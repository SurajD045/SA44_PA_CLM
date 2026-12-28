import csv
import gc
import json
import torch
from pathlib import Path
from torch.utils.data import DataLoader

from traffic_sign_model_configs import build_detector
from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_evaluator import TrafficSignCOCOEvaluator
from fuse_frozen_batchnorm import fuse_model


ROOT = Path("results/quantization")
CANDIDATE_DIR = ROOT / "mixed_rounding"
TAQ_CHECKPOINT = ROOT / "taq/taq_best_fp32.pth"

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
MAPPING_FILE = "python/traffic_sign_classes.json"

OUTPUT_DIR = ROOT / "mixed_rounding"
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


def collate_fn(batch):
    return tuple(zip(*batch))


def main():

    device = torch.device(
        "cuda" if torch.cuda.is_available() else "cpu"
    )

    print("=" * 70)
    print("GLOBAL MIXED-ROUNDING VALIDATION SWEEP")
    print("=" * 70)
    print("Device:", device)

    # Load TAQ checkpoint and original scales.
    checkpoint = torch.load(
        TAQ_CHECKPOINT,
        map_location="cpu",
        weights_only=False
    )

    mse_data = torch.load(
        ROOT / "mse_int4/weights_mse_int4.pt",
        map_location="cpu",
        weights_only=False
    )

    scales = mse_data["scales_per_output_channel"]

    # Load validation data once.
    dataset = TrafficSignDataset(
        root=DATASET_ROOT,
        split="valid",
        class_mapping_file=MAPPING_FILE
    )

    loader = DataLoader(
        dataset,
        batch_size=1,
        shuffle=False,
        num_workers=0,
        collate_fn=collate_fn
    )

    annotation_file = (
        f"{DATASET_ROOT}/valid/_annotations.coco.json"
    )

    print("Validation images:", len(dataset))

    # Build and fuse architecture once.
    model = build_detector(
        config="B",
        pretrained=False
    )

    fusion_count = fuse_model(model)

    if fusion_count != 20:
        raise RuntimeError(
            f"Expected 20 fusion pairs, got {fusion_count}"
        )

    base_state = checkpoint["model_state_dict"]

    results = []

    # Evaluate p = 0.00 to 0.49.
    for step in range(50):

        p = step / 100.0
        filename = f"mixed_p_{step:02d}.pt"
        candidate_path = CANDIDATE_DIR / filename

        print("\n" + "-" * 70)
        print(f"Evaluating p = {p:.2f}")
        print("-" * 70)

        candidate = torch.load(
            candidate_path,
            map_location="cpu",
            weights_only=False
        )

        # Reconstruct the quantized model weights.
        state = {
            key: value.clone()
            for key, value in base_state.items()
        }

        for name, q in candidate["quantized_weights"].items():

            scale = scales[name]

            shape = (
                [q.shape[0]] +
                [1] * (q.ndim - 1)
            )

            scale_broadcast = scale.reshape(shape)

            state[name] = (
                q.float() / scale_broadcast
            ).to(base_state[name].dtype)

        model.load_state_dict(state, strict=True)
        model.to(device)
        model.eval()

        evaluator = TrafficSignCOCOEvaluator(annotation_file)

        with torch.inference_mode():

            for index, (images, targets) in enumerate(loader):

                images = [
                    image.to(device)
                    for image in images
                ]

                predictions = model(images)
                evaluator.update(predictions, targets)

        metrics = evaluator.synchronize_and_evaluate()

        result = {
            "p": p,
            "candidate": filename,
            "metrics": metrics
        }

        results.append(result)

        print(
            f"p={p:.2f} | "
            f"mAP={metrics['mAP']:.6f} | "
            f"mAP50={metrics['mAP50']:.6f} | "
            f"mAP75={metrics['mAP75']:.6f}"
        )

        # Save progress after every candidate.
        with open(
            OUTPUT_DIR / "global_rounding_sweep.json",
            "w"
        ) as file:
            json.dump(results, file, indent=4)

        del candidate, state, evaluator
        gc.collect()

        if device.type == "cuda":
            torch.cuda.empty_cache()

    # Select the highest validation mAP.
    best = max(
        results,
        key=lambda item: item["metrics"]["mAP"]
    )

    # Save CSV.
    with open(
        OUTPUT_DIR / "global_rounding_sweep.csv",
        "w",
        newline=""
    ) as file:

        writer = csv.writer(file)

        writer.writerow([
            "p",
            "mAP",
            "mAP50",
            "mAP75",
            "mAP_small",
            "mAP_medium",
            "mAP_large"
        ])

        for item in results:

            m = item["metrics"]

            writer.writerow([
                item["p"],
                m["mAP"],
                m["mAP50"],
                m["mAP75"],
                m.get("mAP_small"),
                m.get("mAP_medium"),
                m.get("mAP_large")
            ])

    print("\n" + "=" * 70)
    print("GLOBAL MIXED-ROUNDING SWEEP COMPLETE")
    print("=" * 70)

    print("Best p:", best["p"])

    for name, value in best["metrics"].items():
        print(f"{name}: {value:.6f}")

    print("\nSaved:")
    print(OUTPUT_DIR / "global_rounding_sweep.json")
    print(OUTPUT_DIR / "global_rounding_sweep.csv")


if __name__ == "__main__":
    main()
