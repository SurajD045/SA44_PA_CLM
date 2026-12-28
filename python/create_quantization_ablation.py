import torch
from pathlib import Path

original_path = "checkpoints/traffic_sign_B_10epoch/best_model.pth"
quant_path = "results/quantization/weights_int4_per_channel.pt"

output_dir = Path("results/quantization/ablation_checkpoints")
output_dir.mkdir(parents=True, exist_ok=True)

print("Loading original FP32 checkpoint...")
original = torch.load(
    original_path, map_location="cpu", weights_only=False
)

print("Loading INT4 quantized weights...")
quant_data = torch.load(
    quant_path, map_location="cpu", weights_only=False
)

fp32_state = original["model_state_dict"]
quant_weights = quant_data["quantized_weights"]
scales = quant_data["scales_per_output_channel"]

groups = {
    "backbone": ("backbone.body.",),
    "fpn": ("backbone.fpn.",),
    "rpn": ("rpn.",),
    "roi": ("roi_heads.",),
}

variants = {
    "A_backbone": ["backbone"],
    "B_backbone_fpn": ["backbone", "fpn"],
    "C_backbone_fpn_rpn": ["backbone", "fpn", "rpn"],
    "D_all": ["backbone", "fpn", "rpn", "roi"],
}

for variant, selected_groups in variants.items():
    state = {
        key: value.clone()
        for key, value in fp32_state.items()
    }

    replaced = 0

    for name, q in quant_weights.items():
        selected = any(
            name.startswith(prefix)
            for group in selected_groups
            for prefix in groups[group]
        )

        if not selected:
            continue

        scale = scales[name].to(dtype=torch.float32)
        shape = [scale.numel()] + [1] * (q.ndim - 1)

        dequantized = (
            q.to(torch.float32) *
            scale.reshape(shape)
        )

        state[name] = dequantized.to(
            dtype=fp32_state[name].dtype
        )
        replaced += 1

    checkpoint = dict(original)
    checkpoint["model_state_dict"] = state

    output_path = output_dir / f"{variant}.pth"
    torch.save(checkpoint, output_path)

    print(f"\n{variant}")
    print("Quantized layers applied:", replaced)
    print("Saved:", output_path)

print("\nAll ablation checkpoints created successfully.")
