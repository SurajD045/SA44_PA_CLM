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
    checkpoint_dir = Path(
        "results/quantization/ablation_checkpoints"
    )

    output_dir = Path("results/quantization")
    output_dir.mkdir(parents=True, exist_ok=True)

    variants = [
        ("A_backbone", "A: Backbone INT4"),
        ("B_backbone_fpn", "B: Backbone + FPN INT4"),
        ("C_backbone_fpn_rpn", "C: Backbone + FPN + RPN INT4"),
        ("D_all", "D: All components INT4"),
        ("E_fpn_only", "E: FPN only INT4"),
        ("F_rpn_only", "F: RPN only INT4"),
        ("G_roi_only", "G: ROI Head only INT4"),
    ]

    dataset_root = "data/traffic_signs/traffic_dataset"
    mapping_file = "python/traffic_sign_classes.json"

    device = torch.device(
        "cuda" if torch.cuda.is_available() else "cpu"
    )

    print("Device:", device)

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

    all_results = {}

    for filename, label in variants:
        print("\n" + "=" * 60)
        print("Evaluating:", label)
        print("=" * 60)

        checkpoint_path = checkpoint_dir / f"{filename}.pth"

        checkpoint = torch.load(
            checkpoint_path,
            map_location="cpu",
            weights_only=False
        )

        model = build_detector(config="B", pretrained=False)
        model.load_state_dict(checkpoint["model_state_dict"])
        model.to(device)
        model.eval()

        evaluator = TrafficSignCOCOEvaluator(annotation_file)

        with torch.inference_mode():
            for index, (images, targets) in enumerate(valid_loader):
                images = [image.to(device) for image in images]
                predictions = model(images)
                evaluator.update(predictions, targets)

                if (index + 1) % 50 == 0:
                    print(
                        f"Processed {index + 1}/"
                        f"{len(valid_dataset)} images"
                    )

        metrics = evaluator.synchronize_and_evaluate()

        all_results[filename] = {
            "label": label,
            "checkpoint_epoch": int(checkpoint["epoch"]),
            "checkpoint_best_map": float(checkpoint["best_map"]),
            "metrics": metrics
        }

        print("\nResults:")
        for metric, value in metrics.items():
            print(f"{metric}: {value:.6f}")

        del model
        if device.type == "cuda":
            torch.cuda.empty_cache()

    json_path = output_dir / "quantization_ablation_results.json"
    csv_path = output_dir / "quantization_ablation_results.csv"

    with open(json_path, "w") as file:
        json.dump(all_results, file, indent=4)

    metric_names = list(
        next(iter(all_results.values()))["metrics"].keys()
    )

    with open(csv_path, "w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["experiment", "description"] + metric_names)

        for filename, result in all_results.items():
            writer.writerow([
                filename,
                result["label"]
            ] + [
                result["metrics"][metric]
                for metric in metric_names
            ])

    print("\n" + "=" * 60)
    print("ABLATION SUMMARY")
    print("=" * 60)

    print(f"{'Experiment':<28} {'mAP':>10} {'mAP50':>10} {'mAP75':>10}")

    for filename, result in all_results.items():
        metrics = result["metrics"]
        print(
            f"{filename:<28} "
            f"{metrics.get('mAP', 0):>10.6f} "
            f"{metrics.get('mAP50', 0):>10.6f} "
            f"{metrics.get('mAP75', 0):>10.6f}"
        )

    print("\nSaved:", json_path)
    print("Saved:", csv_path)


if __name__ == "__main__":
    main()
