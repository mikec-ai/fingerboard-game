"""Theorem 2 construction re-implemented by the referee from the STATEMENT (parameter schedule
G = kappa = floor(log2(m)/4) per instance, pools reach 4^kappa, exact kappa-chains), using only
foldlib.stamp_plan and foldlib.mono_chains from the claimant.  Returns the program plus, for every
stamp phase, the list of right-arm sites it is supposed to finish."""
import sys, math
sys.path.insert(0, '../fold-compress')
from foldlib import stamp_plan, mono_chains

def theorem_schedule(m):
    G = int(math.floor(math.log2(m) / 4)) if m >= 2 else 0
    return G, G, 4 ** G
def fixed_schedule(G, kappa, thr):
    return lambda m: (G, kappa, thr) if m >= 12 * G else (0, 0, 0)

def t2_program(w, schedule=theorem_schedule, stats=None):
    n = len(w); prog = []; meta = []
    st_ = stats if stats is not None else {}
    for key in ('stamp_phases', 'stamp_turns', 'stamps', 'singles', 'compactions', 'maxdepth', 'instances', 'max_phase_minus_bound'): st_.setdefault(key, 0)
    st_['max_phase_minus_bound'] = -10 ** 9
    def single(site): prog.append([(site, int(w[site - 1]))]); st_['singles'] += 1
    def solve(a, q, m, depth):
        if m <= 0: return
        st_['instances'] += 1; st_['maxdepth'] = max(st_['maxdepth'], depth)
        A = lambda i: a + (i - 1) * q
        G, kappa, thr = schedule(m)
        if G < 2 or kappa < 1:
            for i in range(1, m + 1): single(A(i))
            return
        c = (m + 2) // 2; R = m - c                       # c = ceil((m+1)/2); R <= c-1
        v = lambda d: w[A(c + d) - 1]
        pools = {}; x = 2 * G
        while x + G - 1 <= R:
            pools.setdefault((x % (4 * G), tuple(v(x + t) for t in range(1, G))), []).append(x); x += 2 * G
        done = set()
        for (res, u), X in pools.items():
            while len(X) >= thr:
                inc, dec = mono_chains(X); ch = max([inc, dec], key=len)
                assert len(ch) >= kappa, 'cups-and-caps failed to deliver a kappa-chain'
                ch = ch[:kappa]
                hs, st = stamp_plan(ch, G, G - 1)
                ph = [(A(c), 1)] + [(A(c) + q * h, 1) for h in hs[:st]] + [(A(c) + q * h, int(s)) for h, s in zip(hs[st:], u)]
                st_['max_phase_minus_bound'] = max(st_['max_phase_minus_bound'], len(ph) - (3 * kappa + G + 3 * math.log2(m) + 2))
                meta.append((len(prog), [A(c + xx + t) for xx in ch for t in range(1, G)]))
                prog.append(ph); st_['stamp_phases'] += 1; st_['stamp_turns'] += len(ph); st_['stamps'] += len(ch); st_['compactions'] += st - len(ch)
                for xx in ch:
                    for t in range(1, G): done.add(xx + t)
                S = set(ch); X = [xx for xx in X if xx not in S]
        junk = [0] + list(range(G, 2 * G))
        for d in range(1, R + 1):
            if d % (2 * G) not in junk and d not in done: single(A(c + d))
        for r in junk:
            d0 = r if r >= 1 else 2 * G
            if d0 <= R: solve(A(c + d0), q * 2 * G, (R - d0) // (2 * G) + 1, depth + 1)
        single(A(c))
        solve(a, q, c - 1, depth)
    sys.setrecursionlimit(100000)
    solve(1, 1, n, 0)
    return prog, meta
