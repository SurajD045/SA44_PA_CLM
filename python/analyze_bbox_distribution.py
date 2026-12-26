import json
import numpy as np
from pathlib import Path

ROOT = Path("data/traffic_signs/traffic_dataset")

all_widths = []
all_heights = []
all_areas = []
all_ratios = []

for split in ["train", "valid", "test"]:

    annotation_name = (
        "_annotations.cleaned.coco.json"
        if split == "train"
        else "_annotations.coco.json"
    )

    path = ROOT / split / annotation_name

    with open(path) as f:
        data = json.load(f)

    for ann in data["annotations"]:
        x, y, w, h = ann["bbox"]

        if w <= 0 or h <= 0:
            continue

        all_widths.append(w)
        all_heights.append(h)
        all_areas.append(w * h)
        all_ratios.append(w / h)

def report(name, values):
    values = np.array(values)

    print(f"\n{name}")
    for p in [0, 10, 25, 50, 75, 90, 95, 100]:
        print(f"P{p}: {np.percentile(values, p):.2f}")

report("BOX WIDTH", all_widths)
report("BOX HEIGHT", all_heights)
report("ASPECT RATIO (WIDTH / HEIGHT)", all_ratios)

areas = np.array(all_areas) / (512 * 512) * 100

report("IMAGE AREA COVERED BY BOX (%)", areas)

print("\nTOTAL BOXES:", len(all_areas))
print("BBOX DISTRIBUTION ANALYSIS COMPLETED")
