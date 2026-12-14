"""Exact mean fold count under sources, from the exhaustive tables fold-compress/data (n <= 18).

For every n the table gives F(w) for all 2^n words (bit i set = site i+1 is V).  Source
probabilities are computed exactly for all words, so the means are exact expectations, not samples.
  iid(p):        P(w) = p^#V (1-p)^#M
  Markov(e):     stationary symmetric chain, switch probability e;  h = H2(e)
  period-3+flips: MMV repeated, uniform random phase, each sign flipped independently w.p. e; h = H2(e)
C = E[F] * lg(n) / n is the quantity whose limit is claimed to be h.
"""
import numpy as np, math, os, sys
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fold-compress', 'data')
H2 = lambda p: 0.0 if p <= 0 or p >= 1 else -p * math.log2(p) - (1 - p) * math.log2(1 - p)


def tables(n):
    return {v: np.fromfile(os.path.join(D, f'F_{v}_{n}.bin'), dtype=np.uint8)[:1 << n].astype(float) for v in ('carried', 'strict')}


def popcount(a, n):
    c = np.zeros(a.shape, dtype=np.int64)
    for i in range(n): c += (a >> i) & 1
    return c


def probs(n):
    w = np.arange(1 << n, dtype=np.int64)
    ones = popcount(w, n)
    sw = popcount((w ^ (w >> 1)) & ((1 << (n - 1)) - 1), n)
    out = []
    for p in (0.0, 0.02, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5):
        out.append((f'iid p={p}', H2(p), (p ** ones) * ((1 - p) ** (n - ones)) if p > 0 else (ones == 0).astype(float)))
    for e in (0.02, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.7, 0.9, 0.98):
        out.append((f'Markov e={e}', H2(e), 0.5 * e ** sw * (1 - e) ** (n - 1 - sw)))
    for e in (0.0, 0.02, 0.05, 0.1, 0.2, 0.3, 0.5):
        pr = np.zeros(1 << n)
        for ph in range(3):
            base = sum(1 << i for i in range(n) if (i + ph) % 3 == 2)
            d = popcount(w ^ base, n)
            pr += ((e ** d) * ((1 - e) ** (n - d)) if e > 0 else (d == 0).astype(float)) / 3
        out.append((f'period3+flips e={e}', H2(e), pr))
    return out


def spearman(a, b):
    def rank(x):
        x = np.asarray(x); o = np.argsort(x, kind='stable'); r = np.empty(len(x)); i = 0
        while i < len(x):
            j = i
            while j + 1 < len(x) and x[o[j + 1]] == x[o[i]]: j += 1
            r[o[i:j + 1]] = (i + j) / 2; i = j + 1
        return r
    return float(np.corrcoef(rank(a), rank(b))[0, 1])


ns = [10, 14, 18] if '--quick' not in sys.argv else [10, 14]
res = {}
for n in ns:
    T = tables(n)
    for name, h, pr in probs(n):
        assert abs(pr.sum() - 1) < 1e-9, (name, pr.sum())
        res[(name, n)] = (h, float(pr @ T['carried']), float(pr @ T['strict']))
names = [nm for nm, _, _ in probs(4)]
print('source | h | ' + ' | '.join(f'n={n}: E[F] carried, strict, C carried' for n in ns))
for nm in names:
    row = [f'{nm} | {res[(nm, ns[0])][0]:.3f}']
    for n in ns:
        h, c, s = res[(nm, n)]
        row.append(f'{c:.3f}, {s:.3f}, {c * math.log2(n) / n:.3f}')
    print(' | '.join(row))
n = ns[-1]
for fam in ('iid', 'Markov', 'period3'):
    sel = [nm for nm in names if nm.startswith(fam)]
    hs = [res[(nm, n)][0] for nm in sel]; cs = [res[(nm, n)][1] for nm in sel]
    print(f'Spearman(h, E[F] carried) within {fam} family at n={n}: {spearman(hs, cs):+.3f}')
m = [res[(f'Markov e={e}', n)][1] for e in (0.1, 0.9)]
print(f'Twist check: Markov e=0.1 and e=0.9 have equal means ({m[0]:.6f}, {m[1]:.6f})')
assert abs(m[0] - m[1]) < 1e-9
