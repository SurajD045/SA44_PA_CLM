import json
from pathlib import Path

import numpy as np
import torch
from PIL import Image
from torch.utils.data import Dataset


class TrafficSignDataset(Dataset):
    def __init__(self, root, split, class_mapping_file):
        self.root = Path(root)
        self.split = split
        self.split_dir = self.root / split

        if split not in ["train", "valid", "test"]:
            raise ValueError("split must be train, valid, or test")

        annotation_name = (
            "_annotations.cleaned.coco.json"
            if split == "train"
            else "_annotations.coco.json"
        )

        annotation_file = self.split_dir / annotation_name

        with open(annotation_file, "r") as f:
            self.coco = json.load(f)

        with open(class_mapping_file, "r") as f:
            mapping = json.load(f)

        self.original_to_model = {
            int(k): int(v)
            for k, v in mapping["original_to_model_id"].items()
        }

        self.images = self.coco["images"]

        self.annotations_by_image = {}

        for ann in self.coco["annotations"]:
            image_id = ann["image_id"]

            self.annotations_by_image.setdefault(
                image_id, []
            ).append(ann)

    def __len__(self):
        return len(self.images)

    def __getitem__(self, index):
        image_info = self.images[index]
        image_id = image_info["id"]

        image_path = self.split_dir / image_info["file_name"]

        image = Image.open(image_path).convert("RGB")
        image_array = np.array(image)

        image_tensor = (
            torch.from_numpy(image_array)
            .permute(2, 0, 1)
            .float() / 255.0
        )

        boxes = []
        labels = []
        areas = []
        iscrowd = []

        for ann in self.annotations_by_image.get(image_id, []):
            original_id = ann["category_id"]

            if original_id not in self.original_to_model:
                continue

            x, y, w, h = ann["bbox"]

            # COCO XYWH -> detector XYXY
            boxes.append([x, y, x + w, y + h])

            # Add 1 because label 0 is reserved for background.
            model_label = self.original_to_model[original_id] + 1
            labels.append(model_label)

            areas.append(w * h)
            iscrowd.append(ann.get("iscrowd", 0))

        target = {
            "boxes": torch.tensor(boxes, dtype=torch.float32).reshape(-1, 4),
            "labels": torch.tensor(labels, dtype=torch.int64),
            "image_id": torch.tensor([image_id]),
            "area": torch.tensor(areas, dtype=torch.float32),
            "iscrowd": torch.tensor(iscrowd, dtype=torch.int64),
        }

        return image_tensor, target
