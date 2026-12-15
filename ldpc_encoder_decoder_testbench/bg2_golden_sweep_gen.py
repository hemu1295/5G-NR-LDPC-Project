import re
from pathlib import Path

OUT_DIR = Path(__file__).resolve().parent
RTL = OUT_DIR.parent / "ldpc_encoder_rtl_design" / "BG1 encoder"

# BG2 lives inside "BG1 encoder" (team decision, see
# ../memory/bg2_encoder_file_excluded.md and bg1_bg2_no_cross_file_dep.md):
# there is no separate BG2 encoder file in this project.

KB = 10   # BG2_KB
MB = 42   # BG2_MB
KB_MAX = 22  # ldpc_bg1_bg2_ext_p1p2 default KB_MAX (= BG1_KB); bus width stays
MB_MAX = 46  # fixed regardless of mode, BG2 only occupies the low KB*Z/((MB-4)*Z) bits.

# Set membership per TS 38.212 Table 5.3.2-1 -- shared by BG1 and BG2
# (ils_z_ok uses the same ils_z_member table for bg1_ils_sel and bg2_set_sel).
SET_Z = {
    0: [2, 4, 8, 16, 32, 64, 128, 256],
    1: [3, 6, 12, 24, 48, 96, 192, 384],
    2: [5, 10, 20, 40, 80, 160, 320],
    3: [7, 14, 28, 56, 112, 224],
    4: [9, 18, 36, 72, 144, 288],
    5: [11, 22, 44, 88, 176, 352],
    6: [13, 26, 52, 104, 208],
    7: [15, 30, 60, 120, 240],
}

CONFIGS = [(ils, z) for ils in range(8) for z in SET_Z[ils]]
assert len(CONFIGS) == 51, len(CONFIGS)


def parse_roms(path):
    s = Path(path).read_text(encoding="utf-8", errors="ignore")
    roms = {}
    pat = re.compile(
        r'function\s+automatic\s+int\s+signed\s+bg2_h_matrix_rom_shift_(\d)\s*\([^)]*\);(.*?)endfunction',
        re.S
    )
    for m in pat.finditer(s):
        ils = int(m.group(1))
        body = m.group(2)
        rows = {}
        for rm in re.finditer(r'(\d+)\s*:\s*begin.*?endcase\s*end', body, re.S):
            row = int(rm.group(1))
            rb = rm.group(0)
            rows[row] = {
                int(c): int(v)
                for c, v in re.findall(r'(\d+)\s*:\s*s\s*=\s*(-?\d+)', rb)
            }
        roms[ils] = rows
    if len(roms) != 8:
        raise RuntimeError(f"parsed {len(roms)} BG2 ROMs, expected 8")
    return roms


def rotl(x, sh, z, mask):
    sh %= z
    x &= mask
    if sh == 0:
        return x
    return ((x << sh) | (x >> (z - sh))) & mask


def pack_parity(v, z):
    out = 0
    for b in range(z):
        if (v >> b) & 1:
            out |= 1 << (z - 1 - b)
    return out


def unpack_parity(v, z):
    out = 0
    for b in range(z):
        if (v >> (z - 1 - b)) & 1:
            out |= 1 << b
    return out


def make_msg(msg_w):
    # Matches the SV side: logic [W-1:0] m = '0; for (k=0;k<W;k+=97) m[k]=~m[k];
    v = 0
    for k in range(0, msg_w, 97):
        v ^= (1 << k)
    return v


def gaussian_core4(rhs_blocks, coeff_shifts, z):
    mask = (1 << z) - 1
    n = 4 * z
    rows = []
    for r in range(4):
        for t in range(z):
            coeff = 0
            for c in range(4):
                sh = coeff_shifts[r][c]
                if sh >= 0:
                    b = (t - sh) % z
                    coeff ^= 1 << (c * z + b)
            rhs = (rhs_blocks[r] >> t) & 1
            rows.append(coeff | (rhs << n))

    pivot = 0
    for col in range(n):
        bit = 1 << col
        k = None
        for i in range(pivot, n):
            if rows[i] & bit:
                k = i
                break
        if k is None:
            continue
        rows[pivot], rows[k] = rows[k], rows[pivot]
        for i in range(n):
            if i != pivot and (rows[i] & bit):
                rows[i] ^= rows[pivot]
        pivot += 1
        if pivot == n:
            break

    for i in range(pivot, n):
        if (rows[i] & ((1 << n) - 1)) == 0 and ((rows[i] >> n) & 1):
            raise RuntimeError("inconsistent BG2 core-4 system")

    sol = 0
    for i in range(pivot):
        rhs = (rows[i] >> n) & 1
        if rhs:
            rowmask = rows[i] & ((1 << n) - 1)
            col = (rowmask & -rowmask).bit_length() - 1
            sol |= 1 << col

    return [(sol >> (j * z)) & mask for j in range(4)]


