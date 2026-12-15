`timescale 1ns/1ps

// Phase 3 "Add random traffic tests with backpressure and burst inputs."
// Randomized message content plus randomized in_valid/out_ready timing, on
// top of the deterministic burst/backpressure coverage already in
// tb_ldpc_updated.sv and bg2_reset_backpressure_tb.sv. Uses a fixed seed
// ($srandom) so a failure reproduces instead of being a one-off flake.
//
// Handshake sampling follows the "sample at the edge, before the DUT's
// registers update" convention from tb_ldpc_updated.sv's check_burst task
// (that's the sampling style that caught a real duplicate-output bug in
// ldpc_bg1_bg2_ext_p1p2 -- see the Phase 3 notes in README.md), not the
// "#1 after posedge" style used elsewhere: reading in_ready/out_valid after
// a #1 delay would see this edge's own NBA updates already applied, which
// can hide or misattribute an accept/deliver that happened at this exact
// edge.
module tb_random_traffic;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int NUM_WORDS = 40;
  localparam int SEED = 32'hC0FFEE;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [KB_MAX*Z-1:0] msg_in, sys_out;
  logic [4*Z-1:0] p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  always #5 clk = ~clk;

  task automatic reset_dut();
    begin
      rst_n = 0; in_valid = 0; out_ready = 0;
      bg_mode = 0; bg1_ils_sel = 3'd1; bg2_set_sel = 3'd1; msg_in = '0;
      repeat (3) @(posedge clk);
      @(negedge clk);
      rst_n = 1;
      @(negedge clk);
    end
  endtask

  // NUM_WORDS random messages through one mode (Z=384, the one legal Z for
  // ILS/set 1, same canonical config the other new TBs use). Each word is
  // presented after a random 0-2 cycle gap (geometric: ~1/3 chance per
  // cycle) and consumed under random backpressure (~1-in-10 cycles holds
  // out_ready low). Checks: every delivered output matches the oldest
  // accepted-but-undelivered input (FIFO order, no drops/duplicates),
  // systematic passthrough on the active region, and solve_fail low.
  task automatic run_random_traffic(input logic mode, input string name);
    logic [KB_MAX*Z-1:0] words [NUM_WORDS];
    logic [KB_MAX*Z-1:0] active_mask;
    int kb_active_bits;
    int accepted, delivered, cycles;
    begin
      kb_active_bits = (mode == 1'b0) ? KB_MAX*Z : 10*Z;

      // Part-select width must be a constant in ModelSim, and kb_active_bits
      // only takes two values at runtime (BG1 vs BG2), so build a mask
      // instead of slicing with a variable width.
      active_mask = '0;
      for (int b = 0; b < kb_active_bits; b = b + 1) active_mask[b] = 1'b1;

      for (int w = 0; w < NUM_WORDS; w++) begin
        for (int c = 0; c < KB_MAX*Z; c = c + 32) begin
          words[w][c +: 32] = $urandom;
        end
      end

      bg_mode   = mode;
      accepted  = 0;
      delivered = 0;
      cycles    = 0;
      in_valid  = 0;
      out_ready = 0;
      msg_in    = '0;

      @(negedge clk);

      while (delivered < NUM_WORDS) begin
        if (!in_valid && accepted < NUM_WORDS && ($urandom_range(0, 2) != 0)) begin
          msg_in   = words[accepted];
          in_valid = 1;
        end
        out_ready = ($urandom_range(0, 9) != 0);

        @(posedge clk);
        // Sampled right at the edge, before the DUT's own registers
        // update for this edge -- see the module header comment.
        if (in_valid && in_ready) begin
          accepted = accepted + 1;
          in_valid = 0;
        end
        if (out_valid && out_ready) begin
          if (delivered >= accepted) begin
            $fatal(1, "%s: output with no matching accepted input (delivered=%0d accepted=%0d)",
                   name, delivered, accepted);
          end
          if ((sys_out & active_mask) !== (words[delivered] & active_mask)) begin
            $fatal(1, "%s: word %0d systematic mismatch", name, delivered);
          end
          if (solve_fail) begin
            $fatal(1, "%s: word %0d solve_fail asserted", name, delivered);
          end
          delivered = delivered + 1;
        end
        @(negedge clk);

        cycles = cycles + 1;
        if (cycles > NUM_WORDS * 60) begin
          $fatal(1, "%s: random traffic run timed out (accepted=%0d delivered=%0d)",
                 name, accepted, delivered);
        end
      end

      in_valid  = 0;
      out_ready = 1;
      repeat (3) @(posedge clk);
      #1;
      if (out_valid) begin
        $fatal(1, "%s: extra output after the run finished", name);
      end

      $display("%s random traffic test passed: %0d words, randomized backpressure/bursts", name, NUM_WORDS);
    end
  endtask

  initial begin
    // Bare $srandom(seed) is a convenience system-task form some simulators
    // don't implement (ModelSim ASE 10.5b errors "undefined system
    // task/function '$srandom'" and skips it non-fatally); process::self()
    // .srandom() is the actual LRM-defined form and works here.
    process::self().srandom(SEED);
    reset_dut();
    run_random_traffic(1'b0, "BG1 Z384 ILS1");
    reset_dut();
    run_random_traffic(1'b1, "BG2 Z384 Set1");
    $display("All random traffic checks passed");
    $finish;
  end

endmodule
