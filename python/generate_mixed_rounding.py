import json
import torch
from pathlib import Path

TAQ_CHECKPOINT = Path(
    "results/quantization/taq/taq_best_fp32.pth"
)

MSE_DATA = Path(
    "results/quantization/mse_int4/weights_mse_int4.pt"
)

OUTPUT_DIR = Path(
    "results/quantization/mixed_rounding"
)

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

QMIN = -8
QMAX = 7


def mixed_round(x, p):
    """
    Paper-based mixed rounding.

    R1: 0 <= fractional_part < p
        Nearest rounding.

    R2: p <= fractional_part <= 1-p
        Alternating rounding down/up in original
        flattened tensor order.

    R3: 1-p < fractional_part <= 1
        Nearest rounding.
    """

    sign = torch.sign(x)
    absolute = torch.abs(x)

    lower = torch.floor(absolute)
    fraction = absolute - lower

    # Middle region.
    middle = (
        (fraction >= p) &
        (fraction <= 1.0 - p)
    )

    # Nearest rounding for R1 and R3.
    rounded = torch.floor(absolute + 0.5)

    # Original flattened positions belonging to R2.
    middle_mask = middle.reshape(-1)

    middle_positions = torch.nonzero(
        middle_mask,
        as_tuple=False
    ).flatten()

    if middle_positions.numel() > 0:

        lower_flat = lower.reshape(-1)
        rounded_flat = rounded.reshape(-1).clone()

        # Alternation follows the original tensor order.
        # Even positions: down; odd positions: up.
        alternating = torch.where(
            middle_positions % 2 == 0,
            lower_flat[middle_positions],
            lower_flat[middle_positions] + 1
        )

        rounded_flat[middle_positions] = alternating
        rounded = rounded_flat.reshape(x.shape)

    result = rounded * sign

    return result.clamp(QMIN, QMAX).to(torch.int8)

def pack_int4(q):

    values = torch.bitwise_and(
        q.reshape(-1).to(torch.int16),
        0x0F
    )

    if values.numel() % 2:
        values = torch.cat([
            values,
            torch.zeros(1, dtype=torch.int16)
        ])

    packed = (
        values[0::2] |
        (values[1::2] << 4)
    )

    return packed.to(torch.uint8)


def main():

    print("=" * 65)
    print("TAQ INT4 MIXED-ROUNDING CANDIDATE GENERATION")
    print("=" * 65)

    checkpoint = torch.load(
        TAQ_CHECKPOINT,
        map_location="cpu",
        weights_only=False
    )

    mse_data = torch.load(
        MSE_DATA,
        map_location="cpu",
        weights_only=False
    )

    state = checkpoint["model_state_dict"]
    scales = mse_data["scales_per_output_channel"]

    if not checkpoint.get("taq", False):
        raise RuntimeError("TAQ checkpoint not found.")

    if not checkpoint.get("bn_fused", False):
        raise RuntimeError("Checkpoint must be BN fused.")

    if len(scales) != 35:
        raise RuntimeError("Expected 35 scale tensors.")

    summary = []

    # p = 0.00 to 0.49
    for step in range(50):

        p = step / 100.0

        quantized = {}
        packed = {}

        total_mse = 0.0
        total_weights = 0

        for name, scale in scales.items():

            if name not in state:
                raise KeyError(name)

            weight = state[name].float()

            scale_shape = (
                [weight.shape[0]] +
                [1] * (weight.ndim - 1)
            )

            scale_broadcast = scale.reshape(scale_shape)

            normalized = weight * scale_broadcast

            q = mixed_round(normalized, p)

            dequantized = (
                q.float() / scale_broadcast
            )

            layer_mse = torch.mean(
                (weight - dequantized) ** 2
            ).item()

            total_mse += layer_mse * weight.numel()
            total_weights += weight.numel()

            quantized[name] = q
            packed[name] = pack_int4(q)

        overall_mse = total_mse / total_weights

        candidate = {
            "p": p,
            "quantized_weights": quantized,
            "packed_weights": packed,
            "scales_per_output_channel": scales,
            "quantization_bits": 4,
            "qmin": QMIN,
            "qmax": QMAX,
            "rounding": "mixed",
            "bn_fused": True
        }

        filename = f"mixed_p_{step:02d}.pt"

        torch.save(
            candidate,
            OUTPUT_DIR / filename
        )

        summary.append({
            "p": p,
            "reconstruction_mse": overall_mse,
            "candidate_file": filename
        })

        print(
            f"p={p:.2f} | "
            f"Reconstruction MSE={overall_mse:.8e} | "
            f"Saved={filename}"
        )

    with open(
        OUTPUT_DIR / "candidate_summary.json",
        "w"
    ) as file:
        json.dump(summary, file, indent=4)

    print("\nGenerated 50 mixed-rounding candidates.")
    print("Output directory:", OUTPUT_DIR)


if __name__ == "__main__":
    main()
