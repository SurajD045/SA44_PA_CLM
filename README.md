# Design of Compact LUT Multiplier for Energy-Efficient 4-Bit Quantized CNN Accelerator on FPGA

## 1. Project Overview

This project investigates a Power-Aware Compact LUT Multiplier (PA-CLM) architecture for energy-efficient 4-bit quantized Convolutional Neural Network (CNN) computation on FPGA.

The application under investigation is traffic-sign detection using a Faster R-CNN object detection model. The hardware research focuses on reducing unnecessary switching activity in the multiplier and MAC datapath while maintaining computational correctness.

The project combines two main components:

1. **CNN Application:** Traffic-sign detection using Faster R-CNN with ResNet18-FPN.
2. **Hardware Architecture:** Compact LUT-Based Multiplier with power-aware control mechanisms.

## 2. Proposed Hardware Architecture

The proposed PA-CLM architecture investigates:

- Compact LUT-Based Multiplication.
- Zero Activity Detection (ZAD).
- Operand Isolation.
- Clock-Enabled Accumulation.
- Power-aware MAC operation.

### Design Implementations

1. Baseline Compact LUT Multiplier (CLM).
2. CLM with Zero Activity Detection.
3. CLM with Operand Isolation.
4. CLM with Clock-Enabled Accumulation.
5. Complete Power-Aware Compact LUT Multiplier (PA-CLM).

## 3. CNN Application and Dataset

The application uses an Indian traffic-sign detection dataset in COCO annotation format.

**Dataset statistics:**

| Split | Images | Annotations |
|---|---:|---:|
| Training | 6,834 | 7,527 |
| Validation | 333 | 364 |
| Testing | 666 | 750 |
| Total | 7,833 | 8,641 |

- Image resolution: 512 × 512 pixels.
- Active object classes: 56.
- Dataset format: COCO.
- Dataset preprocessing includes annotation validation and bounding-box cleaning.

The dataset is not included in this repository.

## 4. CNN Model and Experimental Configuration

The detection model uses Faster R-CNN with a ResNet18-FPN backbone.

Two anchor configurations were evaluated:

**Configuration B — Larger Anchors**
- Anchor sizes: 32, 64, 128, 256, 512.
- Total anchors: 65,472 per image.

**Configuration F — Multiscale Anchors**
- Multiple anchor sizes at each FPN level.
- Total anchors: 130,944 per image.

Both configurations were evaluated using the same training settings:

- Optimizer: SGD.
- Initial learning rate: 0.001.
- Momentum: 0.9.
- Weight decay: 0.0005.
- Batch size: 2.
- Random seed: 42.
- Learning-rate scheduler: StepLR, step size 5, gamma 0.1.

## 5. FP32 Experimental Results

Ten-epoch training comparison:

| Metric | Configuration B | Configuration F |
|---|---:|---:|
| Best validation mAP | 0.6626 | 0.6319 |
| Best mAP@50 | 0.8276 | 0.7940 |
| Best mAP@75 | 0.7855 | 0.7422 |
| Epoch 10 training loss | 0.0677 | 0.0830 |

Configuration B achieved better validation detection performance in the ten-epoch experiments and was selected as the provisional FP32 baseline.

Selected checkpoint:

`checkpoints/traffic_sign_B_10epoch/best_model.pth`

Model checkpoint files are excluded from Git.

## 6. RTL Verification Status

The RTL implementation and functional verification have been completed for the current PA-CLM MAC architecture.

Recorded verification results:

| Module / Test | Result |
|---|---:|
| CLM core | 64 combinations passed |
| MAC unit | 7/7 passed |
| Zero detector | 225/225 passed |
| PA-CLM MAC | 235/235 passed |
| Isolated CLM | 225/225 passed |
| MAC comparison | 229 tests passed |

Switching-activity experiments also demonstrated reduced RTL transition counts under workloads containing zero operands.

These transition-count results are not equivalent to measured FPGA power savings. Physical implementation and power estimation remain necessary.

## 7. Development Environment

- OS: Ubuntu 22.04.5 LTS.
- Python: 3.10.
- PyTorch: 2.14.1.
- Torchvision: 0.29.1.
- Vivado: 2025.2.
- Icarus Verilog: 14.0 development build.
- GTKWave: 3.3.104.
- Git: 2.34.1.

## 8. Project Structure

```text
SA44_PA_CLM/
├── rtl/
├── testbench/
├── simulation/
├── python/
│   ├── traffic_sign_dataset.py
│   ├── traffic_sign_model.py
│   ├── traffic_sign_model_configs.py
│   ├── traffic_sign_evaluator.py
│   ├── train_traffic_sign.py
│   └── analysis scripts
├── constraints/
├── reports/
├── docs/
├── data/                 # Excluded from Git
├── checkpoints/          # Excluded from Git
├── .gitignore
└── README.md
```

## 9. Current Project Status

**Completed:**
- Initial architecture study and research planning.
- Development environment setup.
- CLM and PA-CLM RTL implementation.
- Functional RTL verification.
- Switching-activity comparison experiments.
- Traffic-sign dataset preparation and validation.
- Faster R-CNN model development.
- Anchor configuration analysis.
- Five- and ten-epoch FP32 training experiments.
- Initial B-versus-F detector comparison.

**Next stages:**
- Establish the final FP32 evaluation baseline.
- Implement and evaluate 4-bit quantization.
- Integrate quantized arithmetic with the CLM and PA-CLM datapaths.
- Compare accuracy, switching activity, area, timing and estimated power.
- Complete FPGA implementation and hardware evaluation when the target board is available.

## 10. Research Objective

The primary objective is to investigate whether a power-aware compact LUT multiplier can reduce switching activity and estimated power in a 4-bit quantized CNN accelerator while preserving computational correctness and acceptable application-level detection accuracy.

Actual FPGA power, area and timing improvements must be established through synthesis and implementation experiments.

---

**Note:** The dataset and trained model checkpoints are not included in this repository. They must be obtained or generated separately.
