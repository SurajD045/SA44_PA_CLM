# Design of Compact LUT Multiplier for Energy-Efficient 4-Bit Quantized CNN Accelerator on FPGA

## Project Overview

This project investigates a Power-Aware Compact LUT Multiplier (PA-CLM)
for energy-efficient 4-bit quantized CNN computation.

The proposed architecture investigates:
- Zero Activity Detection (ZAD)
- Operand Isolation
- Clock-Enabled Accumulation
- Compact LUT-Based Multiplication

## Design Implementations

1. Baseline Compact LUT Multiplier (CLM)
2. CLM with Zero Activity Detection
3. CLM with Operand Isolation
4. CLM with Clock-Enabled Accumulator
5. Complete proposed PA-CLM architecture

## Development Environment

- OS: Ubuntu 22.04.5 LTS
- Python: 3.10.12
- Vivado: 2025.2
- Icarus Verilog: 14.0 development build
- GTKWave: 3.3.104
- Git: 2.34.1

## Target FPGA

To be confirmed after checking available hardware.
Initial candidate: Xilinx Zynq-7000 XC7Z020.

## Project Structure

- rtl/: Verilog design modules
- testbench/: Verilog testbenches
- simulation/: Simulation outputs and waveforms
- python/: Python scripts for analysis
- constraints/: Timing and implementation constraints
- reports/: Synthesis, timing and power reports
- docs/: Project documentation and design decisions

## Current Status

- Phase 1: Initial literature and architecture study completed.
- Phase 2: Development environment and workspace setup in progress.
- RTL implementation: Not started.

## Important Design Note

The signed 4-bit input encoding and exact CLM internal mapping
must be established before implementing the multiplier.
