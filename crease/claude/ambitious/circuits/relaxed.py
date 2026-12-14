"""E3. A barrier for potential-type lower bounds.

The relaxed game R keeps these TRUE properties of a phase (centre c, turns 0,1,2,...) and forgets
all other geometry:
  P0  turn 0 writes the centre c only, with a free letter
  P1  capacity: turn i >= 1 writes at most 2^(i-1) sites on each arm
  P2  the set written by a turn is symmetric about c and lies within distance min(c-1, n-c)
  P3  all sites written by one turn have the same parity, and their letters ALTERNATE in the order
      of position (this implies: mirror sites get opposite letters)
  P4  the sets written by the turns of one phase are pairwise disjoint, each nonempty
Overwrite rule as in folding: phases in time order, last write wins.
(a) every real phase is an R-phase   -> checked here on random phases with the full-line referee
(b) EVERY word has an R-program of O(log^3 n) turns -> construction below, run and refereed.
So no argument that uses only P0-P4 can prove more than O(log^3 n) for any word.
"""
import sys, os, math, random
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))

def check_phase(n, c, turns):
    """turns: list of dicts site->letter. Raises AssertionError unless P0-P4 hold."""
    R = min(c - 1, n - c)
    assert set(turns[0].keys()) == {c}
    seen = {c}
    for i, T in enumerate(turns[1:], 1):
        assert len(T) > 0
        xs = sorted(T)
        assert all(abs(x - c) <= R and x != c for x in xs)
        assert all((2 * c - x) in T for x in xs)
        assert sum(1 for x in xs if x > c) <= 2 ** (i - 1)
        assert len({x & 1 for x in xs}) == 1
        assert all(T[xs[j]] == -T[xs[j + 1]] for j in range(len(xs) - 1))
        assert not (seen & set(xs)); seen |= set(xs)

def run(n, phases_by_priority):
    """phases_by_priority: highest priority (= last in time) first. Returns word array (0 = blank)."""
    out = np.zeros(n + 1, dtype=np.int8); cost = 0
    for c, turns in phases_by_priority:
        check_phase(n, c, turns); cost += len(turns)
        for T in turns:
            for x, l in T.items():
                if out[x] == 0: out[x] = l
    return out, cost

def real_phase_as_R(n, c, hs, senses):
    """Per-turn write sets of a real fold phase, from a dense full-line simulation (carried rule)."""
    p = np.arange(n + 2, dtype=np.int64); turns = []
    for H, s in zip([c] + hs, senses):
        at = np.nonzero(p[1:n + 1] == H)[0] + 1
        at = at[p[at - 1] != p[at + 1]]
        turns.append({int(a): int(s if p[a - 1] < p[a] else -s) for a in at})
        p = np.where(p < H, 2 * H - p, p)
    return turns

def build(w):
    """w[1..n] in {+1,-1}. Returns R-program (priority order) writing w."""
    n = len(w) - 1; prog = []; stats = dict(fallback=0)
    def single(x): prog.append((x, [{x: int(w[x])}]))
    def solve(a, b):
        m = b - a + 1
        if m <= 0: return
        if m <= 3:
            for x in range(a, b + 1): single(x)
            return
        c = (a + b + 1) // 2
        solve(a, c - 1)                       # higher priority: the whole left part
        single(c)
        arm = b - c
        for par in (1, 2):                    # d = par, par+2, ...
            ds = list(range(par, arm + 1, 2)); N = len(ds)
            if N == 0: continue
            single(c + ds[0])
            Q = 1
            while Q < N: Q *= 2
            q = Q // 2
            while q >= 1:
                new = list(range(q, N, 2 * q))
                if new:
                    X = []
                    for j, t in enumerate(new):
                        if j and w[c + ds[t]] == w[c + ds[new[j - 1]]]: X.append(t - q)   # covered spacer
                        X.append(t)
                    i = 1
                    while 2 ** (i - 1) < len(X): i += 1
                    inX = set(ds[t] for t in X)
                    fill = [d for d in range(1, arm + 1) if d not in inX][: i - 1]
                    if len(fill) < i - 1:
                        stats['fallback'] += 1
                        for t in new: single(c + ds[t])
                    else:
                        turns = [{c: int(w[c])}]
                        for d in fill: turns.append({c + d: int(w[c + d]), c - d: -int(w[c + d])})
                        T = {}; l = int(w[c + ds[X[0]]])
                        for t in X:
                            T[c + ds[t]] = l; l = -l
                        # mirror: alternate across the centre
                        l = -int(w[c + ds[X[0]]])
                        for t in X:
                            T[c - ds[t]] = l; l = -l
                        turns.append(T); prog.append((c, turns))
                q //= 2
    solve(1, n)
    return prog, stats

if __name__ == '__main__':
    rng = random.Random(5); nrng = np.random.default_rng(5)
    # (a) relaxation check
    ph = sites = 0
    for _ in range(20000):
        n = rng.randint(3, 300); c = rng.randint(2, n - 1); R = min(c - 1, n - c)
        k = rng.randint(0, min(R, 9)); hs = sorted(rng.sample(range(c + 1, c + R + 1), k))
        turns = real_phase_as_R(n, c, hs, [rng.choice([1, -1]) for _ in range(k + 1)])
        if any(len(T) == 0 for T in turns): continue      # illegal in folding (turn creases nothing)
        check_phase(n, c, turns); ph += 1; sites += sum(len(T) for T in turns)
    print('(a) %d random real phases (%d written sites) satisfy P0-P4' % (ph, sites))
    # (b) universal polylog upper bound in R
    print('(b) n  word  R-cost  cost/log2(n)^3  fallbacks  [counting bound for real folding (n-1)/log2(3n)]')
    sizes = [100, 1000, 10000, 100000] + ([1000000] if '--long' in sys.argv else [])
    for n in sizes:
        for name in ('random', 'uniform', 'random2'):
            w = np.ones(n + 1, dtype=np.int8)
            if name != 'uniform': w[1:] = nrng.choice([-1, 1], size=n)
            prog, st = build(w)
            out, cost = run(n, prog)
            assert (out[1:] == w[1:]).all()
            print('   ', n, name, cost, round(cost / math.log2(n) ** 3, 3), st['fallback'], ' [%d]' % ((n - 1) / math.log2(3 * n)))
    print('E3 ok: every tested word is written by a refereed R-program of polylog cost')
