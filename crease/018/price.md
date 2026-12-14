---
type: Research Note
title: Study 018 · Exact maximum of the dyadic price
generated:
  by: openai/codex
  at: '2026-12-14T17:04:33.458Z'
superbee_updated_by: openai/codex
---
# Exact maximum of the dyadic price

**Verdict.** The price integral and the factor 1.8 in [the strict all-word draft](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/all-words.tex) survive a separate discrete argument. The same policy gives an upper coefficient **1.781494149**, conditional on the construction and survival lemmas. This is the supremum of the draft's continuous price estimate rounded up, not a lower bound on the compiler or the optimal fold count. No planner was changed.

[Signals result](../signals/all.md) · [Earlier interpolation argument](../signals/all/review.md) · [Exploration policy](../exploration.md)

## Attack 1 · Can a batch straddling a price jump underpay?

Fix a lane of N positions. Let P be the common positive integer budget, k = floor(lg P), z = P/2ᵏ in [1,2), lg base two. Extend d(j) = floor(lg(P/lg(N/j))) to all ranks 1 ≤ j ≤ N/2, allowing negative values there for the estimate only. Work in units of 1/P turns.

At m remaining requests a batch of r offsets covers b = r·2^d(m) fresh sites. Charge them ranks m, m−1,…,m−b+1. The next batch begins at m−b, hence no rank recurs. Their actual per-site cost is (1+(d(m)+1)/r)·2^−d(m). For r ≥ s² and d ≤ s the prefactor is 1+o(1) uniformly. Since j ≤ m implies d(j) ≤ d(m), charging each rank its own price always pays for that batch.

The exact scaled price is

    P·2^−d(j) = z + Σ_{t≥0} z·2^t · [j < N·2^(−z·2^t)].

The price starts at z and doubles when lg(N/j) strictly exceeds each successive z·2^t. Equality retains the cheaper depth. For example P = 8, N = 16, j = 4 gives depth 2 and scaled price 2. Including equality would charge 4. A batch starting at j = 4 can enter the more expensive region without breaking the upper bound.

At most N/2 ranks pay the initial z. Fewer than or equal to N·2^(−z·2^t) ranks incur jump t. Thus the lane cost is at most (1+o(1))·N·F(z)/P for eligible batches, where

    F(z) = z/2 + Σ_{t≥0} g(2^t z),    g(x) = x·2^−x.

This derives the same expression from integer ranks without an integral approximation. All processed lanes across recursive levels are disjoint. The recursion acts only on the two remaining classes after removing 2 mod 3. Their total size at level b is at most n·(2/3)^b + O(2^b) by rounding. Since 2^b₀ grows at most polynomially in L, initializations and omitted endpoints cost O(2^b₀·L²), margins cost O(n/L⁴+2^b₀), and leaves and residual requests cost O(n/L²+2^b₀). These are o(n/L) as required, assuming the exceptional selection fallback disappears uniformly. With P/L tending to 1, the coefficient is bounded by max F.

## Attack 2 · Could the maximum lie between the tabulated values?

Use interval bounds from validated numerics. For context see Johansson, [Arb, introduction](https://arxiv.org/pdf/1611.02831#page=1), on enclosing all values and the cost of wide intervals. Here exact endpoint arithmetic suffices. Let a = ln 2 and q(x) = (a·x−2)·2^−x. Each term g(2^t z) has second derivative a·4^t·q(2^t z). For t ≥ 4 it is positive. For t = 0,…,3, q′(x) = a·(3−a·x)·2^−x has only one sign change, from positive to negative. Hence on each subinterval the minimum of each q is at an endpoint.

Split [1,2] into eighths. For each t take the smaller endpoint bound for 4^t·q(2^t z), replacing a by .693 only in the linear factor, then round downward to hundredths. This substitution is valid since ln 2 > 2·(1/3+1/81+1/1215) > .693. The sum of the four resulting bounds on each successive eighth, in hundredths, is

    1, 9, 14, 15, 18, 19, 20, 19.

All exceed zero. Every step can be checked with integers by raising to the eighth power while retaining the sign. The same enclosure on quarters was inconclusive. The first four terms are jointly strictly convex. The remaining terms have a convergent sum of convex functions, hence F is strictly convex. Reindexing gives F(1)=F(2), so this common endpoint value is the maximum. Summing through x = 64 and bounding the remainder by g(128)/(1−2^−127) yields

    1.78149414807558060039327507695361418 < F(1)
                                        < 1.78149414807558060039327507695361419.

The endpoint cannot be excluded by the budget rule. Along n = 2^(2^r), P/L tends to 1 from below and z tends to 2 from below. Further progress below this coefficient requires a better estimate of what actually gets charged or a changed construction.

## Reproduction and scope

Run `python3 crease/referee/price.py` from the research-lab checkout. Exact rational and integer calculations certify the curvature and endpoint enclosure. The test compares the strict jump formula against independent direct depth inequalities at 41,184 ranks, including 458 equality events and 1,887 negative-depth continuations. The direct proof covers arbitrary lengths. Rank tests alone cannot establish that a legal phase or enough surviving bases exist. The arithmetic does not certify any finite speedup.

Next check whether an odd number of useful translations can survive the strict geometry with a density loss proportional to that number. Avoid charging a group of offsets as one turn. Record the smallest failed three-translation example before trying to change the price model.
