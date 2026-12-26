
import argparse
import csv
import json
import random
from pathlib import Path

import numpy as np
import torch
from torch.utils.data import DataLoader

from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_model_configs import build_detector
from traffic_sign_evaluator import TrafficSignCOCOEvaluator


def set_seed(seed):
    random.seed(seed)
    np.random.seed(seed)
    torch.manual_seed(seed)

    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(seed)


def collate_fn(batch):
    return tuple(zip(*batch))


def create_loader(dataset, batch_size, shuffle, workers):
    return DataLoader(
        dataset,
        batch_size=batch_size,
        shuffle=shuffle,
        num_workers=workers,
        pin_memory=torch.cuda.is_available(),
        collate_fn=collate_fn,
        persistent_workers=(workers > 0),
    )


def train_one_epoch(model, loader, optimizer, device, epoch):
    model.train()

    total_loss = 0.0
    batch_count = 0

    for step, (images, targets) in enumerate(loader, start=1):
        images = [image.to(device) for image in images]

        targets = [
            {
                key: value.to(device) if torch.is_tensor(value) else value
                for key, value in target.items()
            }
            for target in targets
        ]

        optimizer.zero_grad(set_to_none=True)

        loss_dict = model(images, targets)
        loss = sum(loss for loss in loss_dict.values())

        if not torch.isfinite(loss):
            raise RuntimeError(
                f"Non-finite loss at epoch {epoch}, batch {step}: "
                f"{loss.item()}"
            )

        loss.backward()
        optimizer.step()

        total_loss += loss.item()
        batch_count += 1

        if step % 100 == 0 or step == len(loader):
            print(
                f"Epoch {epoch} | "
                f"Batch {step}/{len(loader)} | "
                f"Loss: {loss.item():.4f}"
            )

    return total_loss / max(batch_count, 1)


@torch.no_grad()
def evaluate_model(model, loader, evaluator, device):
    model.eval()
    evaluator.reset()

    for images, targets in loader:
        images = [image.to(device) for image in images]

        predictions = model(images)

        evaluator.update(predictions, targets)

    metrics = evaluator.synchronize_and_evaluate()
    evaluator.reset()

    return metrics


def save_checkpoint(
    path,
    model,
    optimizer,
    scheduler,
    epoch,
    best_map,
    config,
    seed,
):
    torch.save(
        {
            "epoch": epoch,
            "config": config,
            "seed": seed,
            "model_state_dict": model.state_dict(),
            "optimizer_state_dict": optimizer.state_dict(),
            "scheduler_state_dict": scheduler.state_dict(),
            "best_map": best_map,
        },
        path,
    )


def main(args):
    set_seed(args.seed)

    if not torch.cuda.is_available():
        raise RuntimeError(
            "CUDA is not available. Training is configured for GPU."
        )

    device = torch.device("cuda")

    print("=" * 60)
    print("TRAFFIC SIGN FASTER R-CNN - FP32 TRAINING")
    print("=" * 60)
    print("Configuration:", args.config)
    print("Device:", torch.cuda.get_device_name(0))
    print("Batch size:", args.batch_size)
    print("Epochs:", args.epochs)
    print("Seed:", args.seed)

    root = "data/traffic_signs/traffic_dataset"
    mapping = "python/traffic_sign_classes.json"

    train_dataset = TrafficSignDataset(
        root=root,
        split="train",
        class_mapping_file=mapping,
    )

    valid_dataset = TrafficSignDataset(
        root=root,
        split="valid",
        class_mapping_file=mapping,
    )

    train_loader = create_loader(
        train_dataset,
        args.batch_size,
        shuffle=True,
        workers=args.workers,
    )

    valid_loader = create_loader(
        valid_dataset,
        args.batch_size,
        shuffle=False,
        workers=args.workers,
    )

    print("Training images:", len(train_dataset))
    print("Validation images:", len(valid_dataset))
    print("Training batches:", len(train_loader))
    print("Validation batches:", len(valid_loader))

    model = build_detector(
        config=args.config,
        pretrained=True,
    ).to(device)

    optimizer = torch.optim.SGD(
        [p for p in model.parameters() if p.requires_grad],
        lr=args.learning_rate,
        momentum=0.9,
        weight_decay=0.0005,
    )

    scheduler = torch.optim.lr_scheduler.StepLR(
        optimizer,
        step_size=5,
        gamma=0.1,
    )

    annotation_file = (
        f"{root}/valid/_annotations.coco.json"
    )

    evaluator = TrafficSignCOCOEvaluator(annotation_file)

    output_dir = Path("checkpoints") / f"traffic_sign_{args.config}_10epoch"
    output_dir.mkdir(parents=True, exist_ok=True)

    metrics_file = output_dir / "training_metrics.csv"

    if not metrics_file.exists():
        with open(metrics_file, "w", newline="") as file:
            writer = csv.writer(file)
            writer.writerow([
                "epoch",
                "train_loss",
                "mAP",
                "mAP50",
                "mAP75",
                "learning_rate",
            ])

    best_map = -1.0

    for epoch in range(1, args.epochs + 1):
        print("\n" + "=" * 60)
        print(f"STARTING EPOCH {epoch}/{args.epochs}")
        print("=" * 60)

        train_loss = train_one_epoch(
            model,
            train_loader,
            optimizer,
            device,
            epoch,
        )

        print(f"\nEpoch {epoch} training loss: {train_loss:.4f}")

        metrics = evaluate_model(
            model,
            valid_loader,
            evaluator,
            device,
        )

        print("\nValidation metrics:")
        for name, value in metrics.items():
            print(f"{name}: {value:.4f}")

        current_lr = optimizer.param_groups[0]["lr"]

        with open(metrics_file, "a", newline="") as file:
            writer = csv.writer(file)
            writer.writerow([
                epoch,
                train_loss,
                metrics["mAP"],
                metrics["mAP50"],
                metrics["mAP75"],
                current_lr,
            ])

        if metrics["mAP"] > best_map:
            best_map = metrics["mAP"]

            save_checkpoint(
                output_dir / "best_model.pth",
                model,
                optimizer,
                scheduler,
                epoch,
                best_map,
                args.config,
                args.seed,
            )

            print("Best checkpoint saved.")

        save_checkpoint(
            output_dir / "last_checkpoint.pth",
            model,
            optimizer,
            scheduler,
            epoch,
            best_map,
            args.config,
            args.seed,
        )

        scheduler.step()

        print(f"\nCompleted epoch {epoch}.")
        print(f"Best validation mAP so far: {best_map:.4f}")

    print("\nTraining completed.")
    print("Checkpoint directory:", output_dir)
    print("Metrics file:", metrics_file)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()

    parser.add_argument(
        "--config",
        choices=["B", "F"],
        default="B",
    )

    parser.add_argument(
        "--epochs",
        type=int,
        default=1,
    )

    parser.add_argument(
        "--batch-size",
        type=int,
        default=2,
    )

    parser.add_argument(
        "--workers",
        type=int,
        default=2,
    )

    parser.add_argument(
        "--learning-rate",
        type=float,
        default=0.001,
    )

    parser.add_argument(
        "--seed",
        type=int,
        default=42,
    )

    args = parser.parse_args()
    main(args)
