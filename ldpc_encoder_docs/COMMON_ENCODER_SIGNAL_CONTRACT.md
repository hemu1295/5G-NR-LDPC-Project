# Common Encoder Signal Contract (BG1/BG2)

This document defines a shared signal list so BG1 and BG2 can be integrated, tested, and connected with one common contract.

## Contract scope

- Applies to the top-level encoder integration boundary.
- Uses a superset signal set for both base graphs.
- Mode-specific controls are carried together; inactive control fields are ignored by the inactive mode.

## Shared signal list

| Signal | Dir (DUT) | Width | Meaning | BG1 use | BG2 use |
|---|---|---|---|---|---|
| clk | in | 1 | Clock | used | used |
| rst_n | in | 1 | Active-low reset | used | used |
| bg_mode | in | 1 | 0=BG1, 1=BG2 | selects BG1 | selects BG2 |
| bg1_ils_sel | in | 3 | BG1 ILS selector | used | ignored |
| bg2_set_sel | in | 1 | BG2 set index selector | ignored | used |
| in_valid | in | 1 | Input transaction valid | used | used |
| in_ready | out | 1 | Input transaction ready | used | used |
| msg_in | in | KB_MAX*Z | Unified message input bus | lower BG1_KB*Z region used | lower BG2_KB*Z region used |
| out_valid | out | 1 | Output transaction valid | used | used |
| out_ready | in | 1 | Output transaction ready | used | used |
| sys_out | out | KB_MAX*Z | Unified systematic output bus | BG1 region valid | BG2 region valid |
| p1_out | out | 4*Z | First 4 parity blocks | used | used |
| p2_out | out | (MB_MAX-4)*Z | Remaining parity blocks | BG1_P2W region valid | BG2_P2W region valid |
| active_kb | out | 6 | Active Kb for current mode | 22 | 10 |
| active_mb | out | 6 | Active Mb for current mode | 46 | 42 |

## Mode rules

- BG1 mode: set bg_mode=0.
- BG2 mode: set bg_mode=1.
- In BG1 mode, bg2_set_sel is don't-care.
- In BG2 mode, bg1_ils_sel is don't-care.
- Unified buses are zero-filled outside active width regions.

## Practical integration pattern

- Use one shared interface instance at the integration boundary.
- Connect existing wrappers/cores through small adapters if their native ports differ.
- Keep handshake semantics identical across modes.

## Reference file

- Shared SV interface: ldpc_encoder_rtl_design/ldpc_encoder_common_if.sv
