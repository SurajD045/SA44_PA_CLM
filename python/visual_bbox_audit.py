import json
import random
from pathlib import Path
from PIL import Image, ImageDraw
import math

ROOT = Path("data/traffic_signs/traffic_dataset")
OUTPUT = Path("reports/bbox_visual_audit.jpg")

random.seed(42)

annotations = []

for split in ["train", "valid", "test"]:

    filename = (
        "_annotations.cleaned.coco.json"
        if split == "train"
        else "_annotations.coco.json"
    )

    with open(ROOT / split / filename) as f:
        data = json.load(f)

    image_lookup = {
        img["id"]: img for img in data["images"]
    }

    for ann in data["annotations"]:
        x, y, w, h = ann["bbox"]

        annotations.append({
            "split": split,
            "file": image_lookup[ann["image_id"]]["file_name"],
            "bbox": [x, y, w, h],
            "area": w * h,
            "category": ann["category_id"]
        })

annotations.sort(key=lambda a: a["area"])

small = annotations[:4]
medium = annotations[
    len(annotations)//2 - 2:len(annotations)//2 + 2
]
large = annotations[-4:]

selected = small + medium + large

canvas = Image.new("RGB", (1200, 1050), "white")
draw = ImageDraw.Draw(canvas)

cell_w = 400
cell_h = 350

for i, item in enumerate(selected):

    split = item["split"]
    path = ROOT / split / item["file"]

    image = Image.open(path).convert("RGB")
    image.thumbnail((380, 290))

    x0 = (i % 3) * cell_w + 10
    y0 = (i // 3) * cell_h + 35

    canvas.paste(image, (x0, y0))

    scale_x = image.width / 512
    scale_y = image.height / 512

    x, y, w, h = item["bbox"]

    box = (
        x0 + x * scale_x,
        y0 + y * scale_y,
        x0 + (x + w) * scale_x,
        y0 + (y + h) * scale_y
    )

    draw.rectangle(box, outline="red", width=3)

    group = (
        "SMALL" if i < 4
        else "MEDIUM" if i < 8
        else "LARGE"
    )

    draw.text(
        (x0, (i // 3) * cell_h + 8),
        f"{group} | {split} | Category {item['category']}",
        fill="black"
    )

OUTPUT.parent.mkdir(exist_ok=True)
canvas.save(OUTPUT, quality=95)

print("Saved:", OUTPUT)
print("Images inspected:", len(selected))
