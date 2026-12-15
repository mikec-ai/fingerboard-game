"""Referee test of the Fourier-decay claim in crease/025/unification.md (Sidon case).
mu_J = uniform measure on the level-J left endpoints X_J(a).  Phases are computed exactly per table entry
(integer arithmetic mod denominators), then summed in floating point, so there is no loss at large frequencies.
Compared quantity: |mu^(xi)| for xi in band j = [3 j Q_j, Q_{j+1}]  versus  P_{j-1}^{-1/2}.
Controls: T == 0 (no translations); margin frequencies k Q_j / C.
"""
import sys, random, itertools, math
import numpy as np
from avoid import sidon

UD = 1 << 24

def bump_sample(rng):
    while True:  # smooth density ~ exp(-1/(x(1-x))) on (0,1)
        x = rng.random()
        if 0 < x < 1 and rng.random() < math.exp(4 - 1 / (x * (1 - x))):
            return x

class Cons:
    def __init__(self, L, t, C, seed, mode='doc'):
        rng = random.Random(seed)
        self.L, self.t, self.C, self.mode = L, t, C, mode
        J = self.J = len(L)
        self.alph, self.N = [], []
        for j in range(J):
            S, n = sidon(math.prod(L[:t[j]]) * L[j]); self.alph.append(S); self.N.append(n)
        self.M = [C * n for n in self.N]
        self.Q = [math.prod(self.M[:j + 1]) for j in range(J)]
        self.P = [math.prod(L[:j + 1]) for j in range(J)]
        self.enc = []
        for j in range(J):
            shape = tuple(L[:t[j]]) + (L[j],)
            vals = self.alph[j][:]; rng.shuffle(vals)
            self.enc.append(np.array(vals, dtype=object).reshape(shape))
        # U[l][i][a] integer numerators over UD, for l > i (0-based)
        self.U = {(l, i): [max(1, int(bump_sample(rng) * UD)) for _ in range(L[i])]
                  for l in range(J) for i in range(l)}

    def muhat(self, xi):
        """xi: python int.  returns mu_J^(xi)."""
        J, L, t, C, Q = self.J, self.L, self.t, self.C, self.Q
        tot = np.zeros(L)
        for l in range(J):
            # symbol phases  xi*C*b/Q_l mod 1, exact
            f = np.vectorize(lambda b: ((xi * C * b) % Q[l]) / Q[l], otypes=[float])(self.enc[l])
            shape = [1] * J
            for ax in range(t[l]): shape[ax] = L[ax]
            shape[l] = L[l]
            tot = tot + f.reshape(shape)
        if self.mode == 'doc':
            for (l, i), tab in self.U.items():
                den = l * Q[l] * UD          # T_l = (1/l) sum_{i<l} U_{l,i}(a_i)  (0-based l = document's j-1)
                g = np.array([((xi * k) % den) / den for k in tab])
                shape = [1] * J; shape[i] = L[i]
                tot = tot + g.reshape(shape)
        return np.exp(-2j * np.pi * tot).mean()

def bands(c, rng, nrand):
    """yield (band j (1-based doc level), kind, xi)."""
    J, Q, C = c.J, c.Q, c.C
    for j in range(1, J - 1):            # doc level j <-> 0-based j-1 ; band [3 j Q_j, Q_{j+1}]
        lo, hi = 3 * j * Q[j - 1], Q[j]
        if lo >= hi: continue
        for _ in range(nrand):
            yield j, 'rand', int(math.exp(rng.uniform(math.log(lo), math.log(hi))))
        for k in (1, 2, 3, 4, 6, 7):     # margin frequencies of the NEXT level and multiples of Q_j
            x = k * Q[j] // C
            if lo <= x <= hi: yield j, 'margin', x
        for k in range(3 * j, 3 * j + 6):
            x = k * Q[j - 1]
            if lo <= x <= hi: yield j, 'multQ', x
            x = k * Q[j - 1] // C + (Q[j - 1] // C) * 0
            if lo <= x <= hi: yield j, 'multQ/C', x

def report(name, L, t, C, seed, nrand):
    rng = random.Random(1000 + seed)
    cd = Cons(L, t, C, seed, 'doc'); c0 = Cons(L, t, C, seed, 'none')
    print(f"\n== {name}: L={L} t={t} C={C} seed={seed} sizes={[len(s) for s in cd.alph]} N={cd.N}")
    print("   log P_j / log Q_j:", [round(math.log(p) / math.log(q), 3) for p, q in zip(cd.P, cd.Q)])
    fr = list(bands(cd, rng, nrand))
    rows = {}
    for j, kind, xi in fr:
        rows.setdefault((j, kind), []).append((xi, abs(cd.muhat(xi)), abs(c0.muhat(xi))))
    pts = []
    for (j, kind), v in sorted(rows.items()):
        pred = cd.P[j - 2] ** -0.5 if j >= 2 else 1.0
        a = np.array([x[1] for x in v]); b = np.array([x[2] for x in v])
        print(f"   band j={j} {kind:8s} n={len(v):4d} xi~[{min(x[0] for x in v):.2e},{max(x[0] for x in v):.2e}] "
              f"P_(j-1)^-1/2={pred:.4f} | doc: median={np.median(a):.4f} max={a.max():.4f} max/pred={a.max() / pred:5.2f}"
              f" | T=0 control: median={np.median(b):.4f} max={b.max():.4f}", flush=True)
        if kind == 'rand':
            pts.append((np.mean([math.log(x[0]) for x in v]), math.log(a.max()), math.log(np.median(a)), math.log(b.max())))
    if len(pts) >= 3:
        x = np.array([p[0] for p in pts])
        for lab, col in (('doc max', 1), ('doc median', 2), ('T=0 max', 3)):
            sl = np.polyfit(x, np.array([p[col] for p in pts]), 1)[0]
            print(f"   fitted exponent of |mu^| vs xi over bands ({lab}): {sl:+.3f}   "
                  f"(prediction for doc: -(1/2) log P/log Q ~ {-0.5 * math.log(cd.P[-2]) / math.log(cd.Q[-2]):+.3f})")

if __name__ == '__main__':
    which = sys.argv[1]
    if which == 'tag':
        for seed in (0, 1):
            report('tagged, 8 levels', (2, 2, 6, 6, 6, 6, 6, 6), (0, 0, 1, 2, 2, 2, 2, 2), 5, seed, 120)
    if which == 'notag':
        for seed in (0, 1):
            report('untagged 13-symbol Bose alphabets', (13,) * 5, (0,) * 5, 5, seed, 120)
    if which == 'tag2':
        report('tagged, C=5, mixed', (3, 3, 4, 8, 8, 8, 8), (0, 0, 1, 1, 1, 2, 2), 5, 0, 120)
    if which == 'C3':
        report('tagged, C=3', (2, 2, 6, 6, 6, 6, 6, 6), (0, 0, 1, 2, 2, 2, 2, 2), 3, 0, 120)
