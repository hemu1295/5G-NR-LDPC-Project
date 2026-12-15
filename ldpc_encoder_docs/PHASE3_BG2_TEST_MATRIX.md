# Phase 3 Encoder Test Matrix (BG2, plus BG1 legality)

Test plan for the Phase 3 "Verification Expansion" checklist item:
`Create BG2 test matrix: set_sel, Z, input size, expected latency, expected pass criteria.`

## Source of truth

- ILS/Z legality: `ils_z_member`, `ils_idx_valid`, `ils_z_ok`, `lifting_z_supported` in
  `ldpc_encoder_rtl_design/BG1 encoder` (package `ldpc_bg1_z384_pkg_Z384_ONLY`), shared by the BG1
  and BG2 paths. Set membership is TS 38.212 Table 5.3.2-1.
- Base-graph tables: `BG1_BASE_MATRIX_TS38212_ALL_SETS.md`, `BG2_BASE_MATRIX_TS38212_ALL_SETS.md`.
- Packing contract: `PHASE1_BG2_PACKING_LAYOUT.md`.
- Latency budget: `ldpc_encoder_decoder_testbench/bg2_reset_backpressure_tb.sv`
  (`$fatal` if latency > 2 cycles).

## Current implementation state

- **BG2** covers all 8 lifting-size sets (iLS 0..7) and every standardized Z. `rotl`/`rotr` take the
  caller's Z, so the old Z=384-only restriction is gone. `set_sel` is 3 bits.
- **BG1** got the same treatment: `rotl`/`rotr` take the caller's Z, the Z=384-only guard is gone, and
  the guard now checks the (ILS, Z) pairing against Table 5.3.2-1. Z=384 only exists in set 1, so BG1
  at Z=384 needs `bg1_ils_sel = 1`. The old guard accepted `ils 0` at Z=384, which is not a legal
  pairing; the existing BG1 latency/reset checks were changed to `ils 1`.
- **BG1 ROM** had 21 entries that disagreed with the spec (row 44's column index in every set, plus 13
  value typos in sets 0, 1, 3, 6, 7). Fixed; see `BG1_BASE_MATRIX_TS38212_ALL_SETS.md`. Any BG1
  vectors captured before this fix for those sets are not standard-compliant.
- Verified so far: both ROMs match the PDF exactly, and a Python port of the RTL algorithm encodes
  all 51 legal (ILS, Z) configurations of each base graph with every parity equation H*c = 0
  satisfied and no singular-pivot or overflow failures. `verilator --lint-only` shows no errors.
  Simulated in ModelSim ASE 10.5b (a copy of the RTL with `unique0` stripped, which that version rejects):
  `bg2_directed_tests_tb.sv`, `bg2_reset_backpressure_tb.sv` (against both `ldpc_encoder_unified` and
  `ldpc_bg1_bg2_ext_p1p2`), `tb_ldpc_updated.sv`, and a sweep of every legal (iLS, Z) pair of both base graphs
  (102 configurations, 3 vectors each: all-ones plus two random) through `ldpc_bg1_bg2_ext_p1p2`, checking
  passthrough, `solve_fail`, `active_kb/mb`, H*c = 0 and equality with the Python model. 0 failures. The sweep
  testbench is not in the repo yet.

## Fixed parameters (all BG2 rows)

- `BG2_KB` = 10, `BG2_MB` = 42 (`active_kb`/`active_mb`)
- Input size = `BG2_KB * Z` bits; `BG2_P2W` = `(BG2_MB - 4) * Z` bits in `p2_out`, first 4 parity blocks in `p1_out`
- Latency budget: `out_valid` within 2 cycles of the accepted input
- Common pass criteria: `out_valid` in budget; `sys_out[BG2_KB*Z-1:0]` = systematic bits, rest zero;
  `p1_out` = first 4 parity blocks; `p2_out[BG2_P2W-1:0]` = remaining parity, rest zero;
  `active_kb` = 10, `active_mb` = 42; per-block bit order on the bus is natural (bit j*Z+i = bit i of block j; the `Z-1-b` mirror is internal); `solve_fail` low

## Legal BG2 cases: one small / medium / large Z per set

Per the team direction, golden coverage is per configuration (base graph x iLS x Z); one passing
golden test per configuration covers any data under it. These rows are the representative subset;
the full sweep is every Z in every set (51 configurations).

