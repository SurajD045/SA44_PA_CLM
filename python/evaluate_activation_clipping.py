import json
import csv
import torch
from pathlib import Path
from torch.utils.data import DataLoader

from traffic_sign_model_configs import build_detector
from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_evaluator import TrafficSignCOCOEvaluator
from fuse_frozen_batchnorm import fuse_model


CHECKPOINT_PATH = Path(
    "results/quantization/fp32_bn_fused_checkpoint.pth"
)

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
MAPPING_FILE = "python/traffic_sign_classes.json"
OUTPUT_DIR = Path("results/quantization/activation_clipping")

CLIP_VALUE = 6.0


def collate_fn(batch):
    return tuple(zip(*batch))


def apply_clipping_hook(module, inputs, output):
    if isinstance(output, torch.Tensor):
        return output.clamp(max=CLIP_VALUE)
    return output


def build_and_load_model(device):

    model = build_detector(
        config="B",
        pretrained=False
    )

    fusion_count = fuse_model(model)

    if fusion_count != 20:
        raise RuntimeError(
            f"Expected 20 BN fusion pairs, got {fusion_count}"
        )

    checkpoint = torch.load(
        CHECKPOINT_PATH,
        map_location="cpu",
        weights_only=False
    )

    if not checkpoint.get("bn_fused", False):
        raise RuntimeError("Checkpoint is not BN-fused.")

    model.load_state_dict(
        checkpoint["model_state_dict"],
        strict=True
    )

    model.to(device)
    model.eval()

    return model, checkpoint


def run_evaluation(variant_name, clipped_layers, device, dataset, annotation_file):

    print("\n" + "=" * 75)
    print("EXPERIMENT:", variant_name)
    print("Clipped layers:", clipped_layers if clipped_layers else "None")
    print("=" * 75)

    model, checkpoint = build_and_load_model(device)

    handles = []

    # Register clipping hooks only on selected ReLU modules.
    module_dict = dict(model.named_modules())

    for layer_name in clipped_layers:

        if layer_name not in module_dict:
            raise RuntimeError(
                f"Module not found: {layer_name}"
            )

        module = module_dict[layer_name]

        handles.append(
            module.register_forward_hook(apply_clipping_hook)
        )

        print("Clipping enabled:", layer_name)

    loader = DataLoader(
        dataset,
        batch_size=1,
        shuffle=False,
        num_workers=0,
        collate_fn=collate_fn
    )

    evaluator = TrafficSignCOCOEvaluator(annotation_file)

    try:
        with torch.inference_mode():

            for index, (images, targets) in enumerate(loader):

                images = [
                    image.to(device)
                    for image in images
                ]

                predictions = model(images)

                evaluator.update(predictions, targets)

                if (index + 1) % 50 == 0:
                    print(
                        f"Processed {index + 1}/"
                        f"{len(dataset)} images"
                    )

        metrics = evaluator.synchronize_and_evaluate()

    finally:
        for handle in handles:
            handle.remove()

    print("\nResults:")

    for name, value in metrics.items():
        print(f"{name}: {value:.6f}")

    del model
    if device.type == "cuda":
        torch.cuda.empty_cache()

    return {
        "variant": variant_name,
        "clipped_layers": clipped_layers,
        "checkpoint_epoch": int(checkpoint["epoch"]),
        "metrics": {
            name: float(value)
            for name, value in metrics.items()
        }
    }


def main():

    device = torch.device(
        "cuda" if torch.cuda.is_available() else "cpu"
    )

    print("=" * 75)
    print("ACTIVATION CLIPPING EXPERIMENT")
    print("=" * 75)
    print("Device:", device)
    print("Checkpoint:", CHECKPOINT_PATH)
    print("Clip threshold:", CLIP_VALUE)

    if not CHECKPOINT_PATH.exists():
        raise FileNotFoundError(CHECKPOINT_PATH)

    dataset = TrafficSignDataset(
        root=DATASET_ROOT,
        split="valid",
        class_mapping_file=MAPPING_FILE
    )

    annotation_file = (
        f"{DATASET_ROOT}/valid/_annotations.coco.json"
    )

    print("Validation images:", len(dataset))

    experiments = [
        (
            "baseline_no_clipping",
            []
        ),
        (
            "layer4_block1_clipping",
            [
                "backbone.body.layer4.1.relu"
            ]
        ),
        (
            "rpn_clipping",
            [
                "rpn.head.conv.0.1"
            ]
        ),
        (
            "layer4_and_rpn_clipping",
            [
                "backbone.body.layer4.1.relu",
                "rpn.head.conv.0.1"
            ]
        )
    ]

    all_results = []

    for variant_name, clipped_layers in experiments:

        result = run_evaluation(
            variant_name,
            clipped_layers,
            device,
            dataset,
            annotation_file
        )

        all_results.append(result)

    # Save complete JSON results.
    OUTPUT_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    json_path = OUTPUT_DIR / "activation_clipping_results.json"
    csv_path = OUTPUT_DIR / "activation_clipping_results.csv"

    with open(json_path, "w") as file:
        json.dump(all_results, file, indent=4)

    # Save comparison CSV.
    metric_names = list(
        all_results[0]["metrics"].keys()
    )

    with open(csv_path, "w", newline="") as file:

        writer = csv.writer(file)

        writer.writerow(
            ["variant"] + metric_names
        )

        for result in all_results:

            writer.writerow(
                [result["variant"]]
                + [
                    result["metrics"][metric]
                    for metric in metric_names
                ]
            )

    # Print mAP comparison.
    baseline_map = all_results[0]["metrics"]["mAP"]

    print("\n" + "=" * 75)
    print("FINAL ACTIVATION CLIPPING COMPARISON")
    print("=" * 75)

    print(
        f"{'Variant':35s}"
        f"{'mAP':>12s}"
        f"{'Delta (pp)':>14s}"
    )

    for result in all_results:

        current_map = result["metrics"]["mAP"]
        delta_pp = (current_map - baseline_map) * 100

        print(
            f"{result['variant']:35s}"
            f"{current_map:12.6f}"
            f"{delta_pp:14.4f}"
        )

    print("\nSaved JSON:", json_path)
    print("Saved CSV:", csv_path)


if __name__ == "__main__":
    main()
