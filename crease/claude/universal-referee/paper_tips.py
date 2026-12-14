# Does the paper's own all-layers algorithm (Cardinal et al., Theorem 1, Step 0: fold in half until the
# packet "[xxx]" has length 4, "then mountain-fold three times and obtain [MMM]", unfolding to
# +MMM+VVV+MMM+VVV+...) need a previously folded tip on a fold line?
# Finite strip (their proof speaks of edges), material 0..N, N = 2^k panels, sites 1..N-1, every
# straight layer on the hinge is creased (all-layers), free ends.  After the halvings we search ALL
# continuations of up to `extra` folds (any integer hinge, either side, either sense), with old tips on
# the hinge allowed (carried) or forbidden (strict), for the pattern Step 0 claims.
import itertools, sys
def search(k, extra, strict):
    N = 2 ** k; found = []
    p0 = list(range(N + 1)); ink0 = [0] * (N + 1)
    def fold(p, ink, H, left, s):
        cre = []
        for j in range(1, N):
            if p[j] == H:
                if p[j - 1] == p[j + 1]:
                    if strict: return None
                    continue
                cre.append(j)
        if not cre: return None
        ink = list(ink)
        for j in cre: ink[j] = s if p[j - 1] < p[j] else -s
        return [2 * H - v if ((v < H) if left else (v > H)) else v for v in p], ink
    p, ink = p0, ink0; H = N // 2; w = N // 2
    while w >= 4:                                   # halvings: packet [N - w', N] of length 4 at the end
        p, ink = fold(p, ink, H, True, 1); w //= 2; H += w
    lo = min(p)
    assert max(p) - lo == 4
    def target(ink):                                # blocks of 3 equal signs, alternating between blocks, at sites != 0 mod 4
        s = ink[1]
        return s != 0 and all(ink[j] == (s if (j // 4) % 2 == 0 else -s) for j in range(1, N) if j % 4)
    seen = set()
    def grow(p, ink, d, hist):
        if target(ink): found.append(hist); return
        if d == extra: return
        for H in range(min(p), max(p) + 1):
            for left in (True, False):
                for s in (1, -1):
                    r = fold(p, ink, H, left, s)
                    if r: grow(r[0], r[1], d + 1, hist + [(H - lo, 'L' if left else 'R', s)])
    grow(p, ink, 0, [])
    return found
for k in (3, 4, 5):
    for extra in (3, 4, 5):
        a = search(k, extra, False); b = search(k, extra, True)
        print(f'paper Thm 1 Step 0, N = 2^{k} panels, up to {extra} folds after the halvings: {len(a)} continuations reach +MMM+VVV+... with old tips allowed on the hinge'
              + (f' (e.g. packet hinges {a[0]})' if a else '') + f'; {len(b)} with old tips forbidden')
