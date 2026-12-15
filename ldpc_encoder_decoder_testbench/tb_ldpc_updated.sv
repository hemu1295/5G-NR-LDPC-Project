`timescale 1ns/1ps

module tb_ldpc_bg1_bg2_ext_p1p2;

  // ============================================================
  // Parameters
  // ============================================================

  localparam int Z      = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;

  // ============================================================
  // DUT signals
  // ============================================================

  logic clk;
  logic rst_n;

  logic       bg_mode;
  logic [2:0] bg1_ils_sel;
  logic [2:0] bg2_set_sel;

  logic                   in_valid;
  logic                   in_ready;
  logic [KB_MAX*Z-1:0]    msg_in;

  logic                   out_valid;
  logic                   out_ready;
  logic [KB_MAX*Z-1:0]    sys_out;
  logic [4*Z-1:0]         p1_out;
  logic [(MB_MAX-4)*Z-1:0] p2_out;

  logic [5:0] active_kb;
  logic [5:0] active_mb;
  logic       solve_fail;

  // Saved outputs for backpressure testing
  logic [KB_MAX*Z-1:0]     sys_saved;
  logic [4*Z-1:0]          p1_saved;
  logic [(MB_MAX-4)*Z-1:0] p2_saved;

  integer error_count;

  // ============================================================
  // Clock
  // ============================================================

  initial clk = 1'b0;

  always #5 clk = ~clk;

  // ============================================================
  // DUT
  // ============================================================

  ldpc_bg1_bg2_ext_p1p2 #(
    .Z      (Z),
    .KB_MAX (KB_MAX),
    .MB_MAX (MB_MAX)
  ) dut (
    .clk        (clk),
    .rst_n      (rst_n),

    .bg_mode    (bg_mode),
    .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel),

    .in_valid   (in_valid),
    .in_ready   (in_ready),
    .msg_in     (msg_in),

    .out_valid  (out_valid),
    .out_ready  (out_ready),

    .sys_out    (sys_out),
    .p1_out     (p1_out),
    .p2_out     (p2_out),

    .active_kb  (active_kb),
    .active_mb  (active_mb),

    .solve_fail (solve_fail)
  );

  // ============================================================
  // Create deterministic test message
  // ============================================================

  task automatic create_test_message;

    begin

      msg_in = '0;

      // A few deterministic 1s
      msg_in[0]   = 1'b1;
      msg_in[10]  = 1'b1;
      msg_in[100] = 1'b1;
      msg_in[500] = 1'b1;
      msg_in[1000] = 1'b1;
      msg_in[2000] = 1'b1;
      msg_in[3000] = 1'b1;

    end

  endtask

  // ============================================================
  // BG1 single transaction
  // ============================================================

  task automatic run_bg1_test(input logic [2:0] ils);

    integer wait_count;

    begin

      $display("");
      $display("----------------------------------------");
      $display("BG1 ILS%0d TEST", ils);
      $display("----------------------------------------");

      bg_mode     = 1'b0;
      bg1_ils_sel = ils;
      bg2_set_sel = 1'b0;

      create_test_message();

      out_ready = 1'b1;

      // Present input
      @(posedge clk);
      in_valid = 1'b1;

      // Wait for input handshake
      while (!in_ready)
        @(posedge clk);

      @(posedge clk);
      in_valid = 1'b0;

      $display("[%0t] BG1 ILS%0d input accepted",
               $time, ils);

      // Wait for output
      wait_count = 0;
      while (!out_valid) begin
        @(posedge clk);
        wait_count = wait_count + 1;
        if (wait_count > 100) begin
          $error("BG1 ILS%0d: timeout waiting for out_valid", ils);
          error_count++;
          disable run_bg1_test;
        end
      end

      $display("[%0t] BG1 ILS%0d output valid",
               $time, ils);

      // --------------------------------------------------------
      // Dimension checks
      // --------------------------------------------------------

      if (active_kb !== 6'd22) begin
        $error("BG1 ILS%0d: active_kb expected 22, got %0d",
               ils, active_kb);
        error_count++;
      end

      if (active_mb !== 6'd46) begin
        $error("BG1 ILS%0d: active_mb expected 46, got %0d",
               ils, active_mb);
        error_count++;
      end

      // --------------------------------------------------------
      // Solver check
      // --------------------------------------------------------

      if (solve_fail !== 1'b0) begin
        $error("BG1 ILS%0d: solve_fail asserted", ils);
        error_count++;
      end

      // Consume output
      @(posedge clk);

      if (!out_valid) begin
        // Depending on exact cycle semantics, this can be okay
        // after the handshake.
        $display("[%0t] BG1 ILS%0d output consumed",
                 $time, ils);
      end

    end

  endtask

  // ============================================================
  // BG2 Set 1 single transaction
  // ============================================================

  task automatic run_bg2_test;

    integer wait_count;

    begin

      $display("");
      $display("----------------------------------------");
      $display("BG2 SET1 TEST");
      $display("----------------------------------------");

      bg_mode      = 1'b1;
      bg1_ils_sel  = 3'd0;
      bg2_set_sel  = 1'b1;

      create_test_message();

      out_ready = 1'b1;

      // Present input
      @(posedge clk);
      in_valid = 1'b1;

      // Wait for input handshake
      while (!in_ready)
        @(posedge clk);

      @(posedge clk);
      in_valid = 1'b0;

      $display("[%0t] BG2 Set1 input accepted",
               $time);

      // Wait for output
      wait_count = 0;
      while (!out_valid) begin
        @(posedge clk);
        wait_count = wait_count + 1;
        if (wait_count > 100) begin
          $error("BG2 Set1: timeout waiting for out_valid");
          error_count++;
          disable run_bg2_test;
        end
      end

      $display("[%0t] BG2 Set1 output valid",
               $time);

      // --------------------------------------------------------
      // Dimension checks
      // --------------------------------------------------------

      if (active_kb !== 6'd10) begin
        $error("BG2 Set1: active_kb expected 10, got %0d",
               active_kb);
        error_count++;
      end

      if (active_mb !== 6'd42) begin
        $error("BG2 Set1: active_mb expected 42, got %0d",
               active_mb);
        error_count++;
      end

      // --------------------------------------------------------
      // Solver check
      // --------------------------------------------------------

      if (solve_fail !== 1'b0) begin
        $error("BG2 Set1: solve_fail asserted");
        error_count++;
      end

      // Consume output
      @(posedge clk);

      $display("[%0t] BG2 Set1 output consumed",
               $time);

    end

  endtask

  // ============================================================
  // BG1 backpressure test
  // ============================================================

  task automatic run_bg1_backpressure;

    integer wait_count;

    begin

      $display("");
      $display("----------------------------------------");
      $display("BG1 BACKPRESSURE TEST");
      $display("----------------------------------------");

      bg_mode      = 1'b0;
      bg1_ils_sel  = 3'd1;
      bg2_set_sel  = 1'b0;

      create_test_message();

      // Do not consume output
      out_ready = 1'b0;

      // Send input
      @(posedge clk);
      in_valid = 1'b1;

      while (!in_ready)
        @(posedge clk);

      @(posedge clk);
      in_valid = 1'b0;

      // Wait for output
      wait_count = 0;
      while (!out_valid) begin
        @(posedge clk);
        wait_count = wait_count + 1;
        if (wait_count > 100) begin
          $error("BG1 backpressure: timeout waiting for out_valid");
          error_count++;
          disable run_bg1_backpressure;
        end
      end

      $display("[%0t] BG1 output stalled", $time);

      // Save outputs
      sys_saved = sys_out;
      p1_saved  = p1_out;
      p2_saved  = p2_out;

      // --------------------------------------------------------
      // Hold output for 5 cycles
      // --------------------------------------------------------

      repeat (5) begin

        @(posedge clk);

        if (!out_valid) begin
          $error("BG1: out_valid dropped while out_ready=0");
          error_count++;
        end

        if (sys_out !== sys_saved) begin
          $error("BG1: sys_out changed during backpressure");
          error_count++;
        end

        if (p1_out !== p1_saved) begin
          $error("BG1: p1_out changed during backpressure");
          error_count++;
        end

        if (p2_out !== p2_saved) begin
          $error("BG1: p2_out changed during backpressure");
          error_count++;
        end

      end

      $display("BG1 output remained stable for 5 cycles.");

      // Release output
      out_ready = 1'b1;

      @(posedge clk);
      @(posedge clk);

      $display("BG1 backpressure test complete.");

    end

  endtask

// ============================================================
// BG2 backpressure test
// ============================================================

task automatic run_bg2_backpressure;

  integer wait_count;

  begin

    $display("");
    $display("----------------------------------------");
    $display("BG2 BACKPRESSURE TEST");
    $display("----------------------------------------");

    bg_mode     = 1'b1;
    bg1_ils_sel = 3'd0;
    bg2_set_sel = 1'b1;

    create_test_message();

    // Keep output ready while accepting the input.
    // Apply backpressure only after the input transaction is accepted.
    out_ready = 1'b1;

    // ----------------------------------------------------------
    // Wait for input ready
    // ----------------------------------------------------------
    wait_count = 0;

    while (!in_ready) begin
      @(posedge clk);
      wait_count = wait_count + 1;

      if (wait_count > 100) begin
        $error("BG2: timeout waiting for in_ready");
        error_count++;
        out_ready = 1'b1;
        disable run_bg2_backpressure;
      end
    end

    // ----------------------------------------------------------
    // Send input
    // ----------------------------------------------------------
    in_valid = 1'b1;

    @(posedge clk);

    in_valid = 1'b0;

    $display("[%0t] BG2 input accepted", $time);

    // Apply backpressure after accepting the input.
    out_ready = 1'b0;

    // ----------------------------------------------------------
    // Wait for output
    // ----------------------------------------------------------
    wait_count = 0;

    while (!out_valid) begin
      @(posedge clk);
      wait_count = wait_count + 1;

      if (wait_count > 100) begin
        $error("BG2: timeout waiting for out_valid");
        error_count++;
        out_ready = 1'b1;
        disable run_bg2_backpressure;
      end
    end

    $display("[%0t] BG2 output stalled", $time);

    // ----------------------------------------------------------
    // Save output
    // ----------------------------------------------------------
    sys_saved = sys_out;
    p1_saved  = p1_out;
    p2_saved  = p2_out;

    // ----------------------------------------------------------
    // Hold for 5 cycles
    // ----------------------------------------------------------
    repeat (5) begin

      @(posedge clk);

      if (!out_valid) begin
        $error("BG2: out_valid dropped while out_ready=0");
        error_count++;
      end

      if (sys_out !== sys_saved) begin
        $error("BG2: sys_out changed during backpressure");
        error_count++;
      end

      if (p1_out !== p1_saved) begin
        $error("BG2: p1_out changed during backpressure");
        error_count++;
      end

      if (p2_out !== p2_saved) begin
        $error("BG2: p2_out changed during backpressure");
        error_count++;
      end

    end

    $display("BG2 output remained stable for 5 cycles.");

    // ----------------------------------------------------------
    // Release output
    // ----------------------------------------------------------
    out_ready = 1'b1;

    @(posedge clk);
    @(posedge clk);

    $display("BG2 backpressure test complete.");

  end

endtask


// ============================================================
// Multiple consecutive transactions
// ============================================================

task automatic run_multiple_transactions;

  integer i;
  integer wait_count;

  begin

    $display("");
    $display("----------------------------------------");
    $display("MULTIPLE TRANSACTION TEST");
    $display("----------------------------------------");

    bg_mode     = 1'b0;
    bg1_ils_sel = 3'd1;
    bg2_set_sel = 1'b0;
    out_ready   = 1'b1;

    for (i = 0; i < 5; i = i + 1) begin

      msg_in = '0;

      // Change message every transaction
      msg_in[i*10]     = 1'b1;
      msg_in[i*10 + 1] = 1'b1;
      msg_in[i*10 + 2] = 1'b1;

      @(posedge clk);
      in_valid = 1'b1;

      while (!in_ready)
        @(posedge clk);

      @(posedge clk);
      in_valid = 1'b0;

      $display("[%0t] Transaction %0d accepted",
               $time, i);

      wait_count = 0;
      while (!out_valid) begin
        @(posedge clk);
        wait_count = wait_count + 1;
        if (wait_count > 100) begin
          $error("Transaction %0d: timeout waiting for out_valid", i);
          error_count++;
          disable run_multiple_transactions;
        end
      end

      if (active_kb !== 6'd22) begin
        $error("Transaction %0d: active_kb incorrect", i);
        error_count++;
      end

      if (active_mb !== 6'd46) begin
        $error("Transaction %0d: active_mb incorrect", i);
        error_count++;
      end

      if (solve_fail) begin
        $error("Transaction %0d: solve_fail asserted", i);
        error_count++;
      end

      // Consume output
      @(posedge clk);

    end

    $display("Multiple transaction test complete.");

  end

endtask

  // ============================================================
  // MAIN TEST
  // ============================================================

  initial begin

    error_count = 0;

    // ----------------------------------------------------------
    // Initial values
    // ----------------------------------------------------------

    rst_n       = 1'b0;

    bg_mode     = 1'b0;
    bg1_ils_sel = 3'd0;
    bg2_set_sel = 1'b0;

    in_valid    = 1'b0;
    msg_in      = '0;

    out_ready   = 1'b1;

    // ----------------------------------------------------------
    // Reset
    // ----------------------------------------------------------

    $display("");
    $display("========================================");
    $display(" LDPC BG1/BG2 PHASE 3 VERIFICATION");
    $display("========================================");

    repeat (5)
      @(posedge clk);

    rst_n = 1'b1;

    repeat (2)
      @(posedge clk);

    $display("Reset released.");

    // ----------------------------------------------------------
    // TEST 1: BG1 ILS sweep
    // ----------------------------------------------------------

    // Z is fixed at 384 here, and Z=384 only belongs to lifting-size set 1
    // (Table 5.3.2-1), so ILS 1 is the only legal BG1 setting at this Z.
    // Covering the other ILS values needs a DUT instance per (ILS, Z).
    run_bg1_test(3'd1);

    // ----------------------------------------------------------
    // TEST 2: BG2 Set 1
    // ----------------------------------------------------------

    run_bg2_test();

    // ----------------------------------------------------------
    // TEST 3: BG1 backpressure
    // ----------------------------------------------------------

    run_bg1_backpressure();

    // ----------------------------------------------------------
    // TEST 4: BG2 backpressure
    // ----------------------------------------------------------

    run_bg2_backpressure();

    // ----------------------------------------------------------
    // TEST 5: Multiple consecutive transactions
    // ----------------------------------------------------------

    run_multiple_transactions();

    // ----------------------------------------------------------
    // FINAL RESULT
    // ----------------------------------------------------------

    $display("");
    $display("========================================");

    if (error_count == 0) begin
      $display(" ALL PHASE 3 TB CHECKS PASSED ");
    end
    else begin
      $display(" PHASE 3 TB FOUND %0d ERRORS ",
               error_count);
    end

    $display("========================================");

    $finish;

  end

endmodule