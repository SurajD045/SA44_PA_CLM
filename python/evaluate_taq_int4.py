import json
import csv
import torch
from pathlib import Path
from torch.utils.data import DataLoader

from traffic_sign_model_configs import build_detector
from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_evaluator import TrafficSignCOCOEvaluator
from fuse_frozen_batchnorm import fuse_model


def collate_fn(batch):
    return tuple(zip(*batch))


def main():

    checkpoint_path = Path(
        "results/quantization/taq/"
        "taq_int4_dequantized_checkpoint.pth"
    )

    dataset_root = "data/traffic_signs/traffic_dataset"
    mapping_file = "python/traffic_sign_classes.json"

    device = torch.device(
        "cuda" if torch.cuda.is_available() else "cpu"
    )

    print("=" * 65)
    print("TAQ INT4 WEIGHT QUANTIZATION EVALUATION")
    print("=" * 65)
    print("Device:", device)

    # 1. Build Config B architecture.
    model = build_detector(
        config="B",
        pretrained=False
    )

    # 2. Reproduce fused architecture.
    fusion_count = fuse_model(model)

    print("Fusion pairs:", fusion_count)

    if fusion_count != 20:
        raise RuntimeError(
            f"Expected 20 fusion pairs, got {fusion_count}"
        )

    # 3. Load TAQ INT4 dequantized checkpoint.
    checkpoint = torch.load(
        checkpoint_path,
        map_location="cpu",
        weights_only=False
    )

    if not checkpoint.get("bn_fused", False):
        raise RuntimeError("Checkpoint is not BN-fused.")

    if not checkpoint.get("quantized", False):
        raise RuntimeError("Checkpoint is not marked quantized.")

    model.load_state_dict(
        checkpoint["model_state_dict"],
        strict=True
    )

    model.to(device)
    model.eval()

    print("Checkpoint epoch:", checkpoint["epoch"])
    print("TAQ FP32 best mAP:", checkpoint["best_map"])
    print(
        "Quantization method:",
        checkpoint.get("quantization_method")
    )

    # 4. Validation dataset.
    valid_dataset = TrafficSignDataset(
        root=dataset_root,
        split="valid",
        class_mapping_file=mapping_file
    )

    valid_loader = DataLoader(
        valid_dataset,
        batch_size=1,
        shuffle=False,
        num_workers=0,
        collate_fn=collate_fn
    )

    print("Validation images:", len(valid_dataset))

    annotation_file = (
        f"{dataset_root}/valid/_annotations.coco.json"
    )

    evaluator = TrafficSignCOCOEvaluator(annotation_file)

    # 5. Evaluate.
    with torch.inference_mode():

        for index, (images, targets) in enumerate(valid_loader):

            images = [
                image.to(device)
                for image in images
            ]

            predictions = model(images)

            evaluator.update(predictions, targets)

            if (index + 1) % 50 == 0:
                print(
                    f"Processed {index + 1}/"
                    f"{len(valid_dataset)} images"
                )

    metrics = evaluator.synchronize_and_evaluate()

    print("\n===== TAQ INT4 EVALUATION RESULTS =====")

    for name, value in metrics.items():
        print(f"{name}: {value:.6f}")

    # 6. Save independent result files.
    output_dir = Path("results/quantization/taq")
    output_dir.mkdir(parents=True, exist_ok=True)

    output_json = output_dir / "taq_int4_eval.json"
    output_csv = output_dir / "taq_int4_eval.csv"

    result = {
        "model": "Faster R-CNN ResNet18-FPN",
        "config": "B",
        "quantization": "TAQ fine-tuning with MSE per-channel INT4 scales",
        "batchnorm_fused": True,
        "fusion_pairs": fusion_count,
        "checkpoint_epoch": int(checkpoint["epoch"]),
        "taq_fp32_best_map": float(checkpoint["best_map"]),
        "inference_note": (
            "INT4 weights dequantized to FP32 before inference; "
            "not native INT4 arithmetic."
        ),
        "metrics": metrics
    }

    with open(output_json, "w") as file:
        json.dump(result, file, indent=4)

    with open(output_csv, "w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["metric", "value"])

        for name, value in metrics.items():
            writer.writerow([name, value])

    print("\nSaved:", output_json)
    print("Saved:", output_csv)


if __name__ == "__main__":
    main()
