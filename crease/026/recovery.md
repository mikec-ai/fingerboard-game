---
type: Research Note
title: Study 026 · Exact recovery from a single prefix bit
generated:
  by: openai/codex
  at: '2026-12-15T01:21:58.278Z'
superbee_updated_by: openai/codex
---
# Exact recovery from a single prefix bit

[Study 026](../study-026.md) · [Original multi-symbol proposal](../025/unification.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/unified)

**15 December 2026.** The Lean theorem `Crease.Transfer.deterministic_transfer` begins with finite alphabets of Kⱼ≥2 real values in [0,Nⱼ−1], positive integer widths tending to infinity, integer padding c≥2 and log Kⱼ/log Nⱼ→D. It constructs one causal code with ⌊Kⱼ/2⌋ choices at each stage. Every table of shifts in [0,1] gives a convergent real series, a continuous path map and a nonempty compact image E in [0,1] with Hausdorff dimension at most D. Integral alphabet entries imply injectivity. The same E has only balanced solutions for **every** matrix whose absolute row sums are less than c and whose nonbalanced finite tuples at each level have at least one residual of magnitude ≥1. The theorem takes no regularity assumption on successive widths.

## Where the simplification enters

To prove balance, fix just one path v. For each tuple position that differs from v, pick a distinguishing coordinate. Some finite prefix separates v from all of them. At a scheduled stage a single bit tests precisely that prefix. Among the finitely many positions, the ones with the same symbol as v are exactly the ones equal to v. They have zero total coefficient. Repeat for each v. This dispenses with a single stage that decodes every prefix simultaneously.

## Proof map

* `MatrixBalance` proves `balanced_iff` via indicators and grouping by fibers, and `integer_gap_iff` by integer discreteness.
* `Recovery` proves `translation_zero` for sums of functions of individual earlier choices. `tail_induction` recovers balance at each stage and passes the equation to the scaled tail. `balance_from_tags` performs the one-path argument above. `tagged_recovery` lifts to every point in the image with no assumption on address uniqueness.
* `MatrixSeries` proves summability, closed tail bounds and the exact recurrence by nesting partial-sum intervals. `MatrixTower` uses `one_bit_tags` from `TagBit` for the actual series with shifts averaged over earlier indices. `one_bit_transfer` is the arithmetic conclusion alone.
* `MatrixDimension` proves continuity and compactness, then bounds Hausdorff measure by a finite prefix cover. `bit_dimension` applies the cumulative rate in `TagRate` at each larger exponent. `MatrixTransfer` adds `bit_injective` and assembles the result.

## Exact dimension from a Hölder inverse

Under the extra assumptions of integer letters and negligible next-scale cost, `bit_exact_dimension` proves **dim_H E=D for every admissible table**, before any Fourier estimate. Write Lⱼ=⌊Kⱼ/2⌋, Pₙ=∏_{j<n} Lⱼ and Qₙ=∏_{j<n} cNⱼ. The extra cost assumption is log(cNₙ)/log Qₙ→0. It gives Qₙ₊₁^d ≤ B Pₙ for each 0<d<D and some finite B.

Read x in [0,1) into fresh indices by ⌊x Pₙ₊₁⌋ modulo Lₙ. Equal choices through depth n place two sources at distance at most 1/Pₙ. If their first difference is index n, the two translations at that step agree. Their arithmetic digits differ by at least two after padding, and their scaled remaining tails differ by at most one. The corresponding points of E are at distance at least 1/Qₙ₊₁. Thus the inverse on the coded subset has Hölder exponent d and constant B. Its image [0,1) has dimension one, forcing dim_H E≥d. Formal modules are `MatrixLowerGap`, `MatrixLowerHolder` and `MatrixLower`.

## The probability law uses the same coding

`MatrixLaw` pushes Lebesgue probability on [0,1) along the floor and remainder map. Equal-prefix diameter at most 1/Pₙ gives probability at most 1/Pₙ per word. There are exactly Pₙ words in a disjoint partition of the whole space, so all those probabilities must equal 1/Pₙ. This proves `index_uniform` simultaneously at every depth. In `MatrixLawSupport`, `bit_full_support` shows that the geometric pushforward gives mass zero to the complement of E and positive mass to every ball centered in E. Every such ball contains the image of a sufficiently long cylinder of positive probability.

## Verification boundary

An isolated run of the Study 025 verifier on these modules and their dependencies rebuilt 20 modules and replayed 170 safe declarations including 121 theorems with only propext, Classical.choice and Quot.sound. Lean 4.19.0 and Mathlib c44e0c8ee63ca166450922a373c7409c5d26b00b. This count is local to the deterministic and support checks. Consult the [integrated report](../study-026.md) for the existence of a table realizing subcritical Fourier decay.
