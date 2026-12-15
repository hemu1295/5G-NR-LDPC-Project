# RTL Prototype Experiment Log

This curated repository includes the minimal legacy prototype subset required by the accepted Python regression tests. The production decoder RTL lives under `rtl/`; these prototype files are retained only for historical regression coverage.

## 2026-08-11 Initial Scaffold

- Vivado version: N/A, `vivado` is not available on PATH in this portable handoff environment.
- Target part: intended `XCZU67DR-2FSVE1156I`; exact Vivado part string was not selected in the initial portable environment because Vivado is unavailable locally.
- Kernels created:
  - Reconstruction DR3 / DR4
  - Accumulation DA3 / DA4
  - Forward cache/mux NF-parameterized, NF8 default
  - APP LUT8 distributed-memory model
  - Combined DA3/DR3 and DA4/DR4 datapath prototypes
- Parameters: `P=384`, `B=2`, `APP_W=8`, `Q_W=8`, `MSG_W=6`, `EDGE_ID_W=5`, `SHIFT_W=9`.
- Clock constraints: Tcl scripts cover 200, 250, 280, 300, 320, and 350 MHz.
- Synthesis result: N/A.
- Implementation result: N/A.
- WNS/TNS/resources: N/A.
- Local simulation:
  - Icarus Verilog was available during the historical prototype run.
  - `run_sim.ps1` passed reconstruction DR3/DR4 equivalence for 512 streamed cases.
  - `run_sim.ps1` passed accumulation DA3/DA4 equivalence for 512 streamed cases.
  - `run_sim.ps1` passed forwarding mux and APP LUT8 readback smoke tests.
  - Python vector generation produced 2048 reconstruction and 2048 accumulation 384-lane reference vectors.
  - Icarus elaboration succeeded for full-default 384-lane reconstruction DR3/DR4 and accumulation DA3/DA4 kernels.
  - Icarus elaboration succeeded for full-default 384-lane combined DA3/DR3 and DA4/DR4 datapath wrappers.
- Notes: Vivado Tcl scripts query the installed part database for a real matching ZCU670 part. No timing or resource values have been fabricated.

## 2026-08-11 Vivado XCZU67DR Discovery Attempt

- A historical local discovery attempt found no installed `*xczu67dr*`, `*zu67dr*`, or `*zu67dr*fsve1156*-2*` parts in that environment.
- Physical synthesis/place-and-route was not run because the installed Vivado device database did not contain the required XCZU67DR FSVE1156 speed grade -2 target. No alternate part was substituted.
- Fresh verification after discovery:
  - `python tests\run_tests.py`: 33 passed.
  - `powershell -ExecutionPolicy Bypass -File rtl_prototypes\scripts\run_sim.ps1`: reconstruction, accumulation, and forwarding/APP RTL simulations passed. Icarus reported two non-fatal sensitivity-list warnings in `forward_cache_8.sv`.
- Recommendation: physical experiment unavailable until Vivado has the appropriate XCZU67DR RFSoC DFE device support installed.

## 2026-08-13 Vivado XCZU67DR Physical Attempt

- A later historical local Vivado 2025.1 part query reported the requested target part string as `xczu67dr-fsve1156-2-i`.
- The physical flow driver did not modify RTL or architecture. It pinned that exact part and attempted kernel-level out-of-context implementation.
- Physical flow order was started as requested. The first run was Reconstruction DR3 at 200 MHz.
- Actual stop condition:
  - Vivado failed during out-of-context synthesis for `reconstruction_dr3` on `xczu67dr-fsve1156-2-i`.
  - Error: `[Common 17-345] A valid license was not found for feature 'Synthesis' and/or device 'xczu67dr'.`
  - No synthesis, placement, route, timing, or resource results were produced.
- DR3 vs DR4 frequency ratio `F_DR4 / F_DR3`: N/A, because neither implementation completed.
- Combined iteration-time comparison:
  - `t33 = F33 / 70`: N/A.
  - `t44 = F44 / 78`: N/A.
  - `F44 / F33` versus 0.897 break-even: N/A.
- No RTL redesign, floorplanning, B=4 test, or complete-decoder work was started.
