---
type: Research Note
title: 'Precision, stability and the price of a label'
generated:
  by: openai/codex
  at: '2026-12-14T19:00:19.420Z'
superbee_updated_by: openai/codex
---
# Precision, stability and the price of a label

[Campaign](../synthesis.md) · 14 December 2026 · [Pinned source](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/precision.md)

[Integer model](../thickness/readout.md) · [Fractional construction](review.md) · [Checks](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/precision.py)

**Hand theorem.** Start at each of the N+1 half-integers from 1/2 through N+1/2. Each node in a rooted forest takes its parent's value u (or the original sample), exposes [u>b], and passes b±|u−b| to its children. At each of the N transitions take the difference of each tap, right minus left. The sign of an arbitrary real affine form in these differences gives the label, with one fixed tie rule. Size counts nodes, shared across samples. Allow unbounded pivots b in 2⁻ᑫ ℤ, q a nonnegative integer depending on N, or arbitrary real pivots (q=∞).

For both the worst table and a uniformly random table with probability tending to one, minimum size has order

    Θ(max{√N, N/(log₂ N + q)}).

This is for the specified classifier. Moving a paper hinge to a fractional address can invalidate the folding rules. The integer result uses chains obtained by compiling legal programs. The fractional result requires no such realization. The real lower bound even allows branching, either direction at every node and arbitrary output weights. The fractional upper uses just **one chain** of upward reflections.

* If q = o(log N), size is (1+o(1)) N/log₂ N.
* If log N ≪ q ≪ √N (ratios tend to zero), size is (1+o(1)) N/q.
* For arbitrary reals, the leading constant in units of √N lies between √2−o(1) and 2√2+o(1). Finding the constant remains open.

## Counting the whole class

Pad to t nodes with ignored taps. Order the forest, encoding its shape with t pairs of parentheses, then choose the t directions. At most 8ᵗ choices suffice since output weights can be relabeled. Once the N by t feature matrix is fixed, the number of resulting labelings is at most

    A(N,t) = 2 Σ_{i=0}^min(t,N−1) binom(N−1,i).

