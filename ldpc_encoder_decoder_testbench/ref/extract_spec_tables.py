"""Extract TS 38.212 Table 5.3.2-2 (BG1) and 5.3.2-3 (BG2) from the spec PDF into JSON.

usage: extract_spec_tables.py <TS 38.212.pdf> <outdir>
Writes <outdir>/bg1_spec.json and bg2_spec.json ({row: {col: [V for iLS 0..7]}}).
Needs pdftotext (poppler). Pages 22-25 are for release 18.2.0 of the spec.
"""
import re, json, sys, subprocess, os
PDF, SP = sys.argv[1], sys.argv[2]
os.makedirs(SP, exist_ok=True)
for _p in (22, 23, 24, 25):
    subprocess.run(['pdftotext', '-bbox-layout', '-f', str(_p), '-l', str(_p), PDF, f'{SP}/p{_p}.html'], check=True)
wr = re.compile(r'<word xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">([^<]*)</word>')

def load(p):
    return [(float(a),float(b),float(c),float(d),e) for a,b,c,d,e in wr.findall(open(f'{SP}/p{p}.html').read())]

def calib(words):
    """header centers for left/right blocks: (i, j, v0..v7) measured from the header row."""
    js = sorted([w for w in words if w[4]=='j' and w[1] > 95 and w[1] < 140 and (w[3]-w[1]) > 7], key=lambda w: w[0])
    assert len(js) == 2, js
    blocks = []
    for jw in js:
        yj = jw[1]
        iw = [w for w in words if w[4]=='i' and abs(w[1]-yj) < 6 and w[0] < jw[0] and jw[0]-w[0] < 45]
        assert len(iw) == 1, (jw, iw)
        ds = sorted([w for w in words if w[4] in list('01234567') and w[0] > jw[0] and abs(w[1]-(yj+2.5)) < 3.5 and w[0]-jw[0] < 200], key=lambda w: w[0])
        # keep first 8 distinct digits in order 0..7
        seq = []
        for w in ds:
            if len(seq) < 8 and w[4] == str(len(seq)): seq.append(w)
        assert len(seq) == 8, (jw, [(w[4], w[0]) for w in ds])
        cen = lambda w: (w[0]+w[2])/2
        blocks.append(dict(i=cen(iw[0]), j=cen(jw), v=[cen(w) for w in seq], ydig=seq[0][1]))
    return blocks

def bounds(b):
    cs = [b['i'], b['j']] + b['v']
    return [(-1e9 if k==0 else (cs[k-1]+cs[k])/2, 1e9 if k==len(cs)-1 else (cs[k]+cs[k+1])/2) for k in range(len(cs))]

def classify(x, bd):
    for k,(lo,hi) in enumerate(bd):
        if lo <= x < hi: return k
    return None

def parse_table(pages):
    """pages: list of page numbers in order. Returns {row: {col: [8 vals]}} plus diagnostics."""
    streams = {0: {'labels': [], 'lines': []}, 1: {'labels': [], 'lines': []}}
    diag = []
    for p in pages:
        words = load(p)
        cal = calib(words)
        split = (cal[0]['v'][7] + cal[1]['i'])/2
        ylo = cal[0]['ydig'] + 5
        nonnum = [w[1] for w in words if not w[4].isdigit() and w[1] > ylo]
        yhi = min([y for y in nonnum if y > ylo] + [790])
        for bi, b in enumerate(cal):
            bd = bounds(b)
            ws = [w for w in words if ylo < w[1] < yhi and ((w[0]+w[2])/2 < split) == (bi == 0) and w[4].isdigit()]
            labels = sorted([w for w in ws if classify((w[0]+w[2])/2, bd) == 0], key=lambda w: w[1])
            rest = sorted([w for w in ws if classify((w[0]+w[2])/2, bd) != 0], key=lambda w: (w[1], w[0]))
            lines, cur, cy = [], [], None
            for w in rest:
                if cy is None or abs(w[1]-cy) < 3: cur.append(w); cy = w[1] if cy is None else cy
                else: lines.append(cur); cur = [w]; cy = w[1]
            if cur: lines.append(cur)
            streams[bi]['labels'] += [int(w[4]) for w in labels]
            streams[bi]['lines'] += [(p, [(classify((w[0]+w[2])/2, bd), w[4]) for w in sorted(ln, key=lambda t: t[0])]) for ln in lines]
    rows = {}
    for bi in (0, 1):
        labs = iter(streams[bi]['labels']); cur = None; prevj = -1; ngroups = 0
        for p, ln in streams[bi]['lines']:
            cols = [c for c, _ in ln]; txt = [t for _, t in ln]
            if cols != list(range(1, 10)):
                diag.append(f'stream{bi} page{p}: malformed line cols={cols} txt={txt}'); continue
            j = int(txt[0]); vals = [int(t) for t in txt[1:]]
            if cur is None or j <= prevj:
                cur = next(labs, None); ngroups += 1
                if cur is None: diag.append(f'stream{bi}: out of labels at j={j}'); continue
            prevj = j
            if j in rows.get(cur, {}) and rows[cur][j] != vals: diag.append(f'conflict row{cur} col{j}')
            rows.setdefault(cur, {})[j] = vals
        rest = list(labs)
        diag.append(f'stream{bi}: labels={streams[bi]["labels"]} groups={ngroups} unused_labels={rest}')
    return rows, diag

if __name__ == '__main__':
    for name, pages, nrows in (('bg1', [22, 23], 46), ('bg2', [24, 25], 42)):
        rows, diag = parse_table(pages)
        for d in diag: print(name, d)
        missing = sorted(set(range(nrows)) - set(rows))
        print(name, 'rows:', len(rows), 'missing:', missing, 'edges:', sum(len(v) for v in rows.values()))
        json.dump({str(i): {str(j): v for j, v in sorted(r.items())} for i, r in sorted(rows.items())}, open(f'{SP}/{name}_spec.json', 'w'))
