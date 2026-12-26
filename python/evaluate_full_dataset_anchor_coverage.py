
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

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
CLASS_MAPPING = "python/traffic_sign_classes.json"

ANCHOR_CONFIGS = {
    "A_Baseline": (16, 32, 64, 128, 256),

    "B_Larger": (32, 64, 128, 256, 512),

    "C_Wider": (32, 64, 128, 256, 384),

    "D_Hybrid_512": (16, 32, 64, 128, 512),

    "E_Hybrid_384": (16, 32, 64, 128, 384),

    "F_Multiscale": (
        (16, 32),
        (32, 64),
        (64, 128),
        (128, 256),
        (256, 512),
    ),
}

ASPECT_RATIOS = (0.5, 1.0, 2.0)

SIZE_GROUPS = {
    "Small": (0, 32),
    "Medium": (32, 96),
    "Large": (96, float("inf")),
}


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

print("Total training images:", len(dataset))


# --------------------------------------------------
# 3. LOAD MODEL
# --------------------------------------------------

model = build_model(pretrained=False)
model.to(device)
model.eval()

print("Faster R-CNN model loaded.")




# --------------------------------------------------
# 4. CREATE ANCHOR GENERATORS
# --------------------------------------------------

generators = {}

for name, sizes in ANCHOR_CONFIGS.items():

    if name == "F_Multiscale":

        generators[name] = AnchorGenerator(
            sizes=sizes,
            aspect_ratios=(ASPECT_RATIOS,) * len(sizes)
        )

    else:

        generators[name] = AnchorGenerator(
            sizes=tuple((size,) for size in sizes),
            aspect_ratios=(ASPECT_RATIOS,) * len(sizes)
        )

    print(f"{name}: {sizes}")

# --------------------------------------------------
# 5. GENERATE ANCHORS ONCE
# --------------------------------------------------

print("\nGenerating anchor grids...")

with torch.no_grad():

    first_image, first_target = dataset[0]

    first_image = first_image.to(device)

    first_target = {
        key: value.to(device) if torch.is_tensor(value) else value
        for key, value in first_target.items()
    }

    image_list, transformed_targets = model.transform(
        [first_image],
        [first_target]
    )

    features = model.backbone(image_list.tensors)

    if isinstance(features, torch.Tensor):
        features = {"0": features}

    feature_maps = list(features.values())

    anchors_by_config = {}

    for name, generator in generators.items():

        anchors = generator(image_list, feature_maps)[0]

        anchors_by_config[name] = anchors.to(device)

        print(
            f"{name}: {len(anchors)} anchors generated"
        )

    reference_image_size = image_list.image_sizes[0]


# --------------------------------------------------
# 6. INITIALIZE RESULT STORAGE
# --------------------------------------------------

results = {
    config_name: {
        group_name: []
        for group_name in SIZE_GROUPS
    }
    for config_name in ANCHOR_CONFIGS
}

total_objects = 0
processed_images = 0


# --------------------------------------------------
# 7. EVALUATE COMPLETE TRAINING DATASET
# --------------------------------------------------

print("\nStarting full-dataset evaluation...\n")

with torch.no_grad():

    for image_index in range(len(dataset)):

        image, target = dataset[image_index]

        image = image.to(device)

        target = {
            key: value.to(device) if torch.is_tensor(value) else value
            for key, value in target.items()
        }

        # Transform image and GT boxes.
        image_list, transformed_targets = model.transform(
            [image],
            [target]
        )

        # Confirm image dimensions are consistent.
        if image_list.image_sizes[0] != reference_image_size:
            raise RuntimeError(
                f"Unexpected image size at index {image_index}: "
                f"{image_list.image_sizes[0]}"
            )

        gt_boxes = transformed_targets[0]["boxes"]

        if gt_boxes.numel() == 0:
            continue

        total_objects += len(gt_boxes)
        processed_images += 1

        widths = gt_boxes[:, 2] - gt_boxes[:, 0]
        heights = gt_boxes[:, 3] - gt_boxes[:, 1]

        object_scales = torch.sqrt(widths * heights)

        # Evaluate all configurations.
        for config_name, anchors in anchors_by_config.items():

            ious = box_iou(gt_boxes, anchors)

            best_ious = ious.max(dim=1).values

            # Separate objects by scale.
            for group_name, (lower, upper) in SIZE_GROUPS.items():

                mask = (
                    (object_scales >= lower) &
                    (object_scales < upper)
                )

                group_ious = best_ious[mask]

                results[config_name][group_name].extend(
                    group_ious.cpu().tolist()
                )

        if (image_index + 1) % 500 == 0:

            print(
                f"Processed {image_index + 1}/{len(dataset)} images"
            )


# --------------------------------------------------
# 8. DISPLAY RESULTS
# --------------------------------------------------

print("\n" + "=" * 75)
print("FULL DATASET ANCHOR COVERAGE RESULTS")
print("=" * 75)

print("Images containing objects:", processed_images)
print("Ground-truth objects evaluated:", total_objects)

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
            print(f"{config_name}: No objects found.")
            continue

        metrics = {
            "objects": len(values),
            "mean": np.mean(values),
            "median": np.median(values),
            "coverage_03": np.mean(values >= 0.3) * 100,
            "coverage_05": np.mean(values >= 0.5) * 100,
            "coverage_07": np.mean(values >= 0.7) * 100,
        }

        summary[group_name][config_name] = metrics

        print(f"\n{config_name}")
        print("Objects:", metrics["objects"])
        print(f"Mean IoU: {metrics['mean']:.4f}")
        print(f"Median IoU: {metrics['median']:.4f}")

        print(
            f"Coverage >= 0.3: "
            f"{metrics['coverage_03']:.2f}%"
        )

        print(
            f"Coverage >= 0.5: "
            f"{metrics['coverage_05']:.2f}%"
        )

        print(
            f"Coverage >= 0.7: "
            f"{metrics['coverage_07']:.2f}%"
        )


# --------------------------------------------------
# 9. SAVE RESULTS
# --------------------------------------------------

Path("reports").mkdir(exist_ok=True)

csv_path = "reports/full_dataset_anchor_coverage.csv"

with open(csv_path, "w", newline="") as file:

    writer = csv.writer(file)

    writer.writerow([
        "Object Group",
        "Configuration",
        "Objects",
        "Mean IoU",
        "Median IoU",
        "Coverage >= 0.3 (%)",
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
                f"{metrics['coverage_03']:.2f}",
                f"{metrics['coverage_05']:.2f}",
                f"{metrics['coverage_07']:.2f}"
            ])


# --------------------------------------------------
# 10. COMPLETION
# --------------------------------------------------

print("\n" + "=" * 75)
print("FULL DATASET ANCHOR EVALUATION COMPLETED")
print("=" * 75)

print("Total images:", len(dataset))
print("Ground-truth objects:", total_objects)
print("Results saved to:", csv_path)
