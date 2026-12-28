import csv
import json
from pathlib import Path

import torch
from torch.utils.data import DataLoader

from traffic_sign_model_configs import build_detector
from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_evaluator import TrafficSignCOCOEvaluator
from fuse_frozen_batchnorm import fuse_model


# ---------------------------------------------------------
# Configuration
# ---------------------------------------------------------

FP32_CHECKPOINT = (
    "results/quantization/fp32_bn_fused_checkpoint.pth"
)

MSE_QUANT_DATA = (
    "results/quantization/mse_int4/weights_mse_int4.pt"
)

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
MAPPING_FILE = "python/traffic_sign_classes.json"

OUTPUT_DIR = Path("results/quantization/taq")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

EPOCHS = 5
BATCH_SIZE = 2
WORKERS = 2
LEARNING_RATE = 1e-5
MOMENTUM = 0.9
WEIGHT_DECAY = 0.0005

QMAX = 7


def collate_fn(batch):
    return tuple(zip(*batch))


def move_targets_to_device(targets, device):
    return [
        {
            key: value.to(device)
            if torch.is_tensor(value) else value
            for key, value in target.items()
        }
        for target in targets
    ]


def create_loader(dataset, shuffle):
    return DataLoader(
        dataset,
        batch_size=BATCH_SIZE,
        shuffle=shuffle,
        num_workers=WORKERS,
        pin_memory=True,
        collate_fn=collate_fn,
        persistent_workers=(WORKERS > 0)
    )


def build_thresholds(scales):
    """
    Paper's TAQ threshold:
        Threshold = (2^n - 1) / Sopt

    For signed INT4, positive limit = 7.
    """

    thresholds = {}

    for name, scale in scales.items():
        thresholds[name] = QMAX / scale.float()

    return thresholds


@torch.no_grad()
def apply_taq_constraints(model, thresholds):
    """
    Clamp every quantized weight tensor channelwise
    to [-threshold, +threshold].
    """

    parameter_map = dict(model.named_parameters())

    for name, threshold in thresholds.items():

        if name not in parameter_map:
            raise KeyError(
                f"Quantized parameter not found in model: {name}"
            )

        weight = parameter_map[name]

        if weight.ndim < 2:
            raise RuntimeError(
                f"Unexpected parameter dimensions: {name}"
            )

        threshold = threshold.to(
            device=weight.device,
            dtype=weight.dtype
        )

        shape = (
            [threshold.numel()]
            + [1] * (weight.ndim - 1)
        )

        limit = threshold.reshape(shape)

        weight.copy_(
            torch.maximum(
                torch.minimum(weight, limit),
                -limit
            )
        )


def train_one_epoch(model, loader, optimizer, device, thresholds, epoch):

    model.train()

    total_loss = 0.0

    for step, (images, targets) in enumerate(loader, start=1):

        images = [
            image.to(device)
            for image in images
        ]

        targets = move_targets_to_device(
            targets, device
        )

        optimizer.zero_grad(set_to_none=True)

        loss_dict = model(images, targets)
        total_batch_loss = sum(loss_dict.values())

        if not torch.isfinite(total_batch_loss):
            raise RuntimeError(
                f"Non-finite loss at epoch {epoch}, "
                f"batch {step}"
            )

        total_batch_loss.backward()
        optimizer.step()

        # Apply the paper's threshold constraint
        # immediately after every optimizer update.
        apply_taq_constraints(model, thresholds)

        total_loss += total_batch_loss.item()

        if step % 100 == 0 or step == len(loader):
            print(
                f"Epoch {epoch} | "
                f"Batch {step}/{len(loader)} | "
                f"Loss: {total_batch_loss.item():.5f}"
            )

    return total_loss / max(len(loader), 1)


@torch.inference_mode()
def evaluate(model, loader, evaluator, device):

    model.eval()
    evaluator.reset()

    for images, targets in loader:

        images = [
            image.to(device)
            for image in images
        ]

        predictions = model(images)
        evaluator.update(predictions, targets)

    metrics = evaluator.synchronize_and_evaluate()
    evaluator.reset()

    return metrics


