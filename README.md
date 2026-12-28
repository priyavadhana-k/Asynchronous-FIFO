# Asynchronous FIFO Design and RTL-to-GDSII Implementation

## Project Overview

This project presents the design, functional verification, synthesis, and physical implementation of a parameterized Asynchronous FIFO (First-In, First-Out) using Verilog HDL.

The FIFO transfers data between two independent clock domains using binary and Gray-code pointers, two-stage synchronizers, and full/empty status detection. The design was verified using multiple testbenches and implemented through an RTL-to-GDSII flow using open-source EDA tools.

## Design Specifications

| Parameter | Value |
|---|---|
| Data Width | 8 bits |
| Address Width | 4 bits |
| FIFO Depth | 16 locations |
| Total Storage Capacity | 128 bits |
| Write Clock | Independent clock (`wr_clk`) |
| Read Clock | Independent clock (`rd_clk`) |
| Write Clock Period | 10 ns |
| Read Clock Period | 14 ns |
| Reset | Active-low asynchronous reset |
| Pointer Encoding | Binary and Gray code |
| CDC Synchronization | Two-stage synchronizers |

## Architecture

The design consists of separate write and read pointer logic, binary-to-Gray conversion, two-stage synchronizers, FIFO memory, and full/empty detection logic.

The Gray-coded pointers are synchronized into the opposite clock domains to support safe pointer transfer. The full and empty flags control write and read acceptance.

![Asynchronous FIFO Architecture](architecture.png)

## RTL Design Modules

The FIFO is implemented using the following Verilog modules:

| Module | Description |
|---|---|
| `async_fifo.v` | Top-level module integrating the complete FIFO design. |
| `binary_pointer.v` | Generates and updates binary pointers. |
| `bin_to_gray.v` | Converts binary pointer values into Gray code. |
| `write_pointer.v` | Manages write addressing and write pointer updates. |
| `read_pointer.v` | Manages read addressing and read pointer updates. |
| `synchronizer.v` | Implements two-stage pointer synchronization across clock domains. |
| `fifo_full.v` | Generates the FIFO full status flag. |
| `fifo_empty.v` | Generates the FIFO empty status flag. |
| `fifo_memory.v` | Stores and retrieves FIFO data. |

## Functional Verification

The asynchronous FIFO was verified using dedicated Verilog testbenches covering normal operation, boundary conditions, clock-domain crossing, and data integrity.

The verification scenarios include:

- Basic FIFO write and read operations.
- FIFO full and empty conditions.
- Boundary and pointer wrap-around conditions.
- Overflow and underflow protection.
- Asynchronous reset behavior.
- Independent clock ratios and CDC behavior.
- Concurrent read and write operations.
- Data integrity checks.
- Parameterized operation.
- Randomized and stress testing.
- Repeated write and read sequences.

The testbenches were simulated using Icarus Verilog, and signal transitions were inspected using GTKWave.

## Simulation Waveforms

The following GTKWave screenshots demonstrate important FIFO operating conditions.

### 1. Basic Write and Read Operation

![Basic FIFO Waveform](async_fifo_wave.png)

### 2. Concurrent Read and Write Operations

![Concurrent FIFO Waveform](async_fifo_concurrent_wave.png)

### 3. Clock-Domain Crossing Behavior

![FIFO CDC Waveform](async_fifo_cdc_wave.png)

### 4. Full and Empty Flag Transitions

![FIFO Full and Empty Waveform](async_fifo_full_empty_wave.png)

## RTL Synthesis and Timing Analysis

RTL synthesis was performed using Yosys, including generic synthesis and technology mapping to the Nangate45 standard-cell library.

The synthesis and timing analysis stages include:

- RTL elaboration and synthesis.
- Technology mapping using Nangate45.
- Synthesized netlist generation.
- Logic statistics and area estimation.
- Timing analysis using OpenSTA.
- Clock constraints defined using an SDC file.

### Synthesis Schematic

![Synthesized FIFO Schematic](async_fifo_schematic.png)

### Synthesis Reports

Detailed synthesis statistics and implementation constraints are available in the repository:

- `reports/synthesis/synth_stat.txt`
- `async_fifo_stat.txt`
- `async_fifo_synth.v`
- `async_fifo_nangate45.v`
- `async_fifo.sdc`

## Physical Design: RTL-to-GDSII

The synthesized FIFO design was implemented using the OpenROAD physical design flow with the Nangate45 technology library.

