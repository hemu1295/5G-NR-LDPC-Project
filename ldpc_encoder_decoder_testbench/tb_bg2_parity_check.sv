`timescale 1ns/1ps


// Independent BG2 H*c^T = 0 syndrome check, swept over all 51 legal
// (bg2_set_sel, Z) pairs. Mirrors tb_ldpc_parity_check_bg1_fixed2.sv; see
// that file for the column-layout rationale. DUT is ldpc_bg1_bg2_ext_p1p2
// in BG2 mode. Run one tb per sim:
//   vsim -c work.tb_bg2_parity_set0_z2 -do "run -all; quit -f"

module tb_bg2_parity_set0_z2;
  localparam int Z = 2;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 44;
  localparam int P1_W = 8;
  localparam int P2_W = 84;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z2] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 20; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z2] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z2] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z2]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z2]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z2]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z2]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z2]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set0_z4;
  localparam int Z = 4;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 88;
  localparam int P1_W = 16;
  localparam int P2_W = 168;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z4] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 40; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z4] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z4] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z4]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z4]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z4]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z4]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z4]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set0_z8;
  localparam int Z = 8;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 176;
  localparam int P1_W = 32;
  localparam int P2_W = 336;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z8] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 80; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z8] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z8] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z8]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z8]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z8]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z8]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z8]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set0_z16;
  localparam int Z = 16;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 352;
  localparam int P1_W = 64;
  localparam int P2_W = 672;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z16] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 160; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z16] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z16] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z16]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z16]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z16]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z16]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z16]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set0_z32;
  localparam int Z = 32;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 704;
  localparam int P1_W = 128;
  localparam int P2_W = 1344;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z32] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 320; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z32] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z32] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z32]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z32]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z32]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z32]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z32]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set0_z64;
  localparam int Z = 64;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1408;
  localparam int P1_W = 256;
  localparam int P2_W = 2688;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z64] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 640; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z64] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z64] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z64]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z64]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z64]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z64]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z64]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set0_z128;
  localparam int Z = 128;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2816;
  localparam int P1_W = 512;
  localparam int P2_W = 5376;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z128] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1280; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z128] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z128] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z128]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z128]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z128]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z128]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z128]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set0_z256;
  localparam int Z = 256;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 5632;
  localparam int P1_W = 1024;
  localparam int P2_W = 10752;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(0, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set0 Z256] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 0; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 2560; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 0; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z256] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set0 Z256] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set0 Z256]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set0 Z256]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set0 Z256]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set0 Z256]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set0 Z256]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z3;
  localparam int Z = 3;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 66;
  localparam int P1_W = 12;
  localparam int P2_W = 126;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z3] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 30; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z3] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z3] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z3]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z3]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z3]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z3]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z3]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z6;
  localparam int Z = 6;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 132;
  localparam int P1_W = 24;
  localparam int P2_W = 252;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z6] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 60; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z6] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z6] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z6]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z6]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z6]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z6]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z6]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z12;
  localparam int Z = 12;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 264;
  localparam int P1_W = 48;
  localparam int P2_W = 504;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z12] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 120; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z12] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z12] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z12]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z12]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z12]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z12]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z12]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z24;
  localparam int Z = 24;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 528;
  localparam int P1_W = 96;
  localparam int P2_W = 1008;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z24] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 240; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z24] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z24] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z24]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z24]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z24]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z24]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z24]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z48;
  localparam int Z = 48;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1056;
  localparam int P1_W = 192;
  localparam int P2_W = 2016;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z48] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 480; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z48] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z48] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z48]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z48]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z48]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z48]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z48]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z96;
  localparam int Z = 96;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2112;
  localparam int P1_W = 384;
  localparam int P2_W = 4032;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z96] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 960; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z96] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z96] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z96]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z96]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z96]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z96]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z96]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z192;
  localparam int Z = 192;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4224;
  localparam int P1_W = 768;
  localparam int P2_W = 8064;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z192] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1920; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z192] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z192] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z192]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z192]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z192]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z192]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z192]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set1_z384;
  localparam int Z = 384;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 8448;
  localparam int P1_W = 1536;
  localparam int P2_W = 16128;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(1, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set1 Z384] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 1; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 3840; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 1; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z384] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set1 Z384] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set1 Z384]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set1 Z384]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set1 Z384]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set1 Z384]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set1 Z384]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set2_z5;
  localparam int Z = 5;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 110;
  localparam int P1_W = 20;
  localparam int P2_W = 210;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set2 Z5] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 50; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 2; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z5] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z5] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set2 Z5]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set2 Z5]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z5]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set2 Z5]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set2 Z5]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set2_z10;
  localparam int Z = 10;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 220;
  localparam int P1_W = 40;
  localparam int P2_W = 420;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set2 Z10] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 100; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 2; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z10] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z10] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set2 Z10]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set2 Z10]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z10]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set2 Z10]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set2 Z10]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set2_z20;
  localparam int Z = 20;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 440;
  localparam int P1_W = 80;
  localparam int P2_W = 840;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set2 Z20] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 200; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 2; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z20] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z20] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set2 Z20]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set2 Z20]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z20]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set2 Z20]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set2 Z20]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set2_z40;
  localparam int Z = 40;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 880;
  localparam int P1_W = 160;
  localparam int P2_W = 1680;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set2 Z40] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 400; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 2; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z40] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z40] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set2 Z40]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set2 Z40]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z40]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set2 Z40]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set2 Z40]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set2_z80;
  localparam int Z = 80;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1760;
  localparam int P1_W = 320;
  localparam int P2_W = 3360;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set2 Z80] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 800; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 2; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z80] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z80] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set2 Z80]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set2 Z80]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z80]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set2 Z80]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set2 Z80]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set2_z160;
  localparam int Z = 160;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3520;
  localparam int P1_W = 640;
  localparam int P2_W = 6720;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set2 Z160] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1600; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 2; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z160] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z160] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set2 Z160]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set2 Z160]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z160]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set2 Z160]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set2 Z160]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set2_z320;
  localparam int Z = 320;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 7040;
  localparam int P1_W = 1280;
  localparam int P2_W = 13440;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(2, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set2 Z320] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 2; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 3200; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 2; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z320] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set2 Z320] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set2 Z320]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set2 Z320]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set2 Z320]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set2 Z320]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set2 Z320]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set3_z7;
  localparam int Z = 7;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 154;
  localparam int P1_W = 28;
  localparam int P2_W = 294;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set3 Z7] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 70; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 3; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z7] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z7] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set3 Z7]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set3 Z7]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z7]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set3 Z7]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set3 Z7]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set3_z14;
  localparam int Z = 14;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 308;
  localparam int P1_W = 56;
  localparam int P2_W = 588;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set3 Z14] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 140; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 3; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z14] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z14] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set3 Z14]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set3 Z14]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z14]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set3 Z14]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set3 Z14]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set3_z28;
  localparam int Z = 28;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 616;
  localparam int P1_W = 112;
  localparam int P2_W = 1176;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set3 Z28] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 280; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 3; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z28] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z28] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set3 Z28]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set3 Z28]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z28]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set3 Z28]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set3 Z28]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set3_z56;
  localparam int Z = 56;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1232;
  localparam int P1_W = 224;
  localparam int P2_W = 2352;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set3 Z56] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 560; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 3; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z56] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z56] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set3 Z56]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set3 Z56]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z56]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set3 Z56]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set3 Z56]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set3_z112;
  localparam int Z = 112;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2464;
  localparam int P1_W = 448;
  localparam int P2_W = 4704;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set3 Z112] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1120; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 3; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z112] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z112] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set3 Z112]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set3 Z112]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z112]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set3 Z112]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set3 Z112]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set3_z224;
  localparam int Z = 224;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4928;
  localparam int P1_W = 896;
  localparam int P2_W = 9408;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(3, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set3 Z224] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 3; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 2240; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 3; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z224] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set3 Z224] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set3 Z224]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set3 Z224]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set3 Z224]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set3 Z224]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set3 Z224]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set4_z9;
  localparam int Z = 9;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 198;
  localparam int P1_W = 36;
  localparam int P2_W = 378;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set4 Z9] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 90; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 4; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z9] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z9] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set4 Z9]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set4 Z9]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z9]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set4 Z9]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set4 Z9]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set4_z18;
  localparam int Z = 18;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 396;
  localparam int P1_W = 72;
  localparam int P2_W = 756;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set4 Z18] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 180; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 4; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z18] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z18] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set4 Z18]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set4 Z18]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z18]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set4 Z18]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set4 Z18]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set4_z36;
  localparam int Z = 36;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 792;
  localparam int P1_W = 144;
  localparam int P2_W = 1512;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set4 Z36] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 360; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 4; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z36] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z36] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set4 Z36]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set4 Z36]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z36]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set4 Z36]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set4 Z36]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set4_z72;
  localparam int Z = 72;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1584;
  localparam int P1_W = 288;
  localparam int P2_W = 3024;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set4 Z72] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 720; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 4; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z72] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z72] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set4 Z72]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set4 Z72]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z72]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set4 Z72]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set4 Z72]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set4_z144;
  localparam int Z = 144;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3168;
  localparam int P1_W = 576;
  localparam int P2_W = 6048;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set4 Z144] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1440; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 4; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z144] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z144] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set4 Z144]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set4 Z144]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z144]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set4 Z144]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set4 Z144]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set4_z288;
  localparam int Z = 288;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 6336;
  localparam int P1_W = 1152;
  localparam int P2_W = 12096;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(4, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set4 Z288] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 4; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 2880; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 4; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z288] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set4 Z288] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set4 Z288]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set4 Z288]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set4 Z288]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set4 Z288]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set4 Z288]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set5_z11;
  localparam int Z = 11;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 242;
  localparam int P1_W = 44;
  localparam int P2_W = 462;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set5 Z11] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 110; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 5; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z11] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z11] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set5 Z11]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set5 Z11]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z11]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set5 Z11]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set5 Z11]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set5_z22;
  localparam int Z = 22;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 484;
  localparam int P1_W = 88;
  localparam int P2_W = 924;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set5 Z22] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 220; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 5; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z22] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z22] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set5 Z22]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set5 Z22]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z22]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set5 Z22]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set5 Z22]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set5_z44;
  localparam int Z = 44;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 968;
  localparam int P1_W = 176;
  localparam int P2_W = 1848;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set5 Z44] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 440; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 5; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z44] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z44] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set5 Z44]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set5 Z44]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z44]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set5 Z44]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set5 Z44]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set5_z88;
  localparam int Z = 88;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1936;
  localparam int P1_W = 352;
  localparam int P2_W = 3696;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set5 Z88] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 880; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 5; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z88] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z88] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set5 Z88]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set5 Z88]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z88]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set5 Z88]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set5 Z88]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set5_z176;
  localparam int Z = 176;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 3872;
  localparam int P1_W = 704;
  localparam int P2_W = 7392;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set5 Z176] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1760; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 5; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z176] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z176] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set5 Z176]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set5 Z176]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z176]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set5 Z176]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set5 Z176]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set5_z352;
  localparam int Z = 352;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 7744;
  localparam int P1_W = 1408;
  localparam int P2_W = 14784;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(5, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set5 Z352] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 5; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 3520; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 5; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z352] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set5 Z352] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set5 Z352]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set5 Z352]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set5 Z352]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set5 Z352]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set5 Z352]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set6_z13;
  localparam int Z = 13;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 286;
  localparam int P1_W = 52;
  localparam int P2_W = 546;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set6 Z13] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 130; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 6; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z13] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z13] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set6 Z13]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set6 Z13]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z13]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set6 Z13]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set6 Z13]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set6_z26;
  localparam int Z = 26;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 572;
  localparam int P1_W = 104;
  localparam int P2_W = 1092;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set6 Z26] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 260; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 6; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z26] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z26] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set6 Z26]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set6 Z26]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z26]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set6 Z26]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set6 Z26]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set6_z52;
  localparam int Z = 52;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1144;
  localparam int P1_W = 208;
  localparam int P2_W = 2184;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set6 Z52] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 520; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 6; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z52] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z52] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set6 Z52]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set6 Z52]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z52]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set6 Z52]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set6 Z52]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set6_z104;
  localparam int Z = 104;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2288;
  localparam int P1_W = 416;
  localparam int P2_W = 4368;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set6 Z104] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1040; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 6; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z104] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z104] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set6 Z104]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set6 Z104]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z104]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set6 Z104]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set6 Z104]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set6_z208;
  localparam int Z = 208;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 4576;
  localparam int P1_W = 832;
  localparam int P2_W = 8736;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(6, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set6 Z208] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 6; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 2080; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 6; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z208] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set6 Z208] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set6 Z208]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set6 Z208]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set6 Z208]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set6 Z208]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set6 Z208]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set7_z15;
  localparam int Z = 15;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 330;
  localparam int P1_W = 60;
  localparam int P2_W = 630;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set7 Z15] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 150; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 7; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z15] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z15] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set7 Z15]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set7 Z15]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z15]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set7 Z15]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set7 Z15]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set7_z30;
  localparam int Z = 30;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 660;
  localparam int P1_W = 120;
  localparam int P2_W = 1260;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set7 Z30] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 300; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 7; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z30] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z30] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set7 Z30]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set7 Z30]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z30]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set7 Z30]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set7 Z30]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set7_z60;
  localparam int Z = 60;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 1320;
  localparam int P1_W = 240;
  localparam int P2_W = 2520;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set7 Z60] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 600; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 7; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z60] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z60] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set7 Z60]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set7 Z60]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z60]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set7 Z60]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set7 Z60]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set7_z120;
  localparam int Z = 120;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 2640;
  localparam int P1_W = 480;
  localparam int P2_W = 5040;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set7 Z120] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 1200; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 7; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z120] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z120] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set7 Z120]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set7 Z120]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z120]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set7 Z120]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set7 Z120]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

module tb_bg2_parity_set7_z240;
  localparam int Z = 240;
  localparam int KB_MAX = 22;
  localparam int MB_MAX = 46;
  localparam int MSG_W = 5280;
  localparam int P1_W = 960;
  localparam int P2_W = 10080;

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

  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);
    integer s;
    begin
      s = shift % Z;
      if (s < 0) s = s + Z;
      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));
    end
  endfunction

  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);
    integer b;
    begin
      for (b = 0; b < Z; b = b + 1)
        get_packed_blk[b] = packed_blk[Z-1-b];
    end
  endfunction

  task automatic check_syndrome(output integer bad_rows);
    logic [Z-1:0] row_sum, cblk;
    integer r, c, sh;
    begin
      bad_rows = 0;
      for (r = 0; r < 42; r = r + 1) begin
        row_sum = '0;
        for (c = 0; c < 10; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, c);
          if (sh >= 0) begin
            cblk = get_packed_blk(msg_in[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 0; c < 4; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p1_out[c*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        for (c = 4; c < 42; c = c + 1) begin
          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift(7, r, 10+c);
          if (sh >= 0) begin
            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);
            row_sum = row_sum ^ rotl_ref(cblk, sh);
          end
        end
        if (row_sum !== '0) begin
          bad_rows = bad_rows + 1;
          $display("  [BG2 set7 Z240] nonzero syndrome row %0d", r);
        end
      end
    end
  endtask

  initial begin
    integer k, bad_rows, wait_cyc;
    logic [MSG_W-1:0] m;

    rst_n = 0; in_valid = 0; out_ready = 0;
    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = 7; msg_in = '0;
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    m = '0;
    for (k = 0; k < 2400; k = k + 97) m[k] = ~m[k];

    @(posedge clk);
    bg_mode = 1; bg2_set_sel = 7; msg_in = m; in_valid = 1;
    wait_cyc = 0;
    while (!in_ready) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z240] timeout waiting for in_ready");
    end
    @(posedge clk);
    in_valid = 0;

    wait_cyc = 0;
    while (!out_valid) begin
      @(posedge clk);
      wait_cyc = wait_cyc + 1;
      if (wait_cyc > 20) $fatal(1, "[BG2 set7 Z240] timeout waiting for out_valid");
    end
    #1;

    if (solve_fail !== 1'b0) $display("FAIL [BG2 set7 Z240]: DUT solve_fail asserted");
    else if (sys_out !== m) $display("FAIL [BG2 set7 Z240]: systematic output mismatch");
    else if (active_kb !== 10 || active_mb !== 42) $display("FAIL [BG2 set7 Z240]: dimensions KB=%0d MB=%0d", active_kb, active_mb);
    else begin
      check_syndrome(bad_rows);
      if (bad_rows != 0) $display("FAIL [BG2 set7 Z240]: H*c^T has %0d nonzero rows", bad_rows);
      else $display("PASS [BG2 set7 Z240]: systematic + independent H*c^T check");
    end

    $finish;
  end
endmodule

