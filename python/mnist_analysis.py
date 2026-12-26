
import torch
import matplotlib.pyplot as plt
from torchvision import datasets, transforms
from collections import Counter

# -----------------------------------------
# 1. Load MNIST without normalization
# -----------------------------------------

transform = transforms.ToTensor()

train_dataset = datasets.MNIST(
    root="./data",
    train=True,
    download=False,
    transform=transform
)

test_dataset = datasets.MNIST(
    root="./data",
    train=False,
    download=False,
    transform=transform
)

# -----------------------------------------
# 2. Class distribution
# -----------------------------------------

labels = train_dataset.targets.tolist()
class_counts = Counter(labels)

print("\n========== CLASS DISTRIBUTION ==========")

for digit in range(10):
    print(f"Digit {digit}: {class_counts[digit]} images")

# -----------------------------------------
# 3. Pixel statistics
# -----------------------------------------

all_images = train_dataset.data.float() / 255.0

print("\n========== PIXEL STATISTICS ==========")

print("Minimum pixel value:", all_images.min().item())
print("Maximum pixel value:", all_images.max().item())
print("Mean pixel value   :", all_images.mean().item())
print("Std pixel value    :", all_images.std().item())

# -----------------------------------------
# 4. Class distribution plot
# -----------------------------------------

digits = list(range(10))
counts = [class_counts[d] for d in digits]

plt.figure(figsize=(9, 5))
plt.bar(digits, counts)
plt.xlabel("Digit class")
plt.ylabel("Number of images")
plt.title("MNIST Training Dataset Class Distribution")
plt.xticks(digits)
plt.grid(axis="y", alpha=0.3)
plt.tight_layout()

plt.savefig("reports/mnist_class_distribution.png", dpi=150)
plt.close()

# -----------------------------------------
# 5. Pixel intensity histogram
# -----------------------------------------

plt.figure(figsize=(9, 5))
plt.hist(all_images.flatten().numpy(), bins=50)
plt.xlabel("Pixel intensity")
plt.ylabel("Frequency")
plt.title("MNIST Pixel Intensity Distribution")
plt.tight_layout()

plt.savefig("reports/mnist_pixel_distribution.png", dpi=150)
plt.close()

print("\nAnalysis plots saved successfully.")
