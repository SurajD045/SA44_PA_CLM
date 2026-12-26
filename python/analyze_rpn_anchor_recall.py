
import torch
import numpy as np

from torchvision.ops import box_iou

from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_model import build_model


# ==================================================
# CONFIGURATION
# ==================================================

ROOT = "data/traffic_signs/traffic_dataset"
CLASS_MAPPING = "python/traffic_sign_classes.json"

NUM_IMAGES = 100

device = torch.device(
    "cuda" if torch.cuda.is_available() else "cpu"
)

print("Device:", device)


# ==================================================
# LOAD DATASET
# ==================================================

dataset = TrafficSignDataset(
    root=ROOT,
    split="train",
    class_mapping_file=CLASS_MAPPING
)

num_images = min(NUM_IMAGES, len(dataset))

print("Training images available:", len(dataset))
print("Images selected for analysis:", num_images)


# ==================================================
# BUILD FASTER R-CNN MODEL
# ==================================================

model = build_model(pretrained=False)
model.to(device)
model.eval()

print("Faster R-CNN model loaded.")
print("Anchor configuration:", model.rpn.anchor_generator.sizes)
print("Aspect ratios:", model.rpn.anchor_generator.aspect_ratios)


# ==================================================
# ACTUAL RPN ANCHOR RECALL ANALYSIS
# ==================================================

all_best_ious = []

with torch.no_grad():

    for index in range(num_images):

        # Load image and annotations
        image, target = dataset[index]

        image = image.to(device)

        # Apply Faster R-CNN transformations
        image_list, transformed_targets = model.transform(
            [image],
            [target]
        )

        # Extract FPN feature maps
        features = model.backbone(image_list.tensors)

        if isinstance(features, torch.Tensor):
            features = {"0": features}

        feature_maps = list(features.values())

        # Generate actual anchors at FPN locations
        anchors = model.rpn.anchor_generator(
            image_list,
            feature_maps
        )[0]

        # Get transformed ground-truth boxes
        gt_boxes = transformed_targets[0]["boxes"]

        # Ensure both tensors use the same device
        anchors = anchors.to(gt_boxes.device)

        if len(gt_boxes) == 0:
            continue

        # Calculate IoU between GT boxes and all anchors
        ious = box_iou(gt_boxes, anchors)

        # Find best matching anchor for each GT object
        best_ious = ious.max(dim=1).values

        all_best_ious.extend(
            best_ious.cpu().numpy().tolist()
        )

        if (index + 1) % 10 == 0:
            print(f"Processed {index + 1}/{num_images} images")


# ==================================================
# RESULTS
# ==================================================

results = np.array(all_best_ious)

if len(results) == 0:
    raise RuntimeError("No ground-truth boxes were evaluated.")

print("\n========== ACTUAL RPN ANCHOR RECALL ==========")

print("Images selected:", num_images)
print("Ground-truth objects evaluated:", len(results))

print("\nBest anchor IoU statistics:")

print("Mean:", round(results.mean(), 4))
print("Median:", round(np.median(results), 4))
print("P25:", round(np.percentile(results, 25), 4))
print("P75:", round(np.percentile(results, 75), 4))

print("\nAnchor coverage:")

for threshold in [0.3, 0.5, 0.7]:

    recall = np.mean(results >= threshold) * 100

    print(
        f"Coverage at IoU >= {threshold}: "
        f"{recall:.2f}%"
    )

print("\nACTUAL RPN ANCHOR ANALYSIS COMPLETED")
