#!/usr/bin/env python3
"""The abstract round game behind both m(m+1)/2's, solved exactly by dynamic programming.

FOLD game (this is exactly `Potential.Phase` of proof-reset/Potential.lean):
    state L = number of wrong sites; a round of cost k >= 1 moves L -> M with
        L - M <= 2^(k-1)      (capacity / doubling law)
        L - M <= M + 1        (pairing / halving law)
MERGE game (sorting networks that are trees of merges, e.g. Batcher):
    state R = number of sorted runs of length n/R; a round of depth k moves R -> R' with
        R' >= R/2             (a merge is two-way: halving law, here true BY DEFINITION of the class)
        n/R' <= 2^k           (an output of a depth-k network depends on <= 2^k inputs, and
                               the median output of a merge depends on every input)
LEVEL game (the common abstraction): levels m, m-1, ..., 1 must each be crossed, one level per
    round at most, and the round that crosses level j costs >= j.   Value = m(m+1)/2.

(cap, lam) game (covers the two lg^2/lglg proofs as well): a round of cost k moves L -> M with
        L - M <= cap(k),   M >= (L - a) / lam.
"""
import math, sys
from functools import lru_cache
from fractions import Fraction

def w(i):                      # weight of proof-reset: (s+1)/2^s on 2^s <= i < 2^(s+1)
    s = i.bit_length() - 1
    return Fraction(s + 1, 2 ** s)
def Phi(n): return sum(w(i) for i in range(1, n + 1))

def fold_game(N):
    """min total cost from L to 0, and number of optimal plays (sequences of (k, M) rounds
    that strictly decrease L; stalling rounds are never optimal)."""
    val = [0] * (N + 1); cnt = [1] + [0] * N
    for L in range(1, N + 1):
        best, c = None, 0
        for M in range(L):
            d = L - M
            if d > M + 1: continue
            k = 1 + (d - 1).bit_length()          # least k with d <= 2^(k-1)
            t = k + val[M]
            if best is None or t < best: best, c = t, cnt[M]
            elif t == best: c += cnt[M]
        val[L], cnt[L] = best, c
    return val, cnt

def merge_game(m):
    """min total depth to go from n = 2^m runs to 1 run."""
    n = 2 ** m
    @lru_cache(None)
    def f(R):
        if R == 1: return 0
        best = None
        for R2 in range((R + 1) // 2, R):         # R' >= R/2
            k = max(1, math.ceil(math.log2(n / R2) - 1e-12))
            t = k + f(R2)
            best = t if best is None else min(best, t)
        return best
    return f(n)

def cap_lam_game(N, cap, lam, a=1):
    """min cost from L=N to 0 when a round of cost k has L-M <= cap(k), M >= (L-a)/lam."""
    val = [0] * (N + 1)
    for L in range(1, N + 1):
        best = None
        lo = max(0, math.ceil(Fraction(L - a, lam)))
        for M in range(lo, L):
            d = L - M; k = 1
            while cap(k) < d: k += 1
            t = k + val[M]
            best = t if best is None else min(best, t)
        val[L] = best if best is not None else 10 ** 9
    return val[N]

def main():
    ok = True
    N = 4095
    val, cnt = fold_game(N)
    # 1. value of the fold game G(n) versus the potential bound ceil(Phi(n)): G >= ceil(Phi) always,
    #    with equality at n = 2^m - 1; G is strictly better at many other n (first at n = 9).
    ph = 0; bad = []; strict = []
    for n in range(1, N + 1):
        ph += w(n); c = math.ceil(ph)
        if val[n] < c: bad.append(n)
        if val[n] > c: strict.append(n)
    print(f"[fold game] G(n) >= ceil(Phi(n)) for all n <= {N}: {not bad};  G > ceil(Phi) at {len(strict)} values, first {strict[:8]}"); ok &= not bad
    print(f"[fold game] max G(n) - ceil(Phi(n)) for n <= {N}: {max(val[n] - math.ceil(Phi(n)) for n in range(1, 600))} (n < 600)")
    for m in range(1, 13):
        n = 2 ** m - 1
        print(f"  n=2^{m}-1={n:5d}  value={val[n]:3d}  m(m+1)/2={m*(m+1)//2:3d}  optimal plays={cnt[n]}")
        ok &= val[n] == m * (m + 1) // 2
    # 2. exact fold counts from the repository (model A, all-layers = some-layers, infinite strip)
    exactA = [1,2,3,4,5,6,6,7,8,9,9,10,10,11,11,12,13,13]          # n = 1..18
    game  = [val[n] for n in range(1, 19)]
    print("[data] n            :", list(range(1, 19)))
    print("[data] exact F(M^n) :", exactA)
    print("[data] fold game    :", game)
    print("[data] geometry - game:", [a - b for a, b in zip(exactA, game)])
    ok &= all(a >= b for a, b in zip(exactA, game))
    # 3. the dual game for merge networks
    for m in range(1, 11):
        v = merge_game(m)
        print(f"[merge game] n=2^{m}: value={v}  m(m+1)/2={m*(m+1)//2}"); ok &= v == m * (m + 1) // 2
    # 4. (cap, lam) games: value ~ sum over rounds of cap^-1(size handled), rounds ~ log_lam n
    print("[cap,lam game] cap(k)=2^(k-1); value at n=2^m-1 versus m^2/(2 lg lam)")
    for lam in (2, 4, 16, 64):
        row = []
        for m in (6, 8, 10, 12):
            v = cap_lam_game(2 ** m - 1, lambda k: 2 ** (k - 1), lam)
            row.append(f"m={m}: {v} (m^2/(2lg lam)={m*m/(2*math.log2(lam)):.1f})")
        print(f"  lam={lam:3d}: " + "; ".join(row))
    # 5. side-by-side small cases: wires n  <->  strip of n panels = n-1 creases
    opt_depth = {1:0,2:1,3:3,4:3,5:5,6:5,7:6,8:6,9:7,10:7,11:8,12:8,13:9,14:9,15:9,16:9,17:10}  # literature (optimal-depth sorting networks)
    shuffle_min = {2:1,4:3,8:7}                                                               # computed by shuffle_min.c
    def batcher(n): return 0 if n <= 1 else batcher((n + 1) // 2) + math.ceil(math.log2(n))   # merge-tree recurrence
    print("[table] n | F(M^(n-1)) exact | fold game G(n-1) | merge-tree depth | optimal depth | shuffle-based min depth")
    for n in range(2, 18):
        print(f"  {n:2d} | {exactA[n-2]:2d} | {val[n-1]:2d} | {batcher(n):2d} | {opt_depth[n]:2d} | {shuffle_min.get(n,'-')}")
    agree = [n for n in range(2, 18) if exactA[n-2] == opt_depth[n]]
    print(f"[table] F(M^(n-1)) == optimal sorting depth only at n in {agree}")
    print("ALL CHECKS PASSED" if ok else "CHECK FAILED"); sys.exit(0 if ok else 1)
main()