def encode(msg_packed, set_idx, z, roms):
    # Same core-4 Gaussian solve + staircase back-substitution as BG1
    # (ldpc_bg2_z384_p1p2 "mirrors ldpc_bg1_z384_p1p2's coeff16 approach"),
    # just against BG2's own Kb/Mb and bg2_h_shift ROM.
    mask = (1 << z) - 1
    sys_packed = msg_packed

    msg = [unpack_parity((msg_packed >> (j * z)) & mask, z) for j in range(KB)]

    def h(row, col):
        return roms[set_idx].get(row, {}).get(col, -1)

    rhs = []
    for r in range(4):
        x = 0
        for c in range(KB):
            sh = h(r, c)
            if sh >= 0:
                x ^= rotl(msg[c], sh, z, mask)
        rhs.append(x)

    coeff = [[h(r, KB + c) for c in range(4)] for r in range(4)]
    p = [0] * MB
    p[:4] = gaussian_core4(rhs, coeff, z)

    for r in range(4, MB):
        x = 0
        for c in range(KB):
            sh = h(r, c)
            if sh >= 0:
                x ^= rotl(msg[c], sh, z, mask)
        for c in range(r):
            sh = h(r, KB + c)
            if sh >= 0:
                x ^= rotl(p[c], sh, z, mask)
        sh = h(r, KB + r)
        if sh >= 0:
            p[r] = rotl(x, (z - (sh % z)) % z, z, mask)
        else:
            p[r] = x

    p1_packed = sum(pack_parity(p[j], z) << (j * z) for j in range(4))
    p2_packed = sum(pack_parity(p[j], z) << ((j - 4) * z) for j in range(4, MB))

    return sys_packed, p1_packed, p2_packed


def hx(v, bits):
    return f"{v:0{(bits + 3) // 4}X}"


