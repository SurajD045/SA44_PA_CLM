import json
import math
from pathlib import Path

import torch


TAQ_CHECKPOINT = (
    "results/quantization/taq/taq_best_fp32.pth"
)

MSE_DATA = (
    "results/quantization/mse_int4/weights_mse_int4.pt"
)

OUTPUT_DIR = Path("results/quantization/taq")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

QMIN = -8
QMAX = 7


def pack_int4(q):
    """Pack two signed INT4 values into one byte."""

    values = q.reshape(-1).to(torch.int16)

    # Two's complement, retain lower four bits.
    values = torch.bitwise_and(values, 0x0F)

    original_count = values.numel()

    if original_count % 2:
        values = torch.cat([
            values,
            torch.zeros(1, dtype=torch.int16)
        ])

    low = values[0::2]
    high = values[1::2]

    packed = low | (high << 4)

    return packed.to(torch.uint8)


def main():

    print("=" * 70)
    print("TAQ FINAL INT4 WEIGHT CONVERSION")
    print("=" * 70)

    # --------------------------------------------------
    # 1. Load TAQ fine-tuned checkpoint
    # --------------------------------------------------

    checkpoint = torch.load(
        TAQ_CHECKPOINT,
        map_location="cpu",
        weights_only=False
    )

    if not checkpoint.get("taq", False):
        raise RuntimeError("Checkpoint is not TAQ fine-tuned.")

    if not checkpoint.get("bn_fused", False):
        raise RuntimeError("Checkpoint is not BN-fused.")

    state = checkpoint["model_state_dict"]

    print("TAQ epoch:", checkpoint["epoch"])
    print("TAQ FP32 mAP:", checkpoint["best_map"])

    # --------------------------------------------------
    # 2. Load original MSE-optimal scales
    # --------------------------------------------------

    mse_data = torch.load(
        MSE_DATA,
        map_location="cpu",
        weights_only=False
    )

    scales = mse_data["scales_per_output_channel"]

    print("Available MSE scale tensors:", len(scales))

    # --------------------------------------------------
    # 3. Validate tensor names and shapes
    # --------------------------------------------------

    quantized_weights = {}
    packed_weights = {}
    dequantized_state = {
        key: value.clone()
        for key, value in state.items()
    }

    layer_stats = []

    total_weights = 0
    total_squared_error = 0.0
    total_saturated = 0

    for name, scale in scales.items():

        if name not in state:
            raise KeyError(
                f"Weight tensor missing in TAQ checkpoint: {name}"
            )

        weight = state[name]

        if weight.ndim < 2:
            raise RuntimeError(
                f"Unexpected weight dimensions: {name}"
            )

        output_channels = weight.shape[0]

        if scale.numel() != output_channels:
            raise RuntimeError(
                f"Scale mismatch for {name}: "
                f"{scale.numel()} scales for "
                f"{output_channels} channels"
            )

        # --------------------------------------------------
        # 4. Apply original MSE scales to TAQ weights
        # --------------------------------------------------

        scale_shape = (
            [output_channels]
            + [1] * (weight.ndim - 1)
        )

        scale_broadcast = scale.reshape(scale_shape)

        raw = weight.float() * scale_broadcast

        rounded = torch.round(raw)

        saturated = (
            (rounded < QMIN) | (rounded > QMAX)
        )

        q = rounded.clamp(
            QMIN, QMAX
        ).to(torch.int8)

        dequantized = (
            q.float() / scale_broadcast
        )

        # --------------------------------------------------
        # 5. Store results
        # --------------------------------------------------

        quantized_weights[name] = q
        packed_weights[name] = pack_int4(q)

        dequantized_state[name] = (
            dequantized.to(weight.dtype)
        )

        count = weight.numel()

        mse = torch.mean(
            (weight.float() - dequantized) ** 2
        ).item()

        saturation_count = saturated.sum().item()

        total_weights += count
        total_squared_error += mse * count
        total_saturated += saturation_count

        layer_stats.append({
            "layer": name,
            "shape": list(weight.shape),
            "weights": count,
            "mse": mse,
            "saturated_values": int(saturation_count),
            "saturation_percent": (
                100.0 * saturation_count / count
            )
        })

        print(
            f"{name}: MSE={mse:.8e}, "
            f"saturation={saturation_count}/{count}"
        )

    # --------------------------------------------------
    # 6. Verify all expected tensors were processed
    # --------------------------------------------------

    if len(quantized_weights) != 35:
        raise RuntimeError(
            f"Expected 35 quantized layers, "
            f"found {len(quantized_weights)}"
        )

    overall_mse = total_squared_error / total_weights

    # --------------------------------------------------
    # 7. Save packed INT4 and scale data
    # --------------------------------------------------

    quant_output = {
        "quantized_weights": quantized_weights,
        "scales_per_output_channel": scales,
        "packed_weights": packed_weights,
        "quantization_bits": 4,
        "qmin": QMIN,
        "qmax": QMAX,
        "rounding": "nearest",
        "method": "TAQ with MSE-optimal scales",
        "bn_fused": True
    }

    quant_path = OUTPUT_DIR / "taq_int4_weights.pt"

    torch.save(
        quant_output,
        quant_path
    )

    # --------------------------------------------------
    # 8. Save dequantized TAQ checkpoint for evaluation
    # --------------------------------------------------

    dequant_checkpoint = dict(checkpoint)

    dequant_checkpoint["model_state_dict"] = (
        dequantized_state
    )

    dequant_checkpoint["quantization_method"] = (
        "TAQ INT4 with MSE-optimal scales"
    )

    dequant_checkpoint["quantized"] = True

    dequant_path = (
        OUTPUT_DIR / "taq_int4_dequantized_checkpoint.pth"
    )

    torch.save(
        dequant_checkpoint,
        dequant_path
    )

    # --------------------------------------------------
    # 9. Save metadata
    # --------------------------------------------------

    metadata = {
        "method": "TAQ INT4",
        "bits": 4,
        "qmin": QMIN,
        "qmax": QMAX,
        "rounding": "nearest",
        "scale_source": "MSE per-output-channel scale search",
        "taq_checkpoint_epoch": int(checkpoint["epoch"]),
        "taq_fp32_map": float(checkpoint["best_map"]),
        "quantized_layers": len(quantized_weights),
        "quantized_weights": total_weights,
        "overall_reconstruction_mse": overall_mse,
        "saturated_weights": total_saturated,
        "saturation_percent": (
            100.0 * total_saturated / total_weights
        ),
        "ideal_fp32_weight_storage_mib": (
            total_weights * 4 / (1024 ** 2)
        ),
        "packed_int4_weight_storage_mib": (
            math.ceil(total_weights / 2) / (1024 ** 2)
        ),
        "layers": layer_stats
    }

    metadata_path = OUTPUT_DIR / "taq_int4_metadata.json"

    with open(metadata_path, "w") as file:
        json.dump(metadata, file, indent=4)

    # --------------------------------------------------
    # 10. Summary
    # --------------------------------------------------

    print("\n" + "=" * 70)
    print("TAQ INT4 CONVERSION SUMMARY")
    print("=" * 70)

    print("Quantized layers:", len(quantized_weights))
    print("Quantized weights:", f"{total_weights:,}")
    print("Reconstruction MSE:", f"{overall_mse:.10e}")

    print(
        "Saturated weights:",
        f"{total_saturated:,}"
    )

    print(
        "Saturation percentage:",
        f"{metadata['saturation_percent']:.6f}%"
    )

    print(
        "FP32 storage:",
        f"{metadata['ideal_fp32_weight_storage_mib']:.2f} MiB"
    )

    print(
        "Packed INT4 storage:",
        f"{metadata['packed_int4_weight_storage_mib']:.2f} MiB"
    )

    print("\nSaved:")
    print(quant_path)
    print(dequant_path)
    print(metadata_path)


if __name__ == "__main__":
    main()
