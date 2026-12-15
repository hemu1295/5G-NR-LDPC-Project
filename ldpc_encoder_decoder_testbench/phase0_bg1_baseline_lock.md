# Phase 0 BG1 Baseline Lock

This file records the baseline lock process for BG1 before further BG2 integration.

## Scope

- DUT: ldpc_bg1_z384_p1p2
- File: ldpc_encoder_rtl_design/BG1 encoder
- Baseline configuration: Z=384, BG1 path

## Regression Status

- Structural baseline artifacts created: yes
- Runtime regression vectors captured: pending
- Reason pending: no ready-to-run testbench vectors in current workspace

## Required Capture Artifacts

When test vectors are available, capture and commit these outputs:

1. Stimulus manifest file (input seed/config list)
2. Raw DUT outputs (sys_out, p1_out, p2_out)
3. Per-test PASS/FAIL summary
4. SHA256 digest of output artifact files

## Suggested Execution Entry

Use this as the command template once a testbench is available:

verilator --lint-only ldpc_encoder_rtl_design/BG1\ encoder

Then run the project-specific simulation flow and save outputs under this folder with a date tag.

## Lock Rule

Any BG2-related change that modifies BG1 outputs for the same stimulus is a regression and must be blocked until reviewed.
