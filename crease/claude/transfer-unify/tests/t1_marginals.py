"""T1. Size-biased truncated translates: exact marginals (Lemma 1 of unified.md).
D subset Z^d, base M, spline order k.  g = k-fold convolution of uniform on {0..M-1}^d.
Rule: P(t) = g(D+t)/|D|, weights w_c = g(c)/g(D+t) on c in D+t.
Claims: (i) sum_t P(t)=1; (ii) E w_c = g(c) exactly; (iii) q = E sum w_c^2 <= ||g||_inf * #{t}/|D|
        <= (k + R/M)^d/|D| for D in [0,R)^d.
Negative control: t uniform over admissible translates (not size-biased) -> E w_c != g(c)."""
import itertools, random
from fractions import Fraction as Fr
from collections import defaultdict

def conv_mask(M, k, d):
    one = {0: Fr(1)}
    for _ in range(k):
        new = defaultdict(Fr)
        for a, pa in one.items():
            for b in range(M):
                new[a + b] += pa * Fr(1, M)
        one = dict(new)
    g = {}
    for c in itertools.product(sorted(one), repeat=d):
        p = Fr(1)
        for x in c: p *= one[x]
        g[c] = p
    return g

def run(D, M, k, d, R):
    g = conv_mask(M, k, d)
    span = range(-R, k * (M - 1) + 1)
    ts = []
    for t in itertools.product(span, repeat=d):
        tot = sum(g.get(tuple(p[i] + t[i] for i in range(d)), Fr(0)) for p in D)
        if tot > 0: ts.append((t, tot))
    L = len(D)
    assert sum(tot for _, tot in ts) == L                       # (i)
    Ew = defaultdict(Fr); Ew_ctrl = defaultdict(Fr); q = Fr(0)
    for t, tot in ts:
        for p in D:
            c = tuple(p[i] + t[i] for i in range(d))
            gc = g.get(c, Fr(0))
            if gc == 0: continue
            w = gc / tot
            Ew[c] += (tot / L) * w
            Ew_ctrl[c] += Fr(1, len(ts)) * w
            q += (tot / L) * w * w
    ok = all(Ew.get(c, Fr(0)) == g[c] for c in g)               # (ii)
    ctrl_bad = any(Ew_ctrl.get(c, Fr(0)) != g[c] for c in g)
    bound1 = max(g.values()) * len(ts) / L
    bound2 = Fr(k * M + R, M) ** d / L
    assert q <= bound1 <= bound2, (q, bound1, bound2)           # (iii)
    if k == 1: assert q == Fr(len(ts), L * M ** d)              # q = |cube - D|/(L M^d) exactly when k=1
    return ok, ctrl_bad, q, bound2

random.seed(1)
n = 0; nctrl = 0; worst = 0
for d in (1, 2):
    for k in (1, 2, 3):
        for M in (2, 3, 5):
            for trial in range(6 if d == 1 else 3):
                R = random.choice([M, 2 * M, max(2, M - 1)])
                cells = list(itertools.product(range(R), repeat=d))
                D = random.sample(cells, random.randint(1, min(len(cells), 6)))
                ok, ctrl_bad, q, b = run(D, M, k, d, R)
                assert ok
                n += 1; nctrl += ctrl_bad
                worst = max(worst, float(q / b))
print(f"T1: {n} cases, E w_c = g(c) exactly in all; control (uniform t) differs from g in {nctrl}/{n}; max q/bound = {worst:.3f}")
