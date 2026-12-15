LDPC Decoder Testbench – Input Data Requirement (LLR-Based)

1. Objective
   The current UVM testbench framework is ready to evaluate decoder performance over multiple frames (e.g., 1000 frames) and compute statistics such as Bit Errors and Frame Error Rate (FER).

To proceed with realistic evaluation, I need input data representing the channel output.

2. Preferred Input: LLR Values (Recommended)
   Instead of raw AWGN noise, please provide Log-Likelihood Ratio (LLR) values directly.

Reason:

* The decoder consumes LLR inputs
* Avoids mismatch in noise scaling and LLR conversion
* Ensures correct and consistent decoder behavior

3. Data Format Requirements

* Type: Signed integer (fixed-point)
* Bit-width: 6-bit signed (preferred, matches decoder)
  Range: [-32 to +31]
* Each value represents one bit's LLR

4. Data Size

* N (codeword length) = 256
* Number of frames = 1000
* Total values required = 256 × 1000 = 256,000

5. Data Organization
   Data should be arranged frame-by-frame:

Frame 0: 256 LLR values
Frame 1: 256 LLR values
...
Frame 999: 256 LLR values

Access pattern in testbench:
index = frame_id * N + bit_index

6. Channel Assumption

* Transmitted codeword: all-zero
* BPSK mapping: 0 → +1
* Positive LLR → likely 0
* Negative LLR → likely 1

7. SNR Support (Optional but Preferred)
   If possible, provide datasets for different SNR values (e.g., 1dB, 2dB, 3dB).
   Each dataset can be provided separately.

8. File Format Options
   Any of the following formats are acceptable:

* .txt file (one value per line)
* CSV (comma-separated)
* Hex or decimal format
* OR SystemVerilog package (array initialization)

9. Integration Plan
   The testbench will:

* Read LLR values per frame
* Feed them into the decoder
* Compare decoded output against expected all-zero
* Compute:

  * Total bit errors
  * Frame errors
  * FER

10. Current Status

* Decoder UVM testbench framework is complete
* Multi-frame execution and statistics collection implemented
* Placeholder data currently used for validation
* Waiting for realistic LLR data for final evaluation

11. Clarification Needed
    Please confirm:

* LLR bit-width and format
* Data file format
* Number of SNR points available

Once confirmed, I will integrate immediately into the testbench.
