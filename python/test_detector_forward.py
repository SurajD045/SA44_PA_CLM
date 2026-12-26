import torch

from traffic_sign_dataset import TrafficSignDataset
from traffic_sign_model import build_model


# Use NVIDIA GPU
if not torch.cuda.is_available():
    raise RuntimeError("CUDA is not available!")

device = torch.device("cuda")

print("Using device:", device)
print("GPU:", torch.cuda.get_device_name(0))
print("GPU memory:", round(torch.cuda.get_device_properties(0).total_memory / 1024**3, 2), "GB")
# Load one training sample
dataset = TrafficSignDataset(
    root="data/traffic_signs/traffic_dataset",
    split="train",
    class_mapping_file="python/traffic_sign_classes.json"
)

image, target = dataset[0]

# Build model
model = build_model(pretrained=True)
model.to(device)

image = image.to(device)
target = {
    key: value.to(device) if torch.is_tensor(value) else value
    for key, value in target.items()
}

# 1. Training-mode forward pass: calculate losses
model.train()

with torch.no_grad():
    losses = model([image], [target])

print("\nTRAINING-MODE FORWARD PASS")
for name, value in losses.items():
    print(f"{name}: {value.item():.4f}")

print("Total loss:", sum(losses.values()).item())

# 2. Evaluation-mode forward pass: generate detections
model.eval()

with torch.no_grad():
    predictions = model([image])

print("\nEVALUATION-MODE FORWARD PASS")

prediction = predictions[0]

print("Predicted boxes:", prediction["boxes"].shape)
print("Predicted labels:", prediction["labels"].shape)
print("Predicted scores:", prediction["scores"].shape)

print("\nFORWARD-PASS TEST COMPLETED")
