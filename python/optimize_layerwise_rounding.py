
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
from generate_mixed_rounding import mixed_round


# --------------------------------------------------
# CONFIGURATION
# --------------------------------------------------

ROOT = Path("results/quantization")

TAQ_CHECKPOINT = ROOT / "taq/taq_best_fp32.pth"
MSE_DATA = ROOT / "mse_int4/weights_mse_int4.pt"

OUTPUT_DIR = ROOT / "layerwise_mixed_rounding"
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

PROGRESS_FILE = OUTPUT_DIR / "progress.json"
FINAL_FILE = OUTPUT_DIR / "layerwise_best_weights.pt"
SUMMARY_FILE = OUTPUT_DIR / "layerwise_results.csv"

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
MAPPING_FILE = "python/traffic_sign_classes.json"

INITIAL_P = 0.46
P_VALUES = [i / 100.0 for i in range(50)]

BATCH_SIZE = 1
NUM_WORKERS = 0


# --------------------------------------------------
# HELPERS
# --------------------------------------------------

def collate_fn(batch):
    return tuple(zip(*batch))


def atomic_save_json(data, path):
    temp = path.with_suffix(".tmp")

    with open(temp, "w") as f:
        json.dump(data, f, indent=2)

    temp.replace(path)


def quantize_layer(weight, scale, p):
    weight = weight.float()
    scale = scale.float()

    shape = [weight.shape[0]] + [1] * (weight.ndim - 1)
    scale_broadcast = scale.reshape(shape)

    normalized = weight * scale_broadcast
    q = mixed_round(normalized, p)

    dequantized = q.float() / scale_broadcast

    return dequantized.to(weight.dtype)


def reconstruct_state(base_state, scales, selected_p):
    state = {
        name: tensor.clone()
        for name, tensor in base_state.items()
    }

    for name, scale in scales.items():
        state[name] = quantize_layer(
            base_state[name],
            scale,
            selected_p[name]
        )

    return state


def evaluate_model(model, state, loader, annotation_file, device):

    model.load_state_dict(state, strict=True)
    model.eval()

    evaluator = TrafficSignCOCOEvaluator(annotation_file)

    with torch.inference_mode():

        for images, targets in loader:

            images = [
                image.to(device)
                for image in images
            ]

            predictions = model(images)
            evaluator.update(predictions, targets)

    metrics = evaluator.synchronize_and_evaluate()

    return {
        key: float(value)
        for key, value in metrics.items()
        if isinstance(value, (int, float))
        or hasattr(value, "item")
    }


# --------------------------------------------------
# MAIN
# --------------------------------------------------

