"""E1a. Exact trade-off between fold cost and position-code quality for every word, n <= 18.
Lmin(w) = least L such that all length-L windows of w are distinct (w is then an absolute
position track readable through an L-site window).  F from fold-compress/data (exhaustive).
Bit i of the word index = site i (sign convention irrelevant: Lmin is complement-invariant)."""
import numpy as np, os, sys
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress', 'data')

def lmin_all(n):
    N = 1 << n
    idx = np.arange(N, dtype=np.uint32)
    res = np.full(N, n, dtype=np.uint8)       # L = n always works
    undecided = np.ones(N, dtype=bool)
    for L in range(1, n):
        k = n - L + 1
        if k > (1 << L): continue             # pigeonhole: impossible
        sub = idx[undecided]
        win = np.stack([(sub >> s) & ((1 << L) - 1) for s in range(k)], axis=1)
        win.sort(axis=1)
        ok = (np.diff(win.astype(np.int64), axis=1) != 0).all(axis=1)
        hit = sub[ok]
        res[hit] = L; undecided[hit] = False
    return res

print('n  log2-optimum-L | for each strict fold budget k: best Lmin among words with F<=k')
for n in range(8, 19):
    F = np.fromfile(os.path.join(D, f'F_strict_{n}.bin'), dtype=np.uint8)
    assert len(F) == 1 << n
    Lm = lmin_all(n)
    best = int(Lm.min())
    row = []
    for k in range(1, int(F.max()) + 1):
        m = F <= k
        if not m.any(): continue
        row.append(f'k={k}:{int(Lm[m].min())}')
    fbest = int(F[Lm == best].min())
    print(f'n={n:2d} bestL={best} minF(bestL)={fbest} maxF={int(F.max())} meanF={F.mean():.2f} | ' + ' '.join(row))
