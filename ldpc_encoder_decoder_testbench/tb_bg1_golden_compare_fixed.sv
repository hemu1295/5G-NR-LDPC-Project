`timescale 1ns/1ps


// BG1 golden-vector comparison, swept over all 51 legal (bg1_ils_sel, Z)
// pairs per TS 38.212 Table 5.3.2-1. Z is a compile-time module parameter,
// so each pair gets its own top module -- same convention as
// bg2_directed_tests_tb.sv and tb_bg1_parity_ils*_z* in
// tb_ldpc_parity_check_bg1_fixed2.sv. Golden sys/p1/p2 values below were
// produced by gen_bg1_sweep.py (an independent Python re-derivation of the
// RTL's core-4 Gaussian solve + staircase back-substitution, parsing the ROM
// shift tables straight out of the RTL source text). Run one tb per sim:
//   vsim -c work.tb_bg1_golden_ils0_z2 -do "run -all; quit -f"
// Fixes the earlier version of this file, which looped bg1_ils_sel 0..7 at a
// fixed Z=384 -- only ILS 1 is legal at Z=384, so that loop $fatal'd on the
// very first (illegal) iteration and never completed.

module tb_bg1_golden_ils0_z2;
  localparam int Z = 2;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 44;
  localparam int P1_W = 8;
  localparam int P2_W = 84;

  localparam logic [MSG_W-1:0] EXP_SYS = 44'h00000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 8'h4B;
  localparam logic [P2_W-1:0]  EXP_P2  = 84'h1A22AE25522114BD1CA66;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z2] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z2] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z2]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z2]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z2]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z2]: P2 mismatch");
    else $display("PASS [ILS0 Z2]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils0_z4;
  localparam int Z = 4;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 88;
  localparam int P1_W = 16;
  localparam int P2_W = 168;

  localparam logic [MSG_W-1:0] EXP_SYS = 88'h0000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 16'hEA2C;
  localparam logic [P2_W-1:0]  EXP_P2  = 168'h04DD080288920DB4B10202010E1023C401C02D1218;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z4] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z4] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z4]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z4]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z4]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z4]: P2 mismatch");
    else $display("PASS [ILS0 Z4]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils0_z8;
  localparam int Z = 8;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 176;
  localparam int P1_W = 32;
  localparam int P2_W = 336;

  localparam logic [MSG_W-1:0] EXP_SYS = 176'h00000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 32'hEAAA26C4;
  localparam logic [P2_W-1:0]  EXP_P2  = 336'h00065D5D0008004289088D02005F1B54AB0100200012000900C6100102315C0018019C00028910029408;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z8] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z8] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z8]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z8]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z8]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z8]: P2 mismatch");
    else $display("PASS [ILS0 Z8]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils0_z16;
  localparam int Z = 16;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 352;
  localparam int P1_W = 64;
  localparam int P2_W = 672;

  localparam logic [MSG_W-1:0] EXP_SYS = 352'h0000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 64'hFCBCFCAC64D4C878;
  localparam logic [P2_W-1:0]  EXP_P2  = 672'h040043E697DF5E7E100000080000820035190000E198000200005672626B577E73F2000102002000020021E2080000110000CA780010030002001E329F97080413511001561700000240CF0200100A4011070008;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z16] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z16] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z16]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z16]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z16]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z16]: P2 mismatch");
    else $display("PASS [ILS0 Z16]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils0_z32;
  localparam int Z = 32;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 704;
  localparam int P1_W = 128;
  localparam int P2_W = 1344;

  localparam logic [MSG_W-1:0] EXP_SYS = 704'h00000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 128'h0D8644610FC64441048235810B0469C2;
  localparam logic [P2_W-1:0]  EXP_P2  = 1344'h000008004E3058228E21B0C82087EB2201108000000000080040000002001002208D604108044000A43608D30000000000100000E332208FF012934E2087E22284321911000001010400000020000100040000002C10AF080000400000400001100000000B046F42000000100800080002800000C11B7082C18C21B0008420041208540480000001BA9A98320000000002000200C57315C100000010000010002D30516000000008;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z32] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z32] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z32]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z32]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z32]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z32]: P2 mismatch");
    else $display("PASS [ILS0 Z32]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils0_z64;
  localparam int Z = 64;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1408;
  localparam int P1_W = 256;
  localparam int P2_W = 2688;

  localparam logic [MSG_W-1:0] EXP_SYS = 1408'h0000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 256'h6E0261485CAE9644EE02635854EE96446202E145CDBA1904CC04C299BB54AF80;
  localparam logic [P2_W-1:0]  EXP_P2  = 2688'h000020000000100114EDDAAD7C066126C88DC04CA90B90D222770931AC2A770B0C2000000020000000000008000000000090200000010000000080200200040080B85173668661180000000008900000B176A95F01980984400000400000000208000000800000000131AC22764B22775998BF081D78726B22750031EC2A774B10B809852172B2594100000000008001000000001000010020000000000030001002000000000400EDD2AE0330120A66201000000000002004002000000000014000010800000000BB548D80CC04C399000000002100009000820002840000004201000000000000D52BE0310132A66E4C290FD5D3C88DC01004120000020000880B851736E8A011808000010004002029203813BECFEF3B9000000000000020040008000A00800052C94C93F759B23700200010000000500020C00000000A00987B376895F899810800000800000000;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z64] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z64] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z64]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z64]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z64]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z64]: P2 mismatch");
    else $display("PASS [ILS0 Z64]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils0_z128;
  localparam int Z = 128;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2816;
  localparam int P1_W = 512;
  localparam int P2_W = 5376;

  localparam logic [MSG_W-1:0] EXP_SYS = 2816'h20000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 512'h8E8485A0250F0F0AC5CB92580E2A6C908A048180A503075EC5C7AAD80E7A3C10C6028C41E3051D824C4A9A480A296C700C051DC24E0E1F95899D34901452D861;
  localparam logic [P2_W-1:0]  EXP_P2  = 5376'h00020000000400000000208000000000A4A0A096C3486428EE125070FCAC4CE99211D890B404B1E1E150B1724B01C54D08450A40C0529183AF62E1D56C073D1E0000000000800000010000000800000000000008000000100000000000000000020000000000000000200000002000000020200002404000040200000000000090E31078C147609312A692028A5B1C3100000002080004041000000100000002849C1C3F2B133A632028A5A6C2180A3B00010004000200000000000801000002000001000000020100000400000000400240D0528183AF62E3D56C0E3D1E0857675DD7E5F743A4D5A800CDE0D320E18508450240C4528183AF62E2D56C073F3E423A021680943CAC2B172E696038A9B200000002200000004000002200000001000002000000000000000201000000020000800000800000210100004000000020000002004000000000080000000001383A7E562274D240594B21843015F7090000000200000000000000500001000100000008000000010000000202400004000202000004020001004000000000001452DA610C051DC24E061795898D349102004000000000100000102000000004200000004000048000000080010001000200200004000000004000000800900054B61843014F70938397E562674D2501724B01C14C9231D092B444A1E1E978B900000000028000400484000001080000312A492028A531C3180331078C14660D0004010100000002020000000102800065E01F3CEAD0BED4ADADC0312D54A638060000010000000000000400800040000400000A080000101000020006001000EE23F0B63E2072CD64878E0BAD10E62B0000000000000800000008900040003008041100500802000004140000000000A3B849C1C3B2B137A29A00805B1C258400000008100000100000000000000000;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z128] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z128] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z128]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z128]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z128]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z128]: P2 mismatch");
    else $display("PASS [ILS0 Z128]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils0_z256;
  localparam int Z = 256;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 5632;
  localparam int P1_W = 1024;
  localparam int P2_W = 10752;

  localparam logic [MSG_W-1:0] EXP_SYS = 5632'h0400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1024'h4150F34418200F218AF9A09874B934AE18F707334E697780600E867A2F9B00F141D0A3041E600F318AC161B974F9148E12B7073F4E691700640E864A2AFA02B30141A7047A280D579A60A099DC930C8619970609462B7D00A40B92B62C2901F1028144082440126735C14130A962180C3B2608768CD2EA00C01534FC5E5203E2;
  localparam logic [P2_W-1:0]  EXP_P2  = 10752'h002080000400000000000000001040000200000000410000080000000000000009054B10C061D93043B46697504600A9A7E2F2901E10140A204122009339AE0A95C33EF0E669CD2EF00C00D0CF45E3681E282A1E68834421E4315F34130E95264709DB839FA7248B8032074325153D0159A0E051820E300798C540B0DCBA7C8A040040002000000010000000020020001000000000008000400000002000000000000000020020100000000000000000010000080000000004004020000000008000000040800000001000004000000020400001000800008100000000000000800000044000000004000000400000022000000102000008800000000800000065C182518ADF412942E4AD8B0A407C405069C19EAA0355E698282677A4C321862020000008000000018000003000000004000000404000001000000002000000ED19A5DC01802A69F8B8B407C405028C10488024CE698A926152C430187E6C10000020240000800000000000000010120000400000004048000100000000000000001008000000400000000000400804000000200000000000200082000000005B839F87348B803207422515FD0159B0E855820F300798C520B0DCB27C884708137EA5F8FC1BB5FA8DEF570E610C781B1808E1E39BE98D74873A7DBB5538E01759A4EC51820F380798D560B0DCBA7E8A47095B839FAF348B8032164325157D01C50543CD0860A03C862BE68221D264D2BC63DC1CCD39A5DE21807A19EABE6C0382000082000000000800000040000041000000000400010400000000000000000020000000001000000001000010000000000C000000000000000000000006008000080000000000003020004000000000000000001810002000000000400000000002000000400080010000000001020000200000008400000000010002100091024D9CD70504C2A58C6031EC9921DA335BA8030050DBF1F9480F880A0D1022020401000000000000080000010200800000000004080200000000000010000000080100000100010000000000040084000080000010000000020002000000000008500040200000000000000004280000000000001080008040040000000000A962180C3B260C768CD26A01C01434FC5E5201E202810408A4409A6735C0413200000800048000101000200010000040000000000800100009000020200000000040000000000001080000001120000000000000048000000880000200000000020000000000400408000100000000000002240204000000000000080001120058860302C9021DA334BA8000074D7F179480F880A05102111104B9CD70504C2A30130EB72795C316F0E6694D2AF00C21D0CF45D3681E286A1C68831401E4314F2010020000001000881008000008000000000000440804000004200010200000B02E4AD8B0A007C425079C11F8A0355E69808267224CB218665C182558AEF40202000900000000020C000000800004800000000106000000400002440000000088538087429D179BEC295D63148367B1FE729F0E99368D14ACA70D55CB7AE690001000200000080200020000000820580000000000200040000010240004000004080000000000020000040042010000000020010810020020000000004000003843D21B0A9200621E183861782FFC959C388A0FC55C2E17A43B1CAD2C314E9140802040004000000200800020001020002000008100400000000010001100000410000200000010100104080008000110000008082082040000000088000814CB2ED19A5D401802869F8B4A456D4050A8810488024CE6F82AAE952C030186640000000000000010200000000000000080000008000000000000002040000000;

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
    bg_mode = 0; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z256] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS0 Z256] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS0 Z256]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS0 Z256]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS0 Z256]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS0 Z256]: P2 mismatch");
    else $display("PASS [ILS0 Z256]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z3;
  localparam int Z = 3;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 66;
  localparam int P1_W = 12;
  localparam int P2_W = 126;

  localparam logic [MSG_W-1:0] EXP_SYS = 66'h00000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 12'hED5;
  localparam logic [P2_W-1:0]  EXP_P2  = 126'h04F040896874B908104781572AC0C2BA;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z3] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z3] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z3]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z3]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z3]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z3]: P2 mismatch");
    else $display("PASS [ILS1 Z3]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z6;
  localparam int Z = 6;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 132;
  localparam int P1_W = 24;
  localparam int P2_W = 252;

  localparam logic [MSG_W-1:0] EXP_SYS = 132'h000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 24'hA8A2C7;
  localparam logic [P2_W-1:0]  EXP_P2  = 252'h00CA20020002941C50015B42A8100200300122E800038D40302F00071210A90;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z6] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z6] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z6]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z6]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z6]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z6]: P2 mismatch");
    else $display("PASS [ILS1 Z6]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z12;
  localparam int Z = 12;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 264;
  localparam int P1_W = 48;
  localparam int P2_W = 504;

  localparam logic [MSG_W-1:0] EXP_SYS = 264'h000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 48'hB09109F18E51;
  localparam logic [P2_W-1:0]  EXP_P2  = 504'h000957B0D4C200002100008031E040794400000252DC904426C04010000200047D000040400C8300000003028FCD8204463080A5000404065E808400D2A010;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z12] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z12] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z12]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z12]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z12]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z12]: P2 mismatch");
    else $display("PASS [ILS1 Z12]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z24;
  localparam int Z = 24;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 528;
  localparam int P1_W = 96;
  localparam int P2_W = 1008;

  localparam logic [MSG_W-1:0] EXP_SYS = 528'h000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 96'h1C9A411D96611C8661311482;
  localparam logic [P2_W-1:0]  EXP_P2  = 1008'h000000218C451D9A41476D180000000220000000000000A090CC230000408C45220004000000003B2CC2DF6190659A470472690400402000002000020000004560CC00000005000000110090460280000100010008001041189A88E4D20808041843210800005C9E0A0080080C000065D7FE2080011004008411A0000010;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z24] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z24] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z24]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z24]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z24]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z24]: P2 mismatch");
    else $display("PASS [ILS1 Z24]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z48;
  localparam int Z = 48;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1056;
  localparam int P1_W = 192;
  localparam int P2_W = 2016;

  localparam logic [MSG_W-1:0] EXP_SYS = 1056'h000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 192'hF1B2321FD972D1AE320F5932309A1E14C9D2E1746C2B92E5;
  localparam logic [P2_W-1:0]  EXP_P2  = 2016'h4040000000001B0AE4B8785D1F5972E1B23283C6CCB46B8C000000000200000000028000000000000000000100000090993A461343C20010000000000AE4B9785D1B000000000400020000000000875C651EB2653DCB89EF29156B8E83D74CB4C87F65CBC68C0000800400008000000000020000024100000004800000005D5B0AE4B9F80100400001000800000400000020000100005CBC2E8D855280000000000500080020000001001080000072F0BA3617C910F6CB978D95400000008004870532F48C260000808800005CEBF6BD0A54402000010020040001140000F19AD098E60900A000400004008402000410B72E0BA361DC000000000010;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z48] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z48] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z48]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z48]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z48]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z48]: P2 mismatch");
    else $display("PASS [ILS1 Z48]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z96;
  localparam int Z = 96;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2112;
  localparam int P1_W = 384;
  localparam int P2_W = 4032;

  localparam logic [MSG_W-1:0] EXP_SYS = 2112'h000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 384'h24940BD29D30C24C4A49947D249C49D69C30C7CC5A09949DED941FB394318344CA4E84144928576538610488949700A9;
  localparam logic [P2_W-1:0]  EXP_P2  = 4032'h08000000040200000000000015D94E1841222565C22B524AD29C20C24C4A49947D24940A8225A749271275A70C31F316000002004000200000040000020000080000000000020000000000000000200080000440004000000000000001000280D0829DB283F6728638789949202040000000000000000040D94E184322A525C02A524E150200000004080000000000200400000040000004000010004D3893AD38618F9834132932F329836E6F6C545776DE1E0B271275870C31F114826527492F4A74C38931290651F49050000200048000000800000000800000000000000000000018000000800000000003020000006000000000000002000100226525C029524A35D94E18410080020000002000000002000800001400000000000000020010010000000000001000000C00911292A0152B250AEC870000100000400000000000200000400080000200002080008000000000000800D00000003092444A4B8654A49423B29CDF9469861A62D24CA3E924A000000040005400000080020007ECE58C60D1329381013B67000000080800010010080080CAA0CFEC815256276FFC78DD110000000000900000040200000002400218000400040004D6A30EA0E18462504E6C6DFE108001000400000800000040000800000010102000020601E301244024B8050A4942BB29000000000010000000001000;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z96] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z96] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z96]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z96]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z96]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z96]: P2 mismatch");
    else $display("PASS [ILS1 Z96]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z192;
  localparam int Z = 192;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4224;
  localparam int P1_W = 768;
  localparam int P2_W = 8064;

  localparam logic [MSG_W-1:0] EXP_SYS = 4224'h000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 768'hC82F612C45F30A8D1CF5561E641F9216214E8118A8E0AAB7C827632C45F91F9508FD561EE4279616215F8328A2E4AAB64879A12C44DF0A8D1CC44EFA2412B21623028118A8829F95905EC2588926151A392899F4C835242C465D02315045372B;
  localparam logic [P2_W-1:0]  EXP_P2  = 8064'h000000001100000000000040000000000880000000000020490B1197408D54104DCBE417B096224985460E48267F320D0C41F30A8D1CF5561E601F9206234E8118A8E0AAB7C02F61BD2BADB209D8CB117E47E542375507B909E5858857E0CA2800002100000040100000000000001080000080200000000000000800000000000004040000001000000000000002080000000000002000012000020000000000001000024000040000000000000000040008010800000000000000020010008489DF44825642C5605003151053F2A90F34258A9BE111A3980000400000000000002100080000800000000000004080100B119748CC54114DCA6417B096224981668E4A267D720D49000000000C00000000200400000000000C00000000100800100000010000400200000000200000008000200400000000C04F2C2C42BF465145C8556D944EC6588BF21F2A11FA2C3DB059C194FCF1E77D2C38D1BA26BA8FCB92BF70635612DB1D09E5058857A0CA2CB92AADB209D9CB117EC7E5403F5587B9485C853A0462A3C2ABDF20BD84B317CC2A34735558F9907E0024000401000000000000000048000802000000000000000000000000000000000000020000000000000000000014010080000000000000120800000040000000000000241000000800000000000000040100101000000000000000080080208CD4115DEAE415B09622498546CE4A2E3D320C490B119740000004000080000000000C00000008000100000000001200000200040000000000006000000400080000000000003000022000000000020000100010014000000000040000080020CAA0462E08A6E1720BD84B5126C2A3452513369906A485A8000020004081000000010000000040008040800000008000000000020040000C00000001000000010020000C000000020000000020108000100020000000000010090000200040002EA118A802BB95482F612C44934A8D1CD45CFB641A921623B0B12A7408C5C70555BE417119626F985469E7AAB0F320F9004001010008008080000000002000820004010040000000684B1037C2A3472113DE8904AC858840A0462A00A785521E000041000400008000080200000082000800004000100100FDB5A020319064B4C0900C644B33E81BE88989E0E8328700400000000804000000440000A00000000402000000820001001400220440000000000000000A0044088000000014000041DA9E01C74A99B4F5B3D1AE90ACB543890DAA1634B42D5D0080200400000010000044000100100200000020000088000000002001000800401805000000004000801000800C088069B028D1C94CCFA641A9216273C1118A822DB95C82F612C4000000000020000000004000000000000010000000002000;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z192] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z192] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z192]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z192]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z192]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z192]: P2 mismatch");
    else $display("PASS [ILS1 Z192]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils1_z384;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 8448;
  localparam int P1_W = 1536;
  localparam int P2_W = 16128;

  localparam logic [MSG_W-1:0] EXP_SYS = 8448'h008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1536'h1D9B81F507A402D3914F955A8EC54CF2CB4301412CE250414322A65D0790C4E49338B1A4F833532E8F4836A3269EB6F51DBB811F06EC32D1934F91DA8ED54D9F4BE719512DE25641432AA6E7038240EC9B38B2A4F87353738DD856A7229EB775179C80E503A017B6E1C9734A8BD7C4FAC9410BF7D4A033C1492BE21D0691C023AD28916C6C37F10E87403E61CF926AD52B3701CA074025E66292E291158A89F5928212A2F9C065808245443A0D2380C9765123C8D066A21D0E8069C4CD24DDA2;
  localparam logic [P2_W-1:0]  EXP_P2  = 16128'h000000104000000010000000000000082000000008000000000000410000000004000000000000208000000002000000A27D64A484A8FE7019612091510E834AE0305D9448FA3419A88743B01A703349376C8ACDC07281D8097918A4B8A645625D1790C4E4D338B1B4F833532E874836A1269EB6751D9B81F547A402D2914F951A8EC54CF2EB430141ACE250614322A678949050CAA9B9C0E0903B06CE2C293E1CD4DCE37615A9D8A7A9DD476EE047C1BB0CB46CD3E676A3B55367D2F9C6544F042004000001000000000000021002000008000000000000100801000004000000000000080408000002000000000000080000000000400000040000400000000000200000020000200000000000100000100000100000000000800000080000000000000000001000008000000000000000000800040000000000000000000400020000000000440000002000010000000000000010020008000100000000000008010004000080000000000040008020000400000000000020040010000200122D8D82FE21D0E805CC39F24D5AA2D3901CA07403F6DC392E69516AF89F592821FEFA940678292D7C43A0D23C0475A50001000000600002000000000000800000300001000000000000400000180000800000000002000000480004000000007D64B004A8BC7019602091510E8340A0325C9448F23419A88743A43A7133C937688ACDC07281D2197998E4B8A44562A20000020010084000000000000000010008042000000000000000080004201000000000000000040020108000000000000000085000000000000000080000402800000000000000040000201400000000000000020000100A000000000000000115AA9F3E97CE33A25BC4AC8282554FCE0704815936716549D0E6B6E71BB0A94E453D6EEA2B770A3E0DD867A3269F23B5AFE385E99292492163B3F71284D824D6CEACF956CC2AFB81CCE82CD215D7819D9756408386740BAA09EB2DFECBA7EE0D1CD0DCE37615A9CCA7ADDD576EE247C1BB0CB466D3E476ABB55267D2F9C6545B78959010CAA1B9C0E0903B2ECE2CA91E4CBA3D20DACC9E7ADBF4766E07D41E900B6E473E546A3B1533CB2D0C0514B28941850C8A99741E43139A44E2C6D3E0CD20000010000000000200000900000008000000000100000480000004000000000800002040000020000000000400001000000000000000000880000800000000000000004040000400000000000000002200002000000000000000001100001000000000000000100290000000000000000000801480000000000000000000400A400000000000000000002005200000000000000000000510000400000000000000000200000200000000000000000100000100000000000000000800000080BABE7099602011510E8348E03B5D9408F23459A88743A01A75B349176888CDC07281D0097BD8A5B8A44462A27D64A0840000180000010000000080000000C000000080000004000000006000000040000002000000003000000020000001000000000004000201000000100000000020000100800000080000000010000080400000400000000008000040200000200002080000100000000400400001400000080000000202000000A000004000000001010000041000002000000008008000D40D3899E49BB44566E039006A04BCCC725C5222B1513E921142545F280CB01048A88643A4F0192E4A24791A0CD443200003008000010010000000000001804000008008000000000000C0200004004000000000000600100002002000000000000048084000001000000000000024042000008000000000000102201000004000000000000081108000002000000000000080000000080040000001800400000000040020000000C0020000000002001000000060010000000010008000000340BEE266B26ED1159B80E503A453F3315971488AC544FAC94329D17CE832C04122A21D0690D464BB2C91E46833510E8767965A180A0B6712839A193532E83C86272599C58DEFC18A99747A41B519B4F5B5ECECD40FA83D2016988A7CA9D6762E040008800008000000080800020000000004000000400400010000000020000000200200080000000010000000101000203944E825FDB8724CD2A2F5F13EB05142F5F52804F0524AF88740A4F00CEB4A645B1B0DFC43A1504FB873E4BAB545E740000000080000000008080200000000040000000040040100000000200000000020208880000000100000000010104407B407CD74648EC2200A73FA46D145F20616AD611216E8B5254C883E77B81AB2A90EC094A56B1DB60AC90D0E3F2E68A5020000000100001100002000810000000080000880010004008000000040000440008002004000000020000000004001480000004080000000201282400000002040000000100D012000000010200000000806809000000081000000000407001811EDA8A282749AFC5CFCAD9C0BF2A9659AEB7EF7F43FFEF591B958EB5C5B54E2FB1DC42676A9DF7A811EECC8541E6A000400000000000100000000044200000000000080000000022100000000000040000000011080000000000200000000000100000101040000001100000080000800820000000880000040000404010000000000000020000642008000002200ED5C0E4BB2891E56833410E834034A266926ED1959B88E500B010F331497148CAC504FAD9C908517CE032C06122821D0000000000080000000010000000000000040000000008000000000000020000000040000000000000010000000020000;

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
    bg_mode = 0; bg1_ils_sel = 1; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z384] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS1 Z384] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS1 Z384]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS1 Z384]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS1 Z384]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS1 Z384]: P2 mismatch");
    else $display("PASS [ILS1 Z384]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils2_z5;
  localparam int Z = 5;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 110;
  localparam int P1_W = 20;
  localparam int P2_W = 210;

  localparam logic [MSG_W-1:0] EXP_SYS = 110'h0002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 20'h94AA7;
  localparam logic [P2_W-1:0]  EXP_P2  = 210'h005A6408842A23A015388B4004110201711107591E2C804740944;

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
    bg_mode = 0; bg1_ils_sel = 2; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z5] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z5] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS2 Z5]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS2 Z5]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS2 Z5]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS2 Z5]: P2 mismatch");
    else $display("PASS [ILS2 Z5]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils2_z10;
  localparam int Z = 10;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 220;
  localparam int P1_W = 40;
  localparam int P2_W = 420;

  localparam logic [MSG_W-1:0] EXP_SYS = 220'h0000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 40'hB86B5D91C1;
  localparam logic [P2_W-1:0]  EXP_P2  = 420'h000816E34A021001030026C020B808001AC6BCB570E1000001002E2000080034110200021C1DC804C9002F30000097540002C0880;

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
    bg_mode = 0; bg1_ils_sel = 2; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z10] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z10] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS2 Z10]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS2 Z10]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS2 Z10]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS2 Z10]: P2 mismatch");
    else $display("PASS [ILS2 Z10]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils2_z20;
  localparam int Z = 20;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 440;
  localparam int P1_W = 80;
  localparam int P2_W = 840;

  localparam logic [MSG_W-1:0] EXP_SYS = 440'h00000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 80'h0E0446F14CCF0C49C088;
  localparam logic [P2_W-1:0]  EXP_P2  = 840'h00000940C80381134BC500400001000000108200E18990100244E04020000000078E6221F13E2B8D22078402100000080400000204E8C4000000000800000A62701000002000000189C0880801C000047862400800DC8C50004100800C1D3F08500008001811100080;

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
    bg_mode = 0; bg1_ils_sel = 2; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z20] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z20] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS2 Z20]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS2 Z20]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS2 Z20]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS2 Z20]: P2 mismatch");
    else $display("PASS [ILS2 Z20]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils2_z40;
  localparam int Z = 40;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 880;
  localparam int P1_W = 160;
  localparam int P2_W = 1680;

  localparam logic [MSG_W-1:0] EXP_SYS = 880'h0200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 160'h9D891C0334B98D161134A0890C23954912180229;
  localparam logic [P2_W-1:0]  EXP_P2  = 1680'h00000000008023949361700CD27224D2E6341A44000100000000000001000000080100000100000011218472B400002000084A0890C01108000020002000000001085ADCC68BA1624D52892249731A2C4CE019A4EC8020200040000000000010080004000800010000A4090C01040000000080000280000000080004008A424C860000400100000080000002088080002080229491216693B12B8000040480040458611CAF000000080081EA4E23D000808300000000000800290B94CD2F001C0000020080000000F2243004920000000080;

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
    bg_mode = 0; bg1_ils_sel = 2; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z40] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z40] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS2 Z40]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS2 Z40]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS2 Z40]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS2 Z40]: P2 mismatch");
    else $display("PASS [ILS2 Z40]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils2_z80;
  localparam int Z = 80;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1760;
  localparam int P1_W = 320;
  localparam int P2_W = 3360;

  localparam logic [MSG_W-1:0] EXP_SYS = 1760'h00040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 320'h908120AC228769E59795108330BCA68379E1A196F08160EB6186E8409FDDE00241544705D0A32E2B;
  localparam logic [P2_W-1:0]  EXP_P2  = 3360'h1000000000000802000032E2BE00243D44705D4A165E56420482908A1FA79A0DE7868658420C82FA00000001000000801010000000010080000000000841004000000000000000200000002000000000DD0813FBBE902C1D7C3000002000080002008000382E851D715700120A2200000120400000000000000000000002000040805E4341BCF0D08B086198F47559EA7C8511F39DE5796D06F7C3432C2106654F6CB9AC84090561143B0120400000000000800000000180800000000000044000040000000000104000000000004000006082E8519715B08120A2230041000000000010010000408010000000000000000000000800040400408AF800925511C17D28CB10000000000100010202200003000014000000004000820000004000000015C4705D0A32F2BE402484D0EF3C32F2B2100C1500000001000080020084376204FCED040B075B0C00010000080000400804665354F8198CE128C1E900000020004408020008000000080130000020017FCC3D2312C654A57CF300100011000000204200000100400028801000002BA1465C77600482B88C00000010000000000080;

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
    bg_mode = 0; bg1_ils_sel = 2; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z80] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z80] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS2 Z80]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS2 Z80]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS2 Z80]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS2 Z80]: P2 mismatch");
    else $display("PASS [ILS2 Z80]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils2_z160;
  localparam int Z = 160;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3520;
  localparam int P1_W = 640;
  localparam int P2_W = 6720;

  localparam logic [MSG_W-1:0] EXP_SYS = 3520'h0000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 640'h434633CCA003A00F6905574A8030D89CAE07EA86475653CC9003A0077905576A8030E8D48607EA82C14A33544002A01D680F76798011D8B49C0A2A8F86946698C001001ED11AAC93006131691A0ED50D;
  localparam logic [P2_W-1:0]  EXP_P2  = 6720'h0000000000000040200800000000008040100000ED11A8C93006131691E0F950D86946698C8030013DE4155D6A00436272381FAA990D18CF32804E80400E805DE4155DAA40C3A3D2181FAA099D594F3200108200004000000001000000880100000000004000000100000000000000020100000000000000000000000000200011000000000000002201100090020000000004012004000000000000000002005603AC01EECF30023B1693814451F8A9466A88004000000080000100000000202000000040000080000000F6A8D5449803198B489076A86C34A324C6000000200020000000000050000200000010002000000000020000880000000000010000010000045874684303F501232B29E64801D083BC82ABB54052C9C0B96E835D40BBE44C54910C76209FC751859920074006F22AAED50061F1A90C4FD5008EACE7703F54321A319F75001D027B482ABA540186C065002000000200000000400004040000000000400800012000000000004002400000000000000000000008040000000000000000000084020000000000000000100080100000000000000024080040000000804F698D5649803298B48D066AA6C3CE334C600000000000000200002010000000040000442000800080000000000100010000000000000000000100000080000800001080000004100040210000004361A599A622005007B447AB24C0184C5A4E83BD000000010000428100000000000001020000210000048000000000004208000000024000801000000000000080000020080000018000040010000001698C801025ED11AAC93006135691E0AD52D869461B3395C0FD50C8E8CE2994017401ED20BAC950444000040800000002800404100000020400080000E4E051547D0A519EA2001500CF407BB3CC808EC700000600008020000800080001004108100000002F8B5CB2AECEAB0CC6C2B4BC09F42C94D05758660000000200200002002020040000000000100000010400080021000000000010808280000000200140F06B370D67690E37B5B6948F0EB3298B6A561905100000000004000A2000000020080000001000000040010000800000009040001000008080200082003DA235D92600C362F2345DBA1B0D2A897180002000000000000000C000000000000001000000;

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
    bg_mode = 0; bg1_ils_sel = 2; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z160] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z160] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS2 Z160]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS2 Z160]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS2 Z160]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS2 Z160]: P2 mismatch");
    else $display("PASS [ILS2 Z160]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils2_z320;
  localparam int Z = 320;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 7040;
  localparam int P1_W = 1280;
  localparam int P2_W = 13440;

  localparam logic [MSG_W-1:0] EXP_SYS = 7040'h00000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1280'h042DE750147E2FCCA70007835816A8A008DE6CE217B094412C2B0940046BAAF12BA8CAB816800A280C656750146E2F4C37010741DC32C8A00CD66CA257B014216E791948067AAAD10B888AA8368203AC042D61F017DF32CC330000474C16BEE0084CA462DDF0B2E3262B0A48042AE6310EC9D9F8138007AC085A82A02BBD7D9846000306902D75601098C8C4AB6124824856129008554CE215D1937025000C48;
  localparam logic [P2_W-1:0]  EXP_P2  = 13440'h00040010800000000000000000020008000000420000000000010000000800210000000000000000846000304842D75601098C8C4AB6124834256129008554CE215D19370A1000C48205A82A02BBD7D900118EABC4AFA328E0520028A010A79D4051F8BE3298001E0D605AA2802339B3885CC25504B0AC25B9E4652119EAAB442E222AA0DA088EB0B1959D4051B8BD30DC045D0730CB22823359B2895EC070850000000008004000400004040000000000002000200000000000101000000000100080000000080800200801000000080000000000100000000020040000000000000000004010020000000000000000020000004000000020010001010000000000000100008000800000000400000080000000400200000000000000101402000000100000000000080A00000010080000000000000000002028040000000071490085CCC621D93B3F027000F58085E43E02FBE65986600008E982F3DC0109948C5BBE165C64C5000000020000000080000000000000010000000040000000000000000000000420000001000000005DE9ECC230C01834816BAB0084C646255B61241240B0948042AA6710AE889B812980624042D415010004000000000000000000400002000000000000000000200001010000000000000000000000008008000000000000000200008004200000000000000000004008100000100000000000002004080000196550066B36512BD80A10B53C9C24033D556885C445541A4109960632B1A80A3717A61B8087A0EA0098418C424AC1C2030C4A1440056DE81420020BA500248C0139B9D2031848C044102F8C0022C80042DCF632900CD555A2171131506D05275818DACEA028DC5E986E029E83B86D914019ACD944AF6060B4005140016F3A00A3F1766538003C1AD0B5450046F36110BD84A20969584A00235D54895D4655C000202800010000002000000000000400008080001000000000000200004040000000000040000000008000000408200000000000000000000204100000000000000000000100080000100000000000000000800000040000021000000000000000000000000800000800000000000000000400000420000003000000000000000000800801000000040000000000400400000000060000000000200200010000DEBEC4220001834816AAB00A4C646655B09241202B0148052AA6710AE8C9A81080022404AD615011002000002008000000001000000000001080000080200800000000000040000040100000000020000000000080100000008100000040000040000000004080000024000020000000002000000012000000240008800000000000020000020004009000020000010000000000004800110000008000000400120216A0A80AED5766118000C1840B5D59042732312AD06920821584A482155338857074DC0140030009800001000001080000080000C00000200000040000040000200000120000020000020000000000000000000000100400840200000000000000080200020100020000000000040100010000010804004000000000000A1000010000200000010000050000008040000000008000008000005420000000AA03BBD759846000306902D75201898ECC4EB610482485612B008555CE235D1837025000C58085A8195706E0214500A5BCEA038FC5F996F810F07B02D514019BCD9C42F21A882DC5212800CD755E2575100000000100000088040060002000004000000044000010001001002000000022000000000800C0409C083D62216B0790BEF996219804023A60B5F30842650336EF8797193158524421572198764ECF0000000020000000060000040080042010000000030000000840021008000000400000000C200108B1776C3289094D1C42F997A7FF8CA2DD9064E60887285B1D327B5D2A5912F291D216A6ADB1A74A25080000001480000001000000040080000A0000000280000000004000110000002140000000002000000802002020000100228010000401000010000080814008008200C0001000004040000000450020F41D3EDAF5ED5285D8EE111DE706B94F10146341B33E84AB91185225C0239435D8A7095FDC72EAAD00101001008000000000011000000020804040000000008800000010002020020000004400000008000020240200000004040002400010120100000002000001201008090080004005000000900800045AFB308801060D2052EAD02121908954C2490490A8253810A299C42AA326E04A02189410B505405700000000030000000000000000000000018000000000000000000000008000000600000000000000;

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
    bg_mode = 0; bg1_ils_sel = 2; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z320] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS2 Z320] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS2 Z320]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS2 Z320]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS2 Z320]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS2 Z320]: P2 mismatch");
    else $display("PASS [ILS2 Z320]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils3_z7;
  localparam int Z = 7;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 154;
  localparam int P1_W = 28;
  localparam int P2_W = 294;

  localparam logic [MSG_W-1:0] EXP_SYS = 154'h000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 28'hC4A934C;
  localparam logic [P2_W-1:0]  EXP_P2  = 294'h0033C4D40080020C04641005A96405820080033000002780100C92A04DE08A0113E21204A0;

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
    bg_mode = 0; bg1_ils_sel = 3; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z7] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z7] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS3 Z7]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS3 Z7]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS3 Z7]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS3 Z7]: P2 mismatch");
    else $display("PASS [ILS3 Z7]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils3_z14;
  localparam int Z = 14;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 308;
  localparam int P1_W = 56;
  localparam int P2_W = 588;

  localparam logic [MSG_W-1:0] EXP_SYS = 308'h00008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 56'h5D855694FAE682;
  localparam logic [P2_W-1:0]  EXP_P2  = 588'h0041A0BC2B8A5500000080000008BEB400410D0004000154A162FA4A761410040000200009A8A000020800213C1010010000054C06828001EB2C000C03400002A390B20004E03455000;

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
    bg_mode = 0; bg1_ils_sel = 3; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z14] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z14] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS3 Z14]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS3 Z14]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS3 Z14]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS3 Z14]: P2 mismatch");
    else $display("PASS [ILS3 Z14]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils3_z28;
  localparam int Z = 28;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 616;
  localparam int P1_W = 112;
  localparam int P2_W = 1176;

  localparam logic [MSG_W-1:0] EXP_SYS = 616'h0000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 112'h5D787C77D4864F54D8585A990BCE;
  localparam logic [P2_W-1:0]  EXP_P2  = 1176'h0020400BCEA991BC3E3AE12193DF0400000202000001000000420000736161500000042379D5380000040000000DF521836093952CFEFE907C75D780400000200000000000200000001ACEA9100000800020000A0000001979D5B201000080100000000000585C754EEEC363A0000000361415F500800083367F2000000005000017824CAB000080000E40005E75CD84000000;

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
    bg_mode = 0; bg1_ils_sel = 3; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z28] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z28] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS3 Z28]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS3 Z28]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS3 Z28]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS3 Z28]: P2 mismatch");
    else $display("PASS [ILS3 Z28]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils3_z56;
  localparam int Z = 56;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1232;
  localparam int P1_W = 224;
  localparam int P2_W = 2352;

  localparam logic [MSG_W-1:0] EXP_SYS = 1232'h00000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 224'hC1D5022BB3DA6151C50623B1CF31D34702299FBAE0838A04172F75C1;
  localparam logic [P2_W-1:0]  EXP_P2  = 2352'h020800020000005C1838B04172F7EA8115D9ED30E8873CC54714188E0000080004000001200400000000000000200000222020000000002067EEB834F0C08A00000200000004EE3810714282E500001040200000000080000000008EC73DC50714183AA000D709BC09E62A38A0847669A61C1D5022BB35000000004004000000008080000200000000040020400100000000005C1818A0417277000000004002000020400000008805000000020000EB820714082EDE010008000040800002000001060000000000000801D020B93B2E0C1CD9ED32E0AA819D0044000080000176EB83C91C08A640000404100000663881285103F00000000000880004800200008012B199956F24BABF8000800020000000230000A00400120B57BAE0C1D540000080000000;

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
    bg_mode = 0; bg1_ils_sel = 3; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z56] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z56] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS3 Z56]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS3 Z56]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS3 Z56]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS3 Z56]: P2 mismatch");
    else $display("PASS [ILS3 Z56]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils3_z112;
  localparam int Z = 112;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2464;
  localparam int P1_W = 448;
  localparam int P2_W = 4704;

  localparam logic [MSG_W-1:0] EXP_SYS = 2464'h0000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 448'hD094B66C0187DD18481F2FE6C9C19134BE0C01839D18680D6FEDC9457095D24C038A6508483B2564D8C3A1216CD8031DFA3090344ACDB182;
  localparam logic [P2_W-1:0]  EXP_P2  = 4704'h4000800000000000000000008400182A1236CD8031DBA30913448CDBA41F97F364E0E84A5B3620C3EE8C460EF461A035BBB7251644D2F8308000000040002800000000000000000000000000001020006000000000200080004000000100000000100000004A00000000000000000010593630DC25749300E29942122ECB000800000004000000100000800463AF463206895DB63854242D9B0400000000000000000000400000000000100100000001000000040000BFB7251644D2F830060F54E3E03534D9988E930AD9468C88FE7B2E6868B226978180B073A30D05ADFDB97DD18480F2BE6C9C0D094B66C01850000000408080000000000020000004040008000000000000001000004000000000000A0000000000280000000200020004000001000001182A1236CD80A1DEA3090344AC5B04100100000000000000000008008000200000000800100000004001000000008000008000400000000C3AF4612068919B6705C242D9B0860114020010000000001000000000084000000000000010002001010200000028082001000200000000000B62C018EFD18481A3566D8C1D0880C3EE8C200F97F364F0EA0A5BB600060018800080010000400000001E29142120EC9593630D42544930000000040018800000000418000086301A918DA7493E4B744BAB4C2401000480004000000000000040010080410008000080201001000080054C6D15949E14A03B649337B916002080010000000020180000004020000010000400080802000001011A2546D8815080360C010E7D18480000000001000040008000000000;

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
    bg_mode = 0; bg1_ils_sel = 3; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z112] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z112] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS3 Z112]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS3 Z112]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS3 Z112]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS3 Z112]: P2 mismatch");
    else $display("PASS [ILS3 Z112]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils3_z224;
  localparam int Z = 224;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4928;
  localparam int P1_W = 896;
  localparam int P2_W = 9408;

  localparam logic [MSG_W-1:0] EXP_SYS = 4928'h00000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 896'hDBCCD821806940F820D029E8458E44B0F105ACBF003E31CC4AF14388DBE05829802950D820D029E8458A0434F14DA4AF00AE318C4AF363C8C95CC8EE806950B8A040385AE4860C145105AD91007611054A71605B13B9B04700D2A06040A051B1890C8860A20B593E00FC208894E28393;
  localparam logic [P2_W-1:0]  EXP_P2  = 9408'h0040100000000000100000000020080000800000080000000000000039317B9B04704D2A06041A051B18F0C8860A00B593E00FC208897E28106894F4228522587882D64F801F18E62559A1C46DE66C10C034A05C92BC02B8C6312BCD8F236F8160A640A543608340A7A1162810D3C5360004001002000000080020000002000800000000040010000001000000000100000000002000000080000080000002000000000040000040080000000000000005000002140000001000000000800001080000000010004000000000080000002009002000000080000000001004800036BD21830514416B64401D8451529C5816FA57323BA01A542E28100E000000100000000000000020000000080000000000000018000000241A540C08140A363521910C14416B27C01F8411109C50726A773608E401000000800000000004400000810000000000010000000000088000041000000002000000000100020000000020000000040000000002002BCD8F236F8160A600A553628340A6A1162810D3C5369ABD02B8E6B5159E64E0D9DD6839440E60CBE67E43F6CB889250C1A0C925F8F3A981B140C69E69F495E115C631895E6C591B7C0B053085AA1B041A053D08F023E31CC4AF14388D3CED821806940F824D029E8418E44B0F101ACB002000000000800080020000001000000000400000010001000C0000000000440010000000000000000000220008000800000000000000000040000000C00000000000100020000000E0000000000000000000200001000000000208000000000002000000020104000004000001000090C8860A24B51BE00FC008894E283131399B00700D2B16040A051F1800000800000000000800000000000000000010000400000000000000400000002000080000102000200000001000000000001000102000000000081000000080000002004000040800000000000001002000060084C0C08140A363321910C14406727C01BA411139C507262773408E0101000400040240004000000000000000020128002000000000000000110000002000000000084000088100001000000000040000001080008000000000080100000044004000040000000000001022002000020005185AC9F007E11444A7161C9898CD823806950B020502AD8C48E043D65F001F18C62D78A5C46DA66C108134A07C106816B432C72258780200040000001040000002008000400080000820000001804000200140B64401D84495A9C5816DA57323B805A542A28100E16A92183050461600200000002900100100000000100000001400080092000000000000D2D3D4A39E58B942074B323D9928F2DBE2863F0A86BE0020E160A444200200020404000080000000100000010006000048000000000000000081001002420000200000008000808801200000000400000000004014C95A90D521530DF052C838187CACC74D98C7B1402F590C758DFFC64080A00400020000000000082000000001014008000000000000001001000080080000080000004600C000000200010410000031002000085028D8C48644205125AF5F007E18464A7141C989CCD883802957312000000000000000000480000000000000000000000240000001000000;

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
    bg_mode = 0; bg1_ils_sel = 3; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z224] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS3 Z224] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS3 Z224]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS3 Z224]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS3 Z224]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS3 Z224]: P2 mismatch");
    else $display("PASS [ILS3 Z224]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils4_z9;
  localparam int Z = 9;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 198;
  localparam int P1_W = 36;
  localparam int P2_W = 378;

  localparam logic [MSG_W-1:0] EXP_SYS = 198'h04000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 36'h3C985B2B2;
  localparam logic [P2_W-1:0]  EXP_P2  = 378'h100973CB0C000100601B201648084060BB86792500000400324000440B64080042B297205A2411000022450200C6640;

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
    bg_mode = 0; bg1_ils_sel = 4; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z9] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z9] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS4 Z9]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS4 Z9]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS4 Z9]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS4 Z9]: P2 mismatch");
    else $display("PASS [ILS4 Z9]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils4_z18;
  localparam int Z = 18;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 396;
  localparam int P1_W = 72;
  localparam int P2_W = 756;

  localparam logic [MSG_W-1:0] EXP_SYS = 396'h010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 72'h651708C5C7E99B74B8;
  localparam logic [P2_W-1:0]  EXP_P2  = 756'h100006E96611711AB80000000010000041007E998000171BA40002010008C5DBF5966E107194420040000000010000274B8100000001212012E171000400000182374B81419400297E9B80210FDFA4000002007C7D0020000480DDAC80040;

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
    bg_mode = 0; bg1_ils_sel = 4; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z18] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z18] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS4 Z18]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS4 Z18]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS4 Z18]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS4 Z18]: P2 mismatch");
    else $display("PASS [ILS4 Z18]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils4_z36;
  localparam int Z = 36;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 792;
  localparam int P1_W = 144;
  localparam int P2_W = 1512;

  localparam logic [MSG_W-1:0] EXP_SYS = 792'h000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 144'h2D1EAEBF12934A3BF12613BEE914E273D7E2;
  localparam logic [P2_W-1:0]  EXP_P2  = 1512'h0100000009EBF52713B2FC4347A5269475E201000000000000000900000000001400000026139EE9108000000139EBF12710000800000020000048EFC4A4D39221AC9B49A51FFC95CCB47ABAF0400020000000000080020000010000000004E272D7E20120004000000200010100000147E2CE273D0100000090000200400080000444E273D7E29E8E9F52D0040020012611BEE91088000011873F63E44001200000008040180D17522D3D0000008800510000084EA73F7F2000000040;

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
    bg_mode = 0; bg1_ils_sel = 4; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z36] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z36] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS4 Z36]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS4 Z36]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS4 Z36]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS4 Z36]: P2 mismatch");
    else $display("PASS [ILS4 Z36]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils4_z72;
  localparam int Z = 72;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1584;
  localparam int P1_W = 288;
  localparam int P2_W = 3024;

  localparam logic [MSG_W-1:0] EXP_SYS = 1584'h000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 288'h5320916886520880297B20B168A79208422F1BE59328867208525D26C922400CE0100072;
  localparam logic [P2_W-1:0]  EXP_P2  = 3024'h00012000000000000291204670088039136445E019682200A54C82F2410865EF64162D1C0000000000828000000000000008000000410000000000000100000001000000840002001BE59328827008525D004000080000000001499200630080039336000000002000080000000004000002400000108BDEC82C5AA9A4835004E2FF36A610F9C1D042117B99058B453D21D482200A5648245A00000400000000200800001000000002004000000400000000000900002000100010000026C932400CE010007A00210402000000000010000000140000000100004000060040004007226C9224004E210000010000000200004100000000240000010404800000200040100026C922480EE0100072649168C6520A82295310000000A20000000167228524D1BE5932880080000008100010809BD437C61D29DA6518009002800000000004002442000800400400C46E056DA8088A6CC2020010C080000000000100A880008000001026D922000EE8104072000000040000000040;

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
    bg_mode = 0; bg1_ils_sel = 4; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z72] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z72] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS4 Z72]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS4 Z72]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS4 Z72]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS4 Z72]: P2 mismatch");
    else $display("PASS [ILS4 Z72]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils4_z144;
  localparam int Z = 144;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3168;
  localparam int P1_W = 576;
  localparam int P2_W = 6048;

  localparam logic [MSG_W-1:0] EXP_SYS = 3168'h000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 576'h4640295A8293530A98E1777162B159512E0AC242A95EA2B3F31B98E13770629310733E0E5E405B0B88D1770AA8215357EEB2B1D1E6029C8072150066A6153042A42FCD61A1A2DC04;
  localparam logic [P2_W-1:0]  EXP_P2  = 6048'h00000001040000000000000000000400820017E6F0D0D16E024EC039428033530A982152E56A1A4D4C2A6385DDE58AC56544B0691900620E67E1D8C8552BD4167E63731C26EE0C120010000000000020000040240000000000000000000020000000000000000000020010000000000001000000000000200240000000000000000900040000000040080000000480005E405F0B88D1770AA8315357EEB2B1D1E60200001000004000000180000000000A000020297E6B150D16E024E40390A8033530A58215000000000800080004000800100000000000002000000010000000004004000000000008CF81B090AA5528A8FCC6E6394DDC18A4C41DAEB15ABA04E30453F0F90FD9247E9363ADAC8399F07613174AF515BF98DCC709BBC31499AC54444B8291900E56A0A4D0C2A6305DDC58000000004080000000040000000000042040000000200000001000400000002000000020000000000092000400000000000000000049002040000400000080000800000000000200DC80721500E6A6953042A43FCD61A1A2DC6400000001009000000000000000000000C04810000020020000000140000000000200000080040040000000000000400040000020040053042B42FCD61A1A2DC249C8072150866A610000000120020020000000040000000090010000000010000000241000000002080008000080220000000100040040000000110000009C8073154066A6153252A42FCC61A1A2DC04777163F158D12E0A44C0285E8293530A98E10000010006020000060000000000000001032B159E6025E405B1B88D1550AA8215357AEB000000400000000001008C00000102011000B730C52F992F40161E5D0FE6263558B3F336000004001008000108042000000000090004000040002000804088044001000800880000954B44D173CDBB8F859768FCC604BAE21E45100000800004200001000010000000080002004000A004000080000500000200001A00009C8043150066A6153042A02FCD61A922F406080000000080000000000000040000000000;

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
    bg_mode = 0; bg1_ils_sel = 4; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z144] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z144] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS4 Z144]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS4 Z144]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS4 Z144]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS4 Z144]: P2 mismatch");
    else $display("PASS [ILS4 Z144]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils4_z288;
  localparam int Z = 288;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 6336;
  localparam int P1_W = 1152;
  localparam int P2_W = 12096;

  localparam logic [MSG_W-1:0] EXP_SYS = 6336'h000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1152'hD836C883B0C2ED8B189C6541FCD1524895F746034F2E7A36762508072AE5031711A9EAEEF836D183D2C66D8A28946701ECD15EC83DF50603D72A7B167E250C077EED231731B9EE6E085A4082B142E59E181C6D00345332481753660D4D66EE16926D38052BA5133D10ABBA27B02481056385CB343018CA40F8A664902AA6CC1E9A4CF4046CD8300A554A266A2113D4CB;
  localparam logic [P2_W-1:0]  EXP_P2  = 12096'h000080000000000010100000000040000000000008080000000100000000000020040000A513751089EA65D832C082B1C2E49A180C65207C4372481553668F4D267A02366438052AA20EC30BB72CE2719507F345092257DD188F3CB9E8D9D894001CAB940C1D46A7ABBB60DBE6373DEDDF06DA307A588DB145128C603D9A2BD907BE80C07AE54F22CFC4A180EFDDB462000000010000000020000820000000008000000010000410000000020000000008000208000006000008000000000000000003000004000000000000000005000002000000000000000000000002081000000800000000000001044000000400000000000004102000000200000000000000004120000008000000000000002090000004000000000000001048000010095A4082B142E59E101C6D0034D332481753660D6D66EE16906D38052BA5133D00ABBA270000040001008000100000000000020000804000080000000000010000402000040000001207C5332481557620F4D267802366C18052AA711351089EB65D8124082B1C3E49A180C62000000000200002008000001000000000100008004000000800000000080004002000000000000000208000000001200000000000804000000000900000000000402000000000480F7D4180F5CA9EC59F8D4205DFBB48C5CC6E7B9BBE0FB4E2F4B19B628A2519C07B3C57F37DF74076A36945C84C0203D3A5FD172382C55DEDC600FBE1DAC8D96871E08675A3807BA7F641CFA8301EB943D8B3F12C603BE76918B98D8F7377C1B48C1E9E336C514483380F668BC5C46A7ABA360DB220EC309B62C6271950BF345492257DC180D3CB9E8CDD894201CAB94880000000000000000000C008400000000000000000006005000000000000000000003002000040000041000000000000000100000104000000000000000080000082000000000000000000000400000000004104000000000200000000002082000000000100000000001041010000000010000000900000008000000008000000480000004000000020000000240000B024810561C5CB3430188A48F8A664902B86CC1E9A4CD4006CD8300A55DA266A2113C4DB00040000000000010001010000020000000000008000808000080000000000004002004000100000800001000100000000080002000000800400000000040001000002000200000000000102002080080000000000000088001040200000000000000044000820100000000043058CA40F8A664B01AA6CC1E9A6CF4046CD8308A054A266A2193D4CBB02481454B85CB3000002000000000100000024800001000000000080000010000004000000000040000008000040000000020800000240000020000000010400000820000080000000009000000480400000000024010000000002200000000012008000000008800000000009020000000004A02481056385CB347098CB40B8A664902AA6CC1F9A0CF4844CD8300A554A266AA133D48B2AE1031711A9EBEED0B6C8A3B0D2ED8B189C65C1DC91525895FF46034F2E78366725080F000500000020080400000004000600000010040200000002000300000008100100000001510ABBA27885A4082B14A659A181C6D00745332481757260F4D66EE16B26D38052BA733308001802000000040000001004000C010000000200000008020014008000000800000020FEADBE6B91E06BAE5A7E6C106F7BB1999D35D6CCF48CCECB648F7C4CB393B52AFDEE5B080000000000001004000400800004800000000802000200400002400000000408000800201400040000001022800080001800100000000818400200002800080000002045000100006C4C3FEFE45FE6729BECB45B43DF1B72402C37736C2E187E6C9C400F872D63FC81BE02DF000000800008000041010080000000400004000020840040000001000010000082020100000010000041008000010000800040000024020000040002000020000082010000020001CC0F9A4CF40464DA100AD54A26662113D4CBB42C91052385CB323018CA40FAA26C912AA6000000000400100000000000000000000200080000000000000000000100040000000000;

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
    bg_mode = 0; bg1_ils_sel = 4; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z288] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS4 Z288] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS4 Z288]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS4 Z288]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS4 Z288]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS4 Z288]: P2 mismatch");
    else $display("PASS [ILS4 Z288]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils5_z11;
  localparam int Z = 11;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 242;
  localparam int P1_W = 44;
  localparam int P2_W = 462;

  localparam logic [MSG_W-1:0] EXP_SYS = 242'h0000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 44'h9BB7D649937;
  localparam logic [P2_W-1:0]  EXP_P2  = 462'h0003B966F2DC0000800000A4E100726500006B514967B7610004008000332000140005B902400001B93B3420464A008BA04000589210024DD804;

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
    bg_mode = 0; bg1_ils_sel = 5; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z11] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z11] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS5 Z11]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS5 Z11]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS5 Z11]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS5 Z11]: P2 mismatch");
    else $display("PASS [ILS5 Z11]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils5_z22;
  localparam int Z = 22;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 484;
  localparam int P1_W = 88;
  localparam int P2_W = 924;

  localparam logic [MSG_W-1:0] EXP_SYS = 484'h0000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 88'hB71046CC4339090508C821;
  localparam logic [P2_W-1:0]  EXP_P2  = 924'h00000084AC8208DB88C676000000008120000000100084A290800001232080005000000188674FD865543393B882340000001000000028000000C825600000000040000002848C80000180000200040448C8236A20C04001682920002202537B002010440009A123C2000884420019042C00004;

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
    bg_mode = 0; bg1_ils_sel = 5; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z22] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z22] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS5 Z22]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS5 Z22]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS5 Z22]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS5 Z22]: P2 mismatch");
    else $display("PASS [ILS5 Z22]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils5_z44;
  localparam int Z = 44;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 968;
  localparam int P1_W = 176;
  localparam int P2_W = 1848;

  localparam logic [MSG_W-1:0] EXP_SYS = 968'h00000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 176'hB0C0C92A432B4D2D9BA43AB442C8EE01F60819154835;
  localparam logic [P2_W-1:0]  EXP_P2  = 1848'h000000000103560819174881925486561D21D53696CD00000000000000020800100002000000000000001000A61647700FD200100000005408191548308010040000010000020009A5B37487543C5AF349B26D2D9BA43A9C5486561819220040020000001000002000080800110001000000000522D5A20605000000000080401000000800000000000E45522D582040000000002000100001000000040000145520F58206495219786070000040000001647700FDA00000800600844A94174AE00880100000000005001404E263DF181D0000000400040400000400A906AC1032000000000004;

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
    bg_mode = 0; bg1_ils_sel = 5; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z44] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z44] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS5 Z44]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS5 Z44]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS5 Z44]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS5 Z44]: P2 mismatch");
    else $display("PASS [ILS5 Z44]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils5_z88;
  localparam int Z = 88;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1936;
  localparam int P1_W = 352;
  localparam int P2_W = 3696;

  localparam logic [MSG_W-1:0] EXP_SYS = 1936'h0000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 352'h00EA224B3941EA45F1D64000BA020B1140AA4531FEC2006A0C0F2F41FA4ED7524200D00C167A83D48BAEA480;
  localparam logic [P2_W-1:0]  EXP_P2  = 3696'h00080000000000000080008800D00C067A83D48BACA4D44496F283C48BE3AC9001FF61015D010788A055229800000043000040000000000000000001000000000A00000004000000200C0000000000002000000020001000035060797B0BD276BA92100000000020020000004008210D00C167A83D48AAEA480000000000000010004084000004000002200000000017404162281D48A63FDC425EA91667412CF6EF203BB8A4531FEC200BA020B1342A7AC8001D444967283D68BF0004000000000C00000000010010000000000000004000040000001000000000000400000000010000000000A92004340F059CA0F522EB008000000000000200100000010000010000C00000000000000020200010800000AEBA920007403059AA4F52004800000000000000001200200010040040000000020000070000000010000000A3A920003403059EE1F522F8EB220075112594A0D52300400C0000020002000000352607D7A0FE276BA921000020100120000000100000514F9E4AF82D44E8DA4EE300000000000000248007000100080000040000110600004436E305731FD8630E0E24500000000002400000000480200400240001000000D490001A81A1CF507B91750000000000400000020000;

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
    bg_mode = 0; bg1_ils_sel = 5; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z88] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z88] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS5 Z88]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS5 Z88]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS5 Z88]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS5 Z88]: P2 mismatch");
    else $display("PASS [ILS5 Z88]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils5_z176;
  localparam int Z = 176;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3872;
  localparam int P1_W = 704;
  localparam int P2_W = 7392;

  localparam logic [MSG_W-1:0] EXP_SYS = 3872'h00000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 704'hF00A068604B81B824673D02D5F00247244C4F44F2377300E2E8684A8C7864276D0247F007473BCC4FC452377B0022D8205B84283063B502FD5003851544C54CFA15AE0040B048B5087040C47A05BBA0048A2E888A89E46AD;
  localparam logic [P2_W-1:0]  EXP_P2  = 7392'h00000000000001010000000000000000020201000000A05BBA004AA2F888A89C46ADE0040F04AB5087000C47140C1C097037048CE7A052BC2048E48989E89E46EFE0919998071743425463C3217B68133F803A39DE627E22010002000200000200000000048000000104000000000004020200000000000000080000010100000000000001000000404800000000020000008090000000000000000000004001000020000000000000062000000010007EA811D28AA262A67D0AD580316C1025C2141831DA810000000010000040000000000000000008000020000005BBA2048A2E888A89F42ADE0440B048B5087040447200004000120000100000000000000400002000000000000400000500000000000010000008000080000000208DE00E8E77989F88846AE601C4D0D09518F0884EDA069C5366488D4E85F90B490E7D35C911D949A3DD0ED9F14FC452377300E0E8680A8C78642F6D0243F007473BECCE7A05ABA0008E48989C89E46EFE8148D0C09707704809000000000000001001000004800000000000000800000000000048000000800000000000100020010000000000820000001080000000000400400000000840000000000000000000001020480000000000000020009010118B580106C122D421C00311E806F6801228BA222A27000000000000800000020002400000000000400000058200100004000000000000006100000002000000000000000400000200000050000000000000000100800004A2591AB780102C132D421C90311E816EE803228BA3A2000008002000000000000210000044800000000004200000040C0000200000000100081800000000100002001008000000000000008000000A0400000000008000400311E816EE80102ABA022E2791AB780102C523D429D12339E816AF0412B922607A2791ABF9050341021C0DC0000004A0000020040000000009000010400000000200EA8014A8AE262A77D0AD580107C102DC2361831DA81700800240022000200000000004400060010000000000E39B92540C4306A9AA97E8BB43076F231276C5E72CCE40000040C0800010000080000081010020000008000000400000410010200C00001000200000208008100420D3667ACF5E264459F332CA524A60EBE98E5A7C0086C2200000000000021002004810000000000000010811200000080024000014022000020000040012280040000488F603D74029145D111513C8C5BD00D160916A10E0A100000000004000040000000000000080000800000000;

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
    bg_mode = 0; bg1_ils_sel = 5; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z176] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z176] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS5 Z176]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS5 Z176]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS5 Z176]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS5 Z176]: P2 mismatch");
    else $display("PASS [ILS5 Z176]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils5_z352;
  localparam int Z = 352;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 7744;
  localparam int P1_W = 1408;
  localparam int P2_W = 14784;

  localparam logic [MSG_W-1:0] EXP_SYS = 7744'h0000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 1408'h9841D8038C0040D0084BAD39F920DF04C321017E2CE164B40E74E92F51A286198457B1350B1C8587B0935A3C8861D8368C14C08828CBAD397130DF14432B41727CA164E40E7CE82711A2A61DAC37B11F0B358513F1935A3FAC24C933841444BCA042FC2B4112559CC129034C78612C3C3234A8297087830A8C1D93751D1C8514A081F895304390070800813000855852B221AA09824202BC50C248787C49D05EE1050417082F226A36290A2F4102B02B;
  localparam logic [P2_W-1:0]  EXP_P2  = 14784'h00000000000C00000800000000600000000000000400000000300000000000000000000000180000100000005852B221AA09824242BE504248787C49D04EE1052417086F226A36290A274302A02B30439007080001340185681CE9D25EA3450C3700AF626A16390B0F61A6B47B3483B007180081A030D75A72F241BE09864202FC49E2C9AD1FC430FC1B460A60441461569CB8986F8A2195A0B93E52F272073E741388D1530ED61AF88F859AC289F8C10010000000000800400002000008000200001400000000000004000100000A000000000000000000800005000108000000040000000000000084000000020000040000000002000000000000020000000009000000000000040000000100002000800000020000000080001000400000010000000040000808200000000000400120000001000000002000006000000000800000001000003000000000400001800000000200000000400000C0000000EC9BA8E8E428A5240FC4ADE126499C20A225E51217E15A4892ACE609481A63C30961E1B1A5414BC43C1855600000008004800080000000000000004002400040000000001000000000200020000001000800000000100010852B221AA09820212BC50C048787C49505EE1250417082E226A37294A2F410AB02B304390070880A130008150000010000000090100008000000048000000000080004000000024000000000040002000000012020000000000011001400000000008000000000000A000000000044004000000001000000000022002000000000000000F623E156B0A27E226B47F10C3B06D19A9811051175A72E261BE28869682E4F902C9C818F9D04E23654C3B5840634A09CF0D981D43DD6DC1CC21AE89A82FA7916267A380E9C09BC9C33113E8C35615520A61EBAF6E5811C12B41527CA164E40E7CEC2711A2AE1DAC37B11F0B358793F1935E3F8861C8368C14C0C828CBAF397130D714432C3308AF626816390B0F71A6B4793083B0061C0081A018975A73F241BE09044202FC59C2C96C1CE9D25E8245008020000200000000000004104010000000000002000000080008000000001001000000040004000000000800008000000000200000800000004100000000000000400000002080000000000000000000001040000100000000000004010001000004000008000002000000800002000004000001001000400000000002000000800800000000000220088000000000100004000010040000000000080002000008020000000000044011000000000001530921E1B127413B8414505E28BC89A8D8A4289D040AE0ADC50E411C200204C02215714A4886A8A609088AF00020000003000000000001000010000001800000000000800000000000C000000040004000000000004000000010000000000200000240000008000000100100004020000000000000080000002010000000040000048000800000900000008000010000400000400000004200008240000000000000002100000120000000000002000040AC02CC14E441C200204400215410AC8A6AC26090808F1430931E1F137437B8414115C203C81A8D8A429BD0000000004000000204002800000000000001400100000000000000001000A000000000008000000408005000020400000010000190000000000200080008000048000000000000040004000004080000002000030000000000B0000000000200000040000058000000020100020000000008000000010000016000000000040000008004105C20B489A8D0A428BD141AC0ACC10A401C240204C00A1D614AE884A82609080AF1470D21E1E126417BA43C304CA2BD89A858E42C1D849AC1A4820EC01C60220690425D61CFE906F8A619180AF1670B21A063A7493A8D1800004101000000080003000800000080000000200001800400000060000000100000C202000000100002000C9B29E8E428E5840FC4AD612649D8A0A225C50217E15A0892ACC449481A73C30960E191A541CAA43C185460E08400040000000000080100104000020000000002100090000000000020040041080008000000000010020029C60EEBC1278A82866932B12E69FF3E59DB39134129FE58FD83371F2C51184B778D870A50399859C6D23CE7C0000000000C004000010100000008000006002000008080001004000006001000000000000802800003020000C10008400001020000000000600A042000000101040020002005081000000000820010001002840000000000DE10832874133E69FE4C2874E02DE0E12E3C49C6985E70B11103ADB3E63622B97B1E31128A48840AAB396C120001100000800012001800000000081000400008000C000000000008006000040002200001000004002000020000300000020002400003010010180000001001200080008008040000000C009000400040040000800006010EB0AD6443141304840578E18690F4F89380BFC20A082E105F44D66C52045F820560066087A00E1001026080000004000400000000000000200002000000000000000000100001000000000000000800080000000000000;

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
    bg_mode = 0; bg1_ils_sel = 5; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z352] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS5 Z352] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS5 Z352]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS5 Z352]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS5 Z352]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS5 Z352]: P2 mismatch");
    else $display("PASS [ILS5 Z352]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils6_z13;
  localparam int Z = 13;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 286;
  localparam int P1_W = 52;
  localparam int P2_W = 546;

  localparam logic [MSG_W-1:0] EXP_SYS = 286'h000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 52'h7919C8CB445A3;
  localparam logic [P2_W-1:0]  EXP_P2  = 546'h0000EB546F4770000008001000445A00065A000000084C411833A3F8200000008081118600004000006DA10100008025A356F40011540801D302201010745010201996004;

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
    bg_mode = 0; bg1_ils_sel = 6; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z13] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z13] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS6 Z13]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS6 Z13]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS6 Z13]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS6 Z13]: P2 mismatch");
    else $display("PASS [ILS6 Z13]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils6_z26;
  localparam int Z = 26;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 572;
  localparam int P1_W = 104;
  localparam int P2_W = 1092;

  localparam logic [MSG_W-1:0] EXP_SYS = 572'h00000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 104'h1A441993810660A40110230065;
  localparam logic [P2_W-1:0]  EXP_P2  = 1092'h0000002C4604C810661A6CE041120000001000000802000020002052008100041A11803040800080000021439931E428C3041993994910440000000000000000200000003528C09080000000010000000015230870010010000002100800023006F9146E1A000000900641C140100F8424044000400400840D7860100220041000A01806508000004;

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
    bg_mode = 0; bg1_ils_sel = 6; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z26] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z26] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS6 Z26]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS6 Z26]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS6 Z26]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS6 Z26]: P2 mismatch");
    else $display("PASS [ILS6 Z26]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils6_z52;
  localparam int Z = 52;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1144;
  localparam int P1_W = 208;
  localparam int P2_W = 2184;

  localparam logic [MSG_W-1:0] EXP_SYS = 1144'h0000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 208'h1DD0826514A4D9DD083F41635D0F7CC2C474E6E0D588A4454A67;
  localparam logic [P2_W-1:0]  EXP_P2  = 2184'h0000000100000F1AB1948CA94C7528D945293477477420FD058D0080080008400004000000000000200000804000000000002020588E9CDC16F9A0480000000010220A53386AC45100000800000000008000000101237D9DD083F40AEA7DC3F02565E35D9DD083F4347752098450910000000000008000000000000000008000000000200001001009CB522293152900040000000010000020000100000A000000000951529DC35606001800000400000000000400000000000102800015299C35626974283B45293478000000008000D730B1153938204008020020084C8C2495EE8170000040800100040080400020001D07444DE6A70000009000A00141000000108074E670DD8CA442000010000000;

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
    bg_mode = 0; bg1_ils_sel = 6; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z52] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z52] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS6 Z52]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS6 Z52]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS6 Z52]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS6 Z52]: P2 mismatch");
    else $display("PASS [ILS6 Z52]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils6_z104;
  localparam int Z = 104;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2288;
  localparam int P1_W = 416;
  localparam int P2_W = 4368;

  localparam logic [MSG_W-1:0] EXP_SYS = 2288'h00000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 416'h76940002186FE3181229B34E91768400122823D3191239BA4A88E4FA0C12001F23921E29226CD066FC0002107FE3121A21324C91;
  localparam logic [P2_W-1:0]  EXP_P2  = 4368'h000004000000000000000024002CFF8000420FFC664344264992A50200841BF8C6048A6C53A45DF4C6448E6E9AA23DE100048A08100100000000001000000000020040800000A00000000000000000004200000001080000000000000000040000000020000220407244D9A1C9F41824003E47252C0408000000000000000201000101087FF1890D30992648B37A008020000000000000000100000000000100000820000000004000A0208768400122823F3191239B12644D2C18C6140993CB348CACA4A887684001228A3D3191239B05DA50000D61BF8C6048A6CD3A10200000100400000000200000010000000000000000000000001000281000000020000000000000006000100000000100000000441AB00008417F8C486884C93280000001020000200000000000000010200018210000000000000004110000010000000000100080C132459AF0000841FF84C8680014300002000010000000000000020010000000810000020001100000010000100000000120400841BF8C586884C922459BF0046048B6CD3A45DE50091A613F8C8100000C0001002000000800004878A489B34383487248007C8E84080008600000000100000040A9FAEE4FB442DF9962E92A70F700000000100000000124020040040E0100000000000000002140ECA420D229FD043D63BEDFF9E78004000000A10000000010000404080005084088000050000000107FEB121A21324C91667D000200400102000000000000000000;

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
    bg_mode = 0; bg1_ils_sel = 6; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z104] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z104] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS6 Z104]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS6 Z104]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS6 Z104]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS6 Z104]: P2 mismatch");
    else $display("PASS [ILS6 Z104]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils6_z208;
  localparam int Z = 208;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4576;
  localparam int P1_W = 832;
  localparam int P2_W = 8736;

  localparam logic [MSG_W-1:0] EXP_SYS = 4576'h0000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 832'h1F8A56D278E014BF411B867405D02B9C050450DD814CC33F0BE80F8AD6D25A8412BFE91B877405500B9D143614D5DD4CC3BF0BA8E78E9C4418B1553F433B1A74F1D24E973C3C705F80CCCF3E31E8078A1C5018C154BF403B067481D00E9D3C04709F814CC13E09E9;
  localparam logic [P2_W-1:0]  EXP_P2  = 8736'hC00000010004000000000000600000000002000000000000000030F10B8A03182A97E84760CE903A25D3A7808E13F02998A7C13D0AE701491437604330CFC2FB07E295B09E38052FD066E19D017604AFFA46E1DD015442E6450D8535775330EFC2EA23E2B5B496A100001004000000000040008000000002200000000000008001004040010000000000040000000000808000000000020000000000000800010000000040001000000000108000000020000800000000000000000200000040002000A00000000100000000008000506634E9E3A49D2E7878E0BF01919A7C63D1CF1D38883162AA7A841500100000000000000000010080280000000000000000000002280C60AA5FAC1D833A40E8074E9E0238CFC6A6609F04F483C50E18006000000000800000000004003000000000000100000000000000000004000000010800000008000002000000008400000004D4BA90F8AD6D25A84129FE91A877485500B9D143614C5DD4CC3BA61090B971C6306465610B1203174E09A86782D376C56700063A90BB80F8ED6D25A8412BFE91A877805500B95143614D5DD4CC3BA0FE295B49638052DD046E19D01741AE701410437605730CFC2F1002400000000000020000000004200400000000010000000002000200040000200000000000000000060008100000000000000000002800200004000080000000001000100002000000010000000000000300100008002000000000000180080000001000000000A49E2A7140630D52F900EC19F207413A74F015C27E053B04E827000000000000001800840000000000000000000800500008000000000801001000400004000000000400100200200000000800000100000A4008002000000000008000002014000000400000000000F837A41E287100731552FD00EC11D207403A54F819C27E0533081000404100000004000000040000202080000000000800000000020040000000400000000000000020001000200080000000000000000000000000004000A0008000000000000400300000014048670752FD04EC19D207403A74F200CA7E073304F827A41E287105370CDC6FA07E295BD9E38052FD046639901740AE381531437680022000080000220002000000011000000010100005000000000B321CF8C7A38E3A311062D554FD9CEC69D3C7491A5CF0F1C15E0401100000011000020000100040880000008800010000000020A98B69CD0950472B0F9E073C3CA9225E9A6902432EEF532C04140100400200A000000000040000002201004000400000020000000408101004000004800000300000081802000002400100080060DA728188F1B222C75EBCE6AC18BDC4343D47247BE6BB7062485E0800000000010080020800100000100000008002010004180000045410101000400000014004000C08880000200000002002000204701F814EE13E09C9068B1C5018C155BF503F067481108E9F3C0000000004000000000000000000008002000000000000000000;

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
    bg_mode = 0; bg1_ils_sel = 6; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z208] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS6 Z208] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS6 Z208]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS6 Z208]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS6 Z208]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS6 Z208]: P2 mismatch");
    else $display("PASS [ILS6 Z208]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils7_z15;
  localparam int Z = 15;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 330;
  localparam int P1_W = 60;
  localparam int P2_W = 630;

  localparam logic [MSG_W-1:0] EXP_SYS = 330'h00000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 60'h816013C01588561;
  localparam logic [P2_W-1:0]  EXP_P2  = 630'h10001594840B3C20000080080010801588001018620040000007C486E03C01612002000200100013584000040800000C2100040A008002C210896208014882004B9A000040020AA400020052908800;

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
    bg_mode = 0; bg1_ils_sel = 7; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z15] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z15] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS7 Z15]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS7 Z15]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS7 Z15]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS7 Z15]: P2 mismatch");
    else $display("PASS [ILS7 Z15]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils7_z30;
  localparam int Z = 30;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 660;
  localparam int P1_W = 120;
  localparam int P2_W = 1260;

  localparam logic [MSG_W-1:0] EXP_SYS = 660'h000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 120'h5AF621C5E9F8851513660CE9FA1066;
  localparam logic [P2_W-1:0]  EXP_P2  = 1260'h004000027E0019ACAD7B10C28FD3F1400400004000000804000020200100066A26CC008000019E9FA30008000000000002F4DC5289F1465EC428B93F438AD7B10400000010000000020000020000037E8439A0000000000008200000000566A5E8500000009080000020200003F420CF4B18E2B5C4000011517660DC1000000ECD7E7080000000000020001625C84000080000400800E7A841984000000;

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
    bg_mode = 0; bg1_ils_sel = 7; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z30] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z30] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS7 Z30]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS7 Z30]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS7 Z30]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS7 Z30]: P2 mismatch");
    else $display("PASS [ILS7 Z30]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils7_z60;
  localparam int Z = 60;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1320;
  localparam int P1_W = 240;
  localparam int P2_W = 2520;

  localparam logic [MSG_W-1:0] EXP_SYS = 1320'h000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 240'h811A516F1E3BA90809A51671F5B290802FD11D1A372B100B9A27A346E521;
  localparam logic [P2_W-1:0]  EXP_P2  = 2520'h000010400000000344E52900B9A27A8408D28B78F9DDC5210134A2CA3EB40001000000000A010000000042000000004010000004080000100000100088E8D5B958C017E00200000000004027A746AD2100B9A000800000080000100000008040000E3EB65210114A68B222BEA5275AC3128B38FAD948444DA2DC3C77521023600000101000011011000100000000000000000002000400000010000048002C609E9D1A94840000001000000000020008000002000000008021000004840AE789E0D139002800000000002000000400200400210020001000100AB72D0805C513D1D28B78F1DFC8408100200100000000468DCAC601BF6470400000000800042B1EB973CC632590000000000006000000040020088008B64E45AC25EB8700008000048880000002800010004040BDB25AB46E523100000000000040;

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
    bg_mode = 0; bg1_ils_sel = 7; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z60] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z60] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS7 Z60]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS7 Z60]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS7 Z60]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS7 Z60]: P2 mismatch");
    else $display("PASS [ILS7 Z60]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils7_z120;
  localparam int Z = 120;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2640;
  localparam int P1_W = 480;
  localparam int P2_W = 5040;

  localparam logic [MSG_W-1:0] EXP_SYS = 2640'h000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 480'hA78290259831211C0810924DC47613E582B025B831E1040010DA5DC4F213AC87902B9873231C0039B6DF5C5E96490D20063042463800216C9E98BC2D;
  localparam logic [P2_W-1:0]  EXP_P2  = 5040'h000000010000004000000000020000E98BC2D490D20023062463840016C99D7C14812CC18908F04084922E03B0CA080021B4B389E437CB05604F70630020000000800000008000002000001000002000000100000000080000101002000001800000000000000000008C0001100000000000000800000000DB6FAE2F4B5643C815CC39918E803C00200808400000000000000000000200230424EB800216C9E98BC2D490D6000000000080000100001400200000080400000000000200008400000000B3063C2080021B4BB89E4A7EB25600294080BE23699A131364D027E5B61A58129C18F08240886DAEE27909F2C1204B3062463A1021249B8CEC274F0500000000040002080000200000400000000400000001000000002000000200000000003002006001000000000000000000000000000080080040002000084B22A62F09524348018C1091820100000000000100001000000002000000008108010200000010000000002000000001200000002000044000080BD24348038C10918E08085B37A62D0502000240000020000040000000000000000000000000010104200208000A0000040004000200000000000800821231C0010F64F4C5E16A48790031084926E23B09D3C44A12DC18908E04108020210000000000600000800000DD717A5A3A1E40AE61CC8C7010E6DB00000C000000000240000080000000E96183CF8581C06E26EA6999EB1593010040000040000080080100108000000008800001805201000000000004263B4DDCE3109ADB8EC9F5988012750000000010000020000810001020022000000000000004000244000C1080C102364BE98BC29494D2806B842463000080000000000100000200000000;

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
    bg_mode = 0; bg1_ils_sel = 7; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z120] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z120] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS7 Z120]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS7 Z120]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS7 Z120]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS7 Z120]: P2 mismatch");
    else $display("PASS [ILS7 Z120]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

module tb_bg1_golden_ils7_z240;
  localparam int Z = 240;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 5280;
  localparam int P1_W = 960;
  localparam int P2_W = 10080;

  localparam logic [MSG_W-1:0] EXP_SYS = 5280'h000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001000000000000000000000000800000000000000000000000400000000000000000000000200000000000000000000000100000000000000000000000080000000000000000000000040000000000000000000000020000000000000000000000010000000000000000000000008000000000000000000000004000000000000000000000002000000000000000000000001;
  localparam logic [P1_W-1:0]  EXP_P1  = 960'h42C1E85BB828400920F98E64A34046D75C0C80818777B322809223BB408042C0E81BB818400971FCAEB4A74182F35C0480818F75A36A809281A940A0C640E5C88808C20B30AA9A6CE100A15EC41D8080815051278596509D41908481CD9338108016415334D94601C3AC9C3901010EA7F24D012CE1368320;
  localparam logic [P2_W-1:0]  EXP_P2  = 10080'h40000008000000001000000020004004000080000000000000002000000094603C3AC9C2901010EA7F20D012DE13683288481CD9338308016415334526BAE064040C7BBD991406911DDA44021E0F62DDC142004907CC53251E02EB46D51125035283408581D03770308812E3F95C694E8305E6BC0905031E4000008010020000000000000000004008018000000000000000002000001000000000004000000060000000000080002000000020000000000040000800000020000001000000002400000010000000000000001002000000008008210000020000000000000004008000010010420000000000000000004C3670C050AF620EC04040A82893C2EB284EA2C8632072E4440461059855002000000000028000200000280000000000004000100000140000400000901050EA7F24D016CE13483208483CD933810803E415234D94681C3AC9C3000000000000010100400080000000000000000080200000020200000100000000040000200800000001002000020000100000080000001000000002730328012E3F95D694E9305E6980801431EEBC6D101250352814085A1D03426E65AAFB78B571315019B6154BC88487E240E90ED3069B7D6C44252D59024040C7BAD1B54049C8D5A0502160740DDC0C2004FCFED75A53A1D179AE1901030EEF46450124C76681008581D0B76050801241FB1CC946818DAEB000000001800000000006000000000000000000000003000000800000000000008200200000000000000000004100100000000000000000000080080000100008000000044000000000000004000000222010000000088000000000000008000080000000010000000204000040000010008100000100000093404BB949A0C821207664CE042005D056CD36518072EB270E404041A8FC00000080080000800000001000000040044000400100000001000000002000008080000800020200020000000000000000010100001000000000040000024000000080080004000000002000000040040002000000101008000070EB270E204043A9FC9B406B384DA0E811207364CE0420059054CD2651C0000008000000008000404008000004000000000010202000010000808010C00000002000000800000100600000001001000400000080000000000200000000120000000040080400000100290000000000200200000080100800C18400920A99A6CA300E1D65A1C80808753F9068092709B43904240E6C9BC04911DDA2402160F42DD604E004907CC73051A0236BAA066040C3BBDDB0000080200000020001000001080044000000000100400000040002080002B38402C67B107602020540449E165963F50643190397222023082CD2A8694200800020000000200080802100000000008001100040400000000001001A16DA20241F60107AC21BFD0D8AA015DE18A10145421B2F94DEA41499D20000000000000010A0000000004000000008400010000000002100000004000001000003004001021008010000800000802000810804008002002000A6A5A5E356459B20EE672AF8434764CA495C96498D96D19FA67DDDAD339A0800000800008000000800020408002400004000000000010204001200040820210000100000000000000440100000080040020000000220000000042414314D94611C3AC941901010EAFE24D4124E11687308481CD932850A01000000000000000300000000000400000000000100000000000200000000;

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
    bg_mode = 0; bg1_ils_sel = 7; bg2_set_sel = 0; msg_in = '0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    msg_in = EXP_SYS;
    @(posedge clk); in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z240] timeout waiting for in_ready");
    end
    @(posedge clk); in_valid = 0;
    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[ILS7 Z240] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail) $display("FAIL [ILS7 Z240]: solve_fail asserted");
    else if (sys_out !== EXP_SYS) $display("FAIL [ILS7 Z240]: SYS mismatch");
    else if (p1_out !== EXP_P1) $display("FAIL [ILS7 Z240]: P1 mismatch");
    else if (p2_out !== EXP_P2) $display("FAIL [ILS7 Z240]: P2 mismatch");
    else $display("PASS [ILS7 Z240]: exact golden-vector match");

    out_ready = 1;
    @(posedge clk);
    #1;
    out_ready = 0;

    $finish;
  end
endmodule

