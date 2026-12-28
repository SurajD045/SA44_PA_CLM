import torch
import csv
from pathlib import Path

checkpoint_path = (
    "checkpoints/traffic_sign_B_10epoch/best_model.pth"
)

checkpoint = torch.load(
    checkpoint_path,
    map_location="cpu",
    weights_only=False
)

state = checkpoint["model_state_dict"]

results = []

print("\n===== PER-CHANNEL INT4 ANALYSIS =====")

for name, tensor in state.items():

    if not name.endswith(".weight"):
        continue

    if tensor.ndim < 2:
        continue

    weight = tensor.detach().float()

    # First dimension represents output channels.
    channels = weight.shape[0]

    # Flatten all remaining dimensions per output channel.
    flattened = weight.reshape(channels, -1)

    max_abs = flattened.abs().amax(dim=1)

    scales = torch.where(
        max_abs > 0,
        max_abs / 7.0,
        torch.ones_like(max_abs)
    )

    quantized = torch.clamp(
        torch.round(flattened / scales[:, None]),
        -8,
        7
    )

    reconstructed = (
        quantized * scales[:, None]
    )

    mse = torch.mean(
        (flattened - reconstructed) ** 2
    ).item()

    max_error = torch.max(
        torch.abs(flattened - reconstructed)
    ).item()

    results.append({
        "layer": name,
        "channels": channels,
        "scale_min": scales.min().item(),
        "scale_max": scales.max().item(),
        "scale_mean": scales.mean().item(),
        "mse": mse,
        "max_error": max_error
    })

    print(f"\nLayer: {name}")
    print("Output channels:", channels)
    print(f"Scale min: {scales.min().item():.8f}")
    print(f"Scale max: {scales.max().item():.8f}")
    print(f"Scale mean: {scales.mean().item():.8f}")
    print(f"MSE: {mse:.10f}")
    print(f"Maximum error: {max_error:.8f}")

output_dir = Path("results/quantization")
output_dir.mkdir(parents=True, exist_ok=True)

output_file = output_dir / "per_channel_analysis.csv"

with open(output_file, "w", newline="") as f:
    writer = csv.DictWriter(
        f,
        fieldnames=results[0].keys()
    )
    writer.writeheader()
    writer.writerows(results)

print("\n===== SUMMARY =====")
print("Analysed layers:", len(results))
print("Report saved:", output_file)
