import torch
from torchvision.models import ResNet18_Weights
from torchvision.models.detection import FasterRCNN
from torchvision.models.detection.anchor_utils import AnchorGenerator
from torchvision.models.detection.backbone_utils import resnet_fpn_backbone
from torchvision.ops import MultiScaleRoIAlign

NUM_CLASSES = 57  # 56 traffic-sign classes + background

ANCHOR_CONFIGS = {
    "B": {
        "name": "Larger Anchors",
        "sizes": ((32,), (64,), (128,), (256,), (512,)),
    },
    "F": {
        "name": "Multiscale Anchors",
        "sizes": (
            (16, 32),
            (32, 64),
            (64, 128),
            (128, 256),
            (256, 512),
        ),
    },
}


def build_detector(config="B", pretrained=True):
    if config not in ANCHOR_CONFIGS:
        raise ValueError(f"Unknown configuration: {config}")

    settings = ANCHOR_CONFIGS[config]

    weights = ResNet18_Weights.DEFAULT if pretrained else None

    backbone = resnet_fpn_backbone(
        backbone_name="resnet18",
        weights=weights,
        trainable_layers=3,
    )

    anchor_generator = AnchorGenerator(
        sizes=settings["sizes"],
        aspect_ratios=((0.5, 1.0, 2.0),) * 5,
    )

    roi_pooler = MultiScaleRoIAlign(
        featmap_names=["0", "1", "2", "3"],
        output_size=7,
        sampling_ratio=2,
    )

    model = FasterRCNN(
        backbone,
        num_classes=NUM_CLASSES,
        rpn_anchor_generator=anchor_generator,
        box_roi_pool=roi_pooler,
        min_size=512,
        max_size=512,
    )

    return model


if __name__ == "__main__":
    for config in ["B", "F"]:
        model = build_detector(config=config, pretrained=True)

        total_params = sum(p.numel() for p in model.parameters())

        print(f"\nConfiguration {config}: {ANCHOR_CONFIGS[config]['name']}")
        print("Anchor sizes:", ANCHOR_CONFIGS[config]["sizes"])
        print("Total parameters:", f"{total_params:,}")
        print("Model created successfully.")
