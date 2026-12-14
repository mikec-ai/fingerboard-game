"""Item 3: what the exhaustive K-capped tables say.  Reads data/FK_<variant>_K<K>_<n>.bin
(one byte per word; bit i of the index set = site i+1 is V) written by exact_all.sh."""
import os, sys
import numpy as np
here = os.path.dirname(os.path.abspath(__file__)); D = os.path.join(here, 'data')
def load(var, K, n):
    f = os.path.join(D, f'FK_{var}_K{K}_{n}.bin')
    return np.fromfile(f, dtype=np.uint8) if os.path.exists(f) else None
def wstr(v, n): return ''.join('V' if (v >> i) & 1 else 'M' for i in range(n))
def antisym_pairs(v, n):
    """number of pairs i<j, i+j even, with w_i != w_j"""
    w = [(v >> i) & 1 for i in range(n)]
    return sum(1 for i in range(n) for j in range(i + 2, n, 2) if w[i] != w[j])
maxn = max(int(f.split('_')[-1][:-4]) for f in os.listdir(D) if f.startswith('FK_carried_K2_'))
for var in ('carried', 'strict'):
    print(f'\n== {var}: min / mean / max of F_K over all 2^n words; U = F_K(M^n) ==')
    print('  n | ' + ' | '.join(f'K={K if K < 99 else "inf":>3}: min  mean  max   U' for K in (2, 4, 6, 8, 99)))
    for n in range(4, maxn + 1):
        cells = []
        for K in (2, 4, 6, 8, 99):
            a = load(var, K, n)
            cells.append(f'      {a.min():3d} {a.mean():6.3f} {a.max():3d} {a[0]:3d}' if a is not None else ' ' * 24)
        print(f'{n:3d} | ' + ' | '.join(cells))
print('\n== carried: who is hardest, who gains, who loses nothing ==')
for n in range(8, maxn + 1):
    inf = load('carried', 99, n)
    for K in (2, 4, 6, 8):
        a = load('carried', K, n)
        if a is None or inf is None: continue
        hard = np.nonzero(a == a.max())[0]
        unif = {0, (1 << n) - 1, 0x55555555 & ((1 << n) - 1), 0xAAAAAAAA & ((1 << n) - 1)}
        names = 'exactly uniform+pleat classes' if set(hard.tolist()) == unif else f'{len(hard)} words e.g. ' + ', '.join(wstr(int(v), n) for v in hard[:3])
        nogain = int((a == n).sum()); same = int((a == inf).sum())
        easy = np.nonzero(a == a.min())[0]
        print(f'n={n:2d} K={K}: hardest F={a.max()} ({names}); words with F_K = n (no gain over single folds): {nogain}; '
              f'words with F_K = F_inf (cap costs nothing): {same} of {len(a)} ({100 * same / len(a):.1f}%); '
              f'mean F_K/F_inf = {(a / inf).mean():.3f}; easiest F={a.min()} x{len(easy)} e.g. {wstr(int(easy[0]), n)}')
# K = 2 structure
print('\n== K = 2 (one mirror pair per turn): F_2 against the number of antisymmetric pairs ==')
for n in (10, 12, 14):
    a = load('carried', 2, n)
    if a is None: continue
    ap = np.array([antisym_pairs(v, n) for v in range(1 << n)])
    print(f'n={n}: F_2 = n only for words with no antisymmetric same-parity pair: {bool(((a == n) == (ap == 0)).all())};  '
          f'min F_2 = {a.min()} = ceil((n+1)/2) = {-(-(n + 1) // 2)};  corr(F_2, #antisym pairs) = {np.corrcoef(a, ap)[0, 1]:.3f}')
# thickness tables
print('\n== thickness cap T (crease cap off), carried:  min / mean / max, U = uniform ==')
for n in range(6, maxn + 1):
    row = []
    for T in (4, 6, 8, 12, 16):
        f = os.path.join(D, f'FT_carried_T{T}_{n}.bin')
        if os.path.exists(f):
            a = np.fromfile(f, dtype=np.uint8); row.append(f'T={T:2d}: {a.min():2d} {a.mean():6.3f} {a.max():2d} U={a[0]:2d}')
    print(f'{n:3d} | ' + ' | '.join(row))
