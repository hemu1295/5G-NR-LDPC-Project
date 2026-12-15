# BG2 Mode User Guide

How to instantiate and drive the encoder in BG2 mode. BG1 mode uses the exact same ports and
handshake; the only differences are which select signal is live and the active Kb/Mb.

## Which top-level module to instantiate

Both live in `ldpc_encoder_rtl_design/`. They expose the **same port list** and the same
handshake semantics, but differ in latency and internal structure -- pick based on what you need:

| Module | File | Latency (edges after accept) | Structure |
|---|---|---|---|
| `ldpc_encoder_unified` | `ldpc_encoder_unified.sv` | 1 | Combinationally muxes `u_bg1`/`u_bg2`'s own `out_valid`/`sys_out`/`p1_out`/`p2_out` -- no extra register of its own. |
| `ldpc_bg1_bg2_ext_p1p2` | `BG1 encoder` | 2 | Adds its own output register (`out_valid_q`, `sys_q`, `p1_q`, `p2_q`, `active_mode_q`) on top of the core's latency. |

Both are driven by `bg2_golden_sweep_gen.py`/`bg1_golden_sweep_gen.py`'s generated testbenches and
`tb_random_traffic.sv` against `ldpc_bg1_bg2_ext_p1p2`; `bg2_directed_tests_tb.sv` and
`bg2_reset_backpressure_tb.sv` test `ldpc_encoder_unified`. Don't assume one module's latency
applies to the other -- an earlier version of this repo's testbenches got this mixed up (see
`README.md`'s Phase 3 notes); the 1-vs-2 figures above were re-confirmed by direct ModelSim runs on
2026-10-03, not just read off the RTL.

## Port list

Both modules share this interface (parameters `Z`, `KB_MAX`=22, `MB_MAX`=46 by default):

| Signal | Dir | Width | Meaning |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `rst_n` | in | 1 | Active-low async reset |
| `bg_mode` | in | 1 | 0 = BG1, 1 = BG2 |
| `bg1_ils_sel` | in | 3 | BG1 lifting-size-set index (0..7). Ignored in BG2 mode. |
| `bg2_set_sel` | in | 3 | BG2 lifting-size-set index (0..7). Ignored in BG1 mode. |
| `in_valid` | in | 1 | Input transaction valid |
| `in_ready` | out | 1 | Input transaction ready |
| `msg_in` | in | `KB_MAX*Z` | Message bus. BG2 only consumes the low `BG2_KB*Z` (=10*Z) bits; the rest is don't-care. |
| `out_valid` | out | 1 | Output transaction valid |
| `out_ready` | in | 1 | Output transaction ready |
| `sys_out` | out | `KB_MAX*Z` | Systematic passthrough. In BG2 mode only the low `10*Z` bits are the real message; the rest reads zero. |
| `p1_out` | out | `4*Z` | First 4 parity blocks (same width/meaning in both modes) |
| `p2_out` | out | `(MB_MAX-4)*Z` | Remaining parity blocks. In BG2 mode only the low `(42-4)*Z = 38*Z` bits are real; the rest reads zero. |
| `active_kb` | out | 6 | 22 in BG1 mode, 10 in BG2 mode |
| `active_mb` | out | 6 | 46 in BG1 mode, 42 in BG2 mode |
| `solve_fail` | out | 1 | Asserted alongside `out_valid` if the active core's core-4 solve failed (singular submatrix or coeff16 overflow) -- treat that transfer's outputs as garbage, not a valid encode. |

Correction to `COMMON_ENCODER_SIGNAL_CONTRACT.md`: that doc lists `bg2_set_sel` as 1 bit and points
at `ldpc_encoder_common_if.sv` as "the shared SV interface" -- both are stale. `bg2_set_sel` is 3
bits (extended when the BG2 ROM grew from 2 sets to all 8), and `ldpc_encoder_common_if.sv` isn't
instantiated by anything (see `README.md`'s Open RTL items). Use the port list above, taken
directly from the two modules' current declarations, not that doc.

## Legality rules

`Z` is a compile-time module parameter -- one instantiation covers exactly one `Z`. For a given
`Z`, only lifting-size sets that contain that `Z` (per TS 38.212 Table 5.3.2-1) are legal for
`bg2_set_sel` (same table governs `bg1_ils_sel`). See `SUPPORTED_CONFIGURATIONS.md` for the full
set membership. An illegal `(bg2_set_sel, Z)` pair, or `bg2_set_sel`/`bg_mode` containing X/Z bits,
makes the DUT `$fatal` the moment `in_valid && in_ready` is sampled -- this is intentional, checked
at every transfer, and separately regression-tested (`bg2_directed_tests_tb.sv`'s six negative
cases).

## Example instantiation (BG2, Z=384, set 1)

```systemverilog
localparam int Z = 384;

logic clk, rst_n, bg_mode;
logic [2:0] bg1_ils_sel, bg2_set_sel;
logic in_valid, in_ready, out_valid, out_ready, solve_fail;
logic [22*Z-1:0] msg_in, sys_out;
logic [4*Z-1:0] p1_out;
logic [42*Z-1:0] p2_out;
logic [5:0] active_kb, active_mb;

ldpc_encoder_unified #(.Z(Z)) enc (
  .clk(clk), .rst_n(rst_n),
  .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel), .bg2_set_sel(bg2_set_sel),
  .in_valid(in_valid), .in_ready(in_ready), .msg_in(msg_in),
  .out_valid(out_valid), .out_ready(out_ready),
  .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
  .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
);

initial begin
  bg_mode     = 1'b1;   // BG2
  bg2_set_sel = 3'd1;   // Z=384 is only in set 1
  bg1_ils_sel = 3'd0;   // don't-care in BG2 mode
end
```

## Example handshake (drive on negedge, sample after the edge)

```systemverilog
// Present a word and hold in_valid until the accepting edge.
@(negedge clk);
msg_in[10*Z-1:0] = my_payload;   // BG2 only reads the low 10*Z bits
in_valid = 1;
do @(posedge clk); while (!in_ready);
#1;
in_valid = 0;

// ldpc_encoder_unified: out_valid rises 1 edge after the accept edge.
// ldpc_bg1_bg2_ext_p1p2: 2 edges. Either way, consume it:
wait (out_valid);
#1;
if (solve_fail) begin
  // discard -- sys_out/p1_out/p2_out are not a valid encode this transfer
end else begin
  take_output(sys_out[10*Z-1:0], p1_out, p2_out[38*Z-1:0]);
end
@(negedge clk);
out_ready = 1;
@(posedge clk);
#1;
out_ready = 0;
```

This mirrors the pattern already used throughout `ldpc_encoder_decoder_testbench/` (e.g.
`bg2_reset_backpressure_tb.sv`, `tb_random_traffic.sv`) -- see `WAVEFORM_DEBUG_NOTES.md` if the
handshake doesn't behave as expected.

## Related docs

- `PHASE0_BG1_PACKING_CONVENTIONS.md`, `PHASE1_BG2_PACKING_LAYOUT.md` -- bit-ordering/packing detail
- `PHASE3_BG2_TEST_MATRIX.md` -- representative test cases per set
- `SUPPORTED_CONFIGURATIONS.md` -- full legal (set, Z) table and known limitations
- `WAVEFORM_DEBUG_NOTES.md` -- what to probe when a sim doesn't behave as expected
