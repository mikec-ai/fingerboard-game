"""E1c. Heuristic search: with a budget of T turns (model A, carried, referee = foldlib.replay),
how short can the window length L be such that all L-windows of the written strip are distinct?
Blank (never creased) sites are allowed as a third symbol.  Result = upper bounds on L (VERIFIED
BY COMPUTATION for the printed programs; not optimal).
usage: encoder_search.py n T iters seed"""
import sys, os, random, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))
from foldlib import replay, Illegal

def lmin_and_dups(ink, n):
    """(Lmin, number of duplicated windows at L = Lmin-1) for ternary word ink[1..n]."""
    w = ink[1:n + 1].astype(np.int64) + 1
    lo, hi = 1, n
    def dups(L):
        k = n - L + 1
        # rolling polynomial hash in base 3 mod 2^61-ish (python ints via object would be slow): use two mod primes
        h = np.zeros(k, dtype=np.uint64)
        for j in range(L):
            h = h * np.uint64(1000003) + w[j:j + k].astype(np.uint64) + np.uint64(7)
        return k - len(np.unique(h))
    while lo < hi:
        mid = (lo + hi) // 2
        if dups(mid) == 0: hi = mid
        else: lo = mid + 1
    return lo, (dups(lo - 1) if lo > 1 else 0)

def phase(c, q, senses):
    j = len(senses) - 1
    return [(c, senses[0])] + [(c + q * (2 ** j - 2 ** (j - i)), senses[i]) for i in range(1, j + 1)]

def rand_phase(n, rng, maxj):
    j = rng.randint(0, maxj)
    q = rng.choice([1, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 13, 16, 17, 19, 23, 32])
    c = rng.randint(1, n)
    return (c, q, tuple(rng.choice([1, -1]) for _ in range(j + 1)))

CAP = int(os.environ.get('CAP', '0'))   # max sites creased by one turn (layer cap K); 0 = no cap
MAXK = [0]
def replay_cap(n, program):
    """foldlib.replay (carried) instrumented with the number of sites creased per turn."""
    ink = np.zeros(n + 2, dtype=np.int8); mk = 0
    for ph in program:
        p = np.arange(n + 2, dtype=np.int64)
        for (H, s) in ph:
            if (H - p[0]) * (p[0] - p[1]) >= 0 or (H - p[n + 1]) * (p[n + 1] - p[n]) >= 0: raise Illegal('ray')
            at = np.nonzero(p[1:n + 1] == H)[0] + 1
            at = at[p[at - 1] != p[at + 1]]
            if len(at) == 0: raise Illegal('nothing')
            if CAP and len(at) > CAP: raise Illegal('cap')
            mk = max(mk, len(at))
            ink[at] = np.where(p[at - 1] < p[at], s, -s)
            p = np.where(p < H, 2 * H - p, p)
    MAXK[0] = mk
    return ink

def evaluate(n, gens):
    prog = [phase(*g) for g in gens]
    try: ink = replay_cap(n, prog)
    except Illegal: return None
    return lmin_and_dups(ink, n) + (int((ink[1:n + 1] == 0).sum()),)

def main():
    n, T, iters, seed = map(int, sys.argv[1:5])
    rng = random.Random(seed); maxj = max(1, n.bit_length() - 2)
    if CAP: maxj = min(maxj, CAP.bit_length())
    gens = []; best = evaluate(n, gens) or (n, 0, n)
    cost = lambda g: sum(len(x[2]) for x in g)
    for it in range(iters):
        g = list(gens); r = rng.random()
        if r < 0.45 or not g: g.insert(rng.randint(0, len(g)), rand_phase(n, rng, maxj))
        elif r < 0.6: g.pop(rng.randrange(len(g)))
        elif r < 0.8:
            i = rng.randrange(len(g)); c, q, s = g[i]; s = list(s); k = rng.randrange(len(s)); s[k] = -s[k]; g[i] = (c, q, tuple(s))
        else:
            i = rng.randrange(len(g)); c, q, s = g[i]; g[i] = (max(1, min(n, c + rng.randint(-3, 3) * q)), q, s)
        while cost(g) > T: g.pop(rng.randrange(len(g)))
        e = evaluate(n, g)
        if e is None: continue
        if e[:2] <= best[:2]: gens, best = g, e
    prog = [phase(*g) for g in gens]; ink = replay_cap(n, prog)
    assert (ink == replay(n, prog)).all()          # independent referee agrees
    if os.environ.get('DUMP'): np.save(os.environ['DUMP'], ink[1:n + 1])
    print(f'n={n} cap={CAP or None} maxK={MAXK[0]} T<={T} used={cost(gens)} phases={len(gens)} Lmin={best[0]} blanks={best[2]} log2n={np.log2(n):.1f} seed={seed}', flush=True)

main()
