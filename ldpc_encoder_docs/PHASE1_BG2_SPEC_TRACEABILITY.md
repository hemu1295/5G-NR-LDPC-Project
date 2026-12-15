# BG2 Spec Traceability Sheet (TS 38.212)

Requirement id / clause / verification-note table, with the Verification Note column recording
what is implemented and tested as of this pass. Scope: BG2 covers all 8 lifting-size sets and every
standardized Z (the earlier Z=384-only lock is gone), and BG1 has the same ILS/Z legality check.
Both ROMs were checked entry-by-entry against the spec PDF. Simulated in ModelSim ASE 10.5b: a sweep of all
51 legal (iLS, Z) configurations per base graph through `ldpc_bg1_bg2_ext_p1p2` (systematic passthrough,
`solve_fail` low, `active_kb/mb`, H*c = 0 against the spec tables, parity equal to the Python model),
`bg2_directed_tests_tb.sv` (BG2-S1-Z384 plus six negative cases) and `bg2_reset_backpressure_tb.sv`
(latency, backpressure, burst, reset under stall). ModelSim needs `unique0` stripped from a copy of the RTL.

| Req ID | Verified Clause Ref (TS 38.212) | Verification Note |
|---|---|---|
| BG2-SET-01 | 5.3.2 step 1, Table 5.3.2-1 | Step 1 says find set index iLS containing Zc; table defines set 0 and set 1 membership. `ils_z_member` in `BG1 encoder` encodes all 8 sets of Table 5.3.2-1 (used by both BG1 and BG2); checked against the spec text. |
| BG2-SETSEL-SEM | 5.3.2 step 1, Table 5.3.2-1 | Spec defines iLS semantics; `set_sel` is the implementation's mapping to that iLS choice. `set_sel` is 3 bits (iLS 0..7). Implemented via the `ils_idx_valid`/`ils_z_ok` guards in `BG1 encoder` and `ldpc_encoder_unified.sv`; negative tests in `bg2_directed_tests_tb.sv` (BG2-NEG-SETSEL, BG2-NEG-CROSS-*). |
| BG2-Z-SUPPORTED | 5.2.2, Table 5.3.2-1, 5.3.2 step 1 | 5.2.2 selects Zc from lifting-size sets; 5.3.2 step 1 requires Zc to belong to the *selected* iLS's set. `lifting_z_supported` checks Zc is in the union across all 8 sets (elaboration time); `ils_z_ok` checks it belongs to the selected iLS (runtime). Simulated: BG2-NEG-UNSUPPORTED-Z, BG2-NEG-CROSS-01 and BG2-NEG-CROSS-10 each hit the expected `$fatal`. |
| BG2-EDGE-PRESENCE | 5.3.2 step 3, Table 5.3.2-3 | Step 3 defines 0-entry replacement (all-zero block) and 1-entry replacement (circulant block); BG2 edge positions and values come from Table 5.3.2-3. Implemented as `bg2_h_matrix_rom_shift_0` .. `_7` in `BG1 encoder`: 197 edges x 8 sets extracted from Table 5.3.2-3 (PDF pages 24-25); every entry matches the spec, checked programmatically against both the extraction and the PDF text layer. |
| BG2-ROT-DIR | 5.3.2 step 3 | Spec: the identity matrix is circularly shifted to the **right** by P(i,j), so row i of the circulant has its 1 in column (i+P) mod Z and block output bit i = input bit (i+P) mod Z. In the RTL, `get_blk_kb` mirrors each block (internal bit b = bus bit Z-1-b) and `rotl` gives result[b] = in[(b-P) mod Z] on that mirrored view; substituting i = Z-1-b gives out[i] = in[(i+P) mod Z], the spec's circulant. So the bus itself is in natural order (bus bit j*Z+i = bit i of block j) and the mirror is internal. `sh` is the raw Vi,j from the table (`rotl` reduces it mod Z). Confirmed in simulation: the 102-configuration sweep drives natural-order inputs and gets H*c = 0 for every one. |
| BG2-CNG-MAP | 5.3.2 step 3, Table 5.3.2-3 | Step 3 states BG2 dimensions i=0..41, j=0..51; table gives Vi,j values for BG2 by iLS. Extracted into `ldpc_encoder_docs/BG2_BASE_MATRIX_TS38212_ALL_SETS.md`: 42 rows, 197 (row,col) edges, all 8 sets, matching the spec's stated dimensions. |
| BG2-PACK-LAYOUT | 5.3.2 step 2, 5.3.2 step 4 | Step 2 maps systematic bits into d; step 4 maps parity bits into d. Implemented via `get_blk_kb`/`set_blk_4`/`set_blk_ext` in `ldpc_bg2_z384_p1p2` (`BG1 encoder`), same convention as BG1. Simulated: the BG2-S1-Z384 case in `bg2_directed_tests_tb.sv` checks systematic passthrough and active-region zero-fill against the packing contract in `PHASE1_BG2_PACKING_LAYOUT.md`, and the sweep checks the same for every other (iLS, Z). |
| BG2-HANDSHAKE | N/A in 38.212 | Handshake is RTL interface policy, not a 38.212 normative requirement. Implemented per Phase 2 (`ldpc_encoder_unified.sv` / `ldpc_bg1_bg2_ext_p1p2`); covered by `bg2_reset_backpressure_tb.sv` (latency, backpressure, burst, reset under stall), run against both `ldpc_encoder_unified` and `ldpc_bg1_bg2_ext_p1p2`. The burst check found and fixed a duplicate-output bug in the wrapper. |
| BG2-UNSUPPORTED-MODE | N/A in 38.212 | Fail behavior for illegal configs is project policy, not a 38.212 normative requirement. Implemented via `$fatal` guards; the 6 negative cases in `PHASE3_BG2_TEST_MATRIX.md` have test modules in `bg2_directed_tests_tb.sv` (BG2-NEG-MODE, -SETSEL, -CROSS-01, -CROSS-10, -UNSUPPORTED-Z, BG1-NEG-ILS-Z); all six were simulated and hit the expected `$fatal`. |

## Resolved: the Z=384 scope lock

A prior pass of this project added a `Z != 384` `$fatal` lock to `ldpc_bg2_z384_p1p2` and
`ldpc_bg1_bg2_ext_p1p2` as a stopgap, since the shared `rotl`/`rotr` primitives were only
correct at their package-fixed width. That was a project-added restriction, not a spec
requirement, and it has since been removed: `rotl`/`rotr` now take the caller's actual Z and
compute the rotation modulus/wraparound against it instead of a hardcoded 384. The pre-existing
`bg2_set_idx_valid`/`bg2_set01_z_ok`/`bg2_supported_z` checks are the only Z legality gates
needed now, and they already correctly reflect each set's real membership. A
`BG2-NEG-ZLOCK` negative case existed here previously (testing the since-removed lock); it's
gone, since Z=128/set 0 -- its stimulus -- is now a legal case, not a negative one.
