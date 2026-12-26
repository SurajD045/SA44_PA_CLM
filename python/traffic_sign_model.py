import torch
from torchvision.models import ResNet18_Weights
from torchvision.models.detection import FasterRCNN
from torchvision.models.detection.anchor_utils import AnchorGenerator
from torchvision.models.detection.backbone_utils import resnet_fpn_backbone
from torchvision.ops import MultiScaleRoIAlign


NUM_CLASSES = 57  # 56 traffic signs + background


def build_model(pretrained=True):
    weights = ResNet18_Weights.DEFAULT if pretrained else None

    backbone = resnet_fpn_backbone(
        backbone_name="resnet18",
        weights=weights,
        trainable_layers=3
    )

    anchor_generator = AnchorGenerator(
        sizes=((16,), (32,), (64,), (128,), (256,)),
        aspect_ratios=((0.5, 1.0, 2.0),) * 5
    )

    roi_pooler = MultiScaleRoIAlign(
        featmap_names=["0", "1", "2", "3"],
        output_size=7,
        sampling_ratio=2
    )

    model = FasterRCNN(
        backbone=backbone,
        num_classes=NUM_CLASSES,
        rpn_anchor_generator=anchor_generator,
        box_roi_pool=roi_pooler,
        min_size=512,
        max_size=512
    )

    return model


if __name__ == "__main__":
    model = build_model(pretrained=True)

    print("Faster R-CNN with ResNet-18 FPN created.")
    print("Number of classes:", NUM_CLASSES)
    print("Trainable parameters:",
          sum(p.numel() for p in model.parameters() if p.requires_grad))
