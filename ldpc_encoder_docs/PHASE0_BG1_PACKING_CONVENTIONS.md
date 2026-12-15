# Phase 0 BG1 Packing/Order Conventions

This note locks the current BG1 packing behavior so BG2 integration can keep identical downstream bus semantics.

## Module Baseline

- Source module: ldpc_bg1_z384_p1p2
- Source file: ldpc_encoder_rtl_design/BG1 encoder
- Baseline mode in this release: Z=384

## Input Packing

- Message input bus is msg_in[Kb*Z-1:0], with Kb=22 for BG1.
- Each block uses bit-reversed in-block mapping in helper get_blk_kb:
  - Block j, bit b in vector space is read from msg_in[j*Z + (Z-1-b)].
- This means each Z-bit sub-block is mirrored when moved between packed bus and the internal vector representation.
- The mirror is internal only. `rotl`/`rotr` work on the mirrored vector and the parity writers mirror back, so on the bus itself bit j*Z+i is bit i of block j in 38.212 order (natural order). A codeword built from natural-order bus bits satisfies H*c = 0 in simulation for every legal (iLS, Z).

## Output Packing

- sys_out is directly the packed systematic input (same packed format as msg_in).
- p1_out has 4 blocks, each written with bit-reversed in-block mapping via set_blk_4.
- p2_out has Mb-4 blocks (42 for BG1), each written with bit-reversed in-block mapping via set_blk_ext.

## Handshake Semantics

- Single-entry output buffer behavior:
  - in_ready = ~out_valid_q
  - Output remains stable while out_valid=1 and out_ready=0.
  - Input accepted only on in_valid && in_ready.

## Integration Rule for BG2

- BG2 wrappers must preserve the same in-block bit reversal and one-deep handshake behavior.
- Any unified top-level interface must keep stable buses under backpressure exactly as BG1 does.
