"""Same-turn pairing check (why autocorrelation sees fold structure).

Claim checked: in one phase with centre c = H_0 and later hinges H_1 < H_2 < ... (model A), let W
be the set of sites creased by one turn at hinge H.  Every site s in W on the right arm (s > c),
other than s = H itself, has a partner s - 2(H_j - c) in W for some earlier hinge j >= 1, and the
partner received the SAME letter.  So a turn that writes L sites produces at least L/2 - 1
equal-letter pairs whose lags lie in the set {2(H_j - c)} of at most (#turns - 1) values.
The check runs random phases through an instrumented copy of the dense referee (carried rule).
"""
import numpy as np

def check(n, c, hs, senses):
    p = np.arange(n + 2, dtype=np.int64); bad = tot = pairs = 0
    for i, H in enumerate([c] + hs):
        at = np.nonzero(p[1:n + 1] == H)[0] + 1
        at = at[p[at - 1] != p[at + 1]]
        letter = {int(a): (senses[i] if p[a - 1] < p[a] else -senses[i]) for a in at}
        for s in letter:
            if s > c and s != H:
                tot += 1
                ok = any((s - 2 * (hj - c)) in letter and letter[s - 2 * (hj - c)] == letter[s] for hj in hs[:i - 1] if hj < H)
                pairs += ok; bad += not ok
        p = np.where(p < H, 2 * H - p, p)
    return tot, bad

rng = np.random.default_rng(7); T = B = 0; phases = 0
for trial in range(20000):
    n = int(rng.integers(8, 400)); c = int(rng.integers(2, n)); reach = min(c - 1, n - c)
    if reach < 2: continue
    t = int(rng.integers(1, min(reach, 10) + 1))
    if rng.random() < 0.5:                      # superdecreasing gaps (full stacking)
        g = [1]; 
        while len(g) < t and sum(g) + sum(g) + 1 <= reach: g.append(sum(g) + 1 + int(rng.integers(0, 3)))
        if sum(g) > reach: g = g[:-1]
        hs = list(c + np.cumsum(g[::-1]))
    else:
        hs = sorted(int(v) for v in rng.choice(np.arange(c + 1, c + reach + 1), size=t, replace=False))
    a, b = check(n, c, [int(h) for h in hs], rng.choice([-1, 1], size=len(hs) + 1))
    T += a; B += b; phases += 1
print('phases %d, right-arm sites written after the centre fold (excluding the hinge site itself): %d, without an equal-letter partner at a lag 2(H_j - c): %d' % (phases, T, B))
