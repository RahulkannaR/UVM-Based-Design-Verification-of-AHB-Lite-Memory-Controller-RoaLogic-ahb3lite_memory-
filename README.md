# AHB-Lite UVM Verification Environment

UVM-based verification environment for RoaLogic's `ahb3lite_memory` DUT, built to validate AHB-Lite protocol compliance across all burst types, handshake conditions, and corner-case scenarios.

> **Status:** Actively in progress. Core environment and burst-type sequences are functional; RAL (Register Abstraction Layer) integration and full coverage closure are in progress. This README will be updated as the project evolves.

## Overview

This project implements a complete UVM testbench targeting the open-source `ahb3lite_memory` DUT from [RoaLogic](https://github.com/RoaLogic), covering the AHB-Lite protocol as specified in ARM's AMBA 3 specification.

The goal is to verify correct DUT behavior across all AHB-Lite transfer types, burst modes, and handshake edge cases — while also exercising the environment enough to catch real RTL and testbench-level bugs, not just pass directed tests.

## DUT Under Test

- **Target:** RoaLogic `ahb3lite_memory` (`ahb3lite_sram1rw.sv`)
- **Protocol:** AMBA AHB-Lite

## Verification Scope

- **Burst types covered:** SINGLE, INCR, INCR4, INCR8, INCR16, WRAP4, WRAP8, WRAP16
- **Transfer types:** HTRANS encoding (IDLE, BUSY, NONSEQ, SEQ)
- **Handshake modeling:** HREADY / HREADYOUT distinction, wait-state insertion
- **Data width handling:** Byte-lane masking for sub-word transfers (HSIZE < word)
- **Corner cases:** HTRANS BUSY insertion mid-burst, back-to-back burst transitions

## Environment Architecture

Standard UVM testbench structure:

- `ahb_if` — Virtual interface for AHB-Lite signals
- `ahb_seq_item` — Transaction-level sequence item
- `ahb_sequencer`, `ahb_driver`, `ahb_monitor` — Standard UVM agent components
- `ahb_scoreboard` — Reference-model based checking
- `ahb_coverage` — Functional coverage across burst type, size, and handshake states
- Sequence library: `ahb_base_seq`, `ahb_incr_seq`, `ahb_incr4_seq`, `ahb_wrap4_seq`, and additional burst-specific sequences

## Key Findings

During environment development and debug, two significant issues were identified and resolved:

1. **RTL look-ahead bug** in `ahb3lite_sram1rw.sv` — traced through waveform-level debug, affecting address look-ahead behavior during specific burst sequences.
2. **Shared-handle race condition** in the driver — a timing issue in how transaction handles were shared across driver logic, causing intermittent mismatches under back-to-back transfers.

## In Progress

- [ ] RAL (Register Abstraction Layer) integration
- [ ] Full coverage-driven gap closure across burst-type/size matrix
- [ ] Extended HTRANS BUSY insertion corner-case tests
- [ ] Complete regression suite and final coverage report

## Tools

- Simulator: QuestaSim 2024.3
- Language: SystemVerilog, UVM

## About

Built as part of independent hands-on Design Verification training, following ARM AMBA AHB-Lite specification and RoaLogic's open-source RTL implementation. This is one in a series of protocol verification projects (I2C, AXI4-Lite, AHB-Lite) built to develop and demonstrate practical UVM engineering skills.

---

*This repository is actively maintained. Full source and updated results will be pushed as the project progresses.*
