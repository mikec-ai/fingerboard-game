# Analysis of the exhaustive tables data/F_<variant>_<n>.bin (byte v = F of the word whose bit i
# says "site i+1 is V").  Usage: python3 analyze.py [maxn_for_measures=14]
import sys, math, os, numpy as np
from measures import *
NM = int(sys.argv[1]) if len(sys.argv) > 1 else 14
def load(var, n):
    f = f'data/F_{var}_{n}.bin'
    return np.fromfile(f, dtype=np.uint8) if os.path.exists(f) else None
def word(v, n): return ''.join('V' if v >> i & 1 else 'M' for i in range(n))
def rev(v, n): return int(bin(v)[2:].zfill(n)[::-1][:n][::-1].zfill(n)[::-1], 2) if False else sum(((v >> i) & 1) << (n - 1 - i) for i in range(n))
def spearman(a, b):
    ra = np.argsort(np.argsort(a, kind='stable'), kind='stable').astype(float); rb = np.argsort(np.argsort(b, kind='stable'), kind='stable').astype(float)
    # average ranks for ties
    def avg(x, r):
        o = np.argsort(x, kind='stable'); xs = np.asarray(x)[o]; out = np.empty(len(x)); i = 0
        while i < len(xs):
            j = i
            while j + 1 < len(xs) and xs[j + 1] == xs[i]: j += 1
            out[o[i:j + 1]] = (i + j) / 2; i = j + 1
        return out
    ra, rb = avg(a, ra), avg(b, rb)
    return float(np.corrcoef(ra, rb)[0, 1])
print('## 1. Extremes and distribution')
print('n | cap=ceil(lg(n+1)) | counting LB | carried: min #min mean max #max | strict: min mean max #max | max|strict-carried| | hardest words (carried)')
tabs = {}
for n in range(1, 30):
    C = load('carried', n); S = load('strict', n)
    if C is None: break
    tabs[n] = (C, S)
    cap = math.ceil(math.log2(n + 1)); lb = math.floor((n - 1) / math.log2(3 * n)) + 1
    hard = [word(v, n) for v in np.nonzero(C == C.max())[0][:8]]
    srow = f'{S.min()} {S.mean():.3f} {S.max()} {(S == S.max()).sum()} | {int((S.astype(int) - C).max())}' if S is not None else '- | -'
    assert S is None or (S >= C).all()
    print(f'{n} | {cap} | {lb} | {C.min()} {(C == C.min()).sum()} {C.mean():.3f} {C.max()} {(C == C.max()).sum()} | {srow} | {" ".join(hard) if n <= 16 else hard[0][:4] + "..."}')
print()
print('## 2. Symmetries and closure properties (carried unless stated)')
for n, (C, S) in tabs.items():
    if n > 16: continue
    full = (1 << n) - 1; idx = np.arange(1 << n)
    r = np.zeros(1 << n, dtype=np.int64)
    for i in range(n): r |= ((idx >> i) & 1) << (n - 1 - i)
    assert (C[r] == C).all() and (C[idx ^ full] == C).all()
    if S is not None: assert (S[r] == S).all() and (S[idx ^ full] == S).all()
print('F(reverse w) = F(complement w) = F(w): verified for every word, n <= 16, both variants')
for n, (C, S) in tabs.items():
    idx = np.arange(1 << n); tw = sum(1 << i for i in range(0, n, 2))
    assert (C[idx ^ tw] == C).all() and (S is None or (S[idx ^ tw] == S).all())
print(f'pleat twist F(w) = F(w xor MVMV...): verified for every word, n <= {max(tabs)}, both variants')
viol = 0; tight = 0; tot = 0; maxgap = 0
for n in range(2, 15):
    C = tabs[n][0]
    for a in range(1, n):
        b = n - a; A = tabs[a][0]; B = tabs[b][0]; idx = np.arange(1 << n)
        s = A[idx & ((1 << a) - 1)].astype(int) + B[idx >> a]
        viol += int((C > s).sum()); tight += int((C == s).sum()); tot += 1 << n; maxgap = max(maxgap, int((s - C).max()))
print(f'subadditivity F(uv) <= F(u)+F(v): {viol} violations in {tot} (word, split) pairs, n <= 14; equality in {tight}; largest slack {maxgap}')
for var in (0, 1):
    pm = 0; pt = 0; worst = None
    for n in range(2, 17):
        C = tabs[n][var]; A = tabs[n - 1][var]; idx = np.arange(1 << n)
        d = A[idx & ((1 << (n - 1)) - 1)].astype(int) - C
        pm += int((d > 0).sum()); pt += 1 << n
        if d.max() > 0 and (worst is None or d.max() > worst[0]): worst = (int(d.max()), word(int(d.argmax()), n))
    print(f'prefix monotonicity F(w[1..n-1]) <= F(w) ({"strict" if var else "carried"}): violated by {pm} of {pt} words, n <= 16; worst drop {worst}')
