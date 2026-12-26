
from pathlib import Path

import torch
from pycocotools.coco import COCO
from pycocotools.cocoeval import COCOeval


class TrafficSignCOCOEvaluator:
    """
    COCO evaluator for the traffic-sign Faster R-CNN model.

    Model labels:
        0      = background
        1-56   = traffic-sign classes

    Original COCO category IDs:
        1-56   = traffic-sign classes
    """

    def __init__(self, annotation_file):
        self.annotation_file = Path(annotation_file)

        if not self.annotation_file.exists():
            raise FileNotFoundError(self.annotation_file)

        self.coco_gt = COCO(str(self.annotation_file))

        # COCOeval uses annotation ID 0 as an unmatched sentinel.
        # Reassign positive IDs in memory without modifying the source JSON.
        for new_id, annotation in enumerate(
            self.coco_gt.dataset["annotations"], start=1
        ):
            annotation["id"] = new_id

        # Rebuild COCO indexes after changing annotation IDs.
        self.coco_gt.createIndex()

        # Only categories that have ground-truth annotations.
        annotated_ids = {
            ann["category_id"]
            for ann in self.coco_gt.dataset["annotations"]
        }

        self.category_ids = sorted(annotated_ids)

        assert len(self.category_ids) == 56, (
            f"Expected 56 annotated categories, got {len(self.category_ids)}"
        )

        assert 0 not in self.category_ids, (
            "Background category 0 must not be evaluated."
        )

        self.image_ids = set(self.coco_gt.getImgIds())
        self.results = []

        print("COCO evaluator initialized.")
        print("Images:", len(self.image_ids))
        print("Annotated categories:", len(self.category_ids))

    def update(self, predictions, targets):
        """
        Add predictions for a batch.

        predictions: list of Faster R-CNN prediction dictionaries.
        targets: list of dataset target dictionaries.
        """

        if len(predictions) != len(targets):
            raise ValueError(
                "Predictions and targets batch sizes differ."
            )

        for prediction, target in zip(predictions, targets):

            image_id = int(
                target["image_id"].reshape(-1)[0].item()
            )

            if image_id not in self.image_ids:
                raise ValueError(
                    f"Image ID {image_id} not found in COCO annotations."
                )

            boxes = prediction["boxes"].detach().cpu()
            labels = prediction["labels"].detach().cpu()
            scores = prediction["scores"].detach().cpu()

            for box, label, score in zip(boxes, labels, scores):

                model_label = int(label.item())

                # Exclude background and unknown classes.
                if model_label not in self.category_ids:
                    continue

                x1, y1, x2, y2 = box.tolist()

                width = max(0.0, x2 - x1)
                height = max(0.0, y2 - y1)

                if width <= 0 or height <= 0:
                    continue

                self.results.append({
                    "image_id": image_id,
                    "category_id": model_label,
                    "bbox": [
                        float(x1),
                        float(y1),
                        float(width),
                        float(height)
                    ],
                    "score": float(score.item())
                })

    def synchronize_and_evaluate(self):
        """
        Run COCO bbox evaluation and return standard metrics.
        """

        if not self.results:
            raise RuntimeError(
                "No predictions available. Cannot calculate COCO metrics."
            )

        coco_dt = self.coco_gt.loadRes(self.results)

        evaluator = COCOeval(
            self.coco_gt,
            coco_dt,
            iouType="bbox"
        )

        evaluator.params.imgIds = sorted(self.image_ids)
        evaluator.params.catIds = self.category_ids

        evaluator.evaluate()
        evaluator.accumulate()
        evaluator.summarize()

        stats = evaluator.stats

        metrics = {
            "mAP": float(stats[0]),
            "mAP50": float(stats[1]),
            "mAP75": float(stats[2]),
            "mAP_small": float(stats[3]),
            "mAP_medium": float(stats[4]),
            "mAP_large": float(stats[5]),
        }

        return metrics

    def reset(self):
        self.results = []


if __name__ == "__main__":

    annotation_file = (
        "data/traffic_signs/traffic_dataset/"
        "valid/_annotations.coco.json"
    )

    evaluator = TrafficSignCOCOEvaluator(annotation_file)

    print("\nEvaluator setup test passed.")
    print("COCO category IDs:", evaluator.category_ids)
