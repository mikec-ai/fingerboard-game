# 1. The three referees agree (verdict and ink) on random phases, legal or not, both variants.
# 2. L1: exhaustive over all turn sequences (any integer hinge, either side) for n <= 8: the set of
#    (legal) phase outcomes equals the normal-form set, for the carried and the strict rule.
# 3. L2: a random program on m sites, dilated by q and embedded at offset a in a longer strip, writes
#    the same word on a, a+q, ... and nothing else; legality is preserved in both directions.
import random, itertools, sys
import numpy as np
from ref import *
random.seed(4242)
agree = legal = 0
for trial in range(6000):
    n = random.randint(1, 12); T = random.randint(1, 5)
    prog = []
    for ph in range(random.randint(1, 2)):
        phase = []; c = random.randint(-1, n + 2)
        for t in range(T):
            if t == 0 or random.random() < 0.3: H = random.randint(-2, n + 3)
            else: H = phase[-1][0] + random.randint(-2, 6)
            phase.append((H, random.choice([1, -1]), random.choice('LR')))
        prog.append(phase)
    for strict in (False, True):
        res = []
        for f in (lambda: literal(n, prog, 4000, strict=strict), lambda: seg(n, prog, strict=strict),
                  lambda: {j: int(v) for j, v in enumerate(seg_np(n, prog, strict=strict)) if v}):
            try: res.append(('ok', sorted(f().items())))
            except Illegal as e: res.append(('illegal', None))
        assert res[0] == res[1] == res[2], (n, prog, strict, res)
        agree += 1; legal += res[0][0] == 'ok'
print(f'referees: literal == seg == seg_np on {agree} random (program, variant) pairs, {legal} of them legal')

def outcomes(n, strict):
    """all outcomes of legal phases, by exhaustive search with the seg referee semantics (re-implemented
    incrementally here on the literal array so the search does not depend on seg())."""
    W = 64 * (n + 4); out = set()
    mat = list(range(-W, n + 2 + W))
    def grow(p, ink, depth):
        out.add(tuple(ink))
        lo, hi = min(p[W:W + n + 2]) - 1, max(p[W:W + n + 2]) + 1
        for H in range(lo, hi + 1):
            cre = []; ok = True
            for i in range(1, len(p) - 1):
                if p[i] == H:
                    if p[i - 1] == p[i + 1]:
                        if strict: ok = False; break
                        continue
                    j = mat[i]
                    if not 1 <= j <= n: ok = False; break
                    cre.append((j, p[i - 1] < p[i]))
            if not ok or not cre: continue
            assert abs(H - p[W]) < W and abs(H - p[W + n + 1]) < W
            for s in (1, -1):
                ink2 = list(ink)
                for j, rising in cre: ink2[j - 1] = s if rising else -s
                for left in (True, False):
                    q = [2 * H - v if ((v < H) if left else (v > H)) else v for v in p]
                    grow(q, ink2, depth + 1)
    grow(mat[:], [0] * n, 0)
    return out
def normal_form(n, strict):
    out = {tuple([0] * n)}
    for c in range(1, n + 1):
        R = min(c - 1, n - c)
        for m in range(R + 1):
            for hs in itertools.combinations(range(1, R + 1), m):
                for ss in itertools.product([1, -1], repeat=m + 1):
                    try: ink = seg(n, [[(c, ss[0])] + [(c + h, s) for h, s in zip(hs, ss[1:])]], strict=strict)
                    except Illegal: continue
                    out.add(tuple(ink.get(j, 0) for j in range(1, n + 1)))
    return out
for n in range(1, 9):
    for strict in (False, True):
        a = outcomes(n, strict); b = normal_form(n, strict)
        assert a == b, (n, strict, len(a), len(b))
    print(f'L1 exhaustive n={n}: phase outcomes over ALL turn sequences == normal-form outcomes (carried {len(normal_form(n, False))}, strict {len(normal_form(n, True))})')

# L1 detail: in the carried variant every increasing hinge list <= R is legal; site c+d gets z, c-d gets -z
for trial in range(3000):
    n = random.randint(1, 60); c = random.randint(1, n); R = min(c - 1, n - c)
    hs = sorted(random.sample(range(1, R + 1), random.randint(0, R))); ss = [random.choice([1, -1]) for _ in hs]
    ink = seg(n, [[(c, 1)] + [(c + h, s) for h, s in zip(hs, ss)]])
    for d in range(1, R + 1): assert ink.get(c + d, 0) == -ink.get(c - d, 0)
    for h in hs: assert ink[c + h] != 0
    if R < max(c - 1, n - c):          # one step beyond the reach is illegal
        try: seg(n, [[(c, 1)] + [(c + h, s) for h, s in zip(hs, ss)] + [(c + R + 1, 1)]]); raise SystemExit('reach not sharp')
        except Illegal: pass
print('L1: 3000 random normal-form phases legal (carried), antisymmetric about c, and hinge R+1 always illegal')

def rand_program(m):
    prog = []
    for _ in range(random.randint(1, 6)):
        c = random.randint(1, m); R = min(c - 1, m - c)
        hs = sorted(random.sample(range(1, R + 1), random.randint(0, R)))
        prog.append([(c, random.choice([1, -1]))] + [(c + h, random.choice([1, -1])) for h in hs])
    return prog
for trial in range(3000):
    m = random.randint(1, 25); q = random.randint(1, 7); a = random.randint(1, 20); pad = random.randint(0, 20)
    n = a + (m - 1) * q + pad
    prog = rand_program(m); base = seg(m, prog)
    dil = [[(a + (H - 1) * q, s) for (H, s) in ph] for ph in prog]
    ink0 = {j: random.choice([1, -1]) for j in range(1, n + 1)}
    ink = seg(n, dil, ink=dict(ink0))
    for j in range(1, n + 1):
        i, r = divmod(j - a, q)
        if r == 0 and 0 <= i < m and (i + 1) in base: assert ink[j] == base[i + 1]
        else: assert ink[j] == ink0[j]
print('L2: 3000 random programs dilated and embedded in a longer pre-inked strip: same word on the progression, every other site untouched')
