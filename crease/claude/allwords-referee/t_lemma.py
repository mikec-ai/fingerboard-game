"""Brute force / random checks of the combinatorial lemmas (Section 3 'one operation',
separation, Section 4 'choosing the offsets').  The inequalities are asserted inside
cube.find_cube and cube.fan; this file drives them over many sets."""
import itertools, random, math
import numpy as np
from cube import find_cube, fan
from packet import tail_ok

rng = random.Random(99)

# 1. exhaustive: every subset of [0,M), one operation step, small parameters
tot = pair = conc = none = 0
for M, C, s, R in ((12, 12, 2, 1), (13, 6, 2, 1), (14, 14, 3, 2), (14, 5, 2, 1), (15, 15, 1.5, 3)):
    for bits in range(1, 1 << M):
        S = np.array([i for i in range(M) if bits >> i & 1])
        log = []
        got = find_cube(S, M, 1, C, s, R, "max", rng, log)     # asserts the tex inequalities
        tot += 1
        if got is None:
            none += 1
        else:
            A, (g,) = got
            assert np.isin(A, S).all() and np.isin(A + g, S).all()
            pair += 1
        conc += sum(1 for r in log if r[0] == "conc")
print(f"one-operation lemma, exhaustive over {tot} sets (M<=15): pairing found in {pair}, no cube (too few points) in {none}, concentration steps {conc}; all asserted inequalities held")

# 2. random sets, deeper cubes, proof-shaped parameters (R=9, C >> 19 s)
cases = 0; fin = []
for N, C, s, R, d, dens in ((200000, 256, 4, 9, 2, .5), (200000, 256, 4, 9, 1, .1), (2000000, 100, 3, 9, 2, .5),
                            (3000000, 128, 4, 9, 3, .9), (500000, 64, 3, 9, 2, .3), (1000000, 400, 5, 9, 2, .5)):
    for rep in range(4):
        kind = rep % 4
        x = np.random.default_rng(rep * 1000 + N % 977)
        if kind == 0:
            S = np.nonzero(x.random(N) < dens)[0]
        elif kind == 1:   # density ramp towards the right end (dense cell at the right -> negative shifts)
            S = np.nonzero(x.random(N) < dens * 2 * (np.arange(N) / N) ** 2)[0]
        elif kind == 2:   # clustered (forces concentrations)
            p = np.full(N, dens / 50); c = x.integers(0, N, 5)
            for cc in c:
                p[max(0, cc - N // 300):cc + N // 300] = min(.95, dens * 1.5)
            S = np.nonzero(x.random(N) < p)[0]
        else:             # arithmetic structure
            S = np.nonzero((np.arange(N) % 7 < 3) & (x.random(N) < dens * 1.6))[0]
        for pick in ("max", "neg", "near", "rand"):
            log = []
            got = find_cube(S, N, d, C, s, R, pick, rng, log)
            cases += 1
            if got is None:
                continue
            A, gaps = got
            # all 2^d |A| addressed indices are distinct members of S
            pts = A.copy()
            for g in gaps:
                pts = np.concatenate([pts, pts + g])
            assert len(np.unique(pts)) == len(pts) == len(A) << d and np.isin(pts, S).all()
            # mass accounting of Section 4 with explicit constants
            m0 = len(S); a0 = math.log2(N / m0)
            c = math.log2(s / (s - 1)) + 2 * math.log2(1 + 2 / C)
            npair = sum(1 for r in log if r[0] == "pair"); nconc = len(log) - npair
            bound = math.log2(m0) - (2 ** d - 1) * (a0 + c) - d * math.log2(C)     # 'refined' bound (no concentration term)
            ok_small = all(r[1] >= C * C for r in log)       # hypothesis M >= C^2 of the rounding
            fin.append((math.log2(len(A)) - bound, nconc, ok_small))
            idx, side = fan(A)
            t = [(2 if side == 1 else 1) + 6 * abs(i - idx[0]) for i in idx]
            assert tail_ok(t)
print(f"random/structured sets: {cases} runs; cubes found {len(fin)}; min over runs of lg|A| - refined lower bound = {min(f[0] for f in fin):.2f} "
      f"(>=0 expected whenever all M>=C^2: violations among those = {sum(1 for f in fin if f[2] and f[0] < 0)}); runs with concentrations: {sum(1 for f in fin if f[1])}")

# 3. fan lemma: exhaustive subsets of [0,17), plus large random sets
cnt = 0
for M in range(1, 18):
    for bits in range(1, 1 << M, 1 if M < 15 else 7):
        A = [i for i in range(M) if bits >> i & 1]
        idx, side = fan(A)                      # asserts: <=3 candidates between accepts, count bound
        t = [(2 if side == 1 else 1) + 6 * abs(i - idx[0]) for i in idx]
        assert tail_ok(t) and set(idx) <= set(A)
        assert all((i < idx[0]) == (side == 1) for i in idx[1:])
        cnt += 1
worst = 9
for k in range(400):
    size = rng.choice([10, 100, 1000, 10000, 100000])
    span = size * rng.choice([2, 10, 1000, 10 ** 6])
    if k % 3 == 0:   # geometric clusters (adversarial for bisection)
        A = sorted({int(span * rng.random() ** 6) for _ in range(size)})
    else:
        A = sorted(rng.sample(range(span), size))
    idx, side = fan(A)
    t = [(2 if side == 1 else 1) + 6 * abs(i - idx[0]) for i in idx]
    assert tail_ok(t)
    worst = min(worst, len(idx) / (1 + math.ceil(math.ceil(math.ceil(math.log2(len(A))) / 2) / 3)))
print(f"fan lemma: {cnt} exhaustive + 400 random sets; offsets always strictly-increasing jumps; min ratio (offsets found)/(1+ceil(ceil(lg|A|/2)/3)) = {worst:.2f}")
