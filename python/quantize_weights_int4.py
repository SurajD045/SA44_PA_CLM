import torch
import json
from pathlib import Path

SOURCE = Path(
    "checkpoints/traffic_sign_B_10epoch/best_model.pth"
)

OUTPUT = Path("results/quantization")
OUTPUT.mkdir(parents=True, exist_ok=True)

checkpoint = torch.load(
    SOURCE,
    map_location="cpu",
    weights_only=False
)

original_state = checkpoint["model_state_dict"]

quantized_state = {}
dequantized_state = {}
scales_dict = {}
packed_dict = {}

total_quantized = 0
total_original_bytes = 0
total_packed_bytes = 0
total_mse = 0.0
layer_count = 0

print("\n===== INT4 WEIGHT QUANTIZATION =====")

for name, tensor in original_state.items():

    # Quantize convolution and linear weight tensors.
    if name.endswith(".weight") and tensor.ndim >= 2:

        weight = tensor.detach().float()
        shape = tuple(weight.shape)

        channels = weight.shape[0]
        flattened = weight.reshape(channels, -1)

        max_abs = flattened.abs().amax(dim=1)

        scales = torch.where(
            max_abs > 0,
            max_abs / 7.0,
            torch.ones_like(max_abs)
        )

        q = torch.clamp(
            torch.round(flattened / scales[:, None]),
            -8,
            7
        ).to(torch.int8)

        reconstructed = (
            q.float() * scales[:, None]
        ).reshape(shape)

        mse = torch.mean(
            (weight - reconstructed) ** 2
        ).item()

        # Convert signed INT4 to unsigned nibble:
        # -8 -> 8, -1 -> 15, 0 -> 0, 7 -> 7.
        nibble = (q.reshape(-1).to(torch.int16) & 0x0F).to(
            torch.uint8
        )

        # Pack two INT4 values into one byte.
        if nibble.numel() % 2:
            nibble = torch.cat([
                nibble,
                torch.zeros(1, dtype=torch.uint8)
            ])

        packed = (
            nibble[0::2] |
            (nibble[1::2] << 4)
        )

        quantized_state[name] = q.reshape(shape)
        dequantized_state[name] = reconstructed
        scales_dict[name] = scales
        packed_dict[name] = packed

        total_quantized += q.numel()
        total_original_bytes += weight.numel() * 4
        total_packed_bytes += packed.numel()
        total_mse += mse
        layer_count += 1

        print(
            f"{name}: shape={shape}, "
            f"channels={channels}, MSE={mse:.8f}"
        )

    else:
        # Keep non-quantized parameters in FP32.
        dequantized_state[name] = tensor.detach().clone()

print("\n===== SUMMARY =====")
print("Quantized layers:", layer_count)
print("Quantized weights:", f"{total_quantized:,}")
print("Average layer MSE:", total_mse / layer_count)
print(
    "Original weight storage:",
    f"{total_original_bytes / (1024**2):.2f} MiB"
)
print(
    "Packed INT4 storage:",
    f"{total_packed_bytes / (1024**2):.2f} MiB"
)

# Save actual signed INT4 codes (stored in int8 containers),
# per-channel scales and packed nibble arrays.
torch.save({
    "format": "signed_int4_twos_complement_nibble",
    "quantized_weights": quantized_state,
    "scales_per_output_channel": scales_dict,
    "packed_weights": packed_dict,
    "weight_shapes": {
        name: tuple(tensor.shape)
        for name, tensor in quantized_state.items()
    }
}, OUTPUT / "weights_int4_per_channel.pt")

# Save a dequantized FP32 checkpoint for fake-quantized evaluation.
eval_checkpoint = dict(checkpoint)
eval_checkpoint["model_state_dict"] = dequantized_state
eval_checkpoint["quantization"] = {
    "method": "per_channel_symmetric_int4",
    "weight_bits": 4
}

torch.save(
    eval_checkpoint,
    OUTPUT / "fp32_model_with_int4_dequantized_weights.pth"
)

metadata = {
    "method": "per_channel_symmetric_int4",
    "weight_bits": 4,
    "quantized_layers": layer_count,
    "quantized_weights": total_quantized,
    "original_weight_storage_MiB": (
        total_original_bytes / (1024**2)
    ),
    "packed_int4_storage_MiB": (
        total_packed_bytes / (1024**2)
    ),
    "average_layer_mse": total_mse / layer_count
}

with open(OUTPUT / "int4_quantization_metadata.json", "w") as f:
    json.dump(metadata, f, indent=4)

print("\nSaved files:")
print(OUTPUT / "weights_int4_per_channel.pt")
print(OUTPUT / "fp32_model_with_int4_dequantized_weights.pth")
print(OUTPUT / "int4_quantization_metadata.json")
