# FPGA UART-to-VGA Framebuffer Controller

**Platform:** Digilent Nexys A7-100T (Artix-7)


**Language:** Verilog HDL

**Tools:** Xilinx Vivado, Python (for testing)

## Project Overview

This project implements a hardware-based VGA display controller backed by FPGA Block RAM (BRAM). The system is designed to receive image data from a PC via UART (Universal Asynchronous Receiver-Transmitter) and render it on a standard VGA monitor at 640x480 resolution. The design focuses on manual control of memory timing, clock domain management, and serial communication protocols without the use of soft-core processors.

### File Structure

```text
project_root/
├── rtl/
│   ├── top.v                 # Top-level wrapper
│   ├── vga_timing.v          # VGA Sync signal generation
│   ├── framebuffer_bram.v    # Dual-port BRAM memory controller
│   ├── uart_rx.v             # UART Receiver module
│   ├── uart_protocol.v       # Protocol handler (In Progress)
│   └── clk_25.v              # Clock enable generator
├── constraints/
│   └── nexys_a7.xdc          # Pin mappings for Nexys A7
├── sw/
│   ├── test_uart.py          # Python script for UART LED testing
│   └── image_uploader.py     # Image processing and upload script
└── sim/
    └── tb_vga.v              # Testbench for VGA timing
```

## System Architecture

The design operates on a single synchronous 100MHz system clock domain.

* **Clocking:** Instead of using clock dividers (which create unstable "fabric clocks"), the system uses a **Clock Enable** strategy. A pulse is generated every 4th cycle to drive the 25MHz VGA logic while maintaining global clock stability.

* **Memory:** A dual-port BRAM configuration allows simultaneous writing (from UART) and reading (by the VGA controller).

## Implementation Roadmap & Status

### Phase 1: VGA Signal Generation

The initial phase focused on generating industry-standard VGA timing signals for a 640x480 @ 60Hz display.
* **Clock Enable:** Implemented `clk_25.v` to generate a synchronous enable pulse from the 100MHz system clock.
* **Timing Logic:** Developed `vga_timing.v` to handle Horizontal Sync (HSync) and Vertical Sync (VSync) generation.
* **Verification:** Visual confirmation using a color-bar test pattern displayed on a physical monitor.

### Phase 2: Dual-Port BRAM Framebuffer

This phase introduced onboard memory to store pixel data, replacing the static test pattern.
* **Dual-Port Configuration:** Implemented `framebuffer_bram.v` with independent Read (VGA) and Write (Test Logic) ports.
* **Memory Inference Verification:**
    * The code was optimized to ensure Vivado inferred Block RAM (BRAM) rather than Distributed RAM (LUTs).
    * **Utilization Check:** Verified via the Vivado *Report Utilization* tool that "Block RAM Tile" usage was non-zero and within the device limits (0-9 blocks for initial testing).
* **Test Pattern:** Validated by pre-initializing BRAM with a tile-based rainbow pattern and verifying the output on the monitor.

### Phase 3: UART Receiver Module

The serial communication interface was implemented to allow external data input.
* **Module:** `uart_rx.v`
* **Specifications:**
    * Baud Rate: 115200
    * Clock Divider: 868 clock cycles per bit (100MHz base clock).
* **State Machine Implementation:**
    * FSM Path: `IDLE` -> `START` -> `DATA[0:7]` -> `STOP`.
* **Interface:** Outputs 8-bit data byte (`o_rx_byte`) and a data valid strobe (`o_rx_dv`).
* **Verification:** Tested using a Python script to send bytes (0xAA, 0x55, 0xFF) and observing binary counters on the FPGA LEDs.

### Phase 4: UART Protocol Handler [ongoing]

The next phase involves creating a finite state machine to interpret the raw bytes received from the UART module.
* **Goal:** Parse multi-byte packets to control framebuffer writing.
* **Planned Protocol:** Packet structure containing Command, Address, and Color Data.

## Challenges i faced till now

**Fabric Clock vs. Clock Enable**
Early iterations used a generated clock signal for the 25MHz VGA logic. This caused routing skew and signal jitter, resulting in monitor sync failures. The design was refactored to use a Clock Enable signal on the global 100MHz clock network, resolving the stability issues.

**BRAM Inference**
Vivado Synthesis initially inferred Distributed RAM (LUTs) due to ambiguous read logic in the Verilog code. The memory module was refactored to explicitly define synchronous read operations, forcing the tool to utilize the dedicated BRAM resources.

## How to Build

1.  Open Xilinx Vivado.
2.  Create a new RTL Project targeting the Nexys A7-100T.
3.  Add all files from the `rtl` folder.
4.  Add the `nexys_a7.xdc` file from the `constraints` folder.
5.  Run Synthesis and Check Utilization Report (ensure BRAM is inferred).
6.  Run Implementation and Generate Bitstream.
7.  Program the device via Hardware Manager.
