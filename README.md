# UVM-Based Verification of OoO Memory Disambiguation and Store-to-Load Forwarding

This project provides a focused UVM verification environment for an LSU memory path with:
- `Load`, `Store`, and `Fence` operations only.
- Single-core ordering checks.
- 4KB address space to force aliasing.
- Fixed store-buffer depth (default `8`).

## What is Implemented

- UVM Agent (`driver/sequencer/monitor`) that injects randomized memory instructions.
- Store-buffer aware Scoreboard + Reference Model:
  - Tracks in-flight stores not yet retired.
  - Implements expected SLF behavior.
  - Compares every retired load against expected data.
- RAW hazard checker:
  - Reports error if a load should have forwarded from pending store but returns stale cache value.
- Coverage model for key scenarios:
  - Load-after-store same address.
  - Store-after-store overwrite same address.
  - Multiple aliasing patterns and misaligned accesses.
  - Store-buffer occupancy bins including full (`8/8`).
- Directed full-buffer stress sequence to force SB saturation and fence draining.

## Directory Layout

- `tb/agent/` UVM transaction, agent, driver, monitor, sequencer.
- `tb/env/` environment, config, scoreboard/reference model/coverage.
- `tb/seq/` constrained-random and full-buffer stress sequences.
- `tb/test/` base, random, full-buffer tests.
- `tb/top/` virtual interface and top-level testbench.
- `rtl/` sample DUT model (`lsu_dut_model.sv`) with optional intentional SLF bug.
- `sim/` basic Questa make targets.

## Running (Questa)

From `sim/`:

```sh
make run TEST=lsu_random_test
make run TEST=lsu_full_buffer_test
```

Current DUT default is intentionally buggy (`BUG_SLF=1` in `tb/top/tb_top.sv`) so SLF errors are expected.
Set `.BUG_SLF(1'b0)` to validate clean forwarding behavior.

## Scope Boundaries Mapped to Your Requirements

- Instruction subset: only Load/Store/Fence.
- Single core only.
- Address aliasing: 4KB constrained space with hotspot ranges.
- Execution depth: configurable SB depth in env config (default 8).

## Golden Success Metric Support

`lsu_full_buffer_test` runs `lsu_full_buffer_seq` which:
- Bursts stores to fill and pressure SB.
- Issues loads in the same hot address region to stress SLF under pressure.
- Ends with fence to ensure drain and ordering checks.

Scoreboard reports max observed SB occupancy and flags fence retirement with non-empty SB.
