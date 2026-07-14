# 8-bit Synchronous FIFO Memory — Design & Functional Verification

Design and functional verification of an **8-bit wide, 16-word deep Synchronous FIFO** (First-In-First-Out) memory buffer, written in Verilog HDL and verified in **QuestaSim**.

## Overview

FIFOs are essential building blocks in digital systems, used for:
- **Data Buffering** — temporarily holding data between a source and a destination
- **Rate Matching** — connecting two systems operating at different data rates

This design uses a **synchronous** architecture — read and write operations are both governed by a single, shared clock.

## Design Specification

| Feature       | Specification                              |
|---------------|---------------------------------------------|
| Data Width    | 8 bits                                       |
| Memory Depth  | 16 locations                                 |
| Clocking      | Synchronous (single clock)                   |
| Reset         | Asynchronous, active-low (`rst_n`)           |
| Inputs        | `clk`, `rst_n`, `wr`, `rd`, `data_in[7:0]`   |
| Outputs       | `data_out[7:0]`, `fifo_full`, `fifo_empty`   |

## Tools Used

- **Verilog HDL** — design and testbench
- **QuestaSim 2022.4** — compilation and simulation

## Repository Structure

```
synchronous-fifo/
├── src/
│   └── fifo.v          # FIFO design (memory array, pointers, status flags)
├── sim/
│   └── fifo_tb.v        # Task-based behavioral testbench
└── docs/
    └── project_report.pdf   # Full project report
```

## Logic Implementation

### Memory Array
Storage is implemented as a 2D register array: `reg [7:0] mem [15:0]`.

### Pointer Management
- **Write Pointer (`wr_ptr`)** — increments on every valid `wr` to point to the next free slot.
- **Read Pointer (`rd_ptr`)** — increments on every valid `rd` to point to the next byte to retrieve.

### Status Flags
Fill level is tracked using `wr_rd_ptr_diff`:
- **Empty** — asserted when `rd_ptr == wr_ptr` and the fill-level counter is `0`.
- **Full** — asserted when the fill-level counter reaches the defined threshold (`14`), indicating no more space is available.

## Verification Strategy

A task-based testbench (`fifo_tb.v`) drives the design with modular, readable stimulus:

- **`write_fifo` task** — handles the `wr` handshake and `data_in` on the negative clock edge to respect setup/hold timing in simulation.
- **`read_fifo` task** — asserts `rd` and prints the captured `data_out` to the console.

**Test Scenarios**

| # | Scenario           | Purpose                                             |
|---|---------------------|------------------------------------------------------|
| 1 | System Reset        | Verify all registers clear to zero                  |
| 2 | Basic Transaction   | Write one byte, read it back, verify data integrity |
| 3 | Full Buffer Test    | Write 16 consecutive values, observe `fifo_full`    |
| 4 | Empty Buffer Test   | Read until `fifo_empty` is asserted                 |

## How to Simulate

1. Open QuestaSim (or ModelSim) and create a new project.
2. Add `src/fifo.v` and `sim/fifo_tb.v` as source files.
3. Compile both files.
4. Run simulation on the `fifo_tb` module:
   ```
   vsim -voptargs="+acc" work.fifo_tb
   add wave -position insertpoint sim:/fifo_tb/uut/*
   run -all
   ```
5. Observe the transcript window for write/read log messages and the waveform window for `wr_ptr`, `rd_ptr`, `fifo_full`, `fifo_empty`, and `data_out`.

## Simulation Results

The console transcript confirms correct FIFO behavior across all test cases — reset, single write/read, full-buffer fill, and full-buffer drain — with data read back in the exact order it was written (true FIFO ordering).

## Waveform Observations

- `wr_ptr` increments on each rising clock edge while `wr` is high.
- `fifo_full` transitions high once the internal fill-level counter reaches its limit.
- `data_out` accurately reflects the first value written once `rd` is asserted, confirming correct FIFO ordering.

## Conclusion

The Synchronous FIFO was successfully implemented and verified. The testbench validated core functionality, including pointer wrapping and status flag logic. Simulation results in QuestaSim confirm the design follows the First-In-First-Out protocol without data corruption, making it suitable for integration into larger digital systems.

## Future Work

- **Asynchronous FIFO** — support Clock Domain Crossing (CDC) using Gray-code pointer synchronization
- **Configurable Parameters** — fully parameterize `DATA_WIDTH` and `FIFO_DEPTH` at instantiation
- **Programmable Thresholds** — add "Almost Full" / "Almost Empty" early-warning flags
- **UVM Verification** — migrate from directed testbench to a UVM environment with constrained-random stimulus and functional coverage
- **Error Correction** — integrate parity/ECC logic for high-reliability applications

## References

1. Palnitkar, S. (2003). *Verilog HDL: A Guide to Digital Design and Synthesis*. Prentice Hall Professional.
2. Bhasker, J. (1998). *A Verilog HDL Primer*. Star Galaxy Publishing.
3. Cummings, C. E. (2002). "Simulation and Synthesis Techniques for Asynchronous FIFO Design." SNUG Conference Proceedings.
4. IEEE Standard for Verilog Hardware Description Language, IEEE Std 1364-2005.
5. QuestaSim User's Manual, Siemens Digital Industries Software.
6. NIELIT Calicut — Course Materials, PG Program in VLSI SoC Design & Verification.

## Author

A. Kirankumar — National Institute of Electronics and Information Technology (NIELIT)
