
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
# 3. LOAD FASTER R-CNN MODEL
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


# Store best IoU values for every ground-truth object.
results = {
    name: [] for name in ANCHOR_CONFIGS
}


# --------------------------------------------------
# 5. EVALUATE ANCHOR CONFIGURATIONS
# --------------------------------------------------

print("\nStarting anchor evaluation...\n")

with torch.no_grad():

    for processed_count, image_index in enumerate(
        image_indices, start=1
    ):

        # Load image and target.
        image, target = dataset[image_index]

        image = image.to(device)

        # Move target tensors to the same device.
        target = {
            key: value.to(device) if torch.is_tensor(value) else value
            for key, value in target.items()
        }

        # Apply Faster R-CNN image transformation.
        image_list, transformed_targets = model.transform(
            [image],
            [target]
        )

        # Extract FPN feature maps.
        features = model.backbone(image_list.tensors)

        if isinstance(features, torch.Tensor):
            features = {"0": features}

        feature_maps = list(features.values())

        # Ground-truth boxes after transformation.
        gt_boxes = transformed_targets[0]["boxes"]

        if gt_boxes.numel() == 0:
            continue

        # Evaluate all configurations on identical feature maps.
        for name, generator in generators.items():

            anchors = generator(
                image_list,
                feature_maps
            )[0]

            # Ensure anchors and GT boxes are on the same device.
            anchors = anchors.to(gt_boxes.device)

            # Calculate IoU between GT boxes and generated anchors.
            ious = box_iou(gt_boxes, anchors)

            # Find the best matching anchor for each GT object.
            best_ious = ious.max(dim=1).values

            results[name].extend(
                best_ious.cpu().tolist()
            )

        # Display progress.
        if processed_count % 50 == 0:

            print(
                f"Processed {processed_count}/{num_images} images"
            )


# --------------------------------------------------
# 6. CALCULATE AND DISPLAY RESULTS
# --------------------------------------------------

print("\n" + "=" * 65)
print("ANCHOR CONFIGURATION COMPARISON")
print("=" * 65)

summary = {}

for name, values in results.items():

    values = np.asarray(values, dtype=np.float64)

    if len(values) == 0:

        print(f"\n{name}: No ground-truth objects evaluated.")
        continue

    summary[name] = {

        "objects": len(values),

        "mean": np.mean(values),

        "median": np.median(values),

        "p25": np.percentile(values, 25),

        "p75": np.percentile(values, 75),

        "coverage_03": np.mean(values >= 0.3) * 100,

        "coverage_05": np.mean(values >= 0.5) * 100,

        "coverage_07": np.mean(values >= 0.7) * 100,
    }

    print(f"\n{name}")
    print("-" * 45)

    print("Objects evaluated:", len(values))

    print(
        f"Mean best IoU: "
        f"{summary[name]['mean']:.4f}"
    )

    print(
        f"Median best IoU: "
        f"{summary[name]['median']:.4f}"
    )

    print(
        f"P25: "
        f"{summary[name]['p25']:.4f}"
    )

    print(
        f"P75: "
        f"{summary[name]['p75']:.4f}"
    )

    print(
        f"Coverage at IoU >= 0.3: "
        f"{summary[name]['coverage_03']:.2f}%"
    )

    print(
        f"Coverage at IoU >= 0.5: "
        f"{summary[name]['coverage_05']:.2f}%"
    )

    print(
        f"Coverage at IoU >= 0.7: "
        f"{summary[name]['coverage_07']:.2f}%"
    )


# --------------------------------------------------
# 7. SAVE RESULTS TO CSV
# --------------------------------------------------

Path("reports").mkdir(exist_ok=True)

csv_path = "reports/anchor_configuration_comparison_500.csv"

with open(csv_path, "w", newline="") as file:

    writer = csv.writer(file)

    writer.writerow([
        "Configuration",
        "Anchor Sizes",
        "Objects",
        "Mean IoU",
        "Median IoU",
        "P25",
        "P75",
        "Coverage >= 0.3 (%)",
        "Coverage >= 0.5 (%)",
        "Coverage >= 0.7 (%)"
    ])

    for name, metrics in summary.items():

        writer.writerow([
            name,
            str(ANCHOR_CONFIGS[name]),
            metrics["objects"],
            f"{metrics['mean']:.4f}",
            f"{metrics['median']:.4f}",
            f"{metrics['p25']:.4f}",
            f"{metrics['p75']:.4f}",
            f"{metrics['coverage_03']:.2f}",
            f"{metrics['coverage_05']:.2f}",
            f"{metrics['coverage_07']:.2f}"
        ])


# --------------------------------------------------
# 8. FINAL STATUS
# --------------------------------------------------

print("\n" + "=" * 65)
print("ANCHOR COMPARISON COMPLETED")
print("=" * 65)

print("Images evaluated:", num_images)
print("Results saved to:", csv_path)
