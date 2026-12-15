`timescale 1ns/1ps

// ============================================================================
// Phase 3 directed tests: "Add directed tests per BG2 set index and per
// representative Z in each set" (ldpc_encoder_docs/PHASE3_BG2_TEST_MATRIX.md).
//
// Scope note: BG2's earlier Z=384-only lock has been removed (rotl/rotr now
// generalize to any caller-supplied Z; see the test matrix doc). All of these
// tests have been run in ModelSim ASE 10.5b (with `unique0 case` stripped from
// a copy of the RTL, which that version rejects). BG2-S1-Z384 below is the
// only positive-encode case here; the other legal rows are covered by the
// per-configuration sweep.
//
// Each $fatal-driven negative case below is its own top module, since
// $fatal aborts simulation immediately -- one simulation run can only
// observe one such abort. Run each with e.g.:
//   vsim -c work.tb_bg2_neg_mode -do "run -all; quit -f"
// (or tb_bg2_neg_setsel, etc.), picking the top explicitly per run.
// ============================================================================

// --------------------------------------------------------------------------
// Positive case: BG2-S1-Z384 (set_sel=1, Z=384) -- the one BG2 configuration
// with a directed test so far.
// --------------------------------------------------------------------------
module tb_bg2_directed_positive;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int BG2_KB = 10;
  localparam int BG2_MB = 42;

  logic clk = 0;
  logic rst_n;

  logic bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;

  logic in_valid;
  logic in_ready;
  logic [KB_MAX*Z-1:0] msg_in;

  logic out_valid;
  logic out_ready;
  logic [KB_MAX*Z-1:0] sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb;
  logic [5:0] active_mb;
  logic solve_fail;

  ldpc_encoder_unified #(
    .Z(Z),
    .KB_MAX(KB_MAX),
    .MB_MAX(MB_MAX)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .bg_mode(bg_mode),
    .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel),
    .in_valid(in_valid),
    .in_ready(in_ready),
    .msg_in(msg_in),
    .out_valid(out_valid),
    .out_ready(out_ready),
    .sys_out(sys_out),
    .p1_out(p1_out),
    .p2_out(p2_out),
    .active_kb(active_kb),
    .active_mb(active_mb),
    .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  task automatic reset_dut();
    begin
      rst_n = 0;
      in_valid = 0;
      out_ready = 0;
      bg_mode = 0;
      bg1_ils_sel = 3'd1;
      bg2_set_sel = 3'd1;
      msg_in = '0;
      repeat (3) @(posedge clk);
      @(negedge clk);
      rst_n = 1;
      @(negedge clk);
    end
  endtask

  // Latency is counted in clock edges after the edge that accepted the input.
  // Inputs are driven on the falling edge and outputs sampled 1 ns after a
  // rising edge, so the checks do not race the DUT.
  task automatic wait_for_output(output int latency_cycles);
    int cycles;
    begin
      cycles = 0;
      while (!out_valid) begin
        @(posedge clk);
        #1;
        cycles = cycles + 1;
        if (cycles > 8) begin
          $fatal(1, "Timed out waiting for out_valid");
        end
      end
      latency_cycles = cycles;
    end
  endtask

  // Drive one BG2 set-1/Z=384 encode and capture outputs.
  task automatic encode_once(
    input  logic [KB_MAX*Z-1:0] msg,
    output logic [KB_MAX*Z-1:0] sys_r,
    output logic [4*Z-1:0]      p1_r,
    output logic [(MB_MAX-4)*Z-1:0] p2_r,
    output int                  latency_r
  );
    begin
      @(negedge clk);
      bg_mode      = 1;
      bg1_ils_sel  = 1;
      bg2_set_sel  = 1;
      msg_in       = msg;
      in_valid     = 1;
      out_ready    = 0;
      // Hold in_valid until an edge accepts the word.
      do begin
        @(posedge clk);
      end while (!in_ready);
      #1;
      in_valid = 0;

      wait_for_output(latency_r);

      sys_r = sys_out;
      p1_r  = p1_out;
      p2_r  = p2_out;

      // Consume the output.
      @(negedge clk);
      out_ready = 1;
      @(posedge clk);
      #1;
      out_ready = 0;
    end
  endtask

  logic [KB_MAX*Z-1:0] msg_a, msg_b;
  logic [KB_MAX*Z-1:0] sys_a1, sys_a2, sys_b;
  logic [4*Z-1:0]      p1_a1, p1_a2, p1_b;
  logic [(MB_MAX-4)*Z-1:0] p2_a1, p2_a2, p2_b;
  int latency_a1, latency_a2, latency_b;

  initial begin
    // Two distinct, non-trivial systematic patterns across the active
    // BG2_KB*Z = 3840-bit region (upper KB_MAX*Z-BG2_KB*Z bits are don't-care
    // inputs -- the DUT only consumes/echoes the low BG2_KB*Z bits in BG2
    // mode, per PHASE1_BG2_PACKING_LAYOUT.md).
    msg_a = {132{64'hA5A5A5A5A5A5A5A5}};
    msg_b = {132{64'h5A5A5A5A5A5A5A5A}};

    reset_dut();

    // --- Pass 1: encode msg_a, check latency + packing contract ---
    encode_once(msg_a, sys_a1, p1_a1, p2_a1, latency_a1);

    // DUT is ldpc_encoder_unified, which muxes the BG1/BG2 cores' own
    // out_valid directly (no extra output register), so out_valid rises 1
    // edge after the accepting edge -- not 2 (that figure is
    // ldpc_bg1_bg2_ext_p1p2, the *other* wrapper; see README.md's Phase 3
    // notes). Budget is 1 so a latency regression actually gets caught.
    if (latency_a1 > 1) begin
      $fatal(1, "BG2-S1-Z384: latency unexpectedly high: %0d cycles", latency_a1);
    end

    if (active_kb !== 6'd10) begin
      $fatal(1, "BG2-S1-Z384: active_kb expected 10, got %0d", active_kb);
    end
    if (active_mb !== 6'd42) begin
      $fatal(1, "BG2-S1-Z384: active_mb expected 42, got %0d", active_mb);
    end

    // Systematic passthrough: low BG2_KB*Z bits must echo msg_a exactly.
    if (sys_a1[BG2_KB*Z-1:0] !== msg_a[BG2_KB*Z-1:0]) begin
      $fatal(1, "BG2-S1-Z384: sys_out active region does not match msg_in");
    end
    // Bits outside the active BG2 region must be zero-filled.
    if (sys_a1[KB_MAX*Z-1:BG2_KB*Z] !== '0) begin
      $fatal(1, "BG2-S1-Z384: sys_out bits outside active region are not zero");
    end
    if (p2_a1[(MB_MAX-4)*Z-1:(BG2_MB-4)*Z] !== '0) begin
      $fatal(1, "BG2-S1-Z384: p2_out bits outside active region are not zero");
    end

    // Parity should not be trivially all-zero for a non-trivial input --
    // a stuck-at-zero parity path would still pass a naive "it ran" check.
    if (p1_a1 === '0 && p2_a1[(BG2_MB-4)*Z-1:0] === '0) begin
      $fatal(1, "BG2-S1-Z384: parity output is all-zero for a non-trivial input");
    end

    $display("BG2-S1-Z384 pass-1 OK: latency=%0d, active_kb=%0d, active_mb=%0d",
      latency_a1, active_kb, active_mb);

    repeat (2) @(posedge clk);

    // --- Pass 2: re-encode msg_a, check determinism (same input -> same output) ---
    encode_once(msg_a, sys_a2, p1_a2, p2_a2, latency_a2);

    if (p1_a2 !== p1_a1 || p2_a2 !== p2_a1) begin
      $fatal(1, "BG2-S1-Z384: encoding is not deterministic for identical input");
    end
    $display("BG2-S1-Z384 determinism check OK");

    repeat (2) @(posedge clk);

    // --- Pass 3: encode msg_b, check output actually depends on input ---
    encode_once(msg_b, sys_b, p1_b, p2_b, latency_b);

    if (p1_b === p1_a1 && p2_b === p2_a1) begin
      $fatal(1, "BG2-S1-Z384: parity is identical for two different inputs (suspect stuck path)");
    end
    if (sys_b[BG2_KB*Z-1:0] !== msg_b[BG2_KB*Z-1:0]) begin
      $fatal(1, "BG2-S1-Z384: sys_out active region does not match msg_in (pass 3)");
    end
    $display("BG2-S1-Z384 input-dependence check OK");

    $display("All BG2-S1-Z384 directed checks passed");
    $finish;
  end
endmodule

// --------------------------------------------------------------------------
// Negative cases -- one top module each, run individually. See
// PHASE3_BG2_TEST_MATRIX.md "Directed illegal / negative cases" for the
// exact expected $fatal message per case.
// --------------------------------------------------------------------------

module tb_bg2_neg_mode;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [KB_MAX*Z-1:0] msg_in, sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  ldpc_encoder_unified #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  // Expected: $fatal "ldpc_encoder_unified: bg_mode must be 0 (BG1) or 1 (BG2)"
  initial begin
    rst_n = 0; in_valid = 0; out_ready = 1;
    bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    bg_mode = 1'bx;   // neither 0 nor 1
    repeat (3) @(posedge clk);
    rst_n = 1;
    @(posedge clk);
    in_valid = 1;
    @(posedge clk);
    $fatal(1, "BG2-NEG-MODE: expected DUT to $fatal on invalid bg_mode, but it did not");
  end
endmodule

module tb_bg2_neg_setsel;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [KB_MAX*Z-1:0] msg_in, sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  ldpc_encoder_unified #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  // Expected: $fatal "...bg2_set_sel must not contain X/Z bits"
  initial begin
    rst_n = 0; in_valid = 0; out_ready = 1;
    bg_mode = 1; bg1_ils_sel = 0; msg_in = '0;
    bg2_set_sel = 3'bxxx;
    repeat (3) @(posedge clk);
    rst_n = 1;
    @(posedge clk);
    in_valid = 1;
    @(posedge clk);
    $fatal(1, "BG2-NEG-SETSEL: expected DUT to $fatal on invalid bg2_set_sel, but it did not");
  end
endmodule

module tb_bg2_neg_cross01;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [KB_MAX*Z-1:0] msg_in, sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  ldpc_encoder_unified #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  // Z=384 belongs to set 1, not set 0. Expected: $fatal
  // "...BG2 iLS(bg2_set_sel)/Z combination is invalid (Z is not in the selected lifting-size set)"
  initial begin
    rst_n = 0; in_valid = 0; out_ready = 1;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (3) @(posedge clk);
    rst_n = 1;
    @(posedge clk);
    in_valid = 1;
    @(posedge clk);
    $fatal(1, "BG2-NEG-CROSS-01: expected DUT to $fatal on set0/Z=384 mismatch, but it did not");
  end
endmodule

module tb_bg2_neg_cross10;
  localparam int Z = 256;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [KB_MAX*Z-1:0] msg_in, sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  ldpc_encoder_unified #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  // Z=256 belongs to set 0, not set 1. Expected: $fatal
  // "...BG2 iLS(bg2_set_sel)/Z combination is invalid (Z is not in the selected lifting-size set)"
  initial begin
    rst_n = 0; in_valid = 0; out_ready = 1;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (3) @(posedge clk);
    rst_n = 1;
    @(posedge clk);
    in_valid = 1;
    @(posedge clk);
    $fatal(1, "BG2-NEG-CROSS-10: expected DUT to $fatal on set1/Z=256 mismatch, but it did not");
  end
endmodule

module tb_bg2_neg_unsupported_z;
  localparam int Z = 17;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [KB_MAX*Z-1:0] msg_in, sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  ldpc_encoder_unified #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  // Z=17 is not in bg2_supported_z at all. Expected: $fatal
  // "...BG2 iLS(bg2_set_sel)/Z combination is invalid (Z is not in the selected lifting-size set)"
  initial begin
    rst_n = 0; in_valid = 0; out_ready = 1;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (3) @(posedge clk);
    rst_n = 1;
    @(posedge clk);
    in_valid = 1;
    @(posedge clk);
    $fatal(1, "BG2-NEG-UNSUPPORTED-Z: expected DUT to $fatal on unsupported Z=17, but it did not");
  end
endmodule

// BG1 has the same ILS/Z legality check as BG2 (TS 38.212 Table 5.3.2-1):
// Z=384 only exists in lifting-size set 1, so BG1 with ils 0 at Z=384 must
// $fatal. (This pairing used to be accepted -- the old BG1 guard only checked
// Z == 384 and ignored the ILS.)
module tb_bg1_neg_ils_z;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [KB_MAX*Z-1:0] msg_in, sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  ldpc_encoder_unified #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  // Expected: $fatal "...BG1 iLS(bg1_ils_sel)/Z combination is invalid
  // (Z is not in the selected lifting-size set)"
  initial begin
    rst_n = 0; in_valid = 0; out_ready = 1;
    bg_mode = 0; bg1_ils_sel = 3'd0; bg2_set_sel = 0; msg_in = '0;
    repeat (3) @(posedge clk);
    rst_n = 1;
    @(posedge clk);
    in_valid = 1;
    @(posedge clk);
    $fatal(1, "BG1-NEG-ILS-Z: expected DUT to $fatal on ils 0 / Z=384, but it did not");
  end
endmodule

// Note: a tb_bg2_neg_zlock module previously existed here, testing that
// Z=128/set 0 hit a "BG2 datapath is currently locked to Z=384" $fatal.
// That lock has been removed (rotl/rotr now generalize to any caller Z),
// so Z=128/set 0 is a legal case now, not a negative one -- see
// BG2-S0-BOUND-HIGH in PHASE3_BG2_TEST_MATRIX.md. Removed rather than kept
// as a stale/incorrect negative-case assertion.
