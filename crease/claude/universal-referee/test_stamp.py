# L4 (stamp phase) at parameters where it bites, judged by the infinite-line referee seg()/seg_np().
# Uses foldlib.stamp_plan / mono_chains (the construction), never foldlib.replay / half_phase.
import sys, math, random
sys.path.insert(0, '../fold-compress')
import numpy as np
from foldlib import stamp_plan, mono_chains
from ref import *
random.seed(990311)

def chain(kind, k, G, x1max=50, gmax=40):
    x = 2 * G * random.randint(1, x1max); xs = [x]
    if kind == 'random': gaps = [4 * G * random.randint(1, random.choice([1, 3, gmax])) for _ in range(k - 1)]
    elif kind == 'inc': gaps = sorted(4 * G * random.randint(1, gmax) for _ in range(k - 1))
    elif kind == 'dec': gaps = sorted((4 * G * random.randint(1, gmax) for _ in range(k - 1)), reverse=True)
    elif kind == 'geo-dec': gaps = [4 * G * max(1, int(1.7 ** (k - 2 - i) * random.uniform(1, 2))) for i in range(k - 1)]
    elif kind == 'geo-inc': gaps = [4 * G * max(1, int(1.7 ** i * random.uniform(1, 2))) for i in range(k - 1)]
    elif kind == 'saw': gaps = [4 * G * (1 if i % 4 >= 2 else 2 ** random.randint(5, 14)) for i in range(k - 1)]
    elif kind == 'min': gaps = [4 * G] * (k - 1)
    for g in gaps: xs.append(xs[-1] + g)
    return xs

def proved_bound(xs, G):
    """Referee's bound on the number of compactions (proved in the report): 0 for k <= 2; for nondecreasing
    gaps log2(x1/G)+1; for nonincreasing gaps 2(k-3) + log2(x1/G) + 1 + 2 log2(g1/4G)."""
    k = len(xs); gaps = [b - a for a, b in zip(xs, xs[1:])]
    if k <= 2: return 0
    b = math.log2(xs[0] / G) + 1
    if gaps == sorted(gaps): return b
    return b + 2 * (k - 3) + 2 * math.log2(gaps[0] / (4 * G))

def check_stamp(xs, G, rho, u, slackL=0, slackR=0, np_=False):
    """full-line check: centre c, n chosen so that the reach is exactly xs[-1]+rho on the tighter side."""
    hs, st = stamp_plan(xs, G, rho)
    reach = xs[-1] + rho
    c = reach + 1 + slackL; n = c + reach + slackR
    phase = [(c, 1)] + [(c + h, 1) for h in hs[:st]] + [(c + h, s) for h, s in zip(hs[st:], u)]
    assert all(b > a for a, b in zip([0] + hs, hs)), 'hinges not strictly increasing'
    if np_:
        arr = seg_np(n, [phase]); ink = {j: int(arr[j]) for j in np.nonzero(arr)[0]}
    else:
        ink = seg(n, [phase])
    exp = {}
    for x in xs:
        for t in range(1, rho + 1):
            exp[c + x + t] = u[t - 1]; exp[c + x - t] = -u[t - 1]          # right arm, mirrored complement
            exp[c - x - t] = -u[t - 1]; exp[c - x + t] = u[t - 1]           # the other side of the centre (L1)
    for j, v in ink.items():
        if j in exp: assert v == exp[j], ('arm wrong', j)
        else: assert (j - c) % G == 0, ('off-grid crease', j, c, G)
    assert set(exp) <= set(ink)
    # the reach is sharp: one site less on either side is illegal
    if slackL == 0:
        try: seg(n - 1, [[(H - 1, s) for (H, s) in phase]]) if not np_ else seg_np(n - 1, [[(H - 1, s) for (H, s) in phase]]); raise SystemExit('reach not sharp (left)')
        except Illegal: pass
    return len(phase), st - len(xs), len(ink)

