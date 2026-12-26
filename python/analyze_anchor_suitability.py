
import json
import numpy as np
from pathlib import Path

ROOT = Path("data/traffic_signs/traffic_dataset")

# Current Faster R-CNN anchor configuration
ANCHOR_SIZES = [16, 32, 64, 128, 256]
ASPECT_RATIOS = [0.5, 1.0, 2.0]

ground_truth_boxes = []

for split in ["train", "valid", "test"]:

    annotation_name = (
        "_annotations.cleaned.coco.json"
        if split == "train"
        else "_annotations.coco.json"
    )

    annotation_path = ROOT / split / annotation_name

    with open(annotation_path) as f:
        data = json.load(f)

    for ann in data["annotations"]:
        x, y, w, h = ann["bbox"]

        if w > 0 and h > 0:
            ground_truth_boxes.append([w, h])

gt = np.array(ground_truth_boxes, dtype=np.float64)

# Generate anchor shapes.
# Torchvision aspect ratio = height / width.
anchors = []

for size in ANCHOR_SIZES:
    for ratio in ASPECT_RATIOS:
        anchor_width = size / np.sqrt(ratio)
        anchor_height = size * np.sqrt(ratio)
        anchors.append([anchor_width, anchor_height])

anchors = np.array(anchors)

# Shape IoU: assumes anchor and GT boxes share the same centre.
def shape_iou(gt_boxes, anchor_boxes):

    intersection = (
        np.minimum(gt_boxes[:, None, 0], anchor_boxes[None, :, 0])
        * np.minimum(gt_boxes[:, None, 1], anchor_boxes[None, :, 1])
    )

    gt_area = gt_boxes[:, 0] * gt_boxes[:, 1]
    anchor_area = anchor_boxes[:, 0] * anchor_boxes[:, 1]

    union = gt_area[:, None] + anchor_area[None, :] - intersection

    return intersection / union

ious = shape_iou(gt, anchors)

best_iou = ious.max(axis=1)
best_anchor = ious.argmax(axis=1)

print("\n========== ANCHOR SUITABILITY ==========")

print("Total ground-truth boxes:", len(gt))
print("Total anchor shapes:", len(anchors))

print("\nBest anchor shape IoU:")
print("Mean:", round(best_iou.mean(), 4))
print("Median:", round(np.median(best_iou), 4))
print("P25:", round(np.percentile(best_iou, 25), 4))
print("P75:", round(np.percentile(best_iou, 75), 4))

for threshold in [0.3, 0.5, 0.7]:
    percentage = np.mean(best_iou >= threshold) * 100
    print(f"Boxes with best IoU >= {threshold}: {percentage:.2f}%")

print("\n========== GROUND-TRUTH COVERAGE BY ANCHOR ==========")

for i, anchor in enumerate(anchors):
    count = np.sum(best_anchor == i)

    print(
        f"Size={ANCHOR_SIZES[i // len(ASPECT_RATIOS)]}, "
        f"Ratio={ASPECT_RATIOS[i % len(ASPECT_RATIOS)]}, "
        f"Best matches={count}"
    )

print("\nANCHOR SUITABILITY ANALYSIS COMPLETED")
