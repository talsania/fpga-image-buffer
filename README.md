# FPGA UART-to-VGA Framebuffer Controller

**Platform:** [Digilent Nexys A7](https://digilent.com/reference/programmable-logic/nexys-a7/reference-manual) (Artix-7 100T)

**Language:** Verilog HDL

**Tools:** Xilinx Vivado, Python (for testing)

## Project Overview

This project implements a hardware-based VGA display controller backed by FPGA Block RAM (BRAM). The system is designed to receive image data from a PC via UART (Universal Asynchronous Receiver-Transmitter) and render it on a standard VGA monitor at 640x480 resolution. The design focuses on manual control of memory timing, clock domain management, and serial communication protocols without the use of soft-core processors.

**Outcome:** PC sends image bytes → FPGA stores into BRAM → view via VGA

## System Block Diagram

```
                    ┌───────────────────────────────┐
                    │       TOP MODULE (top.v)      │
                    │                               │
 UART RX ──────────>│  uart_rx ──> uart_protocol    │
 115200             │     │          │              │
                    │     └──> framebuffer_bram <┐  │
                    │                │           │  │
 100MHz ───────────>│  clk_25 ──> vga_timing ────┘  │
 Clock              │                │              │
                    │                v              │
                    └────────────────┼──────────────┘
                                     │
                                     v
                                VGA Monitor
                                640×480@60Hz
```

### File Structure

```text
project_root/
├── rtl/
│   ├── top.v                 # Wrapper (set as top)
│   ├── vga_timing.v          # H/V sync generation + pixel coordinates
│   ├── framebuffer_bram.v    # Dual-port memory (Write: UART, Read: VGA)
│   ├── uart_rx.v             # Serial receiver (115200 baud)
│   ├── uart_protocol.v       # Packet parser (Command + Address + Color)
│   └── clk_25.v              # Clock enable generator (25MHz from 100MHz)
├── constraints/
│   └── nexys_a7.xdc          # Pin mappings for Nexys A7
├── sw/
│   └── draw_pixels_script.py # script for testing/fun
└── sim/
    └── tb_vga.v              # Testbench for VGA timing
```

**Note:** `draw_pixels_script.py` is an AI-generated experimental script for pixel manipulation and testing purposes. This is included for exploration and experimentation with the framebuffer interface.

## System Architecture

The design operates on a single synchronous 100MHz system clock domain.

* **Clocking:** Instead of using clock dividers (which create unstable "fabric clocks"), the system uses a **Clock Enable** strategy. A pulse is generated every 4th cycle to drive the 25MHz VGA logic while maintaining global clock stability.

* **Memory:** A dual-port BRAM configuration allows simultaneous writing (from UART) and reading (by the VGA controller).

## Implementation Roadmap & Status

### Stage 1: VGA Signal Generation
Implemented `clk_25.v` for clock enable generation and `vga_timing.v` for HSync/VSync signals. Verified with color-bar test pattern on physical monitor.

![output example - first 16 tiles (topleft corner)](https://github.com/user-attachments/assets/3845d1e4-9e85-4456-b26b-c31ae87eb266)
*Rainbow tile test pattern displayed on monitor (top-left corner, first 16 tiles)*

### Stage 2: Dual-Port BRAM Framebuffer
Implemented `framebuffer_bram.v` with independent Read/Write ports. Verified BRAM inference in Vivado (3 Block RAM Tiles used). Validated with pre-initialized rainbow tile pattern.

![BRAM Utilization](https://github.com/user-attachments/assets/6d22eeb8-751f-4c87-85a4-3c38ee22b05c)
*Vivado utilization report showing 3 Block RAM Tiles (2.22% utilization)*

### Stage 3: UART Receiver Module
Implemented `uart_rx.v` with 115200 baud rate, 868 clock cycle divider. FSM: IDLE → START → DATA[0:7] → STOP. Outputs 8-bit data byte and valid strobe. Verified with Python test script sending 0xAA, 0x55, 0xFF to LED counters.

### Stage 4: UART Protocol Handler
Implemented FSM to parse multi-byte packets containing Command, Address, and Color Data. Protocol handler controls framebuffer write port based on received packets.

### Stage 5: Integration & Testing
Completed integration of all modules. Python image uploader script successfully streams image data via UART. Full data path verified: PC → UART → Protocol Parser → BRAM → VGA → Monitor. Full-resolution image rendering confirmed at 640x480.

![Design Timing Summary](src="https://github.com/user-attachments/assets/f9f2b3f3-f9b5-40ce-8252-88ab88b77ce5)
*Vivado timing analysis showing all timing constraints met (WNS: 5.612ns, WHS: 0.106ns)*

### Stage 6: Address Counter & Stream Mode [in progress]
Implementing auto-increment address counter for faster sequential uploads. Stream protocol format: `[0x03][DATA_H][DATA_L][DATA_H][DATA_L]...` eliminates per-pixel address overhead. Target: Reduce upload time from approximately 2s to 0.8s for full frame updates.

### Stage 7: Image Upload Script [in progress]
Developing Python script to convert JPEG/PNG images to 80x60 tile format with automatic 12-bit RGB color quantization. Features include progress bar, upload verification, and error handling. Goal: Enable direct photo display on VGA monitor.

### Stage 8: Performance Optimization [planned]
Performance enhancements including increased baud rate (115200 → 921600), burst write mode for multiple tiles per packet, and evaluation of hardware compression support for reduced transmission time.

## Challenges I Faced...

**Fabric Clock vs. Clock Enable**
Early iterations used a generated clock signal for the 25MHz VGA logic. This caused routing skew and signal jitter, resulting in monitor sync failures. The design was refactored to use a Clock Enable signal on the global 100MHz clock network, resolving the stability issues.

**BRAM Inference**
Vivado Synthesis initially inferred Distributed RAM (LUTs) due to ambiguous read logic in the Verilog code. The memory module was refactored to explicitly define synchronous read operations, forcing the tool to utilize the dedicated BRAM resources.

## Build Guide

1.  Open Xilinx Vivado.
2.  Create a new RTL Project targeting the Nexys A7-100T.
3.  Add all files from the `rtl` folder.
4.  Add the `nexys_a7.xdc` file from the `constraints` folder.
5.  Run Synthesis and Check Utilization Report (ensure BRAM is inferred).
6.  Run Implementation and Generate Bitstream.
7.  Program the device via Hardware Manager.