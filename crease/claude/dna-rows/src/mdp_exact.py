"""Exact rational solution of the binary window MDP for small w, and exact evaluation of the
paper's LF (w=1) and LF1 (w=2) rules as Markov chains.

For a deterministic stationary policy pi we solve, in exact Fractions,
    h(s) + g = cost(s, pi(s)) + (1/2) sum_c h(next(s, pi(s), c)),   h(s0) = 0,
and then check the optimality inequalities  cost(s,a) + E h(next) >= g + h(s)  for EVERY state and
action.  If they all hold, g is exactly the minimum long-run number of slots per synthesised symbol
over all policies that see the next w symbols of each strand (proof: optional stopping both ways).
"""
from fractions import Fraction as F
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import numpy as np

def model(w):
    N = 1 << w; m = N - 1
    def step(Wx, Wy, act):
        if act == 0:
            a = Wx >> (w - 1); sx = (((Wx << 1) & m) ^ (a * m)) & ~1; fy = Wy ^ (a * m)
            return (1 if a else 2), [(sx | c, fy) for c in (0, 1)]
        b = Wy >> (w - 1); sy = (((Wy << 1) & m) ^ (b * m)) & ~1; fx = Wx ^ (b * m)
        return (1 if b else 2), [(fx, sy | c) for c in (0, 1)]
    return N, step

def float_h(w, iters=100000, tol=1e-13):
    N, step = model(w)
    idx = {(a, b): a * N + b for a in range(N) for b in range(N)}
    nxt = np.zeros((2, N * N, 2), dtype=np.int64); cost = np.zeros((2, N * N))
    for (a, b), s in idx.items():
        for act in (0, 1):
            c, ns = step(a, b, act); cost[act, s] = c; nxt[act, s] = [idx[t] for t in ns]
    h = np.zeros(N * N)
    for _ in range(iters):
        Q = cost + 0.5 * (h[nxt[:, :, 0]] + h[nxt[:, :, 1]]); T = Q.min(axis=0); d = T - h
        if d.max() - d.min() < tol: break
        h = 0.5 * (h + T); h -= h[0]
    return h, Q, idx

def evaluate(w, policy):
    """policy: dict state -> action.  Returns (g, h) exact, by sparse Gaussian elimination."""
    N, step = model(w)
    states = [(a, b) for a in range(N) for b in range(N)]
    # restrict to the states reachable from (0,0) under the policy? No: solve on all states (the
    # equations for transient states are still well-posed when the chain is unichain).
    var = {s: i for i, s in enumerate(states)}; G = len(states)  # column G = g, column G+1 = rhs
    s0 = states[0]; rows = []
    for s in states:
        c, ns = step(s[0], s[1], policy[s]); row = {}
        row[var[s]] = row.get(var[s], F(0)) + 1
        for t in ns: row[var[t]] = row.get(var[t], F(0)) - F(1, 2)
        row[G] = F(1); row[G + 1] = F(c)
        row.pop(var[s0], None)  # h(s0) = 0
        rows.append({k: v for k, v in row.items() if v != 0})
    piv = {}
    for row in rows:
        while True:
            cols = [k for k in row if k <= G and k in piv]
            if not cols: break
            k = cols[0]; f = row[k]; pr = piv[k]
            for kk, vv in pr.items():
                nv = row.get(kk, F(0)) - f * vv
                if nv == 0: row.pop(kk, None)
                else: row[kk] = nv
        lead = [k for k in row if k <= G]
        if not lead:
            if row.get(G + 1, 0) != 0: raise ValueError("inconsistent (multichain?)")
            continue
        k = min(lead); f = row[k]
        piv[k] = {kk: vv / f for kk, vv in row.items()}
    if len(piv) != G: raise ValueError("singular: policy is not unichain")
    sol = {}
    for k in sorted(piv, reverse=True):
        r = piv[k]; val = r.get(G + 1, F(0))
        for kk, vv in r.items():
            if kk != k and kk <= G: val -= vv * sol[kk]
        sol[k] = val
    h = {s: (F(0) if s == s0 else sol[var[s]]) for s in states}
    return sol[G], h

def check_optimal(w, g, h):
    N, step = model(w); worst = None
    for a in range(N):
        for b in range(N):
            for act in (0, 1):
                c, ns = step(a, b, act)
                slack = c + sum(h[t] for t in ns) / 2 - g - h[(a, b)]
                if worst is None or slack < worst: worst = slack
    return worst  # >= 0 means: no window policy beats g

def lf1_policy():
    w = 2; pol = {}
    for Wx in range(4):
        for Wy in range(4):
            a, a2 = Wx >> 1, Wx & 1; b, b2 = Wy >> 1, Wy & 1   # relative to the last symbol
            if a != b: act = 0 if a == 1 else 1                 # exactly one strand can go first
            else:
                ax, ay = (a2 != a), (b2 != b)                   # strand whose next symbol can follow at once
                act = 0 if (ax and not ay) else 1 if (ay and not ax) else 0   # unresolved: x (auxiliary chain)
            pol[(Wx, Wy)] = act
    return pol

if __name__ == "__main__":
    wmax = int(sys.argv[1]) if len(sys.argv) > 1 else 3
    pol = {(a, b): (0 if a >= b else 1) for a in (0, 1) for b in (0, 1)}
    g, h = evaluate(1, pol); print(f"LF  (w=1), exact Markov chain: slots/symbol = {g}  => E[T_LF]/L -> {2*g}   optimality slack {check_optimal(1, g, h)}")
    g, h = evaluate(2, lf1_policy()); sl = check_optimal(2, g, h)
    print(f"LF1 (w=2), exact Markov chain: slots/symbol = {g}  => E[T_LF1]/L -> {2*g}   optimality slack {sl}"
          f"  ({'LF1 is optimal among one-symbol look-ahead policies' if sl >= 0 else 'LF1 is NOT optimal'})")
    for w in range(1, wmax + 1):
        hf, Q, idx = float_h(w)
        pol = {s: (0 if Q[0, i] <= Q[1, i] + 1e-9 else 1) for s, i in idx.items()}
        g, h = evaluate(w, pol); sl = check_optimal(w, g, h)
        print(f"optimal w={w}: tau = {g} = {float(g):.12f}; lim E[T*]/L <= 2 tau = {2*g} = {float(2*g):.12f}; min optimality slack = {sl} ({'EXACT OPTIMUM' if sl >= 0 else 'not verified'})")
