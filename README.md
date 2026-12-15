# 5G NR LDPC Encoding, Decoding and RTL Verification

## Project Overview

Design, simulation, implementation, and verification of Low-Density Parity-Check (LDPC) codes for 5G New Radio (NR), based on the 3GPP TS 38.212 standard.

The project focuses on Forward Error Correction (FEC), iterative decoding algorithms, fixed-point numerical modeling, and hardware-efficient implementation for reliable communication systems.

## Key Features

- 5G NR LDPC encoding and decoding.
- Base Graph 1 (BG1) and Base Graph 2 (BG2).
- Quasi-Cyclic LDPC parity-check matrix construction.
- Normalized Min-Sum decoding algorithm.
- AWGN channel modeling.
- Log-Likelihood Ratio (LLR) computation.
- 6-bit fixed-point LLR quantization.
- Multiple lifting size configurations.
- BER and FER performance evaluation.
- Golden test vector generation.
- RTL design and functional verification.
- Encoder and decoder testbench development.

## System Architecture

```mermaid
flowchart TD
    A[Information Bits] --> B[LDPC Encoder]
    B --> C[Modulation]
    C --> D[AWGN Channel]
    D --> E[LLR Calculation]
    E --> F[Fixed-Point Quantization]
    F --> G[LDPC Decoder]
    G --> H[Syndrome Check]
    H --> I[Recovered Information Bits]
    I --> J[BER and FER Analysis]
```

## Repository Structure

| Directory | Description |
|---|---|
| ldpc_dataset_generation | Dataset and test vector generation |
| ldpc_decoder_docs | Decoder architecture and documentation |
| ldpc_decoder_implementation_TB | Decoder implementation and testbenches |
| ldpc_decoder_rtl_design | Decoder RTL design |
| ldpc_encoder_decoder_testbench | Encoder and decoder functional verification |
| ldpc_encoder_docs | Encoder architecture and documentation |
| ldpc_encoder_rtl_design | Encoder RTL design |

## Technical Concepts

### Forward Error Correction

LDPC-based channel coding for reliable information transmission through noisy communication channels.

### LDPC Encoding

Parity-bit generation using structured parity-check matrices based on 5G NR specifications.

### LDPC Decoding

Iterative message-passing decoding using variable-node and check-node operations with the Normalized Min-Sum algorithm.

### Fixed-Point Modeling

Quantization of soft-decision LLR values to support hardware-oriented numerical processing and verification.

### RTL Verification

Functional verification using reference models, golden test vectors, syndrome checks, and SystemVerilog testbenches.

## Performance Metrics

- Bit Error Rate (BER)
- Frame Error Rate (FER)
- Signal-to-Noise Ratio (SNR)
- Decoding iterations
- Numerical precision
- Functional correctness

## Tools and Technologies

- MATLAB
- Python
- Verilog
- SystemVerilog
- Digital Signal Processing
- Communication System Simulation
- RTL Design and Verification

## Potential Applications

- 5G and 6G Wireless Communications
- Satellite Communications
- Free-Space Optical Communications
- Non-Terrestrial Networks (NTN)
- Hardware-Accelerated FEC Systems

## Reference

3GPP TS 38.212 — NR; Multiplexing and Channel Coding.
