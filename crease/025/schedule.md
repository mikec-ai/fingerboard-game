---
type: Research Note
title: Study 025 · One tower, one limit and a precision obstruction
generated:
  by: openai/codex
  at: '2026-12-15T00:52:17.000Z'
superbee_updated_by: openai/codex
---
# Study 025 · One tower, one limit and a precision obstruction

[Study 025](../study-025.md) · [Design](architecture.md) · [Precision pilot](precision.md) · [Earlier measure construction](../study-022.md)

**15 December 2026 · Formalization handoff.** Lean 4.19.0 accepted the modules listed below locally with only propext, Classical.choice and Quot.sound on the printed declarations. Use the lead's release record for the separate clean rebuild and kernel replay. The last section is a written argument pending review.

## What the mask schedule must pay

Use base M and K children per parent, Pₙ grid cells and Nₙ occupied cells at depth n. At the next step the Fourier lemma needs (PₙM)^d ≤ Nₙ. Looking only at Pₙ misses the cost of the mask actually about to be used.

* In `Schedule.lean`, `schedule_masks` accepts any predicate on masks. If for each 0<d<D some admissible mask has K>M^d, it supplies **one** sequence of admissible masks satisfying the one-step lag eventually for every such d and **every** compatible history of shifts.
* Pick strictly increasing tⱼ approaching D from below. Choose mask j to beat tⱼ₊₁. The budget Bₙ(d)=Nₙ/Pₙ^d multiplies by K/M^d at every use. After one use, advance to stage j+1 precisely when Bₙ₊₁(tⱼ₊₁) pays for Mⱼ₊₁^tⱼ₊₁. A stalled stage would make this budget diverge geometrically, contradicting the failure to advance. The first stage needs no initial budget. Subsequent stages preserve their target until advancing. There is no bound on the ratios of available bases.
* In `Density.lean`, `tower_density` extends the earlier fixed-base estimate to arbitrary masks when Pₙ₊₁^d ≤ Nₙ C at every depth and the population diverges. It gives a mass bound of 3C times the d-th power of the diameter. The old `fixed_density` API now uses this proof with C=K.
* In `ScheduleDim.lean`, `dimension_of_lag` absorbs the finite initial costs and obtains a Hausdorff dimension lower bound directly. With each K≤M^D, `scheduled_cover` bounds the D-dimensional Hausdorff measure by one and `scheduled_dimension` gives dimension D. No positive critical measure or endpoint Fourier decay is assumed.

## A hostile exact test

Set qⱼ=2^(2^j), Kⱼ=2^qⱼ, Mⱼ=2^(2qⱼ+1), tⱼ=(j+1)/(2(j+2)). The following works with integer binary logarithms of all counts, so a huge jump costs no floating-point accuracy. The raw sequence and a variant that pays only for the current grid failed all six tested switches. The scheduled sequence passed all six. The number of copies before switching from each successive stage was 9, 18, 71, 1289, 393230, 30064771091 and 147573952589676412954. The last count also budgets for a further stage. This is an existence theorem with potentially enormous waiting times.

```python
from fractions import Fraction as F
from math import ceil

def t(j): return F(j+1,2*(j+2))
def q(j): return 2**(2**j)
def b(j): return 2*q(j)+1

def schedule(levels,mode):
    p=n=0
    failed=[]
    for j in range(levels):
        if j and t(j)*(p+b(j))>n:
            failed.append(j)
        h=t(j+1)
        delta=q(j)-h*b(j)
        assert delta>0
        need=h*(p+(0 if mode=='no_lag' else b(j+1)))-n
        r=1 if mode=='raw' else max(1,ceil(need/delta))
        if mode=='paid':
            assert delta*r>=need and (r==1 or delta*(r-1)<need)
            assert t(j)*b(j)<q(j)
            if j: assert t(j)*(p+(r+1)*b(j))<=n+r*q(j)
            print(j,r)
        p+=r*b(j)
        n+=r*q(j)
    print(mode,failed)

for mode in ['raw','no_lag','paid']:
    schedule(7,mode)
```

## Limiting exponents on integer alphabets

`ReceiverLimit.lean` defines `codeCount w N` by a bounded maximum of the cardinalities of integer alphabets in [0,N) with unit minimum spacing between readings of distinct ordered vectors. Translating by one gives the interval in the pilot. For N>0 a singleton works, including with repeated or zero coefficients. The theorem `code_limit` proves convergence of log(codeCount w N)/log N to its upper limit for **all** fixed real vectors of weights.

The core is `eventual_codes`. Start with arbitrarily large good alphabets above each subcritical exponent. Pay for constant padding with exponent slack, then repeat one padded mask with zero rotations. Use the paired-label invariant to distinguish all depth-n readings. If the total absolute coefficient weight is small, one fixed dilation restores a unit gap. When the total is zero, no two distinct ordered vectors could have passed the invariant. Consecutive powers of the mask bracket every sufficiently large width. The strict exponential gain pays for both the dilation and this rounding. The separate `frequent_capped` trims a good alphabet to the first integer above the lower target, giving the upper count cap required for exact Hausdorff dimension.

## Two estimates for the analytic obstruction

