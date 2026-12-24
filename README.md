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
