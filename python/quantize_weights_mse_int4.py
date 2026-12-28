import json
import math
from pathlib import Path

import torch


INPUT_PATH = (
    "results/quantization/fp32_bn_fused_checkpoint.pth"
)

OUTPUT_DIR = Path("results/quantization/mse_int4")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

OUTPUT_PATH = OUTPUT_DIR / "weights_mse_int4.pt"
DEQUANT_PATH = OUTPUT_DIR / "mse_int4_dequantized_checkpoint.pth"
METADATA_PATH = OUTPUT_DIR / "mse_int4_metadata.json"

BITS = 4
QMIN = -8
QMAX = 7
GRID_POINTS = 500


def quantize_channel_mse(weight):
    """
    Paper-based per-output-channel MSE scale search.

    q = clip(round(weight * S), -8, 7)
    reconstructed_weight = q / S
    """

    flat = weight.detach().float().reshape(-1)

    max_abs = flat.abs().max().item()
    std = flat.std(unbiased=False).item()

    if max_abs == 0:
        q = torch.zeros_like(flat, dtype=torch.int8)
        return q, 1.0, 0.0, 0.0

    if std == 0:
        std = max_abs

    s_min = QMAX / max_abs
    s_max = QMAX / (2.0 * std)

    # Protect against a degenerate or reversed interval.
    if s_max < s_min:
        s_max = s_min

    candidates = torch.linspace(
        s_min,
        s_max,
        GRID_POINTS,
        dtype=torch.float32,
        device=flat.device
    )

    best_error = float("inf")
    best_scale = float(s_min)
    best_q = None

    # Evaluate one candidate at a time to control GPU memory.
    for scale_tensor in candidates:
        scale = scale_tensor.item()

        q = torch.round(flat * scale).clamp(
            QMIN, QMAX
        )

        reconstructed = q / scale

        mse = torch.mean(
            (flat - reconstructed) ** 2
        ).item()

        if mse < best_error:
            best_error = mse
            best_scale = scale
            best_q = q.to(torch.int8)

    return (
        best_q,
        best_scale,
        best_error,
        max_abs
    )


def pack_int4(q):
    """
    Pack two signed INT4 values into one byte.
    First value occupies the low nibble.
    """

    values = q.reshape(-1).to(torch.int16)

    # Two's-complement representation in four bits.
    values = torch.bitwise_and(values, 0x0F)

    if values.numel() % 2:
        values = torch.cat([
            values,
            torch.zeros(1, dtype=torch.int16)
        ])

    low = values[0::2]
    high = values[1::2]

    packed = low | (high << 4)

    return packed.to(torch.uint8)