tot = 0; worst = -1e9; worst_sharp = -1e9
for kind in ('random', 'inc', 'dec', 'geo-dec', 'geo-inc', 'saw', 'min'):
    cnt = 0; maxcomp = 0
    for trial in range(60):
        G = random.choice([2, 3, 5, 8, 16, 33]); rho = random.choice([1, G - 1, random.randint(1, G - 1)])
        k = random.choice([1, 2, 3, 7, 14, 20]) if kind.startswith('geo') or kind == 'saw' else random.choice([1, 2, 3, 10, 40, 150])
        if kind == 'saw': k = min(k, 20)
        xs = chain(kind, k, G); u = [random.choice([1, -1]) for _ in range(rho)]
        turns, comp, creased = check_stamp(xs, G, rho, u, slackL=random.choice([0, 0, 5, 1000]), slackR=random.choice([0, 3, 777]), np_=(k * G > 600 and kind in ('random', 'inc', 'dec', 'min')))
        cnt += 1; tot += 1; maxcomp = max(maxcomp, comp / max(k, 1))
        gaps = [b - a for a, b in zip(xs, xs[1:])]
        if gaps == sorted(gaps) or gaps == sorted(gaps, reverse=True):
            R = xs[-1] + rho; n = 2 * R + 1
            worst = max(worst, turns - (3 * k + G + 3 * math.log2(n) + 2))
            sharp = proved_bound(xs, G)
            worst_sharp = max(worst_sharp, comp - sharp)
    print(f'L4 {kind:8s}: {cnt} stamp phases legal on the full line, arms exact (4 copies per centre), every other crease at distance = 0 mod G from c; max compactions/k = {maxcomp:.2f}')
print(f'{tot} phases; turn bound 3k+G+3log2(n)+2 on monotone chains: largest (turns - bound) = {worst:.2f} (must be <= 0); largest (compactions - the referee proved bound) = {worst_sharp:.2f}')
assert worst <= 0 and worst_sharp <= 0

# big single instances
for (k, G, kind) in [(400, 64, 'dec'), (400, 64, 'inc'), (1000, 20, 'random'), (64, 200, 'min')]:
    xs = chain(kind, k, G); u = [random.choice([1, -1]) for _ in range(G - 1)]
    turns, comp, creased = check_stamp(xs, G, G - 1, u, np_=True)
    print(f'L4 big: k={k} G={G} {kind}: n={2 * (xs[-1] + G - 1) + 1}, {turns} turns ({comp} compactions), {creased} sites creased, exact')

# compaction counts: pure arithmetic over many monotone chains, incl. adversarial ones; and non-monotone control
def comps(xs, G): hs, st = stamp_plan(xs, G, 0); return st - len(xs)
worst = -1e9; W = None
for trial in range(40000):
    G = random.choice([1, 2, 7]); k = random.randint(3, 30)
    mode = random.random()
    gaps = [4 * G * int(2 ** random.uniform(0, random.choice([2, 12, 40]))) for _ in range(k - 1)]
    if mode < 0.3: gaps = [4 * G * (2 ** (k - 2 - i)) + 4 * G * random.randint(0, 2) for i in range(k - 1)]
    if mode > 0.9: gaps = [4 * G * (3 ** (k - 2 - i)) for i in range(k - 1)]
    gaps.sort(reverse=random.random() < 0.7)
    x1 = 2 * G * int(2 ** random.uniform(0, 40)); xs = [x1]
    for g in gaps: xs.append(xs[-1] + g)
    cc = comps(xs, G); R = xs[-1] + G - 1
    b1 = 2 * k + 3 * math.log2(R / G + 2) + 1                       # the assert inside foldlib.universal
    b2 = proved_bound(xs, G)
    if cc - b2 > worst: worst, W = cc - b2, (G, xs[:4], k)
    assert cc <= b1 and cc <= b2
print(f'compactions on 40000 monotone chains (heavy-tailed, geometric): always <= foldlib asserted 2k+3log2(R/G+2)+1 and <= the the referee proved bound [inc: log2(x1/G)+1; dec: 2(k-3)+log2(x1/G)+1+2log2(g1/4G)]; least slack to the latter {-worst:.2f}')
G = 1; xs = [2]; 
for i in range(40): xs.append(xs[-1] + (4 if i % 4 >= 2 else 4 * 2 ** 30))
print(f'control, NON-monotone saw chain k=41 with gaps 2^32, 2^32, 4, 4 repeating: {comps(xs, G)} compactions (= {comps(xs, G) / 41:.1f} per centre): monotone gaps are needed for the turn bound, not for correctness')

