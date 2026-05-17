# SRAM Memory Controller using ASIC Flow from RTL to GDSII

## Overview
A synchronous SRAM memory controller implemented in Verilog HDL with a complete ASIC flow executed using OpenLane on the SKY130 PDK — covering synthesis, floorplanning, placement, routing, and GDSII export.

## Features
- FSM-based controller: IDLE → READ/WRITE → DONE states
- Bidirectional tristate data bus
- Address decoding for 256 × 8-bit SRAM
- Active-low chip select, write enable, output enable signals
- Ready and valid handshake signals
- Active-low asynchronous reset

## ASIC Flow (OpenLane + SKY130 PDK)
| Step | Tool | Description |
|------|------|-------------|
| RTL Lint | Verilator | Syntax and style checks |
| Synthesis | Yosys | RTL → gate-level netlist |
| Floorplanning | OpenROAD | Die area, IO placement |
| Placement | OpenROAD | Standard cell placement |
| CTS | OpenROAD | Clock tree synthesis |
| Routing | OpenROAD | Global + detailed routing |
| STA | OpenSTA | Setup/hold timing analysis |
| GDSII | KLayout | Final layout export |

## Tools Used
| Tool | Purpose |
|------|---------|
| ModelSim | RTL simulation |
| GTKWave | Waveform debugging |
| OpenLane | Complete ASIC flow |
| SKY130 PDK | 130nm process library |
| Yosys | Synthesis |
| OpenROAD | P&R and STA |

## File Structure
```
sram_controller/
├── sram_controller.v     # RTL design (DUT)
├── tb_sram_controller.v  # Testbench
└── README.md
```

## How to Simulate (ModelSim)
```tcl
vlib work
vlog sram_controller.v tb_sram_controller.v
vsim tb_sram_controller
run -all
```

## Results
- **20%+ timing slack improvement** after STA-driven optimization across PVT corners
- Setup/hold violations eliminated via constraint-driven timing closure
- Functional correctness verified via waveform debugging in GTKWave
- Successful RTL-to-GDSII implementation on SKY130 PDK
