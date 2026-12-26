
import random
import torch
import numpy as np
import csv
from pathlib import Path

from torchvision.ops import box_iou
from torchvision.models.detection.anchor_utils import AnchorGenerator

from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_model import build_model


# --------------------------------------------------
# 1. CONFIGURATION
# --------------------------------------------------

NUM_IMAGES = 500
RANDOM_SEED = 42

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
CLASS_MAPPING = "python/traffic_sign_classes.json"

ANCHOR_CONFIGS = {
    "A_Baseline": (16, 32, 64, 128, 256),
    "B_Larger": (32, 64, 128, 256, 512),
    "C_Wider": (32, 64, 128, 256, 384),
}

ASPECT_RATIOS = (0.5, 1.0, 2.0)

# Object-size groups based on sqrt(width * height), in pixels.
SIZE_GROUPS = {
    "Small": (0, 32),
    "Medium": (32, 96),
    "Large": (96, float("inf")),
}

IOU_THRESHOLDS = (0.5, 0.7)


# --------------------------------------------------
# 2. DEVICE AND DATASET
# --------------------------------------------------

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

print("Device:", device)

if device.type == "cuda":
    print("GPU:", torch.cuda.get_device_name(0))

dataset = TrafficSignDataset(
    root=DATASET_ROOT,
    split="train",
    class_mapping_file=CLASS_MAPPING
)

num_images = min(NUM_IMAGES, len(dataset))

random.seed(RANDOM_SEED)

image_indices = random.sample(
    range(len(dataset)),
    num_images
)

print("Training images available:", len(dataset))
print("Images selected:", num_images)
print("Random seed:", RANDOM_SEED)


# --------------------------------------------------
# 3. LOAD MODEL
# --------------------------------------------------

model = build_model(pretrained=False)

model.to(device)
model.eval()

print("\nFaster R-CNN model loaded.")


# --------------------------------------------------
# 4. CREATE ANCHOR GENERATORS
# --------------------------------------------------

generators = {}

for name, sizes in ANCHOR_CONFIGS.items():

    generators[name] = AnchorGenerator(
        sizes=tuple((size,) for size in sizes),
        aspect_ratios=(ASPECT_RATIOS,) * len(sizes)
    )

    print(f"{name}: {sizes}")


# --------------------------------------------------
# 5. INITIALIZE RESULT STORAGE
# --------------------------------------------------

results = {}

for config_name in ANCHOR_CONFIGS:

    results[config_name] = {}

    for group_name in SIZE_GROUPS:

        results[config_name][group_name] = []


# --------------------------------------------------
# 6. EVALUATE SIZE-WISE ANCHOR COVERAGE
# --------------------------------------------------

print("\nStarting size-wise anchor evaluation...\n")

with torch.no_grad():

    for processed_count, image_index in enumerate(
        image_indices, start=1
    ):

        image, target = dataset[image_index]

        image = image.to(device)

        target = {
            key: value.to(device) if torch.is_tensor(value) else value
            for key, value in target.items()
        }

        # Apply Faster R-CNN transformation.
        image_list, transformed_targets = model.transform(
            [image],
            [target]
        )

        # Extract FPN feature maps.
        features = model.backbone(image_list.tensors)

        if isinstance(features, torch.Tensor):
            features = {"0": features}

        feature_maps = list(features.values())

        gt_boxes = transformed_targets[0]["boxes"]

        if gt_boxes.numel() == 0:
            continue

        # Calculate the scale of each GT box.
        widths = gt_boxes[:, 2] - gt_boxes[:, 0]
        heights = gt_boxes[:, 3] - gt_boxes[:, 1]

        object_scales = torch.sqrt(widths * heights)

        # Evaluate each anchor configuration.
        for config_name, generator in generators.items():

            anchors = generator(
                image_list,
                feature_maps
            )[0]

            anchors = anchors.to(gt_boxes.device)

            ious = box_iou(gt_boxes, anchors)

            best_ious = ious.max(dim=1).values

            # Separate objects into size groups.
            for group_name, (lower, upper) in SIZE_GROUPS.items():

                mask = (
                    (object_scales >= lower) &
                    (object_scales < upper)
                )

                group_ious = best_ious[mask]

                results[config_name][group_name].extend(
                    group_ious.cpu().tolist()
                )

        if processed_count % 50 == 0:

            print(
                f"Processed {processed_count}/{num_images} images"
            )


# --------------------------------------------------
# 7. DISPLAY SIZE-WISE RESULTS
# --------------------------------------------------

print("\n" + "=" * 75)
print("SIZE-WISE ANCHOR COVERAGE COMPARISON")
print("=" * 75)

summary = {}

for group_name in SIZE_GROUPS:

    print(f"\nOBJECT GROUP: {group_name.upper()}")
    print("-" * 75)

    summary[group_name] = {}

    for config_name in ANCHOR_CONFIGS:

        values = np.asarray(
            results[config_name][group_name],
            dtype=np.float64
        )

        if len(values) == 0:
            print(f"{config_name}: No objects in this group.")
            continue

        metrics = {
            "objects": len(values),
            "mean": np.mean(values),
            "median": np.median(values),
            "coverage_05": np.mean(values >= 0.5) * 100,
            "coverage_07": np.mean(values >= 0.7) * 100,
        }

        summary[group_name][config_name] = metrics

        print(f"\n{config_name}")
        print("Objects:", metrics["objects"])
        print(f"Mean IoU: {metrics['mean']:.4f}")
        print(f"Median IoU: {metrics['median']:.4f}")
        print(
            f"Coverage >= 0.5: "
            f"{metrics['coverage_05']:.2f}%"
        )
        print(
            f"Coverage >= 0.7: "
            f"{metrics['coverage_07']:.2f}%"
        )


# --------------------------------------------------
# 8. SAVE RESULTS TO CSV
# --------------------------------------------------

Path("reports").mkdir(exist_ok=True)

csv_path = "reports/anchor_coverage_by_size.csv"

with open(csv_path, "w", newline="") as file:

    writer = csv.writer(file)

    writer.writerow([
        "Object Group",
        "Configuration",
        "Objects",
        "Mean IoU",
        "Median IoU",
        "Coverage >= 0.5 (%)",
        "Coverage >= 0.7 (%)"
    ])

    for group_name in SIZE_GROUPS:

        for config_name in ANCHOR_CONFIGS:

            metrics = summary[group_name].get(config_name)

            if metrics is None:
                continue

            writer.writerow([
                group_name,
                config_name,
                metrics["objects"],
                f"{metrics['mean']:.4f}",
                f"{metrics['median']:.4f}",
                f"{metrics['coverage_05']:.2f}",
                f"{metrics['coverage_07']:.2f}"
            ])


# --------------------------------------------------
# 9. FINAL STATUS
# --------------------------------------------------

print("\n" + "=" * 75)
print("SIZE-WISE ANCHOR ANALYSIS COMPLETED")
print("=" * 75)

print("Images evaluated:", num_images)
print("Results saved to:", csv_path)
