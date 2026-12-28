import torch
import csv
from pathlib import Path

checkpoint_path = Path(
    "checkpoints/traffic_sign_B_10epoch/best_model.pth"
)

checkpoint = torch.load(
    checkpoint_path,
    map_location="cpu",
    weights_only=False
)

state = checkpoint["model_state_dict"]

results = []

print("\n===== INT4 WEIGHT DISTRIBUTION =====")

for name, tensor in state.items():

    # Analyse trainable weight tensors only.
    if not name.endswith(".weight"):
        continue

    if tensor.ndim < 2:
        continue

    weight = tensor.detach().float()

    max_abs = weight.abs().max().item()
    min_val = weight.min().item()
    max_val = weight.max().item()
    mean_val = weight.mean().item()
    std_val = weight.std().item()

    scale = max_abs / 7.0 if max_abs > 0 else 1.0

    quantized = torch.clamp(
        torch.round(weight / scale),
        -8,
        7
    )

    reconstructed = quantized * scale

    mse = torch.mean(
        (weight - reconstructed) ** 2
    ).item()

    max_error = torch.max(
        torch.abs(weight - reconstructed)
    ).item()

    results.append({
        "layer": name,
        "shape": str(tuple(weight.shape)),
        "min": min_val,
        "max": max_val,
        "mean": mean_val,
        "std": std_val,
        "scale": scale,
        "mse": mse,
        "max_error": max_error,
    })

    print(f"\nLayer: {name}")
    print(f"Shape: {tuple(weight.shape)}")
    print(f"Range: [{min_val:.6f}, {max_val:.6f}]")
    print(f"Scale: {scale:.8f}")
    print(f"MSE: {mse:.10f}")
    print(f"Maximum error: {max_error:.8f}")

output_dir = Path("results/quantization")
output_dir.mkdir(parents=True, exist_ok=True)

csv_path = output_dir / "weight_distribution.csv"

with open(csv_path, "w", newline="") as f:
    writer = csv.DictWriter(
        f,
        fieldnames=results[0].keys()
    )
    writer.writeheader()
    writer.writerows(results)

print("\n===== SUMMARY =====")
print("Analysed weight layers:", len(results))
print("Saved:", csv_path)
