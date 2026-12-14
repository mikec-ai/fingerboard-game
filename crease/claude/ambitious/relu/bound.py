"""E5.  The lattice-growth lower bound for the monotone staircase, replayed on instances.

Theorem P (hand proof in the report).  Take any forest of fold units (abs units, arbitrary hinges)
with threshold taps, U units in all, read out by priority (each unit has its own priority; the
highest-priority unit that jumps at a point decides the direction of the jump there).  If the output
jumps UP at n points and DOWN nowhere, then for every integer L >= 2
        n  <=  U * 2^(L-2) * (2L)^(U/L).
Consequently U >= (1 - o(1)) log2(n)^2 / (4 log2 log2 n).

(a) prints what the inequality gives for a few n, next to m(m+1)/2 and the trivial log2(n+1).
(b) replays the three counting steps of the proof on random feasible priority configurations of
    integer-hinge branches:
      chain   every non-seed site x is the mirror image, about the centre of its dominant unit's
              branch, of a site whose dominant unit has strictly higher priority;
      split   following the chain until the first unit of level <= L gives x = g(y), y in S'_L,
              g a product of reflections of DISTINCT units of level > L;
      count   |S'_L| <= U 2^(L-2),  number of such g  <= prod_j (2 T_j + 1) <= (2L)^(U/L),
              and n <= |S'_L| * #g  with the actual numbers."""
import sys, math, random, itertools
import numpy as np
from weighted import phase_taps

def implied(n):
    """Largest U0 such that every U < U0 violates the inequality for some L (so units >= U0)."""
    m = math.log2(n); U = 1
    while True:
        if all(m <= math.log2(U) + L - 2 + (U / L) * math.log2(2 * L) for L in range(2, int(m) + 3)): return U
        U += 1

def part_a():
    print('E5a  n = 2^m - 1:  trivial log2(n+1)   Theorem P   fold model m(m+1)/2   m^2/(4 log2 m)')
    for m in (8, 16, 32, 64, 128, 256, 1024, 4096):
        print(f'   m={m:5d}   {m:6d}   {implied(2 ** m - 1):9d}   {m * (m + 1) // 2:10d}   {m * m / (4 * math.log2(m)):12.0f}')

def random_config(n, rng):
    """Random branches; claim sites greedily in a random priority order, adding seeds when stuck."""
    units = []                                                       # (branch id, centre, level, vector)
    nb = rng.randint(2, 7)
    for j in range(nb):
        c = rng.randint(2, n - 1); R = min(c - 1, n - c); k = rng.randint(1, min(R, 6))
        ds = sorted(rng.sample(range(1, R + 1), k))
        for i, row in enumerate(phase_taps(n, c, ds)):
            if np.abs(row).any(): units.append((j, c, i + 2, row))
    claimed = {}                                                     # site -> ('seed',) or (unit index, time)
    for j in range(nb): pass
    centres = set(u[1] for u in units)
    for c in centres: claimed[c] = None
    order = []; used = set(); t = 0
    while len(claimed) < n:
        progress = False
        idx = list(range(len(units))); rng.shuffle(idx)
        for u in idx:
            if u in used: continue
            for sg in (1, -1):
                v = sg * units[u][3]
                bad = [x + 1 for x in np.nonzero(v < 0)[0]]
                if all(b in claimed for b in bad):
                    used.add(u); order.append(u); t += 1
                    for x in np.nonzero(v > 0)[0]:
                        if x + 1 not in claimed: claimed[x + 1] = (u, t)
                    progress = True; break
            if progress: break
        if not progress:
            free = [x for x in range(1, n + 1) if x not in claimed]
            claimed[rng.choice(free)] = None                         # one more single unit
    nseeds = sum(1 for v in claimed.values() if v is None)
    U = nseeds - len(centres) + sum(1 for _ in units) + len(centres)   # singles + taps + centre units
    # (units of a branch that never fired still count: they are part of the trunk)
    return units, claimed, U

def part_b(trials=300, seed=7):
    rng = random.Random(seed); checked = 0; worst = 0.0
    for _ in range(trials):
        n = rng.randint(12, 60)
        units, claimed, U = random_config(n, rng)
        for L in range(2, 8):
            images = set(); Sp = set(); isos = set()
            for x in range(1, n + 1):
                y = x; coef = {}; par = 0; last_t = None; seen = set()
                while True:
                    cl = claimed[y]
                    if cl is None: break
                    u, t = cl
                    assert last_t is None or t < last_t            # chain: strictly higher priority (earlier claim)
                    last_t = t
                    j, c, lev, v = units[u]
                    if lev <= L: break                               # first small unit: stop here
                    assert u not in seen; seen.add(u)
                    yp = 2 * c - y
                    assert 1 <= yp <= n and v[yp - 1] == -v[y - 1] != 0
                    coef[j] = coef.get(j, 0) + (1 if par == 0 else -1); par ^= 1
                    y = yp
                Sp.add(y); isos.add((par, tuple(sorted((j, a) for j, a in coef.items() if a))))
            T = {}
            for (j, c, lev, v) in units:
                if lev > L: T[j] = T.get(j, 0) + 1
            prod = 1
            for j in T: prod *= 2 * T[j] + 1
            assert len(isos) <= prod <= (2 * L) ** (U / L) + 1e-9, (len(isos), prod, U, L)
            assert len(Sp) <= U * 2 ** (L - 2)
            assert n <= len(Sp) * len(isos)
            assert n <= U * 2 ** (L - 2) * (2 * L) ** (U / L)
            worst = max(worst, n / (U * 2 ** (L - 2) * (2 * L) ** (U / L)))
            checked += 1
    print(f'E5b  chain / split / count verified on {checked} (configuration, L) pairs; '
          f'largest n / bound seen = {worst:.1e}')

if __name__ == '__main__':
    part_a(); part_b(int(sys.argv[1]) if len(sys.argv) > 1 else 300)
