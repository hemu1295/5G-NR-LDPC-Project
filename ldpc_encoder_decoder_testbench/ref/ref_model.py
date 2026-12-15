"""Python port of the RTL encode algorithm (coeff16 core solve + staircase) for every legal
(base graph, iLS, Z), checking every parity equation H*c = 0, plus a check that the RTL's
packed rotl (384-bit container, width = Z) matches the spec rotation.

usage: ref_model.py <dir with bg1_spec.json / bg2_spec.json>
"""
import json, random, sys
SP = sys.argv[1] if len(sys.argv) > 1 else '.'
SETS = {0:[2,4,8,16,32,64,128,256],1:[3,6,12,24,48,96,192,384],2:[5,10,20,40,80,160,320],3:[7,14,28,56,112,224],
        4:[9,18,36,72,144,288],5:[11,22,44,88,176,352],6:[13,26,52,104,208],7:[15,30,60,120,240]}
def load(name): return {int(i):{int(j):v for j,v in r.items()} for i,r in json.load(open(f'{SP}/{name}_spec.json')).items()}
def rot(x,P,Z):            # spec I(P) applied to a block: y[i] = x[(i+P) % Z]
    P %= Z; m=(1<<Z)-1
    return x if P==0 else ((x>>P)|(x<<(Z-P)))&m
class Fail(Exception): pass
def xor_mono(r,s):          # coeff16_xor_mono: toggle, 16-term budget
    if s in r: r.remove(s)
    else:
        if len(r)>=16: raise Fail('coeff16 overflow')
        r.add(s)
def shiftp(p,d,Z): return {(s+d)%Z for s in p}
def encode_rtl(tab,ils,Z,Kb,Mb,u):
    sh=lambda r,c: (tab[r][c][ils] if c in tab.get(r,{}) else None)
    def A(r):
        x=0
        for c in range(Kb):
            s=sh(r,c)
            if s is not None: x^=rot(u[c],s,Z)
        return x
    C=[[({sh(i,Kb+j)%Z} if sh(i,Kb+j) is not None else set()) for j in range(4)] for i in range(4)]
    rhs=[A(i) for i in range(4)]
    for j in range(4):
        piv=next((i for i in range(j,4) if len(C[i][j])==1),None)
        if piv is None: raise Fail('no monomial pivot (singular core)')
        if piv!=j: C[j],C[piv]=C[piv],C[j]; rhs[j],rhs[piv]=rhs[piv],rhs[j]
        pivsh=next(iter(C[j][j])); norm=(Z-pivsh%Z)%Z
        C[j]=[shiftp(c,norm,Z) for c in C[j]]; rhs[j]=rot(rhs[j],norm,Z)
        for i in range(4):
            if i==j or not C[i][j]: continue
            factor=set(C[i][j])
            y=0
            for s in factor: y^=rot(rhs[j],s,Z)
            rhs[i]^=y
            for k in range(4):
                prod=set()
                for m in factor:
                    for t in shiftp(C[j][k],m,Z): xor_mono(prod,t)
                for t in prod: xor_mono(C[i][k],t)
    p=rhs[:]
    for r in range(4,Mb):
        x=A(r)
        for c in range(r):
            s=sh(r,Kb+c)
            if s is not None: x^=rot(p[c],s,Z)
        s=sh(r,Kb+r)
        p.append(rot(x,(Z-s%Z)%Z,Z) if s is not None else x)
    return p
def check(tab,ils,Z,Kb,Mb,u,p):
    blocks=list(u)+p
    for r in range(Mb):
        acc=0
        for c,v in tab.get(r,{}).items(): acc^=rot(blocks[c],v[ils],Z)
        if acc: return False
    return True
def run(name,tab,Kb,Mb,trials=3):
    bad=[]; n=0
    for ils,zs in SETS.items():
        for Z in zs:
            for t in range(trials):
                u=[random.getrandbits(Z) for _ in range(Kb)]
                if t==0: u=[(1<<Z)-1]*Kb
                n+=1
                try:
                    p=encode_rtl(tab,ils,Z,Kb,Mb,u)
                    if not check(tab,ils,Z,Kb,Mb,u,p): bad.append((ils,Z,'H*c != 0'))
                except Fail as e: bad.append((ils,Z,str(e)))
    print(f'{name}: {n} encodes over {sum(len(z) for z in SETS.values())} (ILS,Z) configs -> failures: {len(bad)}')
    for b in bad[:15]: print('   ',b)
    return bad
def main():
    random.seed(1)
    b1=run('BG1',load('bg1'),22,46); b2=run('BG2',load('bg2'),10,42)
    # RTL packed-domain rotl (384-bit container) vs spec-native rotation under the Z-1-b packing reversal
    def rotl_rtl(x,sh,width):
        s=sh%width; M=(1<<384)-1
        return x if s==0 else ((x<<s)|(x>>(width-s)))&M
    def brev(x,Z): return int(format(x,f'0{Z}b')[::-1],2) if Z>0 else 0
    zs=sorted({z for v in SETS.values() for z in v}); bad=0
    for Z in zs:
        for _ in range(40):
            v=random.getrandbits(Z); s=random.randrange(0,2*Z+3)
            out=rotl_rtl(v,s,Z)&((1<<Z)-1)
            if brev(out,Z)!=rot(brev(v,Z),s,Z): bad+=1
    print(f'packed rotl(384-bit container, width=Z) vs spec rotation: {len(zs)} widths x40 samples -> mismatches: {bad}')


if __name__ == '__main__':
    main()