def main():
    print("=" * 65)
    print("PAPER-BASED MSE PER-CHANNEL INT4 QUANTIZATION")
    print("=" * 65)

    checkpoint = torch.load(
        INPUT_PATH,
        map_location="cpu",
        weights_only=False
    )

    if not checkpoint.get("bn_fused", False):
        raise RuntimeError(
            "Input checkpoint is not BN-fused."
        )

    state = checkpoint["model_state_dict"]

    quantized_weights = {}
    scales = {}
    packed_weights = {}
    dequantized_state = {
        key: value.clone()
        for key, value in state.items()
    }

    layer_statistics = []

    total_values = 0
    total_bytes_fp32 = 0
    total_bytes_int4 = 0
    total_squared_error = 0.0

    quantized_layer_count = 0

    for name, weight in state.items():

        if (
            not name.endswith(".weight")
            or weight.ndim < 2
            or not weight.is_floating_point()
        ):
            continue

        print(f"\nProcessing: {name}")

        output_channels = weight.shape[0]
        channel_weights = weight.reshape(
            output_channels, -1
        )

        q_channels = []
        channel_scales = []

        layer_squared_error = 0.0

        for channel_index in range(output_channels):

            q, scale, mse, max_abs = (
                quantize_channel_mse(
                    channel_weights[channel_index]
                )
            )

            q_channels.append(q)
            channel_scales.append(scale)

            channel_size = channel_weights[
                channel_index
            ].numel()

            layer_squared_error += mse * channel_size

        q_tensor = torch.stack(q_channels).reshape(
            weight.shape
        )

        scale_tensor = torch.tensor(
            channel_scales,
            dtype=torch.float32
        )

        scale_shape = (
            [output_channels]
            + [1] * (weight.ndim - 1)
        )

        dequantized = (
            q_tensor.float()
            / scale_tensor.reshape(scale_shape)
        )

        dequantized_state[name] = (
            dequantized.to(weight.dtype)
        )

        quantized_weights[name] = q_tensor
        scales[name] = scale_tensor
        packed_weights[name] = pack_int4(q_tensor)

        count = weight.numel()

        total_values += count
        total_bytes_fp32 += count * 4
        total_bytes_int4 += math.ceil(count / 2)

        total_squared_error += layer_squared_error
        quantized_layer_count += 1

        layer_mse = layer_squared_error / count

        layer_statistics.append({
            "layer": name,
            "shape": list(weight.shape),
            "output_channels": output_channels,
            "weights": count,
            "mse": layer_mse,
            "scale_min": min(channel_scales),
            "scale_max": max(channel_scales),
            "scale_mean": sum(channel_scales)
                          / len(channel_scales)
        })

        print("  Shape:", tuple(weight.shape))
        print("  Output channels:", output_channels)
        print("  MSE:", f"{layer_mse:.10e}")
        print(
            "  Scale range:",
            f"{min(channel_scales):.6f}",
            "to",
            f"{max(channel_scales):.6f}"
        )

    overall_mse = total_squared_error / total_values

    quant_data = {
        "quantized_weights": quantized_weights,
        "scales_per_output_channel": scales,
        "packed_weights": packed_weights,
        "quantization_bits": BITS,
        "qmin": QMIN,
        "qmax": QMAX,
        "grid_points": GRID_POINTS,
        "scale_definition": (
            "q=clip(round(W*S),-8,7); W_dequant=q/S"
        ),
        "bn_fused": True
    }

    torch.save(quant_data, OUTPUT_PATH)

    dequant_checkpoint = dict(checkpoint)
    dequant_checkpoint["model_state_dict"] = (
        dequantized_state
    )
    dequant_checkpoint["quantization_method"] = (
        "MSE per-output-channel INT4"
    )

    torch.save(dequant_checkpoint, DEQUANT_PATH)

    metadata = {
        "method": "MSE-based per-output-channel INT4 PTQ",
        "bits": BITS,
        "qmin": QMIN,
        "qmax": QMAX,
        "grid_points": GRID_POINTS,
        "scale_definition": (
            "q=clip(round(W*S),-8,7); W_dequant=q/S"
        ),
        "batchnorm_fused": True,
        "fusion_pairs": checkpoint.get(
            "bn_fusion_pairs", 0
        ),
        "quantized_layers": quantized_layer_count,
        "quantized_values": total_values,
        "overall_weight_mse": overall_mse,
        "fp32_weight_bytes": total_bytes_fp32,
        "packed_int4_weight_bytes": total_bytes_int4,
        "ideal_weight_storage_reduction_percent": (
            100 * (
                1 - total_bytes_int4 / total_bytes_fp32
            )
        ),
        "layers": layer_statistics
    }

    with open(METADATA_PATH, "w") as file:
        json.dump(metadata, file, indent=4)

    print("\n" + "=" * 65)
    print("QUANTIZATION SUMMARY")
    print("=" * 65)
    print("Quantized layers:", quantized_layer_count)
    print("Quantized weights:", f"{total_values:,}")
    print("Overall weight MSE:", f"{overall_mse:.10e}")
    print(
        "FP32 weight storage:",
        f"{total_bytes_fp32 / (1024**2):.2f} MiB"
    )
    print(
        "Packed INT4 storage:",
        f"{total_bytes_int4 / (1024**2):.2f} MiB"
    )
    print(
        "Ideal weight storage reduction:",
        f"{metadata['ideal_weight_storage_reduction_percent']:.2f}%"
    )

    print("\nSaved files:")
    print(OUTPUT_PATH)
    print(DEQUANT_PATH)
    print(METADATA_PATH)


if __name__ == "__main__":
    main()