| set_sel | Z values in set | Representative Z (small / medium / large) |
|---|---|---|
| 0 | 2, 4, 8, 16, 32, 64, 128, 256 | 2 / 32 / 256 |
| 1 | 3, 6, 12, 24, 48, 96, 192, 384 | 3 / 48 / 384 |
| 2 | 5, 10, 20, 40, 80, 160, 320 | 5 / 40 / 320 |
| 3 | 7, 14, 28, 56, 112, 224 | 7 / 56 / 224 |
| 4 | 9, 18, 36, 72, 144, 288 | 9 / 72 / 288 |
| 5 | 11, 22, 44, 88, 176, 352 | 11 / 88 / 352 |
| 6 | 13, 26, 52, 104, 208 | 13 / 52 / 208 |
| 7 | 15, 30, 60, 120, 240 | 15 / 60 / 240 |

Input size for a row is `10 * Z` bits (e.g. set 1, Z=384: 3840 bits). Expected latency: 2 cycles or fewer.

Status: set 1 / Z=384 has the directed test `tb_bg2_directed_positive` in `bg2_directed_tests_tb.sv` (passes).
Every other row is covered by the ModelSim sweep, which is outside the repo for now.

## Legal BG1 cases

BG1: Kb = 22, Mb = 46; `bg1_ils_sel` picks the set, and Z must be a member of that set. Same
per-configuration sweep applies (51 configurations). The existing latency/reset checks only cover Z=384,
driven with `ils 1`, and they pass.

## Negative cases

Each is its own top module in `bg2_directed_tests_tb.sv` (a `$fatal` ends the run, so one run
observes one abort). All six were run in ModelSim and hit the expected message.

| Test ID | Path | ILS / set_sel | Z | Expected behavior |
|---|---|---|---|---|
| BG2-NEG-MODE | - | - | 384 | `$fatal`: `bg_mode must be 0 (BG1) or 1 (BG2)` |
| BG2-NEG-SETSEL | BG2 | X/Z bits | 384 | `$fatal`: `bg2_set_sel must not contain X/Z bits` |
| BG2-NEG-CROSS-01 | BG2 | 0 | 384 | Z=384 is in set 1, not set 0: `$fatal` `BG2 iLS(bg2_set_sel)/Z combination is invalid ...` |
| BG2-NEG-CROSS-10 | BG2 | 1 | 256 | Z=256 is in set 0, not set 1: same `$fatal` |
| BG2-NEG-UNSUPPORTED-Z | BG2 | 0 | 17 | Z=17 is in no set: `$fatal` `Z is not a standardized lifting size` (elaboration time) |
| BG1-NEG-ILS-Z | BG1 | 0 | 384 | Z=384 is in set 1 only: `$fatal` `BG1 iLS(bg1_ils_sel)/Z combination is invalid ...` |

`BG2-NEG-ZLOCK` (Z=128 / set 0 expected to hit a Z=384 lock) was removed with the lock; that is a
legal case now.

## Handshake / backpressure / reset

Run against Z=384 (BG1 and BG2, set 1) in `bg2_reset_backpressure_tb.sv`; latency is counted in clock edges after the accepting edge (`ldpc_encoder_unified` 1, `ldpc_bg1_bg2_ext_p1p2` 2, budget 2). All pass:

| Test ID | Scenario | Expected pass criteria |
|---|---|---|
| BG2-HS-STALL | Hold `out_ready` low after `out_valid` | Output stays valid and unchanged until `out_ready` |
| BG2-HS-RESET-STALL | Reset while stalled | `out_valid` drops; `sys_out`/`p1_out`/`p2_out` clear |
| BG2-HS-BURST | Back-to-back inputs with `in_ready` respected | No drops or duplicates; latency budget holds per accepted input |

## Golden-vector comparison

Partly built. The sweep already compares against a Python model, but the vector files and a testbench that reads them are not in the repo. Plan: a Python reference that builds H from the spec tables and produces
(input, expected codeword) vectors per configuration, plus a parity-check (H*c = 0) verifier;
a SystemVerilog testbench then sweeps the configurations and compares. The Python port used for the
algorithm check is a starting point.

## Regression manifest

Capture every row as a fixed, reproducible stimulus list, in the same style as
`ldpc_encoder_decoder_testbench/phase0_bg1_baseline_lock.md`.

## Simulation note

`verilator` needs roughly 10 GB to elaborate the current design (the per-set ROM `case` functions
are the bulk of it). On a 15 GB machine it only completes when little else is running, so a full
simulation run probably needs a bigger machine or a slimmer ROM structure.
