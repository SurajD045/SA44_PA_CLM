
import numpy as np
from collections import Counter

from traffic_sign_dataset import TrafficSignDataset


# --------------------------------------------------
# CONFIGURATION
# --------------------------------------------------

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
CLASS_MAPPING = "python/traffic_sign_classes.json"

SIZE_GROUPS = {
    "Small": (0, 32),
    "Medium": (32, 96),
    "Large": (96, float("inf")),
}


# --------------------------------------------------
# LOAD COMPLETE TRAINING DATASET
# --------------------------------------------------

dataset = TrafficSignDataset(
    root=DATASET_ROOT,
    split="train",
    class_mapping_file=CLASS_MAPPING
)

print("Total training images:", len(dataset))


# --------------------------------------------------
# ANALYSE ALL GROUND-TRUTH BOXES
# --------------------------------------------------

all_scales = []
group_counts = Counter()
image_counts = Counter()

for image_index in range(len(dataset)):

    image, target = dataset[image_index]

    boxes = target["boxes"]

    if boxes.numel() == 0:
        continue

    widths = boxes[:, 2] - boxes[:, 0]
    heights = boxes[:, 3] - boxes[:, 1]

    scales = (widths * heights).sqrt().numpy()

    all_scales.extend(scales.tolist())

    for scale in scales:

        for group_name, (lower, upper) in SIZE_GROUPS.items():

            if lower <= scale < upper:
                group_counts[group_name] += 1
                break

    # Count images containing at least one object in each group.
    for group_name, (lower, upper) in SIZE_GROUPS.items():

        if np.any((scales >= lower) & (scales < upper)):
            image_counts[group_name] += 1

    if (image_index + 1) % 1000 == 0:
        print(f"Processed {image_index + 1}/{len(dataset)} images")


# --------------------------------------------------
# DISPLAY RESULTS
# --------------------------------------------------

all_scales = np.asarray(all_scales)

print("\n" + "=" * 65)
print("FULL TRAINING DATASET OBJECT-SIZE DISTRIBUTION")
print("=" * 65)

print("Total ground-truth objects:", len(all_scales))

print("\nOBJECT SIZE GROUPS")

for group_name in SIZE_GROUPS:

    count = group_counts[group_name]

    percentage = count / len(all_scales) * 100

    print(
        f"{group_name}: {count} objects "
        f"({percentage:.2f}%)"
    )

print("\nIMAGES CONTAINING EACH OBJECT GROUP")

for group_name in SIZE_GROUPS:

    print(
        f"{group_name}: {image_counts[group_name]} images"
    )

print("\nOBJECT SCALE STATISTICS")

print(f"Minimum: {np.min(all_scales):.2f} px")
print(f"Maximum: {np.max(all_scales):.2f} px")
print(f"Mean: {np.mean(all_scales):.2f} px")
print(f"Median: {np.median(all_scales):.2f} px")
print(f"P25: {np.percentile(all_scales, 25):.2f} px")
print(f"P75: {np.percentile(all_scales, 75):.2f} px")
print(f"P90: {np.percentile(all_scales, 90):.2f} px")

print("\nFULL DATASET SIZE ANALYSIS COMPLETED.")
