import copy
import torch
from torchvision.ops.misc import FrozenBatchNorm2d
from torchvision.models.resnet import BasicBlock

from traffic_sign_model_configs import build_detector


CHECKPOINT_PATH = (
    "checkpoints/traffic_sign_B_10epoch/best_model.pth"
)

OUTPUT_PATH = (
    "results/quantization/fp32_bn_fused_checkpoint.pth"
)


def fuse_conv_frozen_bn(conv, bn):
    """Fold FrozenBatchNorm2d parameters into a Conv2d."""

    if not isinstance(conv, torch.nn.Conv2d):
        raise TypeError("Expected Conv2d")

    if not isinstance(bn, FrozenBatchNorm2d):
        raise TypeError("Expected FrozenBatchNorm2d")

    fused_conv = copy.deepcopy(conv)

    with torch.no_grad():
        weight = conv.weight
        bias = (
            conv.bias
            if conv.bias is not None
            else torch.zeros(
                conv.out_channels,
                device=weight.device,
                dtype=weight.dtype
            )
        )

        scale = bn.weight * torch.rsqrt(
            bn.running_var + bn.eps
        )

        fused_weight = (
            weight * scale.reshape(-1, 1, 1, 1)
        )

        fused_bias = (
            (bias - bn.running_mean) * scale
            + bn.bias
        )

        fused_conv.weight.copy_(fused_weight)

        if fused_conv.bias is None:
            fused_conv.bias = torch.nn.Parameter(
                fused_bias.clone()
            )
        else:
            fused_conv.bias.copy_(fused_bias)

    return fused_conv


def fuse_model(model):
    body = model.backbone.body
    fusion_count = 0

    # 1. ResNet18 stem
    if isinstance(body.bn1, FrozenBatchNorm2d):
        body.conv1 = fuse_conv_frozen_bn(
            body.conv1, body.bn1
        )
        body.bn1 = torch.nn.Identity()
        fusion_count += 1

    # 2. ResNet18 BasicBlocks
    for module in body.modules():

        if not isinstance(module, BasicBlock):
            continue

        for conv_name, bn_name in [
            ("conv1", "bn1"),
            ("conv2", "bn2"),
        ]:
            conv = getattr(module, conv_name)
            bn = getattr(module, bn_name)

            if isinstance(bn, FrozenBatchNorm2d):
                setattr(
                    module,
                    conv_name,
                    fuse_conv_frozen_bn(conv, bn)
                )
                setattr(
                    module,
                    bn_name,
                    torch.nn.Identity()
                )
                fusion_count += 1

        # Downsample path
        if module.downsample is not None:
            children = list(module.downsample.children())

            if (
                len(children) >= 2
                and isinstance(children[0], torch.nn.Conv2d)
                and isinstance(children[1], FrozenBatchNorm2d)
            ):
                module.downsample[0] = (
                    fuse_conv_frozen_bn(
                        children[0], children[1]
                    )
                )
                module.downsample[1] = torch.nn.Identity()
                fusion_count += 1

    return fusion_count


def main():
    checkpoint = torch.load(
        CHECKPOINT_PATH,
        map_location="cpu",
        weights_only=False
    )

    original = build_detector(
        config="B",
        pretrained=False
    )

    original.load_state_dict(
        checkpoint["model_state_dict"]
    )

    original.eval()

    fused = copy.deepcopy(original)
    fused_count = fuse_model(fused)
    fused.eval()

    # Compare complete detector outputs using the same input.
    torch.manual_seed(42)

    test_image = torch.rand(3, 512, 512)

    with torch.no_grad():
        original_output = original([test_image])[0]
        fused_output = fused([test_image])[0]

    print("\nFUSION VERIFICATION")
    print("-" * 60)
    print("Fusion pairs:", fused_count)

    for key in ["boxes", "scores"]:
        difference = (
            original_output[key] - fused_output[key]
        ).abs()

        max_difference = (
            difference.max().item()
            if difference.numel() > 0 else 0.0
        )

        print(
            f"{key} maximum absolute difference: "
            f"{max_difference:.10f}"
        )

    labels_equal = torch.equal(
        original_output["labels"],
        fused_output["labels"]
    )

    print("Labels identical:", labels_equal)

    if fused_count != 20:
        raise RuntimeError(
            f"Expected 20 fusion pairs, got {fused_count}"
        )

    # Save the fused model state separately.
    output_checkpoint = dict(checkpoint)
    output_checkpoint["model_state_dict"] = (
        fused.state_dict()
    )
    output_checkpoint["bn_fused"] = True
    output_checkpoint["bn_fusion_pairs"] = fused_count

    import os
    os.makedirs(
        "results/quantization",
        exist_ok=True
    )

    torch.save(output_checkpoint, OUTPUT_PATH)

    print("\nSaved fused checkpoint:", OUTPUT_PATH)
    print("Original checkpoint was not modified.")


if __name__ == "__main__":
    main()
