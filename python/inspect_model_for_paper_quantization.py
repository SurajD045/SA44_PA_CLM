import torch
from collections import Counter

from traffic_sign_model_configs import build_detector

checkpoint_path = (
    "checkpoints/traffic_sign_B_10epoch/best_model.pth"
)

checkpoint = torch.load(
    checkpoint_path,
    map_location="cpu",
    weights_only=False
)

model = build_detector(config="B", pretrained=False)
model.load_state_dict(checkpoint["model_state_dict"])
model.eval()

counts = Counter()

print("\nMODEL MODULE SUMMARY")
print("-" * 60)

for name, module in model.named_modules():
    module_type = type(module).__name__
    counts[module_type] += 1

    if isinstance(module, (
        torch.nn.Conv2d,
        torch.nn.BatchNorm2d,
        torch.nn.Linear
    )):
        print(
            f"{name:65s} "
            f"{module_type:20s}"
        )

print("\nMODULE COUNTS")
for name, count in counts.most_common():
    print(f"{name:30s}: {count}")

print("\nModel loaded successfully.")
print("Checkpoint epoch:", checkpoint.get("epoch"))
print("Checkpoint best mAP:", checkpoint.get("best_map"))
