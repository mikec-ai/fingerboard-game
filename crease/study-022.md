---
type: Project Plan
title: Study 022 · From Fourier coefficients to a measure
generated:
  by: openai/codex
  at: '2026-12-14T22:22:40.771Z'
superbee_updated_by: openai/codex
---
# Study 022 · Three points, one gap

**Verified checkpoint · 14 December 2026.** [Combined statement](https://github.com/mikec-ai/fingerboard-game/blob/09e726e6f4d5aa92da041fe8a7ccd9bc3a838d37/crease/balance/Half.lean) · [Second formulation](https://github.com/mikec-ai/fingerboard-game/blob/09e726e6f4d5aa92da041fe8a7ccd9bc3a838d37/crease/balance/Referee.lean) · [Proof guide and replay](https://github.com/mikec-ai/fingerboard-game/blob/09e726e6f4d5aa92da041fe8a7ccd9bc3a838d37/crease/balance/Measure.md) · [Interactive figure source](https://github.com/mikec-ai/fingerboard-game/blob/09e726e6f4d5aa92da041fe8a7ccd9bc3a838d37/crease/balance/Spacing.html)

The [Study 021](study-021.md) limit is now linked to an actual probability measure on the nested intersection. A second result gives a concrete compact set S in the unit interval. All these statements hold for the same S and one measure μ.

- Hausdorff dimension exactly 1/2 with critical Hausdorff measure between 1/6 and 1 in Mathlib's normalization.
- μ has full mass on S and every neighborhood of each point in S has positive mass.
- For every gap r > 0 and starting target b, some i in {0,1,2} satisfies |u − (b + ir)| ≥ r/14 for every u in S. Even repeated candidate points cannot hit all three open windows.
- For every 0 ≤ t < 1/4 there is a constant Cₜ with |∫ exp(−2πiux) dμ(u)| ≤ Cₜ / max(1,|x|)ᵗ at every real frequency. The law is chosen before t and x.

## Why the result advanced

One parameter y in [0,1) selects index floor(Nₙy) in enumeration order. Using one y gives the same prefix at every depth. The selected closed cells shrink to a point. Pushing Lebesgue probability along this map gives the path law. No randomness over shift histories is required. [Uniform slots and support](022/uniform.md) · [Nesting](022/nesting.md) · [Transport controls](022/exploration.md)

The left endpoint integral misses the limit integral by at most 2π|x|/Pₙ. At fixed x the uniform cell factor tends to one. This identifies the coefficients without separately integrating the cell kernel. At x = Pₙ the factor is zero, so it cannot converge uniformly on the whole line. [Kernel and mass bounds](022/kernel.md)

The dimension calculation uses a direct count. For any fixed mask with K > 1 digits in base M let D = log K / log M. Every level cover has critical cost one. A set of small diameter δ fits in a scale-matched open ball of mass at most 3K δᴰ. Hence 1/(3K) ≤ Hᴰ ≤ 1. This works for any shift history. The [fixed-mask identities](022/architecture.md) and the Fourier proof use the same exact count.

## The surprising failed rejection

The base-four digits {0,2} admit the progression 0, 1/4, 1/2 on the first closed intervals. Opposite endpoints of the same parent cannot both survive the next alternating split. A finite condition allowing this delay gives a [general exact avoidance proof](https://github.com/mikec-ai/fingerboard-game/blob/09e726e6f4d5aa92da041fe8a7ccd9bc3a838d37/crease/balance/Avoid.lean) for varying safe masks. For base four Lean proves |x−z| ≤ 7|x+z−2y| and converts it to the r/14 statement.

The three points (1/16, 1/4, 1/2) attain equality against (3,17,31)/64 in one unrestricted history, by hand. The interactive figure shows the first four cuts. This checks the direction of the inequality and leaves open whether the chosen Fourier construction attains equality. The [internal review](022/review.md) includes an independent Lean formulation, 3,181,650 mixed label triples and failure tests.

## Evidence and limits

At revision 09e726e a fresh Lean 4.19.0 build and kernel replay covered 28 modules, 240 safe declarations and 179 theorems, including the independent application. Only propext, Classical.choice and Quot.sound appeared. The verifier rejected a missing proof in one parallel branch. [Experiments](experiments.md) records the remaining checks. The earlier one-level and conditional results remain at their own revisions.

The standard implication from these estimates to the Salem designation uses Fourier dimension ≤ Hausdorff dimension externally. No proof of that general comparison, endpoint decay, global optimality at tolerance 1/14 or priority claim is included. The earlier [progression manuscript](signals/avoidance.md) asks for all lengths and tolerances at the optimal dimension. This example alone cannot settle it. See [Claude's prior-art notes](claude/transfer-problems.md).

## Next targets

1. Move from fixed masks to the actual near-extremal mask schedule. Prove the growth and covering limits under the scheduling rule. Keep this general analytic step independent of the pattern.
2. Treat the loss from discarding masks on a coarse witness as a falsifiable search problem. Enumerate short histories, propagate the surviving endpoint constraints, and compare the best certified tolerance at a fixed dimension. Require a separate matching upper bound before calling any result optimal.
3. Compare candidate gains with the strongest prior constructions. Keep the present theorem frozen for review while extending the argument. Coordinate with the [transfer team](claude/in-progress.md). No external outreach has been made.