def main():

    torch.manual_seed(42)

    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(42)

    device = torch.device(
        "cuda" if torch.cuda.is_available() else "cpu"
    )

    print("=" * 70)
    print("THRESHOLD-AWARE QUANTIZATION - TAQ FINE-TUNING")
    print("=" * 70)
    print("Device:", device)

    # -----------------------------------------------------
    # 1. Load fused FP32 checkpoint
    # -----------------------------------------------------

    checkpoint = torch.load(
        FP32_CHECKPOINT,
        map_location="cpu",
        weights_only=False
    )

    if not checkpoint.get("bn_fused", False):
        raise RuntimeError("FP32 checkpoint is not BN-fused.")

    model = build_detector(
        config="B",
        pretrained=False
    )

    fusion_count = fuse_model(model)

    if fusion_count != 20:
        raise RuntimeError(
            f"Expected 20 fusion pairs, got {fusion_count}"
        )

    model.load_state_dict(
        checkpoint["model_state_dict"],
        strict=True
    )

    model.to(device)

    # -----------------------------------------------------
    # 2. Load MSE-optimal scales
    # -----------------------------------------------------

    quant_data = torch.load(
        MSE_QUANT_DATA,
        map_location="cpu",
        weights_only=False
    )

    scales = quant_data["scales_per_output_channel"]

    model_parameters = dict(model.named_parameters())

    for name in scales:
        if name not in model_parameters:
            raise KeyError(
                f"Scale has no matching model parameter: {name}"
            )

    thresholds = build_thresholds(scales)

    print("Fusion pairs:", fusion_count)
    print("Quantized layers:", len(scales))
    print("Thresholds calculated:", len(thresholds))

    # -----------------------------------------------------
    # 3. Apply constraints before fine-tuning
    # -----------------------------------------------------

    apply_taq_constraints(model, thresholds)

    # -----------------------------------------------------
    # 4. Load datasets
    # -----------------------------------------------------

    train_dataset = TrafficSignDataset(
        root=DATASET_ROOT,
        split="train",
        class_mapping_file=MAPPING_FILE
    )

    valid_dataset = TrafficSignDataset(
        root=DATASET_ROOT,
        split="valid",
        class_mapping_file=MAPPING_FILE
    )

    train_loader = create_loader(
        train_dataset, shuffle=True
    )

    valid_loader = create_loader(
        valid_dataset, shuffle=False
    )

    evaluator = TrafficSignCOCOEvaluator(
        f"{DATASET_ROOT}/valid/_annotations.coco.json"
    )

    print("Training images:", len(train_dataset))
    print("Validation images:", len(valid_dataset))
    print("Training batches:", len(train_loader))

    # -----------------------------------------------------
    # 5. Optimizer
    # -----------------------------------------------------

    optimizer = torch.optim.SGD(
        model.parameters(),
        lr=LEARNING_RATE,
        momentum=MOMENTUM,
        weight_decay=WEIGHT_DECAY
    )

    scheduler = torch.optim.lr_scheduler.StepLR(
        optimizer,
        step_size=3,
        gamma=0.1
    )

    # -----------------------------------------------------
    # 6. Fine-tuning loop
    # -----------------------------------------------------

    metrics_file = OUTPUT_DIR / "taq_training_metrics.csv"

    with open(metrics_file, "w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow([
            "epoch",
            "train_loss",
            "mAP",
            "mAP50",
            "mAP75",
            "learning_rate"
        ])

    best_map = -1.0

    for epoch in range(1, EPOCHS + 1):

        print("\n" + "=" * 70)
        print(f"TAQ EPOCH {epoch}/{EPOCHS}")
        print("=" * 70)

        train_loss = train_one_epoch(
            model,
            train_loader,
            optimizer,
            device,
            thresholds,
            epoch
        )

        print("Training loss:", f"{train_loss:.6f}")

        metrics = evaluate(
            model,
            valid_loader,
            evaluator,
            device
        )

        print("\nValidation metrics:")

        for name, value in metrics.items():
            print(f"{name}: {value:.6f}")

        current_lr = optimizer.param_groups[0]["lr"]

        with open(metrics_file, "a", newline="") as file:
            writer = csv.writer(file)
            writer.writerow([
                epoch,
                train_loss,
                metrics["mAP"],
                metrics["mAP50"],
                metrics["mAP75"],
                current_lr
            ])

        # Save best TAQ fine-tuned FP32 weights.
        if metrics["mAP"] > best_map:

            best_map = metrics["mAP"]

            torch.save(
                {
                    "model_state_dict": model.state_dict(),
                    "epoch": epoch,
                    "best_map": best_map,
                    "config": "B",
                    "bn_fused": True,
                    "taq": True,
                    "optimizer_state_dict": optimizer.state_dict()
                },
                OUTPUT_DIR / "taq_best_fp32.pth"
            )

            print("Best TAQ checkpoint saved.")

        torch.save(
            {
                "model_state_dict": model.state_dict(),
                "epoch": epoch,
                "best_map": best_map,
                "config": "B",
                "bn_fused": True,
                "taq": True
            },
            OUTPUT_DIR / "taq_last_fp32.pth"
        )

        scheduler.step()

        print("Best TAQ mAP so far:", f"{best_map:.6f}")

    print("\nTAQ FINE-TUNING COMPLETED")
    print("Best validation mAP:", best_map)
    print("Output directory:", OUTPUT_DIR)


if __name__ == "__main__":
    main()
