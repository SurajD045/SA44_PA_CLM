
import torch
import time

from torchvision.models.detection.anchor_utils import AnchorGenerator
from torchvision.ops import MultiScaleRoIAlign
from torchvision.models.detection import FasterRCNN
from torchvision.models.detection.backbone_utils import resnet_fpn_backbone
from torchvision.models import ResNet18_Weights

from traffic_sign_dataset import TrafficSignDataset


# --------------------------------------------------
# 1. CONFIGURATION
# --------------------------------------------------

NUM_CLASSES = 57

DATASET_ROOT = "data/traffic_signs/traffic_dataset"
CLASS_MAPPING = "python/traffic_sign_classes.json"

ASPECT_RATIOS = ((0.5, 1.0, 2.0),) * 5

CONFIGURATIONS = {
    "Model_B": (
        (32,), (64,), (128,), (256,), (512,)
    ),

    "Model_F": (
        (16, 32),
        (32, 64),
        (64, 128),
        (128, 256),
        (256, 512),
    ),
}


# --------------------------------------------------
# 2. DEVICE
# --------------------------------------------------

device = torch.device(
    "cuda" if torch.cuda.is_available() else "cpu"
)

print("Device:", device)

if device.type == "cuda":
    print("GPU:", torch.cuda.get_device_name(0))
    torch.cuda.reset_peak_memory_stats()


# --------------------------------------------------
# 3. BUILD DETECTOR
# --------------------------------------------------

def build_detector(anchor_sizes):

    backbone = resnet_fpn_backbone(
        backbone_name="resnet18",
        weights=None,
        trainable_layers=3
    )

    anchor_generator = AnchorGenerator(
        sizes=anchor_sizes,
        aspect_ratios=ASPECT_RATIOS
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


# --------------------------------------------------
# 4. LOAD ONE VALIDATION IMAGE
# --------------------------------------------------

dataset = TrafficSignDataset(
    root=DATASET_ROOT,
    split="valid",
    class_mapping_file=CLASS_MAPPING
)

image, target = dataset[0]

image = image.to(device)

target = {
    key: value.to(device) if torch.is_tensor(value) else value
    for key, value in target.items()
}

print("\nValidation dataset loaded.")
print("Image shape:", image.shape)
print("Ground-truth objects:", len(target["boxes"]))


# --------------------------------------------------
# 5. TEST BOTH CONFIGURATIONS
# --------------------------------------------------

comparison_results = {}

for name, anchor_sizes in CONFIGURATIONS.items():

    print("\n" + "=" * 60)
    print("TESTING:", name)
    print("=" * 60)

    if device.type == "cuda":
        torch.cuda.empty_cache()
        torch.cuda.reset_peak_memory_stats()

    model = build_detector(anchor_sizes)
    model = model.to(device)

    total_parameters = sum(
        parameter.numel()
        for parameter in model.parameters()
    )

    print("Total parameters:", total_parameters)

    # Verify anchors and RPN output channels.
    anchors_per_location = [
        len(sizes) * len(ratios)
        for sizes, ratios in zip(
            anchor_sizes, ASPECT_RATIOS
        )
    ]

    print("Anchors per FPN level:", anchors_per_location)

    print(
        "RPN objectness output channels:",
        model.rpn.head.cls_logits.out_channels
    )

    print(
        "RPN regression output channels:",
        model.rpn.head.bbox_pred.out_channels
    )

    # Training-mode forward pass.
    model.train()

    start_time = time.time()

    losses = model(
        [image],
        [target]
    )

    total_loss = sum(losses.values())

    if not torch.isfinite(total_loss):
        raise RuntimeError(
            f"{name}: Non-finite training loss detected."
        )

    if device.type == "cuda":
        torch.cuda.synchronize()

    train_time = time.time() - start_time

    print("\nTraining-mode forward pass:")

    for loss_name, loss_value in losses.items():
        print(
            f"{loss_name}: {loss_value.item():.4f}"
        )

    print(f"Total loss: {total_loss.item():.4f}")
    print(f"Forward-pass time: {train_time:.3f} seconds")

    # Evaluation-mode forward pass.
    model.eval()

    with torch.no_grad():

        start_time = time.time()

        predictions = model([image])

        if device.type == "cuda":
            torch.cuda.synchronize()

        inference_time = time.time() - start_time

    print("\nEvaluation-mode forward pass:")

    print(
        "Predicted boxes:",
        predictions[0]["boxes"].shape
    )

    print(
        "Predicted scores:",
        predictions[0]["scores"].shape
    )

    print(
        "Predicted labels:",
        predictions[0]["labels"].shape
    )

    print(
        f"Inference time: {inference_time:.3f} seconds"
    )

    peak_memory = None

    if device.type == "cuda":

        peak_memory = (
            torch.cuda.max_memory_allocated() / (1024 ** 2)
        )

        print(
            f"Peak GPU memory: {peak_memory:.2f} MB"
        )

    comparison_results[name] = {
        "parameters": total_parameters,
        "anchors_per_location": anchors_per_location,
        "train_time": train_time,
        "inference_time": inference_time,
        "peak_memory_mb": peak_memory,
        "total_loss": total_loss.item()
    }

    del model
    del losses
    del predictions

    if device.type == "cuda":
        torch.cuda.empty_cache()


# --------------------------------------------------
# 6. SUMMARY
# --------------------------------------------------

print("\n" + "=" * 60)
print("DETECTOR CONFIGURATION COMPARISON")
print("=" * 60)

for name, result in comparison_results.items():

    print(f"\n{name}")

    print("Parameters:", result["parameters"])

    print(
        "Anchors per FPN level:",
        result["anchors_per_location"]
    )

    print(
        f"Training forward time: "
        f"{result['train_time']:.3f} seconds"
    )

    print(
        f"Inference time: "
        f"{result['inference_time']:.3f} seconds"
    )

    print(
        f"Peak GPU memory: "
        f"{result['peak_memory_mb']}"
    )

print("\nDETECTOR CONFIGURATION TEST COMPLETED.")
