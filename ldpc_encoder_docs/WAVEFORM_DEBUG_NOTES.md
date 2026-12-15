# Waveform Debug Notes -- BG2 (and shared BG1/BG2) Internal Milestones

What to probe in ModelSim when a BG2 (or BG1) transaction doesn't behave as expected. Signal names
and the one real gotcha below (`out_ready` vs the one-cycle output pulse) were confirmed by direct
hierarchical tracing during the Phase 3 verification pass, not inferred from reading the RTL --
see `README.md`'s Phase 3 notes for the bug that tracing caught.

## Instance hierarchy

Both top-level modules instantiate the cores as `u_bg1` / `u_bg2`:

```
<dut>.u_bg1   -- ldpc_bg1_z384_p1p2
<dut>.u_bg2   -- ldpc_bg2_z384_p1p2
```

`<dut>.out_valid_q`, `<dut>.active_mode_q`, `<dut>.sys_q`/`p1_q`/`p2_q` only exist on
`ldpc_bg1_bg2_ext_p1p2` (the wrapper with its own output register) -- `ldpc_encoder_unified` has no
equivalent, it reads `u_bg1`/`u_bg2`'s signals directly every cycle via `always_comb`.

## Per-core milestones (both `u_bg1` and `u_bg2`, same structure)

Add these to the wave window to see one transaction end to end:

| Signal | What it means |
|---|---|
| `<dut>.u_bg2.in_valid` / `.in_ready` | Accept edge: both high at a `posedge clk`. |
| `<dut>.u_bg2.compute_pending` | Goes high the edge *after* accept; goes low the edge after that (one-cycle compute window). |
| `<dut>.u_bg2.out_valid_q` | Goes high the same edge `compute_pending` clears. This is the core's own `out_valid` (`assign out_valid = out_valid_q;`). |
| `<dut>.u_bg2.sys_q` / `p1_q` / `p2_q` | Latch their new values the same edge `out_valid_q` rises. |
| `<dut>.u_bg2.solve_fail_q` | Latches alongside the above; if 1, the just-produced `sys_q`/`p1_q`/`p2_q` are not a valid encode. |

So: accept edge N -> `compute_pending`=1 at N+1 -> `out_valid_q`=1 and outputs valid at N+2. That's
the "1 cycle after accept" latency `ldpc_encoder_unified` shows (it mixes `u_bg1`/`u_bg2`'s
`out_valid` straight through).

## `ldpc_bg1_bg2_ext_p1p2`-only milestones (the extra output register)

| Signal | What it means |
|---|---|
| `<dut>.active_mode_q` | Latches `bg_mode` the accept edge; decides which core's output the wrapper's own register watches next. |
| `<dut>.out_valid_q` (wrapper-level, not `u_bg2`'s) | Goes high one edge *after* `u_bg1`/`u_bg2`'s own `out_valid_q` does -- this is the extra register, and why this module's total latency is 2, not 1. |
| `<dut>.sys_q` / `p1_q` / `p2_q` (wrapper-level) | Latch from `u_bg1`/`u_bg2`'s output the same edge the wrapper's `out_valid_q` rises. |

## The `out_ready`/auto-consume gotcha

If a check reads `sys_out`/`p1_out`/`p2_out`/`active_kb` right after a `while (!out_valid)
@(posedge clk);` loop exits and gets all-zero/garbage instead of the real output, look at
`out_ready` first:

- The clear condition is `if (out_valid_q && out_ready) out_valid_q <= 1'b0;` -- it uses
  `out_valid_q`'s value from *before* the current edge, so if `out_ready` has been held high the
  whole time, `out_valid_q` **auto-clears exactly one cycle after it was set**, with no second
  chance to read it.
- Combined with reading `out_valid` immediately after `@(posedge clk)` (no settling delay) -- which
  this repo's testbenches do intentionally, to see the value *as it was during the cycle leading
  into that edge, before the DUT's own registers update* -- the read ends up one cycle behind the
  real register. If `out_ready` auto-consumed the output in the meantime, the check reads the
  *already-cleared* state.
- **Fix/convention:** hold `out_ready = 0` until after you've read and checked the output, then
  pulse `out_ready = 1` for one edge to consume it. Every testbench in this repo that reads
  `sys_out`/`p1_out`/`p2_out` after the wait loop follows this (e.g. `tb_bg1_golden_compare_fixed.sv`).
  Holding `out_ready = 1` continuously is only safe if you *don't* need to inspect the output's
  exact value right at the edge it appears -- e.g. `tb_random_traffic.sv`'s burst loop, which
  samples `out_valid && out_ready` pre-edge specifically to catch the transfer at the right instant
  instead of racing the auto-clear.
- To see this directly in a wave: add `<dut>.out_valid_q` (or `u_bg1.out_valid_q`/`u_bg2.out_valid_q`
  for the core-level signal) and `out_ready`, and watch `out_valid_q` pulse high for exactly one
  clock period when `out_ready` is already 1.

## Negative-case milestones (illegal mode/select/Z)

The legality `$fatal`s fire inside the `always_ff` block, gated on `in_valid && in_ready` --
i.e. only once an accept actually happens, not just because an illegal value is sitting on the
bus. If a negative-case test isn't hitting its expected `$fatal`, check that `in_valid` and
`in_ready` are actually both high at some edge (an illegal `bg2_set_sel`, for instance, might also
affect legality checks that prevent `in_ready` from ever asserting in the first place -- trace
`in_ready` back through the mux to confirm the accept edge really happens).

## Running with waves

ModelSim ASE 10.5b rejects `unique0 case` -- use the scratch copy convention from
`README.md`'s ModelSim notes (`sed 's/unique0 case/case/g'`) before adding a `vsim -do` with
`add wave -r /*` if you want a GUI trace rather than `$display`-only headless runs like
`sim_results.log`.