for n in (8, 12, 16):
    C = tabs[n][0]; idx = np.arange(1 << n); mx = 0
    for i in range(n): mx = max(mx, int(np.abs(C[idx ^ (1 << i)].astype(int) - C).max()))
    print(f'one-site edit, n={n}: max |F(w) - F(w with one sign flipped)| = {mx}')
for m in range(1, 9):
    if 2 * m not in tabs: break
    C = tabs[m][0]; D = tabs[2 * m][0]; idx = np.arange(1 << m); sq = D[idx | (idx << m)].astype(int)
    print(f'squares |w|={m}: F(ww)-F(w) ranges {int((sq - C).min())}..{int((sq - C).max())}; max F(ww)/F(w) = {float((sq / C).max()):.2f}')
for m in range(1, 9):
    n = 2 * m + 1
    if n not in tabs: break
    C = tabs[m][0]; D = tabs[n][0]; worst = 0; lo = 99
    for u in range(1 << m):
        ru = sum((1 - ((u >> i) & 1)) << (m - 1 - i) for i in range(m))     # reverse complement of u
        for s in (0, 1):
            v = ru | (s << m) | (u << (m + 1)); worst = max(worst, int(D[v]) - 2 * int(C[u])); lo = min(lo, int(D[v]) - int(C[u]))
    print(f'fold closure |u|={m}: F(rc(u) s u) - 2F(u) <= {worst} (Prop 7 says <= 0);  F(rc(u) s u) - F(u) >= {lo}')
print()
print('## 3. Fold complexity against compression measures (carried)')
print('n | Spearman(F, runs) (F, z) (F, z_rc) (F, delta) (F, delta_rc) (F, repair) (F, min over twist of z) (same, z_rc) (same, repair) | same nine for strict')
keep = {}
for n in range(6, NM + 1):
    C, S = tabs[n]; W = [word(v, n) for v in range(1 << n)]
    M = {'runs': [runs(w) for w in W], 'z': [lz77(w) for w in W], 'z_rc': [lz77(w, True) for w in W], 'delta': [delta(w) for w in W], 'delta_rc': [delta_rc(w) for w in W], 'repair': [repair(w) for w in W]}
    keep[n] = (W, M)
    tw = sum(1 << i for i in range(0, n, 2))
    for k in ('z', 'z_rc', 'repair'): M[k + '_tw'] = [min(M[k][v], M[k][v ^ tw]) for v in range(1 << n)]
    print(n, '|', ' '.join(f'{spearman(C, M[k]):+.3f}' for k in M), '|', ' '.join(f'{spearman(S, M[k]):+.3f}' for k in M))
n = NM; C, S = tabs[n]; W, M = keep[n]
print(f'\nn = {n}: mean of each measure by F (carried)')
print('F count runs z z_rc delta repair')
for f in range(int(C.min()), int(C.max()) + 1):
    sel = np.nonzero(C == f)[0]
    print(f, len(sel), ' '.join(f'{np.mean([M[k][i] for i in sel]):.2f}' for k in ('runs', 'z', 'z_rc', 'delta', 'repair')))
print(f'\nn = {n}: largest disagreements')
for k in ('runs', 'z', 'z_rc', 'delta', 'repair'):
    a = np.array(M[k], dtype=float)
    hiF = max(range(1 << n), key=lambda i: (int(C[i]), -a[i])); loF = min(range(1 << n), key=lambda i: (int(C[i]), -a[i]))
    print(f'{k}: hardest-to-fold word with smallest {k}: {W[hiF]} F={C[hiF]} {k}={a[hiF]:.2f};  easiest-to-fold word with largest {k}: {W[loF]} F={C[loF]} {k}={a[loF]:.2f}')
print('\n## 4. Named families, exact F (carried / strict)')
def tm(n): return ''.join('M' if bin(i).count('1') % 2 == 0 else 'V' for i in range(n))
def fib(n):
    a, b = 'M', 'MV'
    while len(b) < n: a, b = b, b + a
    return b[:n]
def pd(n): return ''.join('M' if (len(bin(i)) - len(bin(i).rstrip('0'))) % 2 == 0 else 'V' for i in range(1, n + 1))
def pf(n):
    out = []
    for i in range(1, n + 1):
        while i % 2 == 0: i //= 2
        out.append('M' if i % 4 == 1 else 'V')
    return ''.join(out)
fam = {'uniform M^n': lambda n: 'M' * n, 'pleat (MV)^*': lambda n: ('MV' * n)[:n], 'two runs M^a V^b': lambda n: 'M' * (n // 2) + 'V' * (n - n // 2), 'MMV period 3': lambda n: ('MMV' * n)[:n],
       'Thue-Morse': tm, 'Fibonacci': fib, 'period-doubling': pd, 'paperfolding': pf}
ns = [n for n in tabs]
print('family | ' + ' '.join(str(n) for n in ns))
for name, g in fam.items():
    row = []
    for n in ns:
        v = sum(1 << i for i, ch in enumerate(g(n)) if ch == 'V'); C, S = tabs[n]
        row.append(f'{C[v]}/{S[v] if S is not None else "-"}')
    print(name, '|', ' '.join(row))
