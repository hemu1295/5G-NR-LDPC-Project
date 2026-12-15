`timescale 1ns/1ps


// BG2 golden-vector comparison, swept over all 51 legal (bg2_set_sel, Z)
// pairs per TS 38.212 Table 5.3.2-1 (same set membership table BG1 uses).
// Z is a compile-time module parameter, so each pair gets its own top
// module -- same convention as bg2_directed_tests_tb.sv and the BG1 sweep
// in tb_bg1_golden_compare_fixed.sv. Golden sys/p1/p2 values below were
// produced by bg2_golden_sweep_gen.py (an independent Python re-derivation
// of the RTL's core-4 Gaussian solve + staircase back-substitution, parsing
// the bg2_h_matrix_rom_shift_* tables straight out of the RTL source text).
// DUT is ldpc_bg1_bg2_ext_p1p2 in BG2 mode (bg_mode=1); msg_in/sys_out stay
// KB_MAX*Z = 22*Z wide and p2_out stays (MB_MAX-4)*Z = 42*Z wide regardless
// of mode -- BG2 only occupies the low BG2_KB*Z=10*Z / (BG2_MB-4)*Z=38*Z
// bits of those buses, zero above. Run one tb per sim:
//   vsim -c work.tb_bg2_golden_ils0_z2 -do "run -all; quit -f"

module tb_bg2_golden_ils0_z2;
  localparam int Z = 2;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 44;
  localparam int P1_W = 8;
  localparam int P2_W = 84;

  localparam logic [MSG_W-1:0] EXP_SYS = 44'h00000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 8'h5D;
  localparam logic [P2_W-1:0]  EXP_P2  = 84'h00FF1D88444831AEFE495;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z2] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z2] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z2]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z2]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z2]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z2]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z2]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z2]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils0_z4;
  localparam int Z = 4;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 88;
  localparam int P1_W = 16;
  localparam int P2_W = 168;

  localparam logic [MSG_W-1:0] EXP_SYS = 88'h0000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 16'h4EC4;
  localparam logic [P2_W-1:0]  EXP_P2  = 168'h00003C9301918F20401F10200601D7CD3362BFD1BB;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z4] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z4] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z4]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z4]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z4]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z4]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z4]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z4]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils0_z8;
  localparam int Z = 8;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 176;
  localparam int P1_W = 32;
  localparam int P2_W = 336;

  localparam logic [MSG_W-1:0] EXP_SYS = 176'h00000000000000000000000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 32'h04868404;
  localparam logic [P2_W-1:0]  EXP_P2  = 336'h000000001284A31288100954805A0200400001871000020011240010A7250C9430122420291ED0320B29;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z8] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z8] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z8]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z8]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z8]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z8]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z8]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z8]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils0_z16;
  localparam int Z = 16;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 352;
  localparam int P1_W = 64;
  localparam int P2_W = 672;

  localparam logic [MSG_W-1:0] EXP_SYS = 352'h0000000000000000000000000000000000000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 64'h052387B205B20522;
  localparam logic [P2_W-1:0]  EXP_P2  = 672'h0000000000000000C8168745A1EEC816E24A00100B64846FA4408A1E82910000400000000500CF731000000002000000C1582D909302801006DE13E9BA6963B2348C16C8232500224D1BCA1A70E416E8660B440B;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z16] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z16] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z16]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z16]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z16]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z16]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z16]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z16]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils0_z32;
  localparam int Z = 32;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 704;
  localparam int P1_W = 128;
  localparam int P2_W = 1344;

  localparam logic [MSG_W-1:0] EXP_SYS = 704'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 128'h15C7005A1F050073150500F215C50052;
  localparam logic [P2_W-1:0]  EXP_P2  = 1344'h000000000000000000000000000000001403C854CD42E2B5C7C3401CC854140336A0BE69001000002A0A01E4895FC8FD0A42B8A0CC7C54010AE3802D000080000000400000000000010008006EC516F610000000080000000040020000000000C0068571A8280790E2802B0A000000115F398532B229C2C128A39B2218B7671E571C216803CC5414C7225A1500200004A429E6BACC78140132A5014254140368E62A0A01E42A2A01;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z32] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z32] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z32]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z32]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z32]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z32]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z32]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z32]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils0_z64;
  localparam int Z = 64;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1408;
  localparam int P1_W = 256;
  localparam int P2_W = 2688;

  localparam logic [MSG_W-1:0] EXP_SYS = 1408'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 256'h0518A28822800DA0079033CC32800B400790338820800D400510228820800DC0;
  localparam logic [P2_W-1:0]  EXP_P2  = 2688'h000000000000000000000000000000000000000000000000000000000000000040CE20830035001EA0A22A26D109B0040EA002D001E60CF320820035001E40CA101AF80A9341414100100000000008000F20661041001A80827220E681CFEBBC51041001B800A20630CA002D001E00CF020C5144114006D0000400001000000000004000000000808000000000000000010020000000000074A8A948A7D35BCD00000000100000004008000000000000000002000080000000000000000000080378014628A208A000006A003C819CC1881146104006C00200080010000000040B723BE431D00AA44DF49C938AB081E9457A413C9A1C6B2488D8C67CA415190A8A00168094628A2035001E44CE2882001A928822800DA005002101000000001008E60400045AEE0F30CE002D001E40C78ADA845806CA01F9830031201E40CE201141001A820F2027800F20671041281A;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z64] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z64] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z64]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z64]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z64]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z64]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z64]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z64]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils0_z128;
  localparam int Z = 128;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2816;
  localparam int P1_W = 512;
  localparam int P2_W = 5376;

  localparam logic [MSG_W-1:0] EXP_SYS = 2816'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 512'h01046E00850254019181AB820538310001864800C6827E011101FEC30629218001844800848274019501BA830628210001044C00850254011501AA8206282100;
  localparam logic [P2_W-1:0]  EXP_P2  = 5376'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001120021209D0065206EA0C18A0840006844CA0B05214C495A1ABA284B821A04BC18E48600061920031A09F8004427FB00C18A0A400061120021209D8065406EAD0288020A8E9514AC1AC232323DE841A20100000002000000001000000000000AA0375060C504200030890010904EA0333A3AB980FE61ED1415C254C2B581C8C8010A04A8022A0355040C544A00020890418248600061920031A09F8044447FB0082370043812A00C8C0D5C1029C1880000000001000000201800000020000000000400000008000000004000000000000000001000000004000000100000000010200000204000000000000000000004732A1A141134864AEE89E805F0DBE8320000000000000000000000010000800000000200000000000000000011000100400020000000400020000000200000000000000000000000000000000000000950064606AE0814E0C5000411BA02142314108002C2240042413A10CA80DD41880D541031410800082264242812A048A000000000000004000000090010000200301DFE39B2944D06F26818ACEC27E60D281B5E81F04C6347E25C030CB66284046A400F84FD43A39D9094A088A422E2700358B5410014F2BB0A50F6160C4004E140950064606AE0914E0E4000411F8228440061120021209D0065406EA2C18A8818B820578710001006E00850A54019100200200006000000000000000000300A01D551975A90B2A0B5766087850A00B031E09E8044C07FB0C18A4860006192046D0815035D0579A68181703E3C5043018A184200613204A1209D0067406EA0C050904C8032A0375060C584200030890032A1375060C704200034890010904E8;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z128] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z128] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z128]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z128]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z128]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z128]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z128]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z128]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils0_z256;
  localparam int Z = 256;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 5632;
  localparam int P1_W = 1024;
  localparam int P2_W = 10752;

  localparam logic [MSG_W-1:0] EXP_SYS = 5632'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1024'h640040C0D10401118827A0638200600078966088CC1091B1C0080020284B700647804080B98601190E36F042838040004CD7408C89189921400C0030386BC00446804080F90401110A36F042830040006C9740888918992140080020206BC00446000080F10401110827A04283004000689640888810112140080020204B6004;
  localparam logic [P2_W-1:0]  EXP_P2  = 10752'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000005D0222246264810020008085AF00111A010201F410044428DBC10A0C010001BAB24889CC1495B8AC0888E0A85B6E26E42261C4250C5171C027AD714A1171027A0E1AF10111E810202E618046438DBC90A0E410001335D223224626485001000C8081AF00111A014203E410044428DBC10A0C212001B25D022224626485003010204022D0283519C8412B638D02C8514194E228E0018185A6016E23988F40D71A04000000002000000000000002000002001000000800000000400001000000008010044040D780088D009101F20802A2146DE08506008800D92E815112313242C64DBD000641C5CF5310622D1A867FCA0828EE71B00B72148EC18B7DA604E44A101F2080222104F008506008000D92C811110202242A0100040409640088C0000A0E010001325D023224626485003008C0E12F00111E010202E6180064389BC13200206068820088C613D031C1003000344B3044660848D8E00400101025B8038000100000000010800000000000084000000001400000000000042000000000000040000002000000010000000000000001000000008000000000000000800000000002000000820000000000000008000000000000000400000104000000000100000004000000040000000000000002000000020000000800000000000000A618623348F32CFC8B18913B52D005A9387BF070068004E2B06E1BF98E2EF07C000000004000000000040000000000002000000000000000000000001008000000200000000400000880000000000000000200000040000000000000100100000000020080000002000008000000000040000001000004000000000020000000000000000000000000000040000000000000010000000020000000000000000000446209E818E08018101E2598221304242C700200080A12DC01890010103441035E002234020C03C820088851B782041802040364BA044448C4C9020040030113D02141802200344B204644080890A00401181025B002230000407882000C840000004000000008000080000000002000000004000040000000001000010002902E22F61E2790064788489A498710F91E16CE0383C4028DF0CFE06C991882041466A62100BF478CAF1A961052831775D04FB506AFC1589A214C061AD4217A20608D8E513782E5348311134498464458C4894A9680098D035F01803C0026178748010C100EA8A78242C5DE6850189E60055AF880A0E31B2608294B74026B78404410044E209E818E0801A001E25B82273042C6C700200080A12CC01B9001430304111A110203E4100444289BC30A0C010001B25D0A22244264850020008081AF082020284B70066400C0C1510401118827A06382002000B8966088CC1091B2C0002000000004080040800000000000010002040000400000000010008001000000C104F30A5922365FE0810188A00A516FBC13062830428354B244049300818702E618046430DBE10A0E010001335D823220626485003000C0F1AF40111E0102EED884D1163B9C22A944DC08E7606E40099EE71151320BA652073824120D7E811C010001B25D0B62646264850020008081AF04B13A010203E41004C428DBC14A153211324A8010005040D780089D108105F208022A546DE08506008002D92E81428010004040D780088D008101F2080222146DE08506008000D92E8111123132;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z256] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z256] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set0 Z256]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set0 Z256]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set0 Z256]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set0 Z256]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z256]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set0 Z256]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z3;
  localparam int Z = 3;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 66;
  localparam int P1_W = 12;
  localparam int P2_W = 126;

  localparam logic [MSG_W-1:0] EXP_SYS = 66'h00000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 12'h241;
  localparam logic [P2_W-1:0]  EXP_P2  = 126'h000060040A3410808800A4C700C96461;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z3] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z3] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z3]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z3]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z3]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z3]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z3]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z3]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z6;
  localparam int Z = 6;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 132;
  localparam int P1_W = 24;
  localparam int P2_W = 252;

  localparam logic [MSG_W-1:0] EXP_SYS = 132'h000000000000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 24'h4DA493;
  localparam logic [P2_W-1:0]  EXP_P2  = 252'h00000048F6C9020482375D004008242001002525C123B63BB64742BE2D015A5;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z6] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z6] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z6]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z6]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z6]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z6]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z6]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z6]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z12;
  localparam int Z = 12;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 264;
  localparam int P1_W = 48;
  localparam int P2_W = 504;

  localparam logic [MSG_W-1:0] EXP_SYS = 264'h000000000000000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 48'h1810C13C1381;
  localparam logic [P2_W-1:0]  EXP_P2  = 504'h0000000000003C1721600F049E380004F7091380874600004000000200E1008000004000863E09385040E4A374C69E2AE00782614002F9AC1434D1343C509F;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z12] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z12] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z12]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z12]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z12]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z12]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z12]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z12]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z24;
  localparam int Z = 24;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 528;
  localparam int P1_W = 96;
  localparam int P2_W = 1008;

  localparam logic [MSG_W-1:0] EXP_SYS = 528'h000000000000000000000000000000000000000000000000000000000000000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 96'h881505EC1607CC1405C81405;
  localparam logic [P2_W-1:0]  EXP_P2  = 1008'h000000000000000000000000405CC18219B303F603305017AB3E6A8000000501735BAE8A5C81400B13F6620541000000000500000000020000A7F46C0000080000000040000000000AA8B102F60A401C810000401D56523E0C742AED8A62009FA0D41680B9824062050020000B31E107EC12071A5B1485CCCC54052E60A1;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z24] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z24] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z24]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z24]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z24]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z24]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z24]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z24]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z48;
  localparam int Z = 48;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1056;
  localparam int P1_W = 192;
  localparam int P2_W = 2016;

  localparam logic [MSG_W-1:0] EXP_SYS = 1056'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 192'h002E31641008002C2954180C002C29641008002C31601008;
  localparam logic [P2_W-1:0]  EXP_P2  = 2016'h000000000000000000000000000000000000000000000000008002C2964187010583EA2E06001614AA0400B0A590402003432090405D0400008000000402000B0A59142A0EED16571601108002C30C06001604AA590402000B8C000002000000000600000000000400000000020000000002698B38D2E83100000000000801000000000000400000000020000000000082090025C62C04201614B20800C002C316012000000000403400A6B1E268405EC80C395434A2185C62D6A2816004A76710402002B8C5010005852C8202000B8D59040020200000001C41B40B040B0C0028295418205CD26DB0502C2964108800006C296410084B2081400161;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z48] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z48] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z48]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z48]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z48]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z48]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z48]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z48]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z96;
  localparam int Z = 96;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2112;
  localparam int P1_W = 384;
  localparam int P2_W = 4032;

  localparam logic [MSG_W-1:0] EXP_SYS = 2112'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 384'h001FA841062000050010A4820015B0E184300007901CB6C30015B04104200007901C24830015B0410420000520182482;
  localparam logic [P2_W-1:0]  EXP_P2  = 4032'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000200007901C20830015B0410B88402B6A822909040A7F60C180003C00E5B61800AD870CA0056C1041080401E4070B20C29218820103FFD000461000A0000008000000800200000000920C0056C1041080011C4079050C3E28413AA0E5B39810001824820015B0410621000527B61800AD870C2180003D80E5041880001400429208007EA00000400000A080000000000000C000000000000000000000008000000000000280000000200000000100000000000009D420711796DAE002E45D30800010000000800000000000000000000000000000000080000400000000000000000204000002000000040000000000020C40000A00214984203F508100003C80E1241000AF820824200005201024860015B04100000000002000000000000414D801C1BA692D0081D887CC98B10384E961C9DA3831DF4E1D060821A4033810A026AE088C1E158000D801CB14003C988041880301400C29208007EA1906002B60C20840000F203C488000141042920800FEA184102010000000800200000000066C861BA1001E69705328105300003901CB6C3001DB0E1840C8A56E04D14803F4EC074D215B04104A10007901C2481080047801C24A30015B0C1042080E1241800AD82082080003C;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z96] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z96] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z96]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z96]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z96]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z96]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z96]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z96]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z192;
  localparam int Z = 192;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4224;
  localparam int P1_W = 768;
  localparam int P2_W = 8064;

  localparam logic [MSG_W-1:0] EXP_SYS = 4224'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 768'h153041481A00016D04F280048AE0829008000058827800091624616C130001D987ABC0068B42C2D80E000070C3D4000D16244148120001D986BA80068B4282900C000070C35C000D162441481200016906B280048B4282900C00005083580009;
  localparam logic [P2_W-1:0]  EXP_P2  = 8064'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000C000070C35C100D16244149120001D986BA88068B428290843D1687DF29FD0009B4C7B522022C483394D40010F86DE7900003061EA00068B1230B6018000E8C3D5E00345A1616C1758910520481007661AEA401A2D0A0A40300801C30D70803480EAC01262D1A09A749002D141D09409319B1134906000B30000008000004020000000000000010000002010000000000003458910520480005E61AEA001A2D0A0A40300005830D730275A84146D63D5F6C30A896124A9082938E1EA0586AC926B280048B4282901D00005083580009162441481A800169000068B1230B6098000ECD3DDE00345A1616C0700003841EED20680005B413CA00122B821A402000016209E0002454C1000002000000200000000000000001000000100000000000000880000000000000000000001040000000000000000000000400000000000081000000000200000000000042000000004000000040000000000000002000000080000000000000004146187A802DE3D88C2908F8209F3FF578B65351185944B0020000000080000000000000040000000100000000000000000000000041000000020000000000000080800000010000080000000000000000108000040000000000000000210000000400000010000000000000000800000020000000000000100000B104F001522A608290340002DA09E500A915C10520000ECC35D400B45A101480600003861AE00168B12A0A409200016906A280008B4282900C0000508378000116244148100000001000000000000000000000002000000000000000032DB83A5144500278ADDF2401978AA4A283E0011FB6EFE00BD0D7570CEC2850C363C696CF286B9D99D8788861B66D2DB594806A1068861BC3C4E098204A40BD20D89C35476864081E3C0E89C829410909152DC67D5413451045B806122A58E3320682045B4134A00122B820A402040216208E0002454C10501A2C488210240003B30D55000D16850420180000E186F8080005B403CA00102B824A402000016229E0002554C185206084000000400002000000000048000000800004000000000027280C90076D52DF941A09501E55B86001C1896AC0341020001D187ABC0068B52C2D80E000074C3D4000D1604616C1358F703EF403915C0C62B6000B4E995F5205A2A67E483DE00244148110001D986BA80428B42829008800070C35C0085160034C35C004D162401481200015B86BA80868B4202900C001AE00068B1220A4090000ECC35D400345A14148060000386;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z192] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z192] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z192]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z192]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z192]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z192]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z192]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z192]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils1_z384;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 8448;
  localparam int P1_W = 1536;
  localparam int P2_W = 16128;

  localparam logic [MSG_W-1:0] EXP_SYS = 8448'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1536'hC6100342640422380E108159C1081A103221CD1C160C060F18400D0990108868384203078C200684C80844341C2101838410026346063F240B18819171081318233169921C08040A1040098D1818FC5C2C620205082004C68C0C7E2E163101028610034246063E300A18819161081A10233169181408040A18400D091818F848286202050C2006848C0C7C24143101028610034244043A380A10819961081A102221491C140C044A18400D091010E868284202250C2006848808743414210112;
  localparam logic [P2_W-1:0]  EXP_P2  = 16128'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000C0C7C24143141028610134246063E300A18A19161081210233169181409040A184009091818F848286282050C200484876A3950DD799416E770684F2BB51CA86EBCCA0B73FC342687FACA54443C654021BA382CA8F0731A223E382DCEE0D09E5043F170B18808142080131AB021F92058C40C8B884098C5190B4C90E040205082004C6AC087E2E163101028410026356610034242063E120A189081430801A121031F09050CC040A18400D081818F8C028660645842068400CC5A4605022102898E30B0F1810869EDA2865A1DC7186BF491874F0E5529070CCB86C3C60421A7B68A1979331C6161E30210D3DB450CBC900000080000C0000000000000000040000060000000000000000020000300000000000000000010000180000000000004040A18400D09181AF0C028620645842068408CC4E4605020102861003424606BC120A188081430801A123035E09050C1CFAED0C4A0856732292651817FF56879E142904514822C861C02703CF0B0484C60B3CA439F4D398DC858E804164CA3084202250C2006C5880874341421011286100362C4043A380A10819961081B142221491C140C044A18400D8B1010E8682808142080131A3031F92958C40C8B884098C1198B4C9CE040205082004C68C0C7E2E763101028410026346063F173B18426404221A0E1080C1E30811A13202110D07084060F18408D09901088E03842056704202840C88734705830183C6100100021100080000000000000000018800040000000000000000084400200000000000000000042200100000000000000080080000000000000000000400040000000000000000000200200000000000000000000100100000000000000000000004000000000020004000000002000000000010020000000010000000000080010000000008000000000040008000000004000040000000000000000002000200000000000000000010000100000000000000000008000080000000000000000018D87A6C2023A5C92808D8BC8C6C5B361012E392942CFE4E2243A5A91E60F410E02362F231B0F4D840474B925011B179800000000008000000000004000000000040000000000002000000000020000000000001000000000010000000000000000000100001000000008000000000800000800000004000000000400004000000020000000000200002000000010000008000000000000000600000004000000000000003000000020000000000000001800000010000000000000000C00000000100000010000000000000000800000080000000000000000400000040000000000000000200000020000000000000990108868380202078C200684C80844701C0102338210342064439A382D18081E30801A13202110D07004040F18400D00C7C24143109028611034246063E120A18C081430001A123031F18050C60C8B0800D081198B48C0A0412050C2206848C010E868280202210C20068488087434162101328610034244043A380B10818961081A102221491C148C044218400D091000040000000000000200080000200000000000000100040000100000000000000080200000080000000000000040100AB5348082C3B1B6388296E478D74A441689D5D52C47A2412AD4D2020B0EC6D8D54A5B90956A69010587636C6AA52DC841C5CBA2A1C39410F8D083A9B0E2E5D260E1CA197F5851F64432558913E8A143E3006EB5F2830EC543872821F1A1075361352AE6E1650083D9CA1458C89A957730B39063E02D884A4494A83A09C9402907285163226A55CDC2CA0107B39428B19BA08053D87125250C07580845D1D838EC354A129F38AC0E80CA8D48501AA58EBFFE34211165011C282F5A4A180E9210806404321A0E1880C1E30801B13202190D07484060F18400D89901488E03A42056704206800C88534705930183C6100342050C2004848C0C7C601C310322C21024204662D23068100814308012123031F09070C4040A184009091818F8483862004221A0F1000C1E20801A13202110D0F080060F98400D09901088E07862056744206840C88734707820183C4100342642000010000000020000000201000080000000100000000108000040000000080000000084000020000000040000000040344C38E36663E0CA180518E01A269471B331F0650C028C788D134A38D911E83282494F2C28902DD4AE28B080700A31C18FC542C620205086004C68C0C7E2A163101028610026346063F040B18819170081318233169821C08040A10C0098D1804E0F09E143F29B09549D4148270784F0A1F94D8C22CEA0E01F43C49423F47B474306453B2592C2C287E53612A92B8294005091918F848286202050C2046848C8C7C24143101028610234242063E300A18819161080A10213169181408040A186C641431000296100342460634300A188991E1081A10233128181408000A58400D091818D8C8286200052C2006848C0CA188081430801A123531F18050C40C8B0840D081318B48C0A0402050C2006848D4C7C24143101028610034246A63E120;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z384] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z384] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set1 Z384]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set1 Z384]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set1 Z384]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set1 Z384]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z384]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set1 Z384]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils2_z5;
  localparam int Z = 5;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 110;
  localparam int P1_W = 20;
  localparam int P2_W = 210;

  localparam logic [MSG_W-1:0] EXP_SYS = 110'h0000000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 20'h86630;
  localparam logic [P2_W-1:0]  EXP_P2  = 210'h0000022A30E21C404F8002008C20080630049F021262872FD1C4D;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z5] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z5] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set2 Z5]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set2 Z5]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set2 Z5]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set2 Z5]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z5]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set2 Z5]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils2_z10;
  localparam int Z = 10;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 220;
  localparam int P1_W = 40;
  localparam int P2_W = 420;

  localparam logic [MSG_W-1:0] EXP_SYS = 220'h0000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 40'h479916751C;
  localparam logic [P2_W-1:0]  EXP_P2  = 420'h0000000000EB2E79133AA340175B5A88D654780800400004400040100400C8B59C40015FF7C460197967593801C888A6BE70D60EA;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z10] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z10] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set2 Z10]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set2 Z10]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set2 Z10]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set2 Z10]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z10]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set2 Z10]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils2_z20;
  localparam int Z = 20;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 440;
  localparam int P1_W = 80;
  localparam int P2_W = 840;

  localparam logic [MSG_W-1:0] EXP_SYS = 440'h00000000000000000000000000000000000000000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 80'h50111FC0185C01058011;
  localparam logic [P2_W-1:0]  EXP_P2  = 840'h000000000000000000008020BAA137F0062B80204D0000000141700B8475008AC3F00750111000010000900000000012267C00001000800000100000088A905E010045700001F8283158BBB888DC2A8045405105C0544450000180CB031F8180540107C105C00E0083;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z20] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z20] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set2 Z20]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set2 Z20]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set2 Z20]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set2 Z20]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z20]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set2 Z20]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils2_z40;
  localparam int Z = 40;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 880;
  localparam int P1_W = 160;
  localparam int P2_W = 1680;

  localparam logic [MSG_W-1:0] EXP_SYS = 880'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 160'h0425E4600E043526580B0035A6700B0025A4700A;
  localparam logic [P2_W-1:0]  EXP_P2  = 1680'h0000000000000000000000000000000000000000E016006B4CCA9A5908EB960AC10D48CE016006B4E445AA742F04000002012C00D699C0DB96F1069D8050032D2BC10D4996034600E0425E0000024001000000000000000008000000000001DCD06861F2000000000100102000000000000001000000200012F2300703A6700B007509691C028100000000213B3141554827DCF61E6ADCD35803B5848981DA5779180381080B0035A670810879181200800000015941A9870E16086A4CB1609C11B59E5B6780B002A6300B003401AD338059;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z40] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z40] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set2 Z40]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set2 Z40]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set2 Z40]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set2 Z40]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z40]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set2 Z40]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils2_z80;
  localparam int Z = 80;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1760;
  localparam int P1_W = 320;
  localparam int P2_W = 3360;

  localparam logic [MSG_W-1:0] EXP_SYS = 1760'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 320'h462C2A10A10A019C1D5664382318C18E015619F544282318C10E0196197744282210C10A01941956;
  localparam logic [P2_W-1:0]  EXP_P2  = 3360'h0000000000000000000000000000000000000000000000000000000000000000000000000000000031821C032C32EE8A5046F4380381677EB88D80488630638055867D590E09C32EE88504631823C0326E38831AC0961CC25F7A00000008000000100001DD10A08C630438045865DB8E04C5804B1E41B572CAB22141108208504CA0638055867D590E08C631C1D56462C2A10A12A019000000080004000000040400000000000000000100100000000000020000000000200000000000016327799539801873328E0000000000000000000100000002200000020000000001000000000000010000000000004002000000CE0EAB23161548508496197744282318C30E000A0884304280650E5590000800000000000100018ACD92B4298728A78825451DB3F28AFC75D94A6CD73FE0E58163D22D6B11BFE32DC80E89F1B43551670555918B0A842A4281C10E01961977442E2318918B0A9428428067875400000000000000000204A200012A4522B8CBB489EAC8704631821C02AC3201C7EC6AA734C77C74CF82318C10E01961977C4B2318C10E439619774429214118C60A700CB0CBBB;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z80] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z80] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set2 Z80]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set2 Z80]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set2 Z80]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set2 Z80]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z80]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set2 Z80]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils2_z160;
  localparam int Z = 160;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3520;
  localparam int P1_W = 640;
  localparam int P2_W = 6720;

  localparam logic [MSG_W-1:0] EXP_SYS = 3520'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 640'hF0186A1F000210A3E1B8C4240460254487110852A0104F15000318E3412C8630064037C485998C73A0106A15000318E34128C4300440254485118C73A0106A1D000210A14128C4200440254085110852;
  localparam logic [P2_W-1:0]  EXP_P2  = 6720'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000804A89022318E74020D42A800631C68651886008DC6F10810B46C5D0584829DA5E9B826010E1E264C54000C638F04B238C01900DF12166631CF80412318E640A0D42A000631C68251886008C04A890A2CA0F6A1F10A1F119850CC0402104A2518D43F84A0000000004000002000000000800000000000021CE8041A054000C638D04B310C011009112144631211E65829CF0BC464257A84438BA00C0447716514295008350F80010850A0956212022012A04288800C638D04B218C03900DF12166431CE80413C54110852F0986A1F000210A3E1B8C424042025448710200040000000000040000100000024000000000000040000000000200000000000020000000000100000008080000400000000000000004000000000000040000000002000008000000000000000001C67D305646A8053980D978FC7988F04B372A0EDC000000000000000200000000000000000000010180000008000000000100000000000004020000000000000000000002040008000000000008000001000000080000000000000001000000040000000043888429780C350D80010851D0DC6212023012A3E35128CC300440254485118C73A8106E15000318041A8760008428524A31080110095031444214A90100000000400002020000000080000000000001A406E14A32456201EC1CF8C7421301175D59217EAFEC825FB9A68AD846E906A3776E4B15CCCD402678273894A0CA8C2EB9F239BB7A820C4AF0A0F77FC233A8168BCB7A3008771EFC3694F5251866B092C44215BC061A87C2008028F86E31090118015120256485198C73A0106A15000318F3412CC4300440BC061AC7C000942AF86E31090118097121C44A1500000000020480020000000000000000010240014289B0882020702A81203D00C144802100431A81590C600E806F89093318E744209E2A000631C68353B8D5B891523900A45A4C12096C6A19528C9E0006A15004318E16108C43004C02544C5118C73A000440254485118C71A8106A15000318E34128C431088350A80018C7180946218026012A24288C639C;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z160] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z160] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set2 Z160]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set2 Z160]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set2 Z160]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set2 Z160]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z160]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set2 Z160]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils2_z320;
  localparam int Z = 320;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 7040;
  localparam int P1_W = 1280;
  localparam int P2_W = 13440;

  localparam logic [MSG_W-1:0] EXP_SYS = 7040'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1280'h01027A900A020180601005078C80A70805098AC0280C0203064013820204C56014060101832009C10183D3180F0301C05018070588C0F20C078F0CE03C08030244601902030786701E04018122300C81018353980A0201C06010070508C0B20C050D8EE0280C0302046019020206C7701406018102300C81010373900A020180601005040880A208050D8EC0280C0202844011000206C7601406010142200880;
  localparam logic [P2_W-1:0]  EXP_P2  = 13440'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000C0302046019024306A53014040380C0200E0A318165180A1B1DC05018060418C03284040D8EE02810240C08271433308A600A1404020610530A08247570CDE801800000224B18114E3066E514C03008C091180E4080C1E59C07810060488C07204060F6C603C0C070140603C162303D8301E3C3380F0201019020306A63010040380C0200E0A11816418081B19C05018060408C03204050D8CE0280C0302046030075D019800384A5701102098121280CCC8FC2529C080085C0711007014BE0B30E0408C8E0208C0000010800000000000000000000010400000400000000000000008200000200000000000000004104260D4E602808470180401C143302C83014361B80A0300C0811806408481B0DC05018060408C032141070207E650D60473C0E0AEAA09914184000B1F58235839C405CA82820E050F8C21AC0CE382C544400081B9C8050100C030280282044011040286C7601416010142202880010363B00A0B0080A110118064088C1E19C07810060480C03204460F4C603C0C070144601C160303C8301E3C3380F2200C090009C101027A900E020180601005078C80A70807098AC0280C0203064013820304C560140601018320200000000000000000002800101000000000000000001400000800004000000000000A000004000000000080000000000100000000000040000000000000000004000020000000000000000002000010000000000000048000002000000000000000020000000200000080000000010000000100000040000100008008000000000000000000004004000000000000000000002002000000000000000000001E61A08EBB8D47C1B0EC2A2CA37354749802A2F6DE751F9441E1EA327CC3411B6F3A8FCA20F0F51930001000800000000000000000000000400040000000000000000000200020000000000000000000100000004000000C000000000000000000000003000000200000000000000001800000100000000000010000800000000800000040008000400000000000000020000000200200000000000010000000100000000000000400000002000000000000000200000001000000000000000100000000800000000C19004E880813D48050110C030080287C64053840284CD6014060103832009C1010266B00A030081020206C7701406418502300C81018353980A0221C06010071508C0B20C050D9EE0280C030A046019030080A91004400081B1D845018040548802200040DCE4028080611A04014102202882014363B08B00000028000000000000000000000004000000000000000000000002000000000000000000000001CB305056CF46A3B0CC7805866DC96E2AA04351D3CD3B0F823CE8D71D9620A8BD969D47E11A706B8C34008CCDBCE4AE430FE238681A004766BE321723A5B2DE260D8AB1B16A131B8AF9D95F061FC470D0F04ADBE68221D03460468029E8356B77C170483A8E0640B1A51A9084E0B5B7DD0443A068C08D00426701F0A1384912C181E9FC09030044C1981743A4C1685E0787473074CE03E15270942D0383A3983AC802704840AEA40280806018040141E72029C20142A2B00A030080C39004E0808151580501804061058102300C8101C353980A0203C06010170508E0B20C050D8EE0280C0B02047019020206C770140640409EAC0288806018040141F32029C6014662B00A030080C99004E2808331580501804064C8027100000008020000400020000000000004010000200810000000000002000000100408000000000001F61BA8E4351C0871EE16094C5AACCC5210AE8230847928E7B4486529EC3751D86A381063D82412900F0CE034080302446019020307A6303A060380A0300E0B1181E4181D1E19C07810060488C032040F1786976810000D5125340888EBC37BD00C0381A0740E354794E0A60A2E0D2EC020001A224A681101C012204E019020206C5701406018102700401018353980A0209C06030034508C0B20C050D8AE02811406018902300483018353900A0201C46010070508C09204050D8EC2280C0302046009060206C761406018182300C81000363B80A0300C0C118064080C1A9CC010100E010080382846059060086C7700;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z320] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z320] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set2 Z320]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set2 Z320]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set2 Z320]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set2 Z320]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z320]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set2 Z320]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils3_z7;
  localparam int Z = 7;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 154;
  localparam int P1_W = 28;
  localparam int P2_W = 294;

  localparam logic [MSG_W-1:0] EXP_SYS = 154'h000000000000000000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 28'h2CF9B2C;
  localparam logic [P2_W-1:0]  EXP_P2  = 294'h000000019A7FCCF4C0D8571692C00800057E000400109B14114E767A1B33960B3F895911EE;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z7] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z7] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set3 Z7]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set3 Z7]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set3 Z7]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set3 Z7]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z7]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set3 Z7]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils3_z14;
  localparam int Z = 14;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 308;
  localparam int P1_W = 56;
  localparam int P2_W = 588;

  localparam logic [MSG_W-1:0] EXP_SYS = 308'h00000000000000000000000000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 56'h281DE09680540A;
  localparam logic [P2_W-1:0]  EXP_P2  = 588'h00000000000000402C4E279245A0E0D6000D00A6FE814B835281C0000040000020B7638000000400000040A6D009608804DE53C4815174A1289D00B140C12044038A5D06340A602CF40;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z14] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z14] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set3 Z14]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set3 Z14]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set3 Z14]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set3 Z14]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z14]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set3 Z14]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils3_z28;
  localparam int Z = 28;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 616;
  localparam int P1_W = 112;
  localparam int P2_W = 1176;

  localparam logic [MSG_W-1:0] EXP_SYS = 616'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 112'h900A804B80780D9007805201D009;
  localparam logic [P2_W-1:0]  EXP_P2  = 1176'h0000000000000000000000000000803C02C16D0308E036E411E0164080DB0178000000200F00BADE4BC500E8049E01E026A0124020000000000001000000000100002D27C2CD00020000000000000900000000008054034C803C024A0740200104006F65E1DC18DD67C21FD16C951A87908A804813C02C500B2010440000F00620A82DB807414081BC00C803803C82C2C02C80;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z28] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z28] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set3 Z28]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set3 Z28]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set3 Z28]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set3 Z28]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z28]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set3 Z28]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils3_z56;
  localparam int Z = 56;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1232;
  localparam int P1_W = 224;
  localparam int P2_W = 2352;

  localparam logic [MSG_W-1:0] EXP_SYS = 1232'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 224'hC2052801E08086420D680060818E400D2800E0808680085001C1010C;
  localparam logic [P2_W-1:0]  EXP_P2  = 2352'h000000000000000000000000000000000000000000000000000000007040412046940080262829FC21585A0018206390C334A00386021910586DE1538C9E0080000000000000801A5001C1414C040650E66109B00042800E0808640875A001820629021B0814A007C2000000008000000000000000001002040000000000004000200000000B6354A3038E7000000020002000000000000000010020001000100001000000000000F440426102940007040C320069400704043220A140001010000000003200D80201205736022940B3810511F5A10F020A494420B2009868251E09086C2852C008694207040432A5003C1010F840041000000000081D1C10C051A44128006081AE420DE035922B590F30942070404330067040C32006160069400707043200;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z56] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z56] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set3 Z56]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set3 Z56]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set3 Z56]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set3 Z56]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z56]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set3 Z56]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils3_z112;
  localparam int Z = 112;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2464;
  localparam int P1_W = 448;
  localparam int P2_W = 4704;

  localparam logic [MSG_W-1:0] EXP_SYS = 2464'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 448'h0C10160800A0750410E2698004AA04308A1800A05D0C31A63A8001BA04108E1800A0550C01A22A8000A808201C100140AA08214453000550;
  localparam logic [P2_W-1:0]  EXP_P2  = 4704'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000502A8604D1154000560208470CACF800E2A1C502E2802212114526690EA0006E810C2286002807434C0688AA0002A010421840028154300EF3C10430882A1B40404E8C902180010000000000000000000000501883445700015008211C300140AA0FA870A19544D33810605DB258405100E0802A0550410A2298002A8010E2286002817430C698EA0006FA81D4104389A60012283040582002080004000200000000000001000000200100000000000000000000100000040080000020000000000000000400200040000000000000000289B41290250069B59D725DA60DC2400000000000000001000000200010000800000000000200000000004000000000100020000000000001000000000004000000020000000000503A82087134C00254860A0B0454000540308470C00502A8620D11400502A80085504C0015402080700080010000000000300020000000B96C2007541811CBA66D8C001028450EA0406CBE78D19C1430DBAA32104358CA0AA01063068DFA0822BC02EB8160280E17DE190E87CD0E4B98004AA2C9017080020750410E26208470C00502A0600D015400054042C100140EA0221C4D30009561828001000000000004100A0000000040BE0281C4674555401D209E01C2A63A80019A04708A1880A05D0C318B032885B35C421D306201E47203472C0010AA8624D115400054020800506A8610D1144000D40308470C8470C00502AC600D115401054220;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z112] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z112] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set3 Z112]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set3 Z112]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set3 Z112]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set3 Z112]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z112]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set3 Z112]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils3_z224;
  localparam int Z = 224;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4928;
  localparam int P1_W = 896;
  localparam int P2_W = 9408;

  localparam logic [MSG_W-1:0] EXP_SYS = 4928'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 896'h09AE460C01500D008485D0C186866300105E049803A21A61C12BB00018E6CA0400F01500858C70408A80A50030CA0C8802E62A214378D00008A4CE0401700D00858C50408201A700104A048803E61A214338D00011489C0802A01A010909A0810C06CE00209409100744344282536000;
  localparam logic [P2_W-1:0]  EXP_P2  = 9408'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000024401F30D10A91C68000452670200B8068042C628205000D38008254C58D70002B3F7E9C04103902969691C39E8BFF00517617B80D2A72E439C1022A029400C32832200A9CA8850DF34000639B281003C05402168850CE340002A93381005C0B4021631410208069C00512852200F984282C98460D15D9CD80AE8470D1161C6B10D032E49A0AE28B61B568FC0000002008000000000000000000001804000000000000000000000CC34428671A00011499C0802E01A018B18A08304034E002094091007C21D68D18E4B9B9820083262E012E56E40255D831C958F70008E8341700104A008803A61A214129B00008A44E04015205008484D040860369420C32832200B98A8850DE34110639B285003C054021631C1822A02403402121743061A198D00417812600E88698704AEC00026B91A300502000000000000400800000001000002000000200000008010000001002000000000000000000000001040000040000000000000000020000000000000000000000400000000000000000000000200000000000002000020000000800000000001000000040000400000000000000000C710E9383785F0302E719547521F318D86111452773FC9639CC22EC000008000000040000000000000004000000000000000800000002000000000000040200001000400000000000000000000804000000008000000000000020020000800400000000000000010000400400000008000000000000000000000002000080000000000000000001000040000024C01D10D30E095D80104D7230202A806804242E860C3433182092F8204100D3800825064C01F30D10A19C68000452650600B8068042C625024401D30D10A09CF8000452270200A80680424668204301F380082400000010000000010200000400000008000000000000000204000003E29B741343E137160611516BEB068681E128CBA683C866B10D614931B6D00D800323D0281B3F068897F864202DA99B850C3F814475663C19402C13213290638E9890A2D4020A69A281701F4768045514113409A477339D5E04124F425A7EC1EBB878CCAA4E2C1B200C0424C550EFE720C186866380505E069803A31A61C12BB00009AE470C81500D008487D3801825024401F30D10A19C68040C52670200B8068042C628224500D420BC093007443CC382576802135CAC1002A01A01090BB1830D0CD6000000100000000000008200004000080000000000004000002104040E08B0175CAE4A96F1CCE01340D89902945945231D96810517C5C0A0B8C70408A80A54030CA0C8802E42A214378D02018E6CA8400F1150085B129072C381A0C751B0A208C684C4511F3930C2BEEB810483204621C652200F8068042C628284100D2800805020401730D14A19C6880045200B80688424628204300D2800825024001B30D10A19C68800052650204825024401F30D10A09C68002452670200B80680424628205100D38;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z224] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z224] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set3 Z224]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set3 Z224]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set3 Z224]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set3 Z224]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z224]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set3 Z224]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils4_z9;
  localparam int Z = 9;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 198;
  localparam int P1_W = 36;
  localparam int P2_W = 378;

  localparam logic [MSG_W-1:0] EXP_SYS = 198'h00000000000000000000000000000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 36'h50F85C2A1;
  localparam logic [P2_W-1:0]  EXP_P2  = 378'h0000000002E10483DC05A202E63551D3150000800105D5000008003430B0880B6EB3C92AD101728402498324CBBC503;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z9] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z9] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set4 Z9]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set4 Z9]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set4 Z9]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set4 Z9]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z9]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set4 Z9]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils4_z18;
  localparam int Z = 18;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 396;
  localparam int P1_W = 72;
  localparam int P2_W = 756;

  localparam logic [MSG_W-1:0] EXP_SYS = 396'h000000000000000000000000000000000000000000000000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 72'h40067A011600450011;
  localparam logic [P2_W-1:0]  EXP_P2  = 756'h000000000000000000A00228658A031EC2087281800203C00B1B4050013413300CA0002002000000100080DBE8000000000000C000008CA011600880000002458C456C01D0909201132822C00061000100458B28043232C6062CD8088108B;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z18] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z18] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set4 Z18]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set4 Z18]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set4 Z18]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set4 Z18]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z18]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set4 Z18]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils4_z36;
  localparam int Z = 36;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 792;
  localparam int P1_W = 144;
  localparam int P2_W = 1512;

  localparam logic [MSG_W-1:0] EXP_SYS = 792'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 144'h4003C7E82600266BC2600346B82400346A82;
  localparam logic [P2_W-1:0]  EXP_P2  = 1512'h0000000000000000000000000000000000008D704C00E20F0D95D180299AF093001B35C1DDDD65203000800010A35E130019A35EE2FAD000D1AA0E004CD7940078FD0480400004000000008000001000800008000001CD9FD060000810000000080000040000010000000002412021E3E09800D1AE10001A35400008000008235581FC126BA40B72D2A4423CF9148A00C0480278F68D704C0003C7E8340004000000E879825A36BC26002261E8B2AA20068D704CD0068D700D304C0068;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z36] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z36] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set4 Z36]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set4 Z36]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set4 Z36]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set4 Z36]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z36]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set4 Z36]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils4_z72;
  localparam int Z = 72;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1584;
  localparam int P1_W = 288;
  localparam int P2_W = 3024;

  localparam logic [MSG_W-1:0] EXP_SYS = 1584'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 288'h010050154800C00C078100631F4C00800A05810063154800800805010062154800800C05;
  localparam logic [P2_W-1:0]  EXP_P2  = 3024'h000000000000000000000000000000000000000000000000000000000000000000000000010092200C62A9001083800106A00100532204018C7D3000002816C080318AA44140040210134A80403D0DA50002000000000080000000402C082B18AA4004120532C389F1CFB2054048188552002003010200C63F9801001C0B200A02A900180380E0000000100A000000000000040000000008000082002000000000000008000800000000000A801A18160651CCC80000000020000100000800000000000001040000001000000000100040000800000000000380A0280AA400600E1604019C552082002086004006028080310A0000800000000800005333A8A68120441A070D81823B0F4A71D48AE3194D01806A10C92078C35180A02E0BC4443A800180180E0300A00D62A900100100B0200058155800C00C07010001000000050000000AA805414460D5C8300A058100630F4C008400200A2478700032D5200C62AD08100120B00200C62A912101100B62A900100140B0200E;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z72] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z72] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set4 Z72]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set4 Z72]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set4 Z72]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set4 Z72]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z72]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set4 Z72]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils4_z144;
  localparam int Z = 144;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3168;
  localparam int P1_W = 576;
  localparam int P2_W = 6048;

  localparam logic [MSG_W-1:0] EXP_SYS = 3168'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 576'hC582B800010003048C400035C0863E882C0965433000038003874860002501C42BCC3809E5031000010003070840002540C42B8C2809C58310000100030788400025C0842A882809;
  localparam logic [P2_W-1:0]  EXP_P2  = 6048'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000085013CA0620000200060E1080004A8188775000C00D14215D3161C18E13827168AE183C0950CC4000E000E1D218000940710A530E025F28588000080018384200010A06215C614043443421E883EE98797FC1405E2C28C8C408000000108000000000000000000020084000018784200012A06215C61C04F281880000800E65C04738A88000CB0205C063B0263E04C157160C400204000C1E210002970210AA21A02C0004A020857987012C88660000700070E90B057000420006091880006B810C7D105813801000000000800000000100000000000200100002000100000004000000000000000080000000000000001000040000000000080200080080000000100100000000000000000000015F8748E005A747E42BD6D84A7A0F2604E340200000200000000000000000000000100000000000000000000000004000000001000000000000000000004100000000000200000011000000100000000000000000000000080004620001AE0431F461604E2E15C04008001C2210000950310AE30A027940DC00004000C1D4215441404E2C1880002800183C4204412E00000800000000001000020008000000000017118536C179F44C8F6816800E1521983AD60B1A7C3AE5032800397485050A101C67FC07E130789400362C8C42AAD68CDEE0F3809E423C5824660009B22531F4D46BDE822560279C0810C7D105813CB0570100200860918A0206B620000200060E1080804A818857185033CA00035C0963E882809C5A2B800010023048C40000000000804000000000018000000000220284A1C139716F280882307084183A1E08438874840002501C42BC8380965433008038003101AD0339B461450EE81E4C2801E50B34620A0720002200160E10A0004A8188D7185013C80004A918957185013CE0460000200060E10A818857185413CA0620000A00060E5080004;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z144] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z144] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set4 Z144]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set4 Z144]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set4 Z144]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set4 Z144]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z144]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set4 Z144]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils4_z288;
  localparam int Z = 288;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 6336;
  localparam int P1_W = 1152;
  localparam int P2_W = 12096;

  localparam logic [MSG_W-1:0] EXP_SYS = 6336'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1152'h0EC0B0B00014760080103424A4017AC00051D802004160961D8161600028EC010020B04B0C80C0E0001E4400C0181C34B401D38000791003006150D4190181C0003C88018030A86A0C80E2E00016640080101424B4015B8000599002004170941901C5C0002CC8010020B84A0C80E0A00014640080101424A401528000519002004170961901C1400028C8010020B84B;
  localparam logic [P2_W-1:0]  EXP_P2  = 12096'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000170941911C540002CC801002028496842B50000B320040082E12832238A8000599002004F87611E18080B3EC2186C2B57C3B08F0C04059D21052407BD2902D23010167D8430D8563402C058543506406070000F2208602C2A1A83203038000791043086070D2D0074E0001E406407170000B300040080A025A00ADC0002CC0010020B8420C80E2E00016600080105C21246CE1A020A42F0E40A0EC25923670D0103E16A44172CA1203D8AB4041485E1C8141D84B080001400000000000000000200000A00000000000000000100002800000000000000000C80E2E80016640880105C2506407174000B322040080A125A00ADD0002CC8110020B84A04071B2661038700A34224068201CD9EA0CC5C005210821843DA1430CCE70E014684480D0C32038290005190020060509290054A08014640080115C2586407052000A32004008AE128000791103006150D4590181C0003C8C01803038686803A70000F2220600C2A1A8B203030040082C12C3B02C2C08051D802004160961D8161620028EC01002068494802F58100A3B0000000000A000000000A00000000000028000000002800000000000014000000001400000080000100000000000000000200000080000000000000000100000200000000000000004000010000000000200000002000040000000000800000008000020000000000400000000080000000000000000040000200000000000000000020000100000000000000000010053921318B2EFC38B18024DE6A0C9098C5977E1C58C0122734B409C9921279AD630049BCD000000020001000000000000000000010004000000000000000000040002000000000000000000201000000000400000000000804000000001000000000000402000000000800000008000000080000010000000004000000200000040000000010000000100000020000000000000080000200000000000000000040000800000000000000000100000400000000000B0B000147600A010582587405858000A3B00C0081A125280BD600028EC014020B04B0E80170000B320040082E128322B8B800059900200405092D0816E00016640080105C2506445008010DC2586407050020A3200400A0A125200A9400828C8010021B84B0C80E0A00414640000810000000000000001000002008000000000000004000001020000000000000002000076783A9A937C153E4076E1003B3C474D250A66BA00B38400ECF0753526F82A7C80EDC2680704602806304401B6581435B54398C035C11006916170D00E08C0500C60880348B0B81940B1D419690DC1000C704A0CA058EA0CB486E080067024241146A4B4D0CB820018E0948ED0EC9586740770801B6A25C7687648833A03B8400D83127204B8682D68BAE10036D44BD802004124961D8161700028EC01002178494802F5C000A3B0040082492C3B02C2E0005140092E16832038B8000599002004971941901C5C0002CC801000028C96802B70000B320000A8EC110020B04B0EC0B0300214764080103424A40178C00151D822004160961D81606000000000040400000020200000000000101000000080800000000000080800000040400044B9CB1CDCC5A6406514008F221064AC0B40DA00FC50023C89739639B98B4C80CA28011E0181C0003C88018074A86A0C80C0E0001E4400C1081C34B401D3800079100300E950D4190951E41CDC105AE907705A5784BAF20E6E081B741208BC71426BA814B820B5D20EE0B4AF00D0082E12832038B9000199006804170941901C580012CC813002028496802B7200033280007990020041709C1901C5C0003CC805802028696802B70000F320040082E13832038B99002804174941901C5C0002CC803002038496802B70000B320050082E92832038B80005;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z288] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z288] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set4 Z288]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set4 Z288]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set4 Z288]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set4 Z288]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z288]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set4 Z288]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils5_z11;
  localparam int Z = 11;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 242;
  localparam int P1_W = 44;
  localparam int P2_W = 462;

  localparam logic [MSG_W-1:0] EXP_SYS = 242'h0000000000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 44'h89B9B722C45;
  localparam logic [P2_W-1:0]  EXP_P2  = 462'h00000000000117073B768B8398108B840E2C4FB6C400008000008A9010000002003EC22E222022F5ED4DB1020D8AE406D000A96D830B571B90BD;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z11] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z11] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set5 Z11]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set5 Z11]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set5 Z11]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set5 Z11]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z11]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set5 Z11]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils5_z22;
  localparam int Z = 22;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 484;
  localparam int P1_W = 88;
  localparam int P2_W = 924;

  localparam logic [MSG_W-1:0] EXP_SYS = 484'h0000000000000000000000000000000000000000000000000000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 88'h84690B10262C4490211240;
  localparam logic [P2_W-1:0]  EXP_P2  = 924'h000000000000000000000040C448ED431813168892068846A4080004490318BA0C81089272C401A428400000020010000000000138DD8904000000000000004000000691A089204920C200000875F23715E3868113B93B038FA14031124014236000005930871420450D9AE862241248C62481C;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z22] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z22] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set5 Z22]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set5 Z22]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set5 Z22]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set5 Z22]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z22]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set5 Z22]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils5_z44;
  localparam int Z = 44;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 968;
  localparam int P1_W = 176;
  localparam int P2_W = 1848;

  localparam logic [MSG_W-1:0] EXP_SYS = 968'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 176'h5091A0A1401F89920318015899A0218015091A121801;
  localparam logic [P2_W-1:0]  EXP_P2  = 1848'h00000000000000000000000000000000000000000000015899A02183670090094E8C00F44C90143002B13340072A6B502F500080008000899A0218015ACC1518942BD190C00A848007E26580C614015091A0A00000002000022000000000002000000000000000804A0F6C83D1DC00000010000002000000000000040000000000400000091A0B14011C4CD010C40AC002848D09010000000008A2066625993C501204C2C5B198A33B43147DA1CA475A1234142022A15899A0218020A848D050A0002020000021AA47BDBE39098C00FC4CAB392630242F010C00AC4C180158998021334043002F;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z44] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z44] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set5 Z44]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set5 Z44]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set5 Z44]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set5 Z44]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z44]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set5 Z44]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils5_z88;
  localparam int Z = 88;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1936;
  localparam int P1_W = 352;
  localparam int P2_W = 3696;

  localparam logic [MSG_W-1:0] EXP_SYS = 1936'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 352'h00C103818890800A1C82E180E182E10CD4F00F1CC2B100C102C108C4E00B1CC2B100C102C10880E00A0C82A1;
  localparam logic [P2_W-1:0]  EXP_P2  = 3696'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000B100C102E10844E00B1CC21C50686C2480CEAD30B4506158C872C170866A78078E98542018205861189C0163822DF01A85C3101703604300000000000100004080000C100C188C4E00B1CC2B1038C7EC4578C2F7E1C8C65A50641508060816084447023353C03C730AC603860B8418891800A1C82E100C10380000000411000000400000000000000800200000000004010000000002000000000000000000404000000000A2EF807DE854FC856C96C82000000000000000010000400100000000000010000000000400000000000000000080000000000080000000840A1C82E100C1039188900609160A46270058E6158884487005024150806081600000000000020000800008347F321ABA72E95C1534176D4F880626E0FC846D8189E5491D40B4825003011CDDD50EC7208308EC920098C10014390DC2218207031161100C10AC108C4E00B0CC2B64840152E4170806081C0C00010201000100000000009728DCC0533DD2AD058092C170826A7807866158C07098E1162DBE67438387841258E61D88260A1608466700108C4E00B0CC2B100C362C18205821189C0123985624;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z88] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z88] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set5 Z88]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set5 Z88]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set5 Z88]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set5 Z88]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z88]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set5 Z88]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils5_z176;
  localparam int Z = 176;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3872;
  localparam int P1_W = 704;
  localparam int P2_W = 7392;

  localparam logic [MSG_W-1:0] EXP_SYS = 3872'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 704'h16C100507AA181F0280019868C20C66021A088A004091BE18078533101003C0011C7883084502140E8F006091AC100585321010028001186883084602140C8F004091AC10050532101E0280011868820846021C0C8A00409;
  localparam logic [P2_W-1:0]  EXP_P2  = 7392'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000091A4100585321010028000186887084602140C8F004A60D03A8166AA229196AC7B8061602B4EA7C4A91AA710018E3C418422910A07478030485F0C03C299800801E00812358200B0A642020050C0230D106108C04281916002220B66658C45141C98B1781A8C0259BA1C31192B320000800000000000080000010000400000001000000AC300585321010068001186883184602140C8F004091E04066AB64F1FAC03A483BC8B1860860C1EC19406DA045202048D608028291080F0140108C34410433010E064CC42400F000471E20C211408503B3C018246F8401E147AA181F0280019868C20C66221A088A0040916C100500000000002100010000200000000002001200000000000000000040000000000080000000000020000001000000000000040020200000000000000800000000100000000000004000000000000800000080000000000010BCDAC7BF9430441C4A11A0A998D845B0028AB721040B00000000000400000100000000000000000002000000000000000000000001200002000000000000020000140008000000000010000400000004000000000008000000000004000000000002000000000002000000000001A088A4040916C120507AA181F0280219868C20D66021D60002C29908082140008C34418023010A0647902048299890F0140008C34410422010E06C5002048D60802800001000000000000110000020000000000000000088218FAF6503E017A4693CF0675C061028BD1E46DB03BE0E074FF908242860800E28498CE1C512455790902CB740EBFD1449120143D9C26109121D821126AE7287A0710D1B80EAD654E1A1014E1A210591B002E603C0D8D4DF03E05008330D18618C404341115008122D8201B0F54393AC10059532101002800118698308460A140C8F0040D50C0F8144004C34610633210D0445002248F60802C3020400000000000040800400000200000000000020408650F044D87C003103D504DB7079210A226431BA8534C03429988080160008E3C408422810A0647803048DF082C2D0F5681A27AF82F006B7410BB050233E1D79496C47802048D60A02D39908084140008C30418423090A864602140C8F004091EC52058532101082800198EC8308D106108C0428991E00812758200B0A65202005000A30;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z176] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z176] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set5 Z176]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set5 Z176]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set5 Z176]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set5 Z176]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z176]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set5 Z176]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils5_z352;
  localparam int Z = 352;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 7744;
  localparam int P1_W = 1408;
  localparam int P2_W = 14784;

  localparam logic [MSG_W-1:0] EXP_SYS = 7744'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1408'h5882000B02321B40032180B88C40400639000DB50218C02C10C821000CC006CAB10C6016086410800660036570C3400D83221660023300EC8860600431800B25831580361888318008A0058AE18AC01B0C4418C0045002C550C2C00D02221260022700E89860400431000B25031B80341888218008C0058AA18DC01A0C4410C0046002C55082800D02221A40022500A88840400431000D35021A80341088210008C0068AA10D401A0844108004600345;
  localparam logic [P2_W-1:0]  EXP_P2  = 14784'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000C550C2C00D0222126002A701E89860400431000325035B80341888218008C0018AA1ADC01A0C4410C00460001087921988206932100D56800443C88CC0D0349D680623C032202A40213D4E0EB40F04711840D060201AAD02C5E0C5600D86220C6002280162F061A006C1910B30411980766430300218C00592E18AC01B1C4418C00450020058AA185801A044425C4044E01D130C0880862001648063700683110470011800B14431B80341888238008C6838904F9573880D394AD2ED341C0E23E239C10692450536CE0C273430476A855123809B22A6319A3225A542000000000000000002804000000000001400000000000000000000000A0100000000000000000000050080000341888218008C0050AA189C01A0C4410C0044002C550C2C00D02221060023700E89860400431000A25031386410204161886012AB82890EB2181DA077DC30E954B84007524D0C101BC42436E35440034B30C60D4D00120723001A2A041400681112D2001128054442120021880069AA10D401A08449080046003454086A00D042248400C6000280162B862B006C3110630001400B15D30D00368C88598008CC03B22981801086002C960C5600D86620821000CC006CAB10C601E08641080066003255882000B02321B40032180988C40400639000DB50218C03C10C00100000200000800000004100000000000000400040000080000000000001200020000040000000000000900000800000400000000000000000400000200000000200000100000000000000000100000080000000000000000000100000000040000080000400000000000000000040000200010000000000000020000100008000000000000000004000000000400002000000000200000000000001000000000100000000000000800000000080003046064283F373002A0B682B18F3036199F5C8020305A0950DF92DA86C7DF6E4618F1CC506F6D6103606D006000000000000080001000000000000000800000000000000000020000400000000000000000010000200000000000010100000000008008000000000004000000000004040000000002000000000002020000000001000000008010000000000200000000004008000000000002004000000000080000000001002000000000040000000000000000020000000000020000000000010000000000000000000000008008000000000000000000004004080066003655882200A02321B40032180B88C40500639000DB50218402810C821000CC006CAB10C201408641009A0C4410C0046006C550C7E00D0622086002380362A861600681110930011781744C30200218800592818FC5088046003455086A04D04222840023001A2A840402681110D20011280544420A0121880069A810D401A084400800080000000000410000000000040000000000208000000000020004000000100000000000010002000007201453010940BA41F3A58376900CA98081603F8CF99681154646E580C2860CCF32C8A00B530174E3655B06EB1A6E9FD6003813D5E3C57135A166CFE202098962E149BCDAD031CF710D19C67668653E6C101067B2478AE31D5467A82F0404AE10D0AE214EAA32200F21C247484354A0A70139B003C7A883BEA0CF505E0809D821A1DC41D7513E2041D3122094AC61680B0B9F0220C288006B06112801810404C8404460768908C4002E84426160C030219800D9D6218C22C10C821600CC016CAB1040016046436B0064309711880800C72001B720431845821904200550C2C00D022212E0022740E89860400431020B65031B80341888218008C105AAA18DC01A0C4410C0046082D080076003655986300B0430084003B001B2ACD1000585190DA00190C05C466820031E8006DA810C60160840100040040000042000000000000020020000021000010000000000810000010000008000000000408000008005865B8C3456980D5404EC065A8324261226343A09824E011200C0325C53B8192B8CB71868AD301AA8095C0CB0C4418C004500BC570C5600D86224C60022801E2B861A006C1912B30011980364430300218C01592C18AC03BE9B108ECC5CC6B34849A124040F6845842D041D800C86E7217516C3B31E86931D36211998B98D67D98F43498230816AA8614006813109300112C0704C302002188005B2818D601A0CC410C0046002D550C6B00D066208600C4410C0046092C550C2E00D0226D260022600E89860400431026B25031B00341888218008C1358AA18D801A0B803418A8218008C0058AE085801A044424C2044E01D1304080086200164B063700683150430011800B15C31;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z352] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z352] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set5 Z352]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set5 Z352]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set5 Z352]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set5 Z352]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z352]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set5 Z352]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils6_z13;
  localparam int Z = 13;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 286;
  localparam int P1_W = 52;
  localparam int P2_W = 546;

  localparam logic [MSG_W-1:0] EXP_SYS = 286'h000000000000000000000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 52'h1190CFC47623A;
  localparam logic [P2_W-1:0]  EXP_P2  = 546'h000000000000011D9F14F088EC5978A0023B4CE63A8F4664204000080000012F8500000000080023311D815D080AF0F748EE7C0A89471D83258283B2F3F9A8790FA29003B;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z13] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z13] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set6 Z13]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set6 Z13]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set6 Z13]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set6 Z13]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z13]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set6 Z13]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils6_z26;
  localparam int Z = 26;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 572;
  localparam int P1_W = 104;
  localparam int P2_W = 1092;

  localparam logic [MSG_W-1:0] EXP_SYS = 572'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 104'h92130826C6B20921A882484E20;
  localparam logic [P2_W-1:0]  EXP_P2  = 1092'h00000000000000000000000000441243746F19835924D0412435A035520008800243510451773C989C41114D8D6412426000400000000100000000010003311B650002000000000000008400000090D841220921A96138800000063244ACF88D2AE414B5825A28410D2130A535104209A93000202082DF102C6B201100B1D2C024868C25869441043;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z26] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z26] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set6 Z26]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set6 Z26]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set6 Z26]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set6 Z26]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z26]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set6 Z26]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils6_z52;
  localparam int Z = 52;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1144;
  localparam int P1_W = 208;
  localparam int P2_W = 2184;

  localparam logic [MSG_W-1:0] EXP_SYS = 1144'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 208'h0508CCB6037200708AEE403DB00508CEE4035300508CCA401520;
  localparam logic [P2_W-1:0]  EXP_P2  = 2184'h0000000000000000000000000000000000000000000000000000A640A119DCC0680645193599BC1ED8030C577209CC806A604A11465191BB844E10000000000802211A9803846773B93060F00495802A400A11914640E195DC807B65B05B90028460000004004800000000000000400020800000000010000000000386D3145AED390200000000800000120000000000000010400018000000000000C02E400A119964C014233B902D0108CC840152000100080000006E650762C0F53029D33D98A3A81473F75A4D59205208881B34C92C80DC8114233284E77A01A980280548CCB403700020820000005A47CCA02AD6700F6C00C22BB180B33AEE5865A7100108CEE42344014232B900DA980284637001;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z52] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z52] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set6 Z52]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set6 Z52]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set6 Z52]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set6 Z52]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z52]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set6 Z52]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils6_z104;
  localparam int Z = 104;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2288;
  localparam int P1_W = 416;
  localparam int P2_W = 4368;

  localparam logic [MSG_W-1:0] EXP_SYS = 2288'h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 416'h008085911EB55C6018504150000080C15191E5964010D861D8000080819194A59440105061D800008081911EA194401050415000;
  localparam logic [P2_W-1:0]  EXP_P2  = 4368'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000004B288022A0C3B0000101032321155EA9860B20082A1010223366872CB20086C30EC0000C160A8C0123294B288020A0E3B0000101CA3D83F8AEB28E22A0A804044C000000200000000000001008100CA52CA20082830EE00004040CC06BAC9182B02D98E31800095123D43A88020A082A0001101032B6C0021B0C7B000010182A323C2C88F52AE300C2820A80000404400000000000002000100020000000000000004084000000000000000010000000000000010002000000004000000102000000008E387018CCA8004020EA807D910000001000000000000000081000000200000004000004000000000000000000122000000004000100000000200000000000000082E08001010B223D6AB84030A0400020206465296514041418764009050455000008081911EA19000000810010000000000010005A4DBC6020121A2C766E249902C0E5D701B7B861DA0206C693CF020A0E5F437C4844444C837500C405012A9575AAEB00DB9B40D96447AD561A061010740000202120082831EC00004040CACA52CA80008085931AB55C601858415020004810000000000040000000CCCE5E42D5048A306E820A8140976000020305464796590243695709162622C0B28822AB687EAD8204080C191D4A59441105061D96510040438760020206164652C00004040C2CE52CA20082830E;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z104] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z104] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set6 Z104]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set6 Z104]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set6 Z104]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set6 Z104]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z104]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set6 Z104]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils6_z208;
  localparam int Z = 208;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4576;
  localparam int P1_W = 832;
  localparam int P2_W = 8736;

  localparam logic [MSG_W-1:0] EXP_SYS = 4576'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 832'h00A44010005C820301027BE804526008000E011080A025E8725000FE4010007A830201824EB0047F4008001D019800F0374C5A6000FC0010005A830201026EB0047E4008000D019800A0274C5A6000B40010005C820201026AB0045A4008000E011000A0254C5260;
  localparam logic [P2_W-1:0]  EXP_P2  = 8736'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000B526040204DD6008FC0010001A133001404E98B4C041F8002000904BD0402D764FF6488B4C00C023C02614BD8EF10E5C8016880903D418100C12758823FA104000E80CC00781BA62D3100FF22080002000B506048204DD2008FC8010001A033041404E98B44001F8A00AE43E510993D4BDD6D0297004700F808D417A7067392DA052A0000000000000000000200050000000000000000000000048008002D418102813758063F2004000680CC015013A62D30087E000802800DB47058385A0940AD7A014003D03B841B07C6C8DE809AE000B904040204D56008348050001C022001404A98A4C0006800A5068403049D6008FE8011003A037000E06E98B4C001FC002000F008002E510180813DF40229300400070088605012F4392800522800000000000800080000000080100000000400040000000040000000000000040010000000080000000000000008000000040000000300000400000000000000000080040200000000000000000000000000000000002002000000000000000000001001400400041799B2710C40256101C00384109409135AC3B17A056202680E62000000000000000040000001000000000000000020000000800000010040000000000000010000000002008000000000000002000004000000010004000000080002000000000002000000040000000040000000080000000000000020000000000010000000000D0A4A10149802000B904060204F7D088A4C012001C022101404B011E900200034066002809D31618803F00040016A0C080409BEC00020254C5A6000B40010005C824200026AB0145A4008000E011000000010010000000000008000000008002002000000004001002E0318C11E6C82200335E0042B0D4E7690FEBF10047A5590C166078039F30ABCEB3F43F00096A11099C094AF7DDA34020FE7416BCA4208034E671028A9765ACA603FB4041016FC42820198C6B11A1990A34C5D6088BC5002F463AB02332266B02A3F41888130F590408172180C4409EFA01949802000390442228097A1CD4002910205013A62D34007E0008002D51810081375A023F2004000680CC5000A440121054820305027BE804526008080A011082A025E872000000100000000060000100000000080020000030004080000001A6804C02B402B6252355FE20DA006D41F108813259285DB30421698003F9004001EA0C0802013AE011FD00200074066003C0D5CBE829097BBE87003D15ED8B5B209F40429EF15534D8224FD5808E0007C0010005A830201026FF0047E4008000D019800A0274C506E002808F31698003F80040016A0D0805099EC011FD002000348023F20040206A8CC005013A62D30007E0008142D41810081375;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z208] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z208] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set6 Z208]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set6 Z208]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set6 Z208]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set6 Z208]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z208]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set6 Z208]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils7_z15;
  localparam int Z = 15;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 330;
  localparam int P1_W = 60;
  localparam int P2_W = 630;

  localparam logic [MSG_W-1:0] EXP_SYS = 330'h00000000000000000000000000000000000000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 60'h2121C6CB8586120;
  localparam logic [P2_W-1:0]  EXP_P2  = 630'h00000000000000021C2B0529971C2C110D00042C3967C18481B2C1090000001000001080FD7810000000800000048361C2098603014E0A4FF2146A2E1A040587408C0A02A2A71A263D0AC3A2C3F0B2;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z15] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z15] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set7 Z15]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set7 Z15]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set7 Z15]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set7 Z15]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z15]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set7 Z15]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils7_z30;
  localparam int Z = 30;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 660;
  localparam int P1_W = 120;
  localparam int P2_W = 1260;

  localparam logic [MSG_W-1:0] EXP_SYS = 660'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 120'h404041030313010C0C440020202040;
  localparam logic [P2_W-1:0]  EXP_P2  = 1260'h00000000000000000000000000000011000C0F05050000860E260800606218184850000000418880063C28E0E220408080313010E1040404000000100000008000000001000800000D0848040000000000800080000200000000080808180C0C44002820408040200030C1454A71210D881808980D05013120206020003033180820230041000008D0E4618086072C0440710313200C8622001B0311002;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z30] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z30] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set7 Z30]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set7 Z30]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set7 Z30]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set7 Z30]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z30]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set7 Z30]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils7_z60;
  localparam int Z = 60;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1320;
  localparam int P1_W = 240;
  localparam int P2_W = 2520;

  localparam logic [MSG_W-1:0] EXP_SYS = 1320'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 240'h2D9A0442E69843036EA04C223884102FFA00C222884105B740084C510860;
  localparam logic [P2_W-1:0]  EXP_P2  = 2520'h000000000000000000000000000000000000000000000000000000000000E802088A21040BFED2CEC43EF12620081B75026113C420861114420817FD759552A1B0CDC09000000000000004FF40184451092055401ECB8D9A65020021314421816DD6EA04C2238841018110B9A610D0B660000000020000000400008000000000000000400000001000000080000009E6CB68A5609F2A0400000000000000000001000100000800100000000000000000004000008705B340885CD3440BFF803088A200C5108605B54208421000000000000038A8BDE4435FED01D58589FF99B28D2373CC6387A4700398F8B4EF603A4A885CC308601A3404102FF800C23288300885CD308605F0000000004000005067B651CA42DB3027111C42081B65F19AA32E832703EFFA088222884102D5108205FF401842FFA00CA22A8410;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z60] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z60] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set7 Z60]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set7 Z60]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set7 Z60]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set7 Z60]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z60]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set7 Z60]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils7_z120;
  localparam int Z = 120;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2640;
  localparam int P1_W = 480;
  localparam int P2_W = 5040;

  localparam logic [MSG_W-1:0] EXP_SYS = 2640'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 480'h8000082BC08E81E009245161430180800018F9418B80201924F321410783800018B9408380600924532141038100001052810501C01248A242820603;
  localparam logic [P2_W-1:0]  EXP_P2  = 5040'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000063E5020E018024914C85042E060038900C225C6058C8600080B658C8BE0110C9279908083C180000C7CA0C5C0C5CA041C03004922990E181C0C00090A28B70E3A07C16E9551820C4F2080000000000000048008080000000001268A60282070300003172810700C0170B040031B3DD12744F3000C4C9880414A041407004922890A00180C02000018F9418B80021924F72141078389345850C0602000020AF023A07802400000000000008101000000000400000000080000110000020000000000000000000000008800000000800000008000000000000010000020000000002BA63136814419B02060261E5268100010000000000004000008000000002000000000400000000010000000008000011000000004000000000000080000000000000000000000000008010100841057811D03C01248A2C28640E000062E5220E018024914C81040E814501C01048A246820603000010520100000220000080000000000000000E5C63C48262611CB86041E7F7281670A8AE44CB3BCB7041D19280013E90B04A8A9CE809249CEB451F0280492A1D6056C0F26533161AC83BA07989DD057811D03400249A2E28603012000180600924532101038180001CB94083248A2C28603010480105E811D03C010000020104000008000200000000004E82D0C7341710380852808695D82A0C7CA0C5C0100D927992A081C1C000CA05F27430381E0AF1A834703A6F140924F321410381800018B9408380E0010701C01248A442820701400031720092453A1410281840018B94083806;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z120] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z120] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set7 Z120]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set7 Z120]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set7 Z120]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set7 Z120]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z120]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set7 Z120]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg2_golden_ils7_z240;
  localparam int Z = 240;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 5280;
  localparam int P1_W = 960;
  localparam int P2_W = 10080;

  localparam logic [MSG_W-1:0] EXP_SYS = 5280'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 960'h188007000A5742002028CC50880C82913503F100000404A6840658599C0109800D003ADCC60060394471981586930D065300000C05A18C0AC87A8403098005001AD4C6006029C470881D82911D025300000405B1840EC85B8C0111000A0034AB8400405188E1101905223A05A20000080967080C90B31802;
  localparam logic [P2_W-1:0]  EXP_P2  = 10080'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000004014006B53180100A711C220760A4474094C80401016C6103B216E300426032E6DC49A96AB2951F03E50069532CA604A5499BBC3312C4730B5E57421300301CA238CC0AC30986832980000202D0C605641D420184C006021D6E6812980000202D8C207642DC60084C022840D6A63003014E238440ED14A8E7504FA01488F8041210194143EC245042D0602119082880719F5221334C6004000000100000000008000002000000000008000004200000000010000C05388E1503B05221A04A60000080B63081D90B7080293000A0035A98C006B693293A4B98800182B642C35A237C4E61BC41A3875EA3610C173CE85B481688000028259C203262EC600844002800D2AE10011156238440641488E30D065300000C05A18C0EC86A840309800D003ADCC60260314471981D8691019616670046A001C00295D080080A3314224320A44D40FC4000010129A000000010000004000000080000000000000002000020040000000080000000000800002000002000008000000000000000001000004000000000000000000000040000000000000600000000020000000000080300000000000000000000000000108000000000400000000000004000000000210000000180190F78BC679377C3C307B4C1C00194B8430AB82DB520C140A70D4E4B600000000400000004000000000010000000000000000800000008000000000040004000000300000000000000000000000080008000000400000000008000000040060000000000000000000000010000000080080000000000000000000020200000000080000000000000100000000040000000000000080231000E2114AE8400405198A110190532EA07E2000008094D080CB0BB704260214006B53184180A711C220770A4474094C00001016C610BBA16E3000000809E5080C90B3180A11000A0034AB8400405189E5101905223A05A2400000020002000000000000200000010001000000040000100000000000D8CCBB34B8971F52AC3426C1EEA2419440B6B380B16873323F910062635977620CF91E6A19443F6502C1419CC9630B1CF8D41AB00DA00AC255AACC0E239E152E10A8C0D6E8881CA2BC9122A742DC640CFF8426488F2A310B814B9E58400722380A487D982910D10C900196563C1806C88478C2854800580BE4014AE8400545198A1101945226A07E2000288094D080C98B33802310000405B1840EC85B8C41898005001AD4C6006029C470881D82911D83530000D080CB0B3380031000E0814A68400405198A0101905266A07E20000180950000000004000000000010010000000000000000000008008000000000024857A9F3F487A9C01A9834FB85AD1CB18EE38C5E0DA3E22CB3D0257809670680156E6300301CA23ACC0AC34982832980000602D1C605643D420584C016BE4C38059569ED9025310129E15A86568B85FEF0111802C5D12D446A35B1240EC85A8C09098005001AD4860060294470C81D82931D12530000040535898900C05388E1103B05223A14A68008080B63021D90B7180213000E0006029C4F0881D82911F025B00000405B1840EC85B8D01098005001AD4D60;

  logic clk = 0;
  logic rst_n;
  logic bg_mode;
  logic [2:0] bg1_ils_sel, bg2_set_sel;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [MSG_W-1:0] msg_in, sys_out;
  logic [P1_W-1:0] p1_out;
  logic [P2_W-1:0] p2_out;
  logic [5:0] active_kb, active_mb;
  logic solve_fail;

  always #5 clk = ~clk;

  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (
    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),
    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),
    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),
    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),
    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)
  );

  initial begin
    integer wait_cyc;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z240] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z240] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [BG2 set7 Z240]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set7 Z240]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set7 Z240]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set7 Z240]: P2 mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z240]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else $display("PASS [BG2 set7 Z240]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