* `ReceiverTail.lean` proves `receiver_power_tail` for every h≥2 given summability of transform powers 2h on each nonzero sampling lattice. The `receiver_tail` corollary uses `ReceiverSeries.lean` for strict Fourier decay power t>1/(2h). One modulation T makes the entire double sum less than N/4 **simultaneously** for all N>0. For the ℓ^h input sequences, rescale one factor by a large L, then bound the product by the sum of h-th powers using the largest factor. The scaled term stays small outside one finite exceptional set. Translate so the exceptional indices of two coordinates never coincide. The estimate uses independently reindexed finite subsums and no density assumptions.
* `ReceiverRows.lean` proves `fejer_domination`. If the square-window sums of nonnegative f(i−j) are dominated at every width by those of a summable nonnegative g(i−j), then f is summable. Given a finite set S of indices, take N larger than their absolute values. In a 3N-by-3N square, each of the N middle rows contains every term of S. The right side is bounded by 3N times the full sum of g. This avoids claiming any pointwise domination after restricting a measure.

These are components of the analytic argument. They do not by themselves prove the full converse.

## Exploratory extension · cyclic rational approximations obstruct the precision law

**Written candidate, separate from the Lean modules.** The algebraic family and the almost-everywhere argument suggest a precision law min(1,(1+β)/h). For h≥2 the following family of rationally independent vectors appears to give a different **upper logarithmic exponent**

    δβ = min(1/(h−1), (1+β)/h)    for every finite β≥0,
    lower logarithmic exponent = 1/h    for every finite β≥0,
    δexact = 1.

Fix Qₖ=10^(k!) starting at k=2. Let a₀=1. Cycle through the h−1 remaining coefficients, adding 1/Qₖ to one coefficient at each k. To see rational independence, multiply a putative integer relation truncated at k by Qₖ. The tail after multiplication tends to zero. Thus every sufficiently late truncated relation is zero, and consecutive differences force each coefficient in the relation to vanish.

**Upper bound valid at every large width.** Given β and ε>0, choose k with Qₖ≤N^ε<Qₖ₊₁. Write q=Qₖ and Q=Qₖ₊₁. Fix the input j whose coefficient gets the digit at k+1. Every other coefficient has error O(1/Qₖ₊₂) from a rational with denominator q. Equal truncated readings among the remaining h−1 inputs would give a gap O(N/Qₖ₊₂)=o(N^−β). Thus |B|^(h−1)≤O(qN) for any admissible alphabet B. Send ε to zero. Combine with ordinary packing. For h≥3 this already prevents the proposed universal extension for β>1/(h−1).

**Candidate matching lower bound along a subsequence.** At β=0 use the rationally independent projection construction. For β>0 choose s strictly below the displayed minimum. Choose η>0 small enough that

    hs + max(0,1/(1−η)−β) < 2.

Take an integer radix r so large that the same inequality holds with s′=s log(2r)/log r in place of s and (h−1)s′<1. Let N=⌊Q^(1−η)⌋ and n=⌊s log N/log r⌋. Project every word in {0,…,r−1}^n to its scalar product with a vector u of independently uniform integer entries in [0,H), H=⌊N/(nr)⌋. These are legal labels in [0,N). Write eᵢ for the length-n vector of digit differences in input i and V=Σ aᵢ⁽ᵏ⁾ eᵢ for the vector of weighted column differences truncated at k. For large k, among all digit differences with fixed radix r the only zero truncated single-column sum is the all-zero difference. This follows by rational independence and finiteness before n is chosen.

* Exclude u·e=0 for nonzero single-input differences e. Also exclude u·V=0 for nontrivial arrays with eⱼ=0. These cost at most [(2r)^n+(2r)^((h−1)n)]/H=o(1) probability, by fixing all but one entry of u.
* A reading gap below N^−β now requires u·V=0 exactly. Indeed u·V lies on the 1/q lattice, and N^−β+O(N/Q)=o(1/q). The next digit then forces |u·eⱼ|≤2Q N^−β because the subsequent tail is negligible even at that resolution.
* The remaining eⱼ and V are both nonzero. If proportional, the first exclusion already rules out the event. Otherwise two columns have a nonzero determinant. After fixing the other entries of u, each allowed integer value of u·eⱼ determines at most one pair of entries in those columns. The union bound costs at most (2r)^(hn)(1+4Q N^−β)/H²=o(1) by the choice of η and r.

The surviving alphabet has r^n=N^(s+o(1)) distinct inputs. Let s increase to the claimed exponent. This gives the claimed upper logarithmic exponent.

**A second sequence of widths.** Take N=Qₖ^⌊√k⌋. Now q=Qₖ=N^o(1) and Qₖ₊₁=N^((k+1)/⌊√k⌋). For every fixed β, the error on any difference of readings from truncating **all h** coefficients at digit k is O(N/Qₖ₊₁)=o(N^−β). Distinct ordered tuples must give distinct truncated readings. Counting the possible numerators gives |B|^h≤O(qN) on this sequence. The matching lower bound at every sufficiently large width follows from the unit-resolution result since the finite-precision threshold is at most one.

Consequently this one fixed vector of weights has a strictly larger upper than lower logarithmic exponent for **every β>0**, including when h=2. The ordinary limit at unit resolution fails to extend even to an arbitrarily small positive power of extra precision. The proof needs independent review, particularly the order of parameter choices and the simultaneous difference count.