def gen_golden_compare_tb(roms):
    out = []
    out.append('`timescale 1ns/1ps\n')
    out.append('')
    out.append('// BG2 golden-vector comparison, swept over all 51 legal (bg2_set_sel, Z)')
    out.append('// pairs per TS 38.212 Table 5.3.2-1 (same set membership table BG1 uses).')
    out.append('// Z is a compile-time module parameter, so each pair gets its own top')
    out.append('// module -- same convention as bg2_directed_tests_tb.sv and the BG1 sweep')
    out.append('// in tb_bg1_golden_compare_fixed.sv. Golden sys/p1/p2 values below were')
    out.append('// produced by bg2_golden_sweep_gen.py (an independent Python re-derivation')
    out.append('// of the RTL\'s core-4 Gaussian solve + staircase back-substitution, parsing')
    out.append('// the bg2_h_matrix_rom_shift_* tables straight out of the RTL source text).')
    out.append('// DUT is ldpc_bg1_bg2_ext_p1p2 in BG2 mode (bg_mode=1); msg_in/sys_out stay')
    out.append('// KB_MAX*Z = 22*Z wide and p2_out stays (MB_MAX-4)*Z = 42*Z wide regardless')
    out.append('// of mode -- BG2 only occupies the low BG2_KB*Z=10*Z / (BG2_MB-4)*Z=38*Z')
    out.append('// bits of those buses, zero above. Run one tb per sim:')
    out.append('//   vsim -c work.tb_bg2_golden_ils0_z2 -do "run -all; quit -f"')
    out.append('')

    for (ils, z) in CONFIGS:
        bus_msg_w = KB_MAX * z
        active_msg_w = KB * z
        p1_w = 4 * z
        bus_p2_w = (MB_MAX - 4) * z

        active_msg = make_msg(active_msg_w)
        sysv, p1, p2 = encode(active_msg, ils, z, roms)
        assert sysv == active_msg

        exp_sys_full = sysv  # zero-extends into bus_msg_w automatically (upper bits unset)
        exp_p2_full = p2     # zero-extends into bus_p2_w automatically

        name = f"tb_bg2_golden_ils{ils}_z{z}"
        out.append(f"module {name};")
        out.append(f"  localparam int Z = {z};")
        out.append(f"  localparam int KB_MAX = {KB_MAX};")
        out.append(f"  localparam int MB_MAX = {MB_MAX};")
        out.append(f"  localparam int MSG_W = {bus_msg_w};")
        out.append(f"  localparam int P1_W = {p1_w};")
        out.append(f"  localparam int P2_W = {bus_p2_w};")
        out.append("")
        out.append(f"  localparam logic [MSG_W-1:0] EXP_SYS = {bus_msg_w}'h{hx(exp_sys_full, bus_msg_w)};")
        out.append(f"  localparam logic [P1_W-1:0]  EXP_P1  = {p1_w}'h{hx(p1, p1_w)};")
        out.append(f"  localparam logic [P2_W-1:0]  EXP_P2  = {bus_p2_w}'h{hx(exp_p2_full, bus_p2_w)};")
        out.append("")
        out.append("  logic clk = 0;")
        out.append("  logic rst_n;")
        out.append("  logic bg_mode;")
        out.append("  logic [2:0] bg1_ils_sel, bg2_set_sel;")
        out.append("  logic in_valid, in_ready, out_valid, out_ready;")
        out.append("  logic [MSG_W-1:0] msg_in, sys_out;")
        out.append("  logic [P1_W-1:0] p1_out;")
        out.append("  logic [P2_W-1:0] p2_out;")
        out.append("  logic [5:0] active_kb, active_mb;")
        out.append("  logic solve_fail;")
        out.append("")
        out.append("  always #5 clk = ~clk;")
        out.append("")
        out.append("  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (")
        out.append("    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),")
        out.append("    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),")
        out.append("    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),")
        out.append("    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),")
        out.append("    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)")
        out.append("  );")
        out.append("")
        out.append("  initial begin")
        out.append("    integer wait_cyc;")
        out.append("")
        out.append("    rst_n = 0; in_valid = 0; out_ready = 0;")
        out.append(f"    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = {ils}; msg_in = '0;")
        out.append("    repeat (5) @(posedge clk);")
        out.append("    rst_n = 1;")
        out.append("    repeat (2) @(posedge clk);")
        out.append("")
        out.append("    msg_in = EXP_SYS;")
        out.append("    @(posedge clk); in_valid = 1;")
        out.append("    wait_cyc = 0;")
        out.append("    while (!in_ready) begin")
        out.append("      @(posedge clk);")
        out.append("      wait_cyc = wait_cyc + 1;")
        out.append(f'      if (wait_cyc > 20) $fatal(1, "[BG2 set{ils} Z{z}] timeout waiting for in_ready");')
        out.append("    end")
        out.append("    @(posedge clk); in_valid = 0;")
        out.append("    wait_cyc = 0;")
        out.append("    while (!out_valid) begin")
        out.append("      @(posedge clk);")
        out.append("      wait_cyc = wait_cyc + 1;")
        out.append(f'      if (wait_cyc > 20) $fatal(1, "[BG2 set{ils} Z{z}] timeout waiting for out_valid");')
        out.append("    end")
        out.append("    #1;")
        out.append("")
        out.append(f'    if (solve_fail) $display("FAIL [BG2 set{ils} Z{z}]: solve_fail asserted");')
        out.append(f'    else if (sys_out !== EXP_SYS) $display("FAIL [BG2 set{ils} Z{z}]: SYS mismatch");')
        out.append(f'    else if (p1_out !== EXP_P1) $display("FAIL [BG2 set{ils} Z{z}]: P1 mismatch");')
        out.append(f'    else if (p2_out !== EXP_P2) $display("FAIL [BG2 set{ils} Z{z}]: P2 mismatch");')
        out.append(f'    else if (active_kb !== {KB} || active_mb !== {MB}) $display("FAIL [BG2 set{ils} Z{z}]: dimensions KB=%0d MB=%0d", active_kb, active_mb);')
        out.append(f'    else $display("PASS [BG2 set{ils} Z{z}]: exact golden-vector match");')
        out.append("")
        out.append("    out_ready = 1;")
        out.append("    @(posedge clk);")
        out.append("    #1;")
        out.append("    out_ready = 0;")
        out.append("")
        out.append("    $finish;")
        out.append("  end")
        out.append("endmodule")
        out.append("")

    return "\n".join(out) + "\n"


