"""Compare the ROM case tables in the RTL against the extracted spec tables.

usage: check_rom_vs_spec.py <path to 'BG1 encoder'> <dir with bg1_spec.json / bg2_spec.json>
Reports missing, extra, and mismatched entries per iLS set for BG1 and BG2.
"""
import re, json, sys
SP = sys.argv[2]
src = open(sys.argv[1]).read()

def rtl_roms(prefix):
    roms = {}
    for m in re.finditer(r'function automatic int signed\s+(' + prefix + r'_(\d))\s*\(.*?endfunction', src, re.S):
        n = int(m.group(2)); body = m.group(0); d = {}; dup = []
        for rm in re.finditer(r'(\d+)\s*:\s*begin\s*unique0\s*case\s*\(col\)(.*?)endcase\s*end', body, re.S):
            r = int(rm.group(1))
            for cm in re.finditer(r'(\d+)\s*:\s*s\s*=\s*(\d+)\s*;', rm.group(2)):
                c, v = int(cm.group(1)), int(cm.group(2))
                if c in d.get(r, {}): dup.append((n, r, c))
                d.setdefault(r, {})[c] = v
        roms[n] = (d, dup)
    return roms

def compare(name, prefix, spec_file, sets):
    spec = {int(i): {int(j): v for j, v in r.items()} for i, r in json.load(open(spec_file)).items()}
    roms = rtl_roms(prefix)
    print(f'== {name}: RTL ROM sets present: {sorted(roms)}')
    total_bad = 0
    for n in sets:
        if n not in roms: print(f'  set {n}: NOT IN RTL'); continue
        d, dup = roms[n]
        bad = []
        for i, r in spec.items():
            for j, v in r.items():
                got = d.get(i, {}).get(j)
                if got is None: bad.append(('missing_in_rtl', i, j, v[n]))
                elif got != v[n]: bad.append(('value_mismatch', i, j, 'spec', v[n], 'rtl', got))
        for i, r in d.items():
            for j, v in r.items():
                if j not in spec.get(i, {}): bad.append(('extra_in_rtl', i, j, v))
        rtl_edges = sum(len(r) for r in d.values())
        print(f'  set {n}: rtl edges={rtl_edges} spec edges={sum(len(r) for r in spec.values())} dup_entries={dup} mismatches={len(bad)}')
        for b in bad[:12]: print('     ', b)
        total_bad += len(bad) + len(dup)
    print(f'  {name} total problems: {total_bad}')

compare('BG1 (Table 5.3.2-2)', 'h_matrix_rom_shift', f'{SP}/bg1_spec.json', range(8))
compare('BG2 (Table 5.3.2-3)', 'bg2_h_matrix_rom_shift', f'{SP}/bg2_spec.json', range(8))
