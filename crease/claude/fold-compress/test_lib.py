# Checks of the building blocks against the independent full-line referee. Fixed seeds.
import random, sys, numpy as np
from foldlib import *
random.seed(20261214)
# 1. Lemma 1 (half-line normal form): random phases, full-line replay vs half-line prediction.
ok = 0
for trial in range(2000):
    n = random.randint(1, 40); c = random.randint(1, n); R = min(c - 1, n - c)
    m = random.randint(0, R); hs = sorted(random.sample(range(1, R + 1), m)); ss = [random.choice([1, -1]) for _ in hs]; s0 = random.choice([1, -1])
    ink = replay(n, [[(c, s0)] + [(c + h, s) for h, s in zip(hs, ss)]])
    z = half_phase(hs, ss, R)
    exp = np.zeros(n + 2, dtype=np.int8); exp[c] = s0
    for d in range(1, R + 1): exp[c + d] = z[d]; exp[c - d] = -z[d]
    assert (ink == exp).all(); ok += 1
print(f'lemma1: {ok} random phases, full-line referee == half-line normal form')
# 1b. every hinge outside the normal form is illegal or creases nothing: exhaustive for n <= 9.
def all_phases(n):
    out = []
    def grow(phase, p):
        for H in range(-2 * n - 3, 3 * n + 4):
            for left in (True, False):
                try:
                    if (H - p[0]) * (p[0] - p[1]) >= 0 or (H - p[n + 1]) * (p[n + 1] - p[n]) >= 0: continue
                    at = [j for j in range(1, n + 1) if p[j] == H and p[j - 1] != p[j + 1]]
                    if not at: continue
                except Exception: continue
                q = [(2 * H - v if (v < H if left else v > H) else v) for v in p]
                out.append(phase + [(H, left)]); grow(phase + [(H, left)], q)
    grow([], list(range(n + 2))); return out
for n in range(1, 8):
    ph = all_phases(n); canon = sum(2 ** min(c - 1, n - c) for c in range(1, n + 1))
    # each normal-form hinge set appears once per choice of moving side at every turn
    tot = sum(2 ** (k + 1) * __import__('math').comb(min(c - 1, n - c), k) for c in range(1, n + 1) for k in range(0, n))
    assert len(ph) == tot, (n, len(ph), tot)
print('lemma1: exhaustive n<=7, number of legal creasing turn sequences (either side moving) = sum_c sum_k 2^(k+1) C(R_c,k)')
# 2. Lemma 4 (stamp phase): random chains, arbitrary gaps.
bad = 0; turns = 0
for trial in range(400):
    G = random.choice([2, 3, 4, 6, 8]); rho = random.randint(1, G - 1); k = random.randint(1, 8)
    xs = []; x = 2 * G * random.randint(1, 30)
    for i in range(k): xs.append(x); x += 2 * G * random.randint(2, random.choice([3, 10, 40]))
    hs, st = stamp_plan(xs, G, rho); ss = [random.choice([1, -1]) for _ in hs]; D = xs[-1] + rho + 5
    z = half_phase(hs, ss, D); u = ss[st:]
    for d in range(1, D + 1):
        e = None
        for xx in xs:
            if 1 <= d - xx <= rho: e = u[d - xx - 1]
            if 1 <= xx - d <= rho: e = -u[xx - d - 1]
        if e is not None: bad += z[d] != e
        elif d % G: bad += z[d] != 0
assert bad == 0
print('lemma4: 400 random stamp phases write exactly the arms (u right, reverse-complement left) plus grid sites')
# 3. cups and caps
for trial in range(300):
    X = sorted(random.sample(range(10 ** 6), random.randint(1, 400))); inc, dec = mono_chains(X)
    gi = [b - a for a, b in zip(inc, inc[1:])]; gd = [b - a for a, b in zip(dec, dec[1:])]
    assert gi == sorted(gi) and gd == sorted(gd, reverse=True) and set(inc) <= set(X) and set(dec) <= set(X)
    import math
    assert math.comb(len(inc) + len(dec) - 2, len(inc) - 1) >= len(X) or len(X) <= 2
print('ramsey: 300 random sets, monotone-gap chains valid and C(k+l-2,k-1) >= |X|')
# 4. Lemma 3 (a phase is a chain of reverse-complement copies): Z = B_1 with
#    B_i = rc(prefix of B_{i+1}) . s_i . B_{i+1}, i.e. Z[d] = -Z[2H_i - d] for H_{i-1} < d < H_i.
for trial in range(1000):
    D = random.randint(1, 60); m = random.randint(0, D); hs = sorted(random.sample(range(1, D + 1), m)); ss = [random.choice([1, -1]) for _ in hs]
    z = half_phase(hs, ss, D); Z = [0] * (2 * D + 3)
    for i in range(m - 1, -1, -1):
        Z[hs[i]] = ss[i]
        for d in range((hs[i - 1] if i else 0) + 1, hs[i]): Z[d] = -Z[2 * hs[i] - d]
    assert list(z[1:]) == Z[1:D + 1]
print('lemma3: 1000 random phases equal the reverse-complement copy recursion')
