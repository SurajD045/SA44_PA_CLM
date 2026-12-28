import json
import csv
import torch
from pathlib import Path
from torch.utils.data import DataLoader

from traffic_sign_model_configs import build_detector
from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_evaluator import TrafficSignCOCOEvaluator


def collate_fn(batch):
    return tuple(zip(*batch))


def main():
    checkpoint_path = Path(
        "results/quantization/fp32_model_with_int4_dequantized_weights.pth"
    )

    dataset_root = "data/traffic_signs/traffic_dataset"
    mapping_file = "python/traffic_sign_classes.json"

    device = torch.device(
        "cuda" if torch.cuda.is_available() else "cpu"
    )

    print("Device:", device)

    # 1. Build the same Config B architecture.
    model = build_detector(config="B", pretrained=False)

    # 2. Load original FP32 checkpoint.
    checkpoint = torch.load(
        checkpoint_path,
        map_location="cpu",
        weights_only=False
    )

    model.load_state_dict(checkpoint["model_state_dict"])
    model.to(device)
    model.eval()

    print("Checkpoint epoch:", checkpoint["epoch"])
    print("Checkpoint best mAP:", checkpoint["best_map"])

    # 3. Load validation dataset.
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

    annotation_file = (
        f"{dataset_root}/valid/_annotations.coco.json"
    )

    evaluator = TrafficSignCOCOEvaluator(annotation_file)

    # 4. Run inference and evaluate.
    with torch.inference_mode():
        for index, (images, targets) in enumerate(valid_loader):
            images = [image.to(device) for image in images]

            predictions = model(images)

            evaluator.update(predictions, targets)

            if (index + 1) % 50 == 0:
                print(
                    f"Processed {index + 1}/{len(valid_dataset)} images"
                )

    # 5. Calculate COCO metrics.
    metrics = evaluator.synchronize_and_evaluate()

    print("\n===== FP32 BASELINE RESULTS =====")
    for name, value in metrics.items():
        print(f"{name}: {value:.6f}")

    # 6. Save results.
    output_dir = Path("results/quantization")
    output_dir.mkdir(parents=True, exist_ok=True)

    output_json = output_dir / "int4_weights_eval.json"
    output_csv = output_dir / "int4_weights_eval.csv"

    result = {
        "model": "Faster R-CNN ResNet18-FPN",
        "config": "B",
        "checkpoint_epoch": int(checkpoint["epoch"]),
        "checkpoint_best_map": float(checkpoint["best_map"]),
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
