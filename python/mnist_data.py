
import torch
from torchvision import datasets, transforms
from torch.utils.data import DataLoader
import matplotlib.pyplot as plt

# --------------------------------------------------
# 1. Configuration
# --------------------------------------------------

BATCH_SIZE = 64
DATA_DIR = "./data"

# MNIST dataset mean and standard deviation
MNIST_MEAN = 0.1307
MNIST_STD = 0.3081

# --------------------------------------------------
# 2. Image preprocessing
# --------------------------------------------------

transform = transforms.Compose([
    transforms.ToTensor(),
    transforms.Normalize((MNIST_MEAN,), (MNIST_STD,))
])

# --------------------------------------------------
# 3. Download and load MNIST
# --------------------------------------------------

print("Downloading/loading MNIST dataset...")

train_dataset = datasets.MNIST(
    root=DATA_DIR,
    train=True,
    download=True,
    transform=transform
)

test_dataset = datasets.MNIST(
    root=DATA_DIR,
    train=False,
    download=True,
    transform=transform
)

print("MNIST dataset loaded successfully.")

# --------------------------------------------------
# 4. Create DataLoaders
# --------------------------------------------------

train_loader = DataLoader(
    train_dataset,
    batch_size=BATCH_SIZE,
    shuffle=True,
    num_workers=0
)

test_loader = DataLoader(
    test_dataset,
    batch_size=BATCH_SIZE,
    shuffle=False,
    num_workers=0
)

# --------------------------------------------------
# 5. Display dataset information
# --------------------------------------------------

print("\n========== DATASET INFORMATION ==========")

print("Training images :", len(train_dataset))
print("Testing images  :", len(test_dataset))

image, label = train_dataset[0]

print("Image shape     :", image.shape)
print("Image label     :", label)
print("Training batches:", len(train_loader))
print("Testing batches :", len(test_loader))

print("Normalized pixel minimum:", image.min().item())
print("Normalized pixel maximum:", image.max().item())

# --------------------------------------------------
# 6. Visualize sample images
# --------------------------------------------------

images, labels = next(iter(train_loader))

fig, axes = plt.subplots(2, 5, figsize=(10, 5))

for i, ax in enumerate(axes.flat):
    # Reverse normalization for display
    display_image = images[i].squeeze() * MNIST_STD + MNIST_MEAN

    ax.imshow(display_image, cmap="gray")
    ax.set_title(f"Label: {labels[i].item()}")
    ax.axis("off")

plt.tight_layout()

# Save the image
plt.savefig("reports/mnist_samples.png", dpi=150)

plt.show()

print("\nSample visualization saved to reports/mnist_samples.png")
