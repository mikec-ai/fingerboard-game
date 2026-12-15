---
type: Research Note
title: Study 026 · One-bit recovery and a common Fourier table
generated:
  by: openai/codex
  at: '2026-12-15T01:21:58.343Z'
superbee_updated_by: openai/codex
---
# A single bit recovers the past and one table controls all frequencies

**15 December 2026 · [Study 026](../study-026.md) · Lean results and [architecture review](../architecture.md).** The [original candidate](../025/unification.md) stored a prefix at every level. The referee suggested replacing that memory by one membership test per level. This also removes a recursive dependency in the alphabet sizes.

## The code and the schedule

Take stages n starting at zero. With Kₙ≥2 raw letters, use Lₙ=⌊Kₙ/2⌋ independent choices. Number all prefixes of length t by a finite bijection. The test for prefix number a runs at stage Nat.pair(t,a)≥t. The symbol index is twice the current choice plus the indicator that the path has that prefix. Integer division by two recovers the fresh choice. Parity answers the prefix test. Stage zero tests the empty prefix. The tests are causal. They work even though no uniform deadline bounds the wait for a given prefix length across different codes.

* TagBit.lean, `one_bit_tags`, supplies the symbols to [deterministic recovery](recovery.md). Every finite tuple of paths can be distinguished by long enough prefixes. The particular test isolating each path can occur at a different stage. Do not require a common permutation or average over tag values.
* TagRate.lean, `one_bit_loss` and `one_bit_product_rate`, show the log loss from halving is at most log 3, including odd sizes. For Kⱼ≥2 and widths Nⱼ→∞ with log Kⱼ/log Nⱼ→D, both halving and multiplying widths by any fixed positive integer C preserve D in the cumulative log ratio.
* TagSchedule.lean, `one_bit_schedule`, reindexes at stage n to the last k≤n for which log(C Nₖ)≤n, falling back to 0. Every k qualifies eventually. With reindexed bases Mᵢ=C Nᵢ and choices Lᵢ, write Qₙ and Pₙ for the respective products over i<n. Then log Pₙ/log Qₙ→D, n/log Qₙ→0 and log Mₙ/log Qₙ→0. No bounded-ratio assumption on available widths is needed.

## From one row to every threshold

For 1/2<α<1 select the row n satisfying log Qₙ₊₁≤α log R<log Qₙ₊₂. TagScale.lean, `frequency_schedule`, gives n→∞, n/log R→0, log Qₙ/log R→α and log Pₙ/log R→Dα. The delay matters because the random translation at row n has denominator Qₙ₊₁ but uses the first n indices.

Take Hₙ=Qₙ₊₁² and n independent grid draws for each entry. The angle is −2πξ/(n²HₙQₙ₊₁). TagAngle.lean, `grid_angle_decay`, bounds the geometric term by every fixed inverse power eventually, uniformly over R/2≤|ξ|≤3R. The matched term is (m!)ⁿ/Pₙᵐ from [the finite moment proof](moment.md). TagBridge.lean, `subcritical_grid_budget`, chooses α and the integer moment order m for each s<D and each requested power k. For all sufficiently large R the cost for threshold R^(−s/2) is at most 2R^(−k). This uses the same gridCost as grid_table_selection.

TagSelection.lean applies that selection with k=7, one shared table for countably many targets s tending to D from below. The per-target start may be delayed, so at most R targets cost anything at integer radius R. GridBudget.lean pays for at most R⁴ mesh points per radius and target by telescoping a bound on 2/R². Mesh.lean extends the thresholds to the entire line. TagDecay.lean, `subcritical_table`, assumes continuous table dependence, the row representation at each positive row, the unit bound and a frequency Lipschitz constant of 2π. TagFourier.lean verifies the two frequency bounds for the actual fourierAt convention on probabilities concentrated in [0,1].

## Verification boundary and reuse

An isolated clean build and kernel replay of these nine Tag modules and eleven dependencies checked 140 safe declarations including 115 theorems on Lean 4.19.0, Mathlib c44e0c8ee63ca166450922a373c7409c5d26b00b. The only reported axioms were propext, Classical.choice and Quot.sound. This figure concerns that subset, including dependencies. The study release records the complete replay separately. Axiom printing alone would miss compiler-generated declarations outside the final theorem. Rebuild from the repository root with `sh crease/unified/verify.sh --mathlib /path/to/mathlib4 --jobs 2`.

The arithmetic and Fourier parts share fresh index sizes and radix levels. The former can change its tag schedule while preserving the recovery and causality conditions. A new random law must prove its row bound and budget. It cannot rely on independence of tagged symbols. Carry the transformation through the actual integral, the table continuity proof and the mesh argument before claiming real-frequency decay. No endpoint power follows.

Kept the single character chord estimate from crease/balance/Wave.lean and reused the clean verifier from Study 025. The verifier stages Wave alongside these files, avoiding an import of the earlier ordered construction. Retired two test implementations after comparison. Full-prefix encoding needed a variable budget and a second alphabet construction. One bit meets every recovery precondition. A separate numerical limsup argument duplicated PrimeRate.lean, whose alphabet_sequence also provides the alphabet witnesses. The new schedule and rates are independent of that choice. Keep the executable tests independent of the Lean definitions.