# invariants (a)-(d) of the proof, checked directly on a dense half-line simulation at every arrival of the stack
def invariants(xs, G):
    hs, st = stamp_plan(xs, G, 0); D = 2 * xs[-1] + 4 * G
    p = np.arange(D + 1, dtype=np.int64); e = 0; i = 0; k = len(xs); X = np.array(xs)
    near = np.zeros(D + 1, dtype=bool)
    def chk(i, e):
        P = xs[i]
        assert e <= P - 2 * G                                                             # (a)
        for j in range(i + 1):
            seg_ = p[xs[j] - G: xs[j] + G + 1] - P
            assert (seg_ == np.arange(-G, G + 1)).all() or (seg_ == -np.arange(-G, G + 1)).all()   # (b)
        inside = np.nonzero((p > P - G) & (p < P + G))[0]
        d = np.abs(inside[:, None] - X[None, :i + 1]).min(axis=1); assert (d < G).all()   # (c)
        if i + 1 < k: assert p[:e + 1].min() >= e and p[:e + 1].max() <= xs[i + 1] - G     # (d)
    chk(0, 0); n_chk = 1
    for h in hs[:st - 1]:
        p = np.where(p < h, 2 * h - p, p); e = h
        if i + 1 < k and 2 * h == xs[i] + xs[i + 1] and p[xs[i]] == xs[i + 1]: i += 1
        chk(i, e); n_chk += 1
    assert i == k - 1
    return n_chk
tot = 0
for trial in range(300):
    G = random.choice([1, 2, 3, 5]); k = random.randint(1, 12)
    tot += invariants(chain(random.choice(['random', 'inc', 'dec', 'saw', 'min']) if k > 1 else 'min', k, G, x1max=30, gmax=12) if True else None, G)
print(f'proof invariants (a)-(d) hold at all {tot} checkpoints (after every compaction and chain hinge) of 300 stamp phases, arbitrary gaps')

# cups and caps
import itertools
def N(k, l):
    if k <= 2 or l <= 2: return min(k, l, 2) if min(k, l) >= 1 else 0
    return N(k - 1, l) + N(k, l - 1) - 1
for trial in range(400):
    X = sorted(random.sample(range(10 ** random.randint(4, 9)), random.randint(1, 3000)))
    if trial % 4 == 0: X = sorted(set(int(2 ** random.uniform(0, 60)) for _ in range(random.randint(1, 3000))))
    inc, dec = mono_chains(X)
    gi = [b - a for a, b in zip(inc, inc[1:])]; gd = [b - a for a, b in zip(dec, dec[1:])]
    assert gi == sorted(gi) and gd == sorted(gd, reverse=True) and set(inc) <= set(X) and set(dec) <= set(X)
    assert len(set(inc)) == len(inc) and len(set(dec)) == len(dec)
    assert len(X) <= 2 or math.comb(len(inc) + len(dec) - 2, len(inc) - 1) >= len(X)
    kk = max(len(inc), len(dec))
    assert len(X) < 4 ** kk
# exhaustive: every subset of {0..13} obeys the binomial bound
for mask in range(1, 1 << 14):
    X = [i for i in range(14) if mask >> i & 1]; inc, dec = mono_chains(X)
    gi = [b - a for a, b in zip(inc, inc[1:])]; gd = [b - a for a, b in zip(dec, dec[1:])]
    assert gi == sorted(gi) and gd == sorted(gd, reverse=True)
    assert len(X) <= 2 or math.comb(len(inc) + len(dec) - 2, len(inc) - 1) >= len(X)
print('cups-and-caps: 400 random sets (uniform and exponential spreads) and all 16383 subsets of {0..13}: chains valid, C(a+b-2,a-1) >= |X|, hence |X| >= 4^k forces a monotone chain of length > k')
# where does the strict rule fail?  not only in the unit roll: stacking alone (rho = 0) already puts old tips on hinges
res = {}
for trial in range(600):
    G = random.choice([2, 3, 5]); k = random.randint(1, 10); xs = chain('random', k, G, x1max=20, gmax=30)
    for rho in (0, 1, 2):
        if rho >= G: continue
        hs, st = stamp_plan(xs, G, rho); reach = xs[-1] + rho; c = reach + 1
        try: seg(2 * reach + 1, [[(c, 1)] + [(c + h, 1) for h in hs]], strict=True); v = 'strict-legal'
        except Illegal: v = 'strict-illegal'
        res[(rho, v)] = res.get((rho, v), 0) + 1
print('strict rule on 600 random chains, by arm length rho:', {f'rho={r} {v}': c_ for (r, v), c_ in sorted(res.items())})
