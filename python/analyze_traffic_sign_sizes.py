import json
from pathlib import Path
from collections import Counter

import numpy as np
from PIL import Image


ROOT = Path("data/traffic_signs/traffic_dataset")

splits = ["train", "valid", "test"]

all_widths = []
all_heights = []
image_sizes = []

for split in splits:

    split_dir = ROOT / split

    annotation_file = (
        "_annotations.cleaned.coco.json"
        if split == "train"
        else "_annotations.coco.json"
    )

    with open(split_dir / annotation_file) as f:
        data = json.load(f)

    print(f"\n========== {split.upper()} ==========")

    print("Images:", len(data["images"]))
    print("Annotations:", len(data["annotations"]))

    dimensions = Counter()

    for image_info in data["images"]:
        image_path = split_dir / image_info["file_name"]

        with Image.open(image_path) as img:
            dimensions[img.size] += 1

    print("Most common image dimensions:")

    for size, count in dimensions.most_common(5):
        print(size, ":", count)

    widths = []
    heights = []

    for ann in data["annotations"]:
        x, y, w, h = ann["bbox"]

        if w > 0 and h > 0:
            widths.append(w)
            heights.append(h)

    all_widths.extend(widths)
    all_heights.extend(heights)

    print("Valid bounding boxes:", len(widths))

print("\n========== OVERALL OBJECT SIZE STATISTICS ==========")

for name, values in [
    ("Width", all_widths),
    ("Height", all_heights)
]:
    values = np.array(values)

    print(f"\n{name}")
    print("Minimum:", round(values.min(), 2))
    print("Maximum:", round(values.max(), 2))
    print("Mean:", round(values.mean(), 2))
    print("Median:", round(np.median(values), 2))
    print("25th percentile:", round(np.percentile(values, 25), 2))
    print("75th percentile:", round(np.percentile(values, 75), 2))

print("\nDATASET SIZE ANALYSIS COMPLETED")
