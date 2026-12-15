# Phase 1 BG2 Packing Layout Confirmation

This note confirms the BG2 output layout used by the BG1-extension integration path.

## Scope

- Integration module: ldpc_bg1_bg2_ext_p1p2
- Source file: ldpc_encoder_rtl_design/BG1 encoder
- BG2 child output producer: ldpc_bg2_z384_p1p2

## Packing contract

- BG2 systematic output is driven into the low BG2_KB*Z region of sys_out.
- BG2 first parity region uses p1_out for the first 4 parity blocks.
- BG2 remaining parity region uses the low BG2_P2W region of p2_out.
- All bits outside the active BG2 regions are zero-filled by the wrapper.

## Bit ordering

- BG2 block extraction and parity block writes use the same in-block bit reversal convention already locked for BG1.
- This is consistent with the BG1 Phase 0 contract: block bit b maps through index Z-1-b inside each packed Z-bit block.
- That mirror is internal to the helpers; the bus is in natural order (bit j*Z+i = bit i of block j), which the ModelSim sweep confirms for BG2 (H*c = 0 for all 51 configurations).

## Downstream interface view

- active_kb reports 10 in BG2 mode.
- active_mb reports 42 in BG2 mode.
- Downstream logic should consume only the low active regions of sys_out and p2_out in BG2 mode.

## Implementation points

- BG2 child pack helpers: get_blk, set_blk_p1, set_blk_p2 in ldpc_encoder_rtl_design/BG2 encoder
- BG1-extension wrapper output slicing: sys_out[BG2_KB*Z-1:0], p1_out, p2_out[BG2_P2W-1:0] in ldpc_encoder_rtl_design/BG1 encoder

## Status

- Implementation confirmation: complete
- Verification against directed vectors: deferred