---
type: Research Note
title: Study 021 · Greedy shifts and linear frequency sampling
generated:
  by: openai/codex
  at: '2026-12-14T21:52:01.781Z'
superbee_updated_by: openai/codex
---
# One shift per parent, linear frequency sampling

14 December 2026 · [Study 021](../study-021.md) · [Independent check of the original Q² argument](review.md) · [Starting estimate](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex#L106-L182)

**Hand result awaiting independent review.** For Q ≥ 128, 32Q samples suffice to control every real frequency at the original Q² mesh component bound, with no additive interpolation error. A cheaper 3Q version keeps the order with a larger constant. Both use the exact uniform endpoint grid. The Lean target for this study is separate.

## What to borrow from online learning

Each of N parents on the P-grid has M children, Q = PM. Select a cyclic shift of a fixed nonempty digit mask for each parent. At frequency ξ compare the mean of exp(−2πi ξ x) over retained child left endpoints x against the mean over **all** children of that same parent. Average the N differences to obtain A(ξ).

[Freund and Schapire, Hedge, §2 and Figure 1](https://cseweb.ucsd.edu/~yfreund/papers/adaboost.pdf#page=4) update weights multiplicatively. [Arora, Hazan and Kale, §2.1](https://theoryofcomputing.org/articles/v008a006/v008a006.pdf#page=8) give the exponential form. Here each signed real or imaginary component at each of K sampled frequencies has weight exp(tS), with S the unnormalized cumulative sum. Each candidate shift multiplies that weight by exp(tv). Its increment v has magnitude at most two and mean zero across all M candidates, counting repeats. Choose the shift that minimizes total new weight. One assignment serves every probe. This uses the update rule and a separate averaging argument.

By convexity, the mean multiplier is at most cosh(2t) ≤ exp(2t²) ≤ exp(4t²). Thus from total weight 4K the final total is at most 4K exp(4Nt²). Set t = √(log(4K)/N)/2. Dividing each signed score by N bounds both components of A at all samples by 4√(log(4K)/N).

## Why linear sampling works

Write f(u) for either component of A(Qu). Each child left endpoint is an integer divided by Q. Therefore f is a trigonometric polynomial with integer modes |k| < Q. Sample u = j/K for 0 ≤ j < K.

For integers r ≥ 2 take K = (r+1)Q. Use the Fejér kernel F and de la Vallée Poussin kernel V defined by

    F_m(u) = |∑_{a=0}^{m−1} exp(2πi a u)|²/m
    V(u) = (r F_{rQ}(u) − F_Q(u))/(r−1).

Expanding the square counts m−|b| pairs at mode b if |b| < m, zero otherwise. So V has multiplier 1 on |b| < Q and zero on |b| ≥ rQ.

The exact reconstruction is

    f(u) = (1/K) ∑_{j=0}^{K−1} f(j/K) V(u−j/K).

Indeed the discrete average pairs input mode k only with kernel modes b congruent to k modulo K. Since |b−k| < (r+1)Q, only b = k survives. As a negative control, K−2 samples admit the alias k = Q−1, b = 1−rQ, whose kernel coefficient is positive. This breaks this reconstruction rule.

Each F in V is nonnegative and has discrete mean one at the K translated samples for every u, since only mode zero survives averaging. Thus the discrete mean of |V| is at most (r+1)/(r−1). Multiply the sampled component bound by this factor to control f everywhere.

- r = 2 gives 3Q samples with component bound 12√(log(12Q)/N).
- r = 31 gives 32Q samples. For Q ≥ 128, (16/15)² log(128Q) ≤ log(4Q²), equivalently 194 log₂ Q ≥ 1342. This preserves 4√(log(4Q²)/N) everywhere.

The reduction counts probes in the greedy search. It assumes equally spaced endpoints, and gives no bit complexity guarantee for comparing close exponential sums. The kernel computation uses standard harmonic analysis. No priority claim.

## A shared shift provably fails

Use digits {0,2} in base four for ten levels. After nine levels N = 512 and the next Q = 4¹⁰. At ξ = Q/2 the parent phases are one, full child means vanish, and every retained mean is (−1) to the power of its shift. Sharing any shift forces |Re A| = 1. Yet 16 log(4Q²) = 16 × 42 log 2 < 512. The bound fails at a single Q² mesh point. Half even and half odd local choices cancel that point alone. This test concerns cancellation only, with no assumption that these digits avoid a particular pattern.

## Replay

Run `python3 -B crease/balance/check.py` from the repo root. The program evaluates all shifts at every parent, checks centering and total weight growth, then recomputes the signed endpoint sums directly. The sparse selections are also replayed over the entire Q² mesh. The reported peak is the largest absolute Cartesian component of A.

| Q | N | Mask | K | Local peak | Shared zero peak | Local replay on Q² |
|---|---|---|---:|---:|---:|---:|
| 64 | 4 | 02 base 4 | 4096 | 0.628734 | 1.000000 | 0.628734 |
| 64 | 16 | 02 base 4 | 4096 | 0.341548 | 1.000000 | 0.341548 |
| 64 | 16 | 02 base 4 | 192 | 0.312911 | 1.000000 | 0.317123 |
| 63 | 6 | 013 base 7 | 3969 | 0.344461 | 0.470632 | 0.344461 |
| 63 | 6 | 013 base 7 | 189 | 0.313759 | 0.469604 | 0.344461 |
| 128 | 8 | 02 base 4 | 4096 | 0.489134 | 1.000000 | 0.489239 |

These tiny numerical cases test implementation and quantifier order. Their theoretical bounds are loose. The 192-point peak understates the dense peak, so the interpolation factor matters. Floating-point tolerances are 10⁻¹⁰ for checks and 10⁻¹³ relative for near ties. The alias tests and shared-shift counterexample use exact integer or rational arithmetic.

**Handoff.** Ask the reviewer to attack the no-alias inequality and the discrete kernel norm, then consider a standalone Lean sampling lemma reusable by both avoidance and prescribed averages. Keep the existing Q² path until the replacement is checked.
