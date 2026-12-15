# Supported BG1/BG2 Configurations and Known Limitations

## Fixed dimensions

| Base graph | Kb | Mb | Nb |
|---|---|---|---|
| BG1 | 22 | 46 | 68 |
| BG2 | 10 | 42 | 52 |

These are fixed regardless of lifting size -- only `Z` and the selected set change.

## Legal (set, Z) pairs -- shared by `bg1_ils_sel` and `bg2_set_sel`

Per TS 38.212 Table 5.3.2-1, set membership is the same table for both base graphs
(`ils_z_member` in `ldpc_bg1_z384_pkg_Z384_ONLY`, `BG1 encoder`). 51 legal pairs total, per base
graph:

| Set | Z values | Count |
|---|---|---|
| 0 | 2, 4, 8, 16, 32, 64, 128, 256 | 8 |
| 1 | 3, 6, 12, 24, 48, 96, 192, 384 | 8 |
| 2 | 5, 10, 20, 40, 80, 160, 320 | 7 |
| 3 | 7, 14, 28, 56, 112, 224 | 6 |
| 4 | 9, 18, 36, 72, 144, 288 | 6 |
| 5 | 11, 22, 44, 88, 176, 352 | 6 |
| 6 | 13, 26, 52, 104, 208 | 5 |
| 7 | 15, 30, 60, 120, 240 | 5 |

Any `(set, Z)` pair not in this table is rejected: `Z` not in any set at all fails at elaboration
(`$fatal` from `lifting_z_supported`); `Z` valid for some *other* set fails at the first transfer
(`$fatal` from `ils_z_ok`). Both are exercised by `bg2_directed_tests_tb.sv`'s negative cases.

All 51 pairs, for both base graphs, have a passing golden-vector test and an independent H*c^T = 0
check in ModelSim -- see `ldpc_encoder_decoder_testbench/sim_results.log` (205/205 PASS) and
`README.md`'s Phase 3 notes.

## Known limitations

- **Z is compile-time only.** One module instantiation covers exactly one `Z`; there is no
  runtime-reconfigurable lifting size. Covering multiple `Z` values needs one instantiation per
  `Z` (see how `bg1_golden_sweep_gen.py`/`bg2_golden_sweep_gen.py` generate 51 separate top modules
  rather than one parameterized sweep).
- **Random-traffic and backpressure/burst coverage is narrow.** `tb_random_traffic.sv` and
  `bg2_reset_backpressure_tb.sv` only exercise BG1 ILS1 and BG2 Set1 at Z=384 -- the one legal pair
  per base graph at that Z -- not all 51 configurations. The golden-vector and independent-parity
  sweeps *do* cover all 51 per base graph, but only with a single deterministic message per
  configuration, not randomized/backpressured traffic.
- **Duplicated mux/guard logic.** `ldpc_encoder_unified.sv` and `ldpc_bg1_bg2_ext_p1p2` (in `BG1
  encoder`) each independently implement the same BG1/BG2 mode mux and the same legality guards.
  They've been kept in sync by hand so far; nothing enforces it.
- **`ldpc_encoder_common_if.sv` is unused.** It's present in the RTL directory and described in
  `COMMON_ENCODER_SIGNAL_CONTRACT.md` as the shared interface, but neither top-level module
  instantiates it, and that doc's port widths are stale (lists `bg2_set_sel` as 1 bit; it's
  actually 3). Use `BG2_USER_GUIDE.md`'s port table instead.
- **Elaboration cost.** The per-set ROM `case` functions make this design large to elaborate:
  Verilator needs roughly 10 GB (impractical on a 15 GB machine with much else running), and
  ModelSim ASE 10.5b flags "Design size ... exceeds recommended capacity" on every run (it still
  completes, just slower). See `PHASE3_BG2_TEST_MATRIX.md`'s simulation note.
- **ModelSim ASE 10.5b doesn't accept `unique0 case`.** Every simulation run in this project uses a
  scratch copy of the RTL with `unique0 case` replaced by plain `case` (`sed 's/unique0 case/case/g'`).
  The checked-in RTL is left as `unique0 case`; don't "fix" this by editing the real source.
- **Naming says `z384`, but every Z works.** `ldpc_bg1_z384_pkg_Z384_ONLY`,
  `ldpc_bg2_z384_pkg_Z384_ONLY`, `ldpc_bg1_z384_p1p2`, `ldpc_bg2_z384_p1p2` all predate the general-Z
  support added later. Left alone so existing instantiations by name keep working -- don't infer a
  Z=384 restriction from the names.
- **Debug fingerprint print.** `ldpc_bg1_z384_p1p2` prints a `DUT PKG FP: h_shift(...)` line on
  every elaboration regardless of its `DEBUG_FP` parameter -- harmless, but shows up in every
  ModelSim transcript in this repo.

## See also

- `BG2_USER_GUIDE.md` -- how to instantiate and drive either mode
- `PHASE3_BG2_TEST_MATRIX.md` -- representative small/medium/large Z per set, negative-case table
- `README.md` -- Open RTL items (same duplication/naming points, tracked as a checklist)