def gen_parity_check_tb(roms):
    out = []
    out.append('`timescale 1ns/1ps\n')
    out.append('')
    out.append('// Independent BG2 H*c^T = 0 syndrome check, swept over all 51 legal')
    out.append('// (bg2_set_sel, Z) pairs. Mirrors tb_ldpc_parity_check_bg1_fixed2.sv; see')
    out.append('// that file for the column-layout rationale. DUT is ldpc_bg1_bg2_ext_p1p2')
    out.append('// in BG2 mode. Run one tb per sim:')
    out.append('//   vsim -c work.tb_bg2_parity_set0_z2 -do "run -all; quit -f"')
    out.append('')

    for (ils, z) in CONFIGS:
        bus_msg_w = KB_MAX * z
        active_msg_w = KB * z
        bus_p1_w = 4 * z
        bus_p2_w = (MB_MAX - 4) * z

        name = f"tb_bg2_parity_set{ils}_z{z}"
        out.append(f"module {name};")
        out.append(f"  localparam int Z = {z};")
        out.append(f"  localparam int KB_MAX = {KB_MAX};")
        out.append(f"  localparam int MB_MAX = {MB_MAX};")
        out.append(f"  localparam int MSG_W = {bus_msg_w};")
        out.append(f"  localparam int P1_W = {bus_p1_w};")
        out.append(f"  localparam int P2_W = {bus_p2_w};")
        out.append("")
        out.append("  logic clk = 0;")
        out.append("  logic rst_n;")
        out.append("  logic bg_mode;")
        out.append("  logic [2:0] bg1_ils_sel, bg2_set_sel;")
        out.append("  logic in_valid, in_ready, out_valid, out_ready;")
        out.append("  logic [MSG_W-1:0] msg_in, sys_out;")
        out.append("  logic [P1_W-1:0] p1_out;")
        out.append("  logic [P2_W-1:0] p2_out;")
        out.append("  logic [5:0] active_kb, active_mb;")
        out.append("  logic solve_fail;")
        out.append("")
        out.append("  always #5 clk = ~clk;")
        out.append("")
        out.append("  ldpc_bg1_bg2_ext_p1p2 #(.Z(Z), .KB_MAX(KB_MAX), .MB_MAX(MB_MAX)) dut (")
        out.append("    .clk(clk), .rst_n(rst_n), .bg_mode(bg_mode), .bg1_ils_sel(bg1_ils_sel),")
        out.append("    .bg2_set_sel(bg2_set_sel), .in_valid(in_valid), .in_ready(in_ready),")
        out.append("    .msg_in(msg_in), .out_valid(out_valid), .out_ready(out_ready),")
        out.append("    .sys_out(sys_out), .p1_out(p1_out), .p2_out(p2_out),")
        out.append("    .active_kb(active_kb), .active_mb(active_mb), .solve_fail(solve_fail)")
        out.append("  );")
        out.append("")
        out.append("  function automatic logic [Z-1:0] rotl_ref(input logic [Z-1:0] x, input integer shift);")
        out.append("    integer s;")
        out.append("    begin")
        out.append("      s = shift % Z;")
        out.append("      if (s < 0) s = s + Z;")
        out.append("      rotl_ref = (s == 0) ? x : ((x << s) | (x >> (Z - s)));")
        out.append("    end")
        out.append("  endfunction")
        out.append("")
        out.append("  function automatic logic [Z-1:0] get_packed_blk(input logic [Z-1:0] packed_blk);")
        out.append("    integer b;")
        out.append("    begin")
        out.append("      for (b = 0; b < Z; b = b + 1)")
        out.append("        get_packed_blk[b] = packed_blk[Z-1-b];")
        out.append("    end")
        out.append("  endfunction")
        out.append("")
        out.append("  task automatic check_syndrome(output integer bad_rows);")
        out.append("    logic [Z-1:0] row_sum, cblk;")
        out.append("    integer r, c, sh;")
        out.append("    begin")
        out.append("      bad_rows = 0;")
        out.append(f"      for (r = 0; r < {MB}; r = r + 1) begin")
        out.append("        row_sum = '0;")
        out.append(f"        for (c = 0; c < {KB}; c = c + 1) begin")
        out.append(f"          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift({ils}, r, c);")
        out.append("          if (sh >= 0) begin")
        out.append("            cblk = get_packed_blk(msg_in[c*Z +: Z]);")
        out.append("            row_sum = row_sum ^ rotl_ref(cblk, sh);")
        out.append("          end")
        out.append("        end")
        out.append("        for (c = 0; c < 4; c = c + 1) begin")
        out.append(f"          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift({ils}, r, {KB}+c);")
        out.append("          if (sh >= 0) begin")
        out.append("            cblk = get_packed_blk(p1_out[c*Z +: Z]);")
        out.append("            row_sum = row_sum ^ rotl_ref(cblk, sh);")
        out.append("          end")
        out.append("        end")
        out.append(f"        for (c = 4; c < {MB}; c = c + 1) begin")
        out.append(f"          sh = ldpc_bg2_z384_pkg_Z384_ONLY::bg2_h_shift({ils}, r, {KB}+c);")
        out.append("          if (sh >= 0) begin")
        out.append("            cblk = get_packed_blk(p2_out[(c-4)*Z +: Z]);")
        out.append("            row_sum = row_sum ^ rotl_ref(cblk, sh);")
        out.append("          end")
        out.append("        end")
        out.append("        if (row_sum !== '0) begin")
        out.append("          bad_rows = bad_rows + 1;")
        out.append(f'          $display("  [BG2 set{ils} Z{z}] nonzero syndrome row %0d", r);')
        out.append("        end")
        out.append("      end")
        out.append("    end")
        out.append("  endtask")
        out.append("")
        out.append("  initial begin")
        out.append("    integer k, bad_rows, wait_cyc;")
        out.append("    logic [MSG_W-1:0] m;")
        out.append("")
        out.append("    rst_n = 0; in_valid = 0; out_ready = 0;")
        out.append(f"    bg_mode = 1; bg1_ils_sel = 0; bg2_set_sel = {ils}; msg_in = '0;")
        out.append("    repeat (4) @(posedge clk);")
        out.append("    rst_n = 1;")
        out.append("    @(posedge clk);")
        out.append("")
        out.append("    m = '0;")
        out.append(f"    for (k = 0; k < {active_msg_w}; k = k + 97) m[k] = ~m[k];")
        out.append("")
        out.append("    @(posedge clk);")
        out.append(f"    bg_mode = 1; bg2_set_sel = {ils}; msg_in = m; in_valid = 1;")
        out.append("    wait_cyc = 0;")
        out.append("    while (!in_ready) begin")
        out.append("      @(posedge clk);")
        out.append("      wait_cyc = wait_cyc + 1;")
        out.append(f'      if (wait_cyc > 20) $fatal(1, "[BG2 set{ils} Z{z}] timeout waiting for in_ready");')
        out.append("    end")
        out.append("    @(posedge clk);")
        out.append("    in_valid = 0;")
        out.append("")
        out.append("    wait_cyc = 0;")
        out.append("    while (!out_valid) begin")
        out.append("      @(posedge clk);")
        out.append("      wait_cyc = wait_cyc + 1;")
        out.append(f'      if (wait_cyc > 20) $fatal(1, "[BG2 set{ils} Z{z}] timeout waiting for out_valid");')
        out.append("    end")
        out.append("    #1;")
        out.append("")
        out.append(f'    if (solve_fail !== 1\'b0) $display("FAIL [BG2 set{ils} Z{z}]: DUT solve_fail asserted");')
        out.append(f"    else if (sys_out !== m) $display(\"FAIL [BG2 set{ils} Z{z}]: systematic output mismatch\");")
        out.append(f"    else if (active_kb !== {KB} || active_mb !== {MB}) $display(\"FAIL [BG2 set{ils} Z{z}]: dimensions KB=%0d MB=%0d\", active_kb, active_mb);")
        out.append("    else begin")
        out.append("      check_syndrome(bad_rows);")
        out.append(f'      if (bad_rows != 0) $display("FAIL [BG2 set{ils} Z{z}]: H*c^T has %0d nonzero rows", bad_rows);')
        out.append(f'      else $display("PASS [BG2 set{ils} Z{z}]: systematic + independent H*c^T check");')
        out.append("    end")
        out.append("")
        out.append("    $finish;")
        out.append("  end")
        out.append("endmodule")
        out.append("")

    return "\n".join(out) + "\n"