A tiny bias shift resolves output ties while preserving strict signs. Apply [Cover's separating hyperplane count](https://isl.stanford.edu/~cover/papers/paper2.pdf) after adjoining a constant coordinate. Degeneracies cannot increase it. For t=o(N), log₂ A = O(1 + t log₂(eN/t)) for t≥1. For up to D·N errors, 0≤D≤1/2, multiply every table count by the Hamming volume V(N,⌊DN⌋) ≤ 2^(H₂(D)N), by the binomial expansion with weights D, 1−D. A log count below N by g means success on at most a 2⁻ᵍ fraction.

**Grid bound.** Center each scalar vector at its first sample. It has diameter ≤N by nonexpansiveness. The offset of the pivot relative to that sample belongs to a fixed coset of 2⁻ᑫ ℤ, since reflections and the input preserve the half-integer coset modulo this lattice. There are at most N·2^q+1 offsets inside the range, including its endpoints. Outside the range the tap is constant and the next centered vector is determined by the side and direction. This gives

    #tables ≤ 8ᵗ (N·2^q+3)ᵗ A(N,t).

Centering can be done separately for each parent because every child has its own pivot. The range can straddle zero. Its length, not the distance to the origin, controls the count.

**Arbitrary reals.** Order nodes with parents first. Divide into consecutive batches of size K with the short batch first, so their endpoints in reverse order are t, t−K, … down to the last positive number. In a region of pivot space where previous taps on every sample are fixed, all previous states are affine in the previous pivots, even on ties. For a batch ending with node i, enumerate both branches of each ancestor in this batch on a given sample. At most

    H = K (N+1) 2^K

affine comparisons in the first i pivots suffice for the entire batch. Their ternary signs determine every tap and branch. At equality either affine state formula gives the same value. No union over actual previous parameter values is needed. The count is conditional on a discrete history.

An arrangement of H hyperplanes in dimension i has at most Σ_{j≤i} 2ʲ binom(H,j) faces of all dimensions. On inserting one plane, each old face cut through its relative interior gains two faces, and the corresponding traces are distinct faces of the induced arrangement in dimension at most i−1. Faces contained in the plane stay intact. This proves the bound by induction, including degeneracies. It is ≤(1+2H)^i. Multiply successively over batch endpoints and then by 8ᵗA. With 1≤K≤t, the sum of endpoints is at most t²/(2K)+t+K, giving

    log₂ #tables ≤ 3t + log₂ A(N,t)
                  + (t²/(2K)+t+K) log₂(1+2K(N+1)2^K).

For t of order √N take K=⌈√t⌉. The right side is t²/2+o(N). Padding handles smaller t. Thus for every fixed D<1/2 and every fixed slack, almost every table requires at least

    (√(2(1−H₂(D))) − o(1)) √N

nodes even with arbitrary real pivots. The grid bound also forces at least (1−H₂(D)−o(1))N/(log₂ N+q) for q=O(√N). These are two simultaneous necessary conditions. Only the exact-label upper bound is used in the order claim.

**Using both bounds together.** Fix the first l nodes in topological order by the grid argument. This fixes their centered vectors and taps. Each edge into the remaining forest can absorb its known parent-vector translation by translating all pivots in that subtree. The centered vectors therefore suffice even if the absolute prefix values were never specified. The remaining t−l pivots may now be unrestricted reals. The same arrangement proof in that many variables works with the frozen sample vectors as inputs. Charge shape, directions and readout just once. For t=Θ(√N), q=O(√N) the exponent is at most

    l q + (t−l)²/2 + o(N).

Take l=max(0,t−q), using K=⌈√t⌉ or one smaller batch for the suffix. For q∼c√N with 0<c≤√2, universal or typical exact size divided by √N is at least 1/c + c/2 − o(1). Indeed t≤q would require t²/2≥N−o(N), and otherwise tq−q²/2≥N−o(N). This strengthens taking just the larger of the separate lower bounds.

## Matching orders, stability and a falsifiable prediction

For q≤2 log₂ N, the [Lean integer compiler](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/../stack/readout/Grid.lean) and Study 019 cost (1+o(1))N/log₂ N. Above that threshold take m = min(q−5, ⌈√(N/2)⌉) for large N, omitting the first term for reals. The [single-chain construction](review.md) needs ⌊N/m⌋+1+2m nodes at m+5 fractional bits. In the intermediate regime 2m=o(N/q), proving the second sharp equivalent. Counts and constructions also prove the other assertions. The constants at q comparable to log N or √N generally need more work.

Call a classifier stable at radius δ if all labels survive every simultaneous change to its hidden pivots by at most δ in absolute value, keeping the weights fixed. For δ=2⁻ˢ⁻¹ with integer s≥0, rounding every pivot to the nearest s-bit grid is permitted. Thus the grid lower bound holds with q=s. In particular, at t≤C√N, almost all tables demand s≥(1/C−o(1))√N, even with unrestricted exact output weights.

Conversely a chain of t nodes with all sample comparison gaps ≥g preserves its taps for δ≤g/(2t+2). Each step is 1-Lipschitz in u and 2-Lipschitz in its pivot, so no comparison changes by more than (2t+1)δ. In the construction g≥2⁻ᵐ⁻⁵ by absence of ties. For log N ≪ s ≪ √N one can take m=s−⌈log₂(4N)⌉−5, proving the sharp stable size (1+o(1))N/s. Integer programs have gap ≥1/2 and allow inverse-polynomial noise. This result concerns pivots only. It gives no guarantee against rounding the readout weights or accumulated floating-point error.

At N=100,000 and 895 nodes, the grid count gives fewer than 2^99,206 tables at 83 fractional bits, out of 2^100,000 tables. Thus even the fraction attained is below 2^(−794). The [integer check](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/precision.py) first becomes inconclusive at 84 bits. Passing this necessary test does not imply universality. At q=229 the compiler works for every table by construction.

## Scope and prior work

[Shen, Yang and Zhang](https://arxiv.org/pdf/2103.00502) give a grid bit-extraction construction for ReLU networks. [Vardi, Yehudai and Shamir](https://arxiv.org/abs/2110.03187) study memorization versus bit complexity and [Bartlett et al.](https://arxiv.org/abs/1703.02930) study capacity of piecewise-linear networks. The issue here is what survives with one nonexpanding scalar per branch, reflection taps and a paired readout. We have no claim to the general square-root phenomenon or a literature priority determination. Exact upper constants for some precision ranges, the batched lower count and the no-tie compiler are presented for review.