def main():

    device = torch.device(
        "cuda" if torch.cuda.is_available() else "cpu"
    )

    print("=" * 75)
    print("LAYER-SPECIFIC MIXED-ROUNDING OPTIMIZATION")
    print("=" * 75)

    print("Device:", device)
    print("Initial p:", INITIAL_P)
    print("Candidate values:", len(P_VALUES))

    if device.type == "cuda":
        print("GPU:", torch.cuda.get_device_name(0))

    # Load TAQ checkpoint.
    checkpoint = torch.load(
        TAQ_CHECKPOINT,
        map_location="cpu",
        weights_only=False
    )

    if not checkpoint.get("taq", False):
        raise RuntimeError("TAQ checkpoint is invalid.")

    if not checkpoint.get("bn_fused", False):
        raise RuntimeError("Checkpoint is not BN fused.")

    base_state = checkpoint["model_state_dict"]

    # Load MSE scales.
    mse_data = torch.load(
        MSE_DATA,
        map_location="cpu",
        weights_only=False
    )

    scales = mse_data["scales_per_output_channel"]

    layer_names = list(scales.keys())

    if len(layer_names) != 35:
        raise RuntimeError(
            f"Expected 35 layers, found {len(layer_names)}"
        )

    # Validate scale mapping.
    for name, scale in scales.items():

        if name not in base_state:
            raise KeyError(f"Missing model weight: {name}")

        weight = base_state[name]

        if scale.numel() != weight.shape[0]:
            raise RuntimeError(
                f"Scale mismatch: {name}"
            )

    # Dataset.
    dataset = TrafficSignDataset(
        root=DATASET_ROOT,
        split="valid",
        class_mapping_file=MAPPING_FILE
    )

    loader = DataLoader(
        dataset,
        batch_size=BATCH_SIZE,
        shuffle=False,
        num_workers=NUM_WORKERS,
        collate_fn=collate_fn
    )

    annotation_file = (
        f"{DATASET_ROOT}/valid/_annotations.coco.json"
    )

    print("Validation images:", len(dataset))
    print("Quantized layers:", len(layer_names))

    # Build and fuse model.
    model = build_detector(
        config="B",
        pretrained=False
    )

    fusion_count = fuse_model(model)

    if fusion_count != 20:
        raise RuntimeError(
            f"Expected 20 fusion pairs, got {fusion_count}"
        )

    model.to(device)

    # --------------------------------------------------
    # INITIALIZE OR RESUME
    # --------------------------------------------------

    if PROGRESS_FILE.exists():

        with open(PROGRESS_FILE) as f:
            progress = json.load(f)

        if progress["layer_names"] != layer_names:
            raise RuntimeError("Layer order differs from saved progress.")

        selected_p = progress["selected_p"]
        layer_index = progress["layer_index"]
        current_results = progress["current_results"]
        current_best = progress["current_best"]

        print("\nResuming previous optimization.")
        print("Completed layers:", layer_index)
        print("Current layer:", (
            layer_names[layer_index]
            if layer_index < len(layer_names)
            else "All complete"
        ))

    else:

        selected_p = {
            name: INITIAL_P
            for name in layer_names
        }

        layer_index = 0
        current_results = []
        current_best = None

        progress = {
            "layer_names": layer_names,
            "selected_p": selected_p,
            "layer_index": layer_index,
            "current_results": current_results,
            "current_best": current_best
        }

        atomic_save_json(progress, PROGRESS_FILE)

    # Reconstruct the current complete model.
    current_state = reconstruct_state(
        base_state,
        scales,
        selected_p
    )

    total_evaluations = 0

    # --------------------------------------------------
    # COORDINATE DESCENT
    # --------------------------------------------------

    while layer_index < len(layer_names):

        layer_name = layer_names[layer_index]

        completed_p = {
            round(item["p"], 2)
            for item in current_results
        }

        print("\n" + "=" * 75)
        print(
            f"LAYER {layer_index + 1}/{len(layer_names)}: "
            f"{layer_name}"
        )
        print("=" * 75)

        # Evaluate remaining p candidates.
        for p in P_VALUES:

            if round(p, 2) in completed_p:
                continue

            candidate_state = {
                name: tensor.clone()
                for name, tensor in current_state.items()
            }

            candidate_state[layer_name] = quantize_layer(
                base_state[layer_name],
                scales[layer_name],
                p
            )

            metrics = evaluate_model(
                model,
                candidate_state,
                loader,
                annotation_file,
                device
            )

            result = {
                "p": p,
                "mAP": metrics["mAP"],
                "mAP50": metrics.get("mAP50"),
                "mAP75": metrics.get("mAP75")
            }

            current_results.append(result)
            total_evaluations += 1

            if (
                current_best is None
                or result["mAP"] > current_best["mAP"]
            ):
                current_best = result.copy()

            print(
                f"p={p:.2f} | "
                f"mAP={result['mAP']:.6f} | "
                f"Best p={current_best['p']:.2f} | "
                f"Best mAP={current_best['mAP']:.6f}"
            )

            # Save after every candidate.
            progress = {
                "layer_names": layer_names,
                "selected_p": selected_p,
                "layer_index": layer_index,
                "current_results": current_results,
                "current_best": current_best
            }

            atomic_save_json(progress, PROGRESS_FILE)

            del candidate_state
            gc.collect()

            if device.type == "cuda":
                torch.cuda.empty_cache()

        # --------------------------------------------------
        # COMMIT BEST P FOR THIS LAYER
        # --------------------------------------------------

        selected_p[layer_name] = current_best["p"]

        print("\nSelected layer configuration:")
        print("Layer:", layer_name)
        print("Selected p:", current_best["p"])
        print("Selected mAP:", current_best["mAP"])

        # Update the complete model with the selected layer p.
        current_state[layer_name] = quantize_layer(
            base_state[layer_name],
            scales[layer_name],
            selected_p[layer_name]
        )

        # Move to next layer.
        layer_index += 1
        current_results = []
        current_best = None

        progress = {
            "layer_names": layer_names,
            "selected_p": selected_p,
            "layer_index": layer_index,
            "current_results": current_results,
            "current_best": current_best
        }

        atomic_save_json(progress, PROGRESS_FILE)

        # Save current selected configuration.
        torch.save(
            {
                "model_state_dict": current_state,
                "selected_p": selected_p,
                "layer_names": layer_names,
                "bn_fused": True,
                "taq": True,
                "rounding": "layerwise_mixed"
            },
            FINAL_FILE
        )

    # --------------------------------------------------
    # FINAL EVALUATION
    # --------------------------------------------------

    print("\nEvaluating final layer-specific model...")

    final_metrics = evaluate_model(
        model,
        current_state,
        loader,
        annotation_file,
        device
    )

    print("\nFINAL LAYER-SPECIFIC RESULTS")

    for key, value in final_metrics.items():
        print(f"{key}: {value:.6f}")

    # Save final checkpoint.
    torch.save(
        {
            "model_state_dict": current_state,
            "selected_p": selected_p,
            "layer_names": layer_names,
            "final_metrics": final_metrics,
            "bn_fused": True,
            "taq": True,
            "rounding": "layerwise_mixed"
        },
        FINAL_FILE
    )

    # Save layer-wise p summary.
    with open(SUMMARY_FILE, "w", newline="") as f:

        writer = csv.writer(f)

        writer.writerow(["layer", "selected_p"])

        for name in layer_names:
            writer.writerow([
                name,
                selected_p[name]
            ])

    progress["final_metrics"] = final_metrics
    progress["complete"] = True

    atomic_save_json(progress, PROGRESS_FILE)

    print("\nSaved final checkpoint:", FINAL_FILE)
    print("Saved layer p values:", SUMMARY_FILE)
    print("Saved progress:", PROGRESS_FILE)


if __name__ == "__main__":
    main()