The implementation flow covered the following stages:

1. **Floorplanning:** Defined the core area and initial design layout.
2. **Placement:** Placed standard cells within the floorplan.
3. **Clock Tree Synthesis (CTS):** Built the clock distribution network.
4. **Global Routing:** Estimated routing paths across the design.
5. **Detailed Routing:** Completed signal routing and checked routing violations.
6. **Final Reporting:** Generated final timing, area, and power reports.
7. **GDSII Generation:** Exported the final physical layout.

### OpenROAD Implementation Stages

#### Floorplan
![FIFO Floorplan](physical_design/openroad/async_fifo_floorplan.png)

#### Placement
![FIFO Placement](physical_design/openroad/async_fifo_placement.png)

#### Clock Tree Synthesis
![FIFO Clock Tree Synthesis](physical_design/openroad/async_fifo_cts.png)

#### Global Routing
![FIFO Global Routing](physical_design/openroad/async_fifo_global_routing.png)

#### Detailed Routing
![FIFO Detailed Routing](physical_design/openroad/async_fifo_detailed_routing.png)

## Final Layout Visualization

The final GDSII layout was opened and inspected using KLayout. The following image shows the generated layout with selected layers visible.

![Final FIFO Layout in KLayout](physical_design/klayout/async_fifo_klayout_clean.png)

The original layout view is also included for reference:

![Original KLayout View](physical_design/klayout/async_fifo_klayout_original.png)

### Final GDSII Output

- `6_final.gds` — Final generated GDSII layout.
- `async_fifo.sdc` — Timing constraints used for implementation.

## Physical Design Results

The following results were obtained from the completed OpenROAD implementation flow.

### Area Summary

| Metric | Result |
|---|---:|
| Standard-Cell Instance Count | 1,055 |
| Standard-Cell Area | 1,696.28 |
| Core Area | 3,474.49 |
| Die Area | 3,771.8 |
| Standard-Cell Utilization | 48.821% |
| Macro Count | 0 |
| I/O Count | 23 |

*Area values are reported in the flow's area units.*

### Timing Summary

| Metric | Result |
|---|---:|
| Worst Setup Slack | +8.65025 ns |
| WNS | 0.00 ns |
| TNS | 0.00 ns |
| Setup Violations | 0 |
| Hold Violations | 0 |
| Hold Path Slack | +0.01 ns |
| Clock Setup Skew | Approximately 0.103 ns |

### Estimated Power

| Power Component | Result |
|---|---:|
| Internal Power | 0.408865 mW |
| Switching Power | 0.223190 mW |
| Leakage Power | 0.0376992 mW |
| Total Estimated Power | 0.669754 mW |

*Power values are estimates under the configured OpenROAD analysis conditions, not measured silicon power.*

### Detailed Routing Check

- Final detailed-routing violations: **0**
- The final routing iteration completed with zero reported violations.

*These results represent the completed educational implementation flow and do not constitute foundry signoff or complete CDC signoff.*

## Tools and Technologies

| Category | Tools |
|---|---|
| Hardware Description Language | Verilog HDL |
| Simulation | Icarus Verilog |
| Waveform Analysis | GTKWave |
| Synthesis | Yosys |
| Technology Library | Nangate45 |
| Static Timing Analysis | OpenSTA |
| Physical Design | OpenROAD |
| Layout Visualization | KLayout |
| Version Control | Git |
| Repository Hosting | GitHub |
| Operating Environment | Ubuntu on WSL |


## Repository Structure

- RTL source files (`*.v`)
- Verilog testbenches (`tb_*.v`)
- Simulation waveforms (`*.vcd`, `*.gtkw`, `*.png`)
- Synthesis netlists and reports
- `physical_design/openroad/` — OpenROAD implementation screenshots
- `physical_design/klayout/` — KLayout views
- `reports/logs/` — Implementation logs
- `reports/physical_design/` — Physical design reports
- `reports/synthesis/` — Synthesis reports
- `architecture.mmd` and `architecture.png` — Architecture diagram source and image
- `6_final.gds` — Final GDSII layout
- `reports/physical_design/timing_summary.rpt` — Timing results
- `reports/physical_design/area_summary.rpt` — Area results
- `reports/physical_design/power_summary.rpt` — Estimated power results
- `async_fifo.sdc` — Timing constraints
- `README.md` — Project documentation

## Project Repository

GitHub: https://github.com/priyavadhana-k/Asynchronous-FIFO
