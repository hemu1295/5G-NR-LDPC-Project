`timescale 1ns/1ps

// Handshake / latency / reset regression for ldpc_encoder_unified at Z=384.
//
// Inputs are driven on the falling clock edge and outputs are sampled 1 ns
// after a rising edge, so nothing races the DUT's clock-edge processes.
//
// Latency is counted in clock edges after the edge that accepted the input
// (in_valid && in_ready sampled high). ldpc_encoder_unified muxes the BG1/BG2
// cores' own out_valid/sys_out/p1_out/p2_out directly (no extra register of
// its own), so out_valid rises 1 edge after the accepting edge -- the core's
// own accept -> compute -> out_valid_q pipeline. (ldpc_bg1_bg2_ext_p1p2, the
// *other* wrapper, adds its own output register on top of that and shows 2;
// don't confuse the two -- see README.md's Phase 3 notes.)
//
// Z=384 is only in lifting-size set 1 (Table 5.3.2-1), so BG1 runs with
// bg1_ils_sel = 1 and BG2 with bg2_set_sel = 1.
module tb_ldpc_encoder_unified;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int LATENCY_BUDGET = 1;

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

  // Snapshot of the output bus, used for stability checks.
  logic [KB_MAX*Z-1:0]     snap_sys;
  logic [4*Z-1:0]          snap_p1;
  logic [(MB_MAX-4)*Z-1:0] snap_p2;

  task automatic snapshot();
    snap_sys = sys_out;
    snap_p1  = p1_out;
    snap_p2  = p2_out;
  endtask

  task automatic check_stable(input string what);
    if (sys_out !== snap_sys || p1_out !== snap_p1 || p2_out !== snap_p2) begin
      $fatal(1, "%s: output changed while stalled", what);
    end
  endtask

  task automatic reset_dut();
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
  endtask

  // Present one word and hold in_valid until an edge accepts it. Returns just
  // after the accepting edge with in_valid deasserted.
  task automatic send_word(input logic mode, input logic [KB_MAX*Z-1:0] msg);
    @(negedge clk);
    bg_mode  = mode;
    msg_in   = msg;
    in_valid = 1;
    do begin
      @(posedge clk);
    end while (!in_ready);   // in_ready as it was at the edge (pre-update)
    #1;
    in_valid = 0;
  endtask

  // After send_word: count edges until out_valid is high.
  task automatic wait_for_output(output int latency_cycles);
    int cycles;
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
  endtask

  task automatic check_latency_and_backpressure(input logic mode, input string name);
    int latency;
    logic [KB_MAX*Z-1:0] msg;
    begin
      msg = {(KB_MAX*Z/64){64'h5A5A5A5A5A5A5A5A}};
      out_ready = 0;
      send_word(mode, msg);
      wait_for_output(latency);
      if (latency > LATENCY_BUDGET) begin
        $fatal(1, "%s latency unexpectedly high: %0d cycles (budget %0d)", name, latency, LATENCY_BUDGET);
      end
      $display("%s latency test passed: out_valid %0d edges after the accepting edge", name, latency);

      // Output must hold, unchanged, while out_ready is low, and the wrapper
      // must not accept another word meanwhile.
      snapshot();
      repeat (4) begin
        @(posedge clk);
        #1;
        if (!out_valid) begin
          $fatal(1, "%s output dropped while out_ready was low", name);
        end
        if (in_ready) begin
          $fatal(1, "%s in_ready high while an output is waiting", name);
        end
        check_stable(name);
      end

      // Release the output; it must clear on the next edge.
      @(negedge clk);
      out_ready = 1;
      @(posedge clk);
      #1;
      if (out_valid) begin
        $fatal(1, "%s output did not clear after out_ready was released", name);
      end
      if (!in_ready) begin
        $fatal(1, "%s in_ready did not return after the output was consumed", name);
      end
      out_ready = 0;
      $display("%s backpressure test passed", name);
    end
  endtask

  // Back-to-back words with out_ready high: every accepted word must produce
  // exactly one output transfer.
  task automatic check_burst(input logic mode, input string name);
    int accepted, delivered, cycles;
    logic [KB_MAX*Z-1:0] msg [4];
    begin
      for (int k = 0; k < 4; k++) begin
        msg[k] = {(KB_MAX*Z/64){64'h1111111111111111 * (k + 1)}};
      end
      out_ready = 1;
      accepted = 0;
      delivered = 0;
      cycles = 0;
      @(negedge clk);
      bg_mode = mode;
      while (delivered < 4) begin
        in_valid = (accepted < 4);
        msg_in   = msg[(accepted < 4) ? accepted : 3];
        @(posedge clk);
        // Sampled at the edge, before the DUT's registers update.
        if (in_valid && in_ready) begin
          accepted = accepted + 1;
        end
        if (out_valid && out_ready) begin
          if (delivered >= accepted) begin
            $fatal(1, "%s produced an output with no matching accepted input", name);
          end
          if (sys_out[63:0] !== msg[delivered][63:0]) begin
            $fatal(1, "%s output %0d does not match the input sent in that slot", name, delivered);
          end
          delivered = delivered + 1;
        end
        @(negedge clk);
        cycles = cycles + 1;
        if (cycles > 200) begin
          $fatal(1, "%s burst timed out (accepted %0d, delivered %0d)", name, accepted, delivered);
        end
      end
      in_valid = 0;
      repeat (3) @(posedge clk);
      #1;
      if (out_valid) begin
        $fatal(1, "%s produced an extra output after the burst", name);
      end
      $display("%s burst test passed: 4 words in, 4 out, in order", name);
    end
  endtask

  task automatic check_reset_under_stall(input logic mode, input string name);
    int latency;
    logic [KB_MAX*Z-1:0] msg;
    begin
      msg = {(KB_MAX*Z/64){64'h123456789ABCDEF0}};
      out_ready = 0;
      send_word(mode, msg);
      wait_for_output(latency);   // output now valid and stalled

      @(negedge clk);
      rst_n = 0;
      #1;   // reset is asynchronous
      if (out_valid) begin
        $fatal(1, "%s output should clear on reset", name);
      end
      if (sys_out !== '0 || p1_out !== '0 || p2_out !== '0) begin
        $fatal(1, "%s outputs should be zeroed after reset", name);
      end
      repeat (2) @(posedge clk);
      @(negedge clk);
      rst_n = 1;
      @(negedge clk);

      // The DUT must be usable again after reset.
      out_ready = 1;
      send_word(mode, msg);
      wait_for_output(latency);
      if (sys_out[63:0] !== msg[63:0]) begin
        $fatal(1, "%s did not encode correctly after reset", name);
      end
      @(posedge clk);
      #1;
      out_ready = 0;
      $display("%s reset-under-stall test passed", name);
    end
  endtask

  initial begin
    reset_dut();
    check_latency_and_backpressure(1'b0, "BG1");
    check_latency_and_backpressure(1'b1, "BG2");
    check_burst(1'b0, "BG1");
    check_burst(1'b1, "BG2");
    check_reset_under_stall(1'b0, "BG1");
    check_reset_under_stall(1'b1, "BG2");
    $display("All encoder wrapper regression checks passed");
    $finish;
  end

endmodule