def gen_vectors_txt(roms):
    lines = []
    for (ils, z) in CONFIGS:
        active_msg_w = KB * z
        msg = make_msg(active_msg_w)
        sysv, p1, p2 = encode(msg, ils, z, roms)
        lines.append(f"SET {ils} Z {z}")
        lines.append(f"SYS {hx(sysv, active_msg_w)}")
        lines.append(f"P1 {hx(p1, 4*z)}")
        lines.append(f"P2 {hx(p2, (MB-4)*z)}")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    roms = parse_roms(RTL)
    print("BG2 ROMs:", {k: sum(len(v) for v in rows.values()) for k, rows in roms.items()})
    print("Configurations:", len(CONFIGS))

    golden_tb = gen_golden_compare_tb(roms)
    parity_tb = gen_parity_check_tb(roms)
    vectors_txt = gen_vectors_txt(roms)

    (OUT_DIR / "tb_bg2_golden_compare.sv").write_text(golden_tb)
    (OUT_DIR / "tb_bg2_parity_check.sv").write_text(parity_tb)
    (OUT_DIR / "bg2_golden_vectors.txt").write_text(vectors_txt)

    print("Wrote tb_bg2_golden_compare.sv")
    print("Wrote tb_bg2_parity_check.sv")
    print("Wrote bg2_golden_vectors.txt")
