# Asynchronous FIFO Design Using Verilog HDL

## Project Overview

An Asynchronous FIFO (First-In, First-Out) is a storage architecture used to transfer data between two independent clock domains.

This project focuses on designing and verifying an asynchronous FIFO using Verilog HDL. It uses separate read and write clocks, binary and Gray-code pointers, and clock-domain crossing (CDC) synchronization techniques to support reliable data transfer between independent clock domains.

The design will be developed progressively, covering RTL design, functional verification, synthesis, timing analysis, and physical implementation.


## Key Features

- Dual-clock architecture with independent read and write clock domains.
- Binary pointer generation for memory addressing.
- Binary-to-Gray code conversion for safe pointer synchronization.
- Two-flop synchronizers for clock-domain crossing (CDC).
- Full and empty flag generation.
- FIFO memory with independent read and write operations.
- Functional verification using Verilog testbenches.
- RTL synthesis, timing analysis, and physical design using open-source EDA tools.


## Architecture

The asynchronous FIFO consists of the following main blocks:

1. **FIFO Memory:** Stores the data written into the FIFO and provides data during read operations.
2. **Write Pointer:** Tracks the memory location where the next data word will be written.
3. **Read Pointer:** Tracks the memory location from which the next data word will be read.
4. **Binary-to-Gray Converter:** Converts binary pointers into Gray code to support safer clock-domain crossing.
5. **Synchronizers:** Transfer Gray-coded pointers between the independent clock domains using two-stage synchronization.
6. **Status Logic:** Generates the full and empty flags to prevent invalid write and read operations.

The write logic operates using the write clock (`wr_clk`), while the read logic operates using the read clock (`rd_clk`).


## Tools and Technologies

| Category | Tools / Languages |
|---|---|
| Hardware Description Language | Verilog HDL |
| Simulation | Icarus Verilog |
| Waveform Analysis | GTKWave |
| Version Control | Git |
| Repository Hosting | GitHub |
| Synthesis | Yosys |
| Physical Design | OpenROAD |
| Layout Visualization | KLayout |
| Operating Environment | Ubuntu (WSL) |


## Project Directory Structure

```text
Asynchronous-FIFO/
│
├── binary_pointer.v
├── bin_to_gray.v
├── tb_binary_pointer.v
├── tb_bin_to_gray.v
├── .gitignore
└── README.md
```


## Implementation Progress

- [x] Binary pointer design and simulation
- [x] Binary-to-Gray code converter and simulation
- [ ] Read pointer design
- [ ] Write pointer integration
- [ ] Two-flop synchronizer design
- [ ] FIFO memory design
- [ ] Full and empty flag generation
- [ ] Complete asynchronous FIFO integration
- [ ] Functional verification
- [ ] RTL synthesis
- [ ] Static timing analysis
- [ ] Physical design and layout generation
