"""T8. Theorem A with spline order k = 2 in d = 1: the overlapping-range construction still avoids.
Children of a node at integer position a (level units) sit at M*a + c, c in (D+t) cap [0, 2(M-1)], t drawn with
P(t) = g(D+t)/|D|, g = triangle mask; fat cell of a node = [a, a+2].
Check: for every triple of level-n nodes, not all the same node, no x1+x3=2x2 with x_i in the fat cells
(a1+a3-2a2 not in [-4,4]).  D = 2*5*{0,1,3,4} is a 2-cell avoider for 3-APs.
Control: D = 3*{0,1,3,4} is a 1-cell avoider but not a 2-cell avoider (|b1+b3-2b2| >= 3 < 4)."""
import numpy as np
rng = np.random.default_rng(5)

def build(D, M, n, k=2):
    one = np.ones(M) / M; g = one.copy()
    for _ in range(k - 1): g = np.convolve(g, one)
    D = np.array(D); top = len(g) - 1
    ts = np.arange(-D.max(), top - D.min() + 1)
    wt = np.array([g[(D + t)[(D + t >= 0) & (D + t <= top)]].sum() for t in ts]); pb = wt / wt.sum()
    assert abs(wt.sum() - len(D)) < 1e-9
    pos = [0]
    for _ in range(n):
        new = []
        for a in pos:
            t = rng.choice(ts, p=pb)
            new += [M * a + c for c in D + t if 0 <= c <= top]
        pos = new
    return np.array(pos)

def violations(pos, k=2):
    a = np.array(pos); bad = 0
    s = a[:, None] + a[None, :]
    for i, a2 in enumerate(a):
        m = np.abs(s - 2 * a2) <= 2 * k
        m[i, i] = False                      # the triple (node i, node i, node i)
        bad += int(m.sum())
    return bad

for D, name in (([0, 10, 30, 40], "D = 10*{0,1,3,4}"), ([0, 3, 9, 12], "control D = 3*{0,1,3,4} (a 1-cell avoider, not a 2-cell avoider)")):
    tot = 0; nodes = 0
    for rep in range(20):
        p = build(D, 24, 3); nodes += len(p); tot += violations(p)
    print(f"T8 {name}, M=24, k=2, 3 levels, 20 runs: nodes {nodes}, violating triples {tot}")
