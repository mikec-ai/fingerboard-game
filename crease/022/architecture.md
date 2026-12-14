---
type: Research Note
title: Study 022 · Fixed-mask growth and the next grid
generated:
  by: openai/codex
  at: '2026-12-14T22:15:11.538Z'
superbee_updated_by: openai/codex
---
# Population growth for fixed masks

[Study 022](../study-022.md) · [Previous Fourier estimate](../study-021.md) · [Verifier](../021/architecture.md)

## What can be reused

The children are indexed in blocks of K. A label is represented in base M. Keeping these numbers separate gives two independent identities for any fixed mask and any sequence of allowed cyclic shifts from the unit root. The full grid has Pₙ = Mⁿ and the occupied population is Nₙ = Kⁿ. The proof only needs the refinement and its injective label encoding in [Tower](https://github.com/mikec-ai/fingerboard-game/blob/3992127a3a63e7a245d1e9b67f36c08a1bfa5802/crease/balance/Tower.lean).

The new module `crease/balance/Example.lean` imports Tower and Mathlib’s real powers. It has no measure or pattern hypotheses. The first base-four proof used powers of two throughout. Base six prompted replacing that argument with a single log comparison in `fixed_growth_at` for arbitrary masks.

    Pₙ₊₁ᵈ ≤ Nₙ    iff    d log M ≤ n (log K − d log M).

Thus every d < log K / log M works eventually. For K > 1, d = log K / log M fails the growth comparison at *every* depth. This last fact rules out substituting the current grid in that inequality. It says nothing about the possibility of proving endpoint Fourier decay using another argument. In the singleton case d = 0 satisfies the inequality but cannot give a positive decay exponent.

| Digits before shifting | Growth range | Consequence for the coefficient theorem |
| --- | --- | --- |
| {0,2} in base four | d < 1/2 | 0 ≤ t < 1/4 |
| {0,3} in base six | d < log 2 / log 6 | 0 ≤ t < log 2 / (2 log 6) |

The range holds for every permitted shift history. The Fourier conclusion uses the particular history selected by Study 021. An independent scratch theorem combined `six_growth` with `decay_tower` at every eligible t via a d strictly between 2t and log 2 / log 6. A second scratch theorem checked the strict cutoff and endpoint failure for one actual base-four tower. Both and the public mask lemmas compiled with only propext, Classical.choice and Quot.sound. The lead owns the full replay.

## Controls

An exact integer sweep used each reduced fraction d=p/q in [0,1] with q ≤ 16, including both endpoints, and n from 0 through 64 inclusive. For each of the 81 fractions per mask, compare M^((n+1)p) ≤ 2^(nq) against the tempting test M^(np) ≤ 2^(nq). In 5,265 evaluations per mask, the correct test passed 2,487 in base four and 1,900 in base six. The tempting test added 218 and 229 false positives respectively. For d = 1/3 the first acceptable depths were 2 and 7. These are finite diagnostics. The Lean proofs quantify over all depths.

The two growth examples differ in their geometric safety. In the unshifted base-four first level, 0, 1/4, 1/2 form a progression in two closed cells. That observation only concerns a single level. For either mask and each cyclic shift, enumerate the six ordered nonconstant digit triples (a,b,c). The smallest value of |a+c−2b|−2 was 0 in every base-four case and 1 in every base-six case. Offsets in [0,1] can change the residual by at most 2. A full progression argument must still connect the per-cell bound to the first split in the nested set.

## Architecture handoff

Frequency estimates, address transport and fixed-mask growth all consume the same `Level` and `refineLevel` definitions. The address map assigns y in [0,1) to floor(Nₙ y), which depends on construction order. A sorted enumeration of geometric labels would require a proof that it preserves parent indexing. Half-open address slots and closed geometric cells intentionally have separate definitions. Keep the measure layer free of specific masks and the independent transport checks free of the selector. A new constant mask only needs its digits, the fixed growth result, and its own geometric safety argument. A varying mask schedule must establish its own population comparison on the next grid before using the same Fourier theorem.

## Critical Hausdorff upper bound

Write s = log K / log M for one fixed mask. In `Example.lean`, the Lean theorem `fixed_power` gives Pₙˢ = Nₙ exactly. That equality concerns the **current** grid. It cannot be substituted into the Fourier growth condition on the next grid. The small-set mass calculation also needs the current equality, so the common theorem lives below the measure and cover modules.

In `Cover.lean`, `fixed_cover_cost` proves that the sum of the s-powers of the occupied closed-cell diameters is exactly one at every depth. All these covers contain the nested intersection and their maximum diameter tends to zero. Mathlib’s `Measure.hausdorffMeasure_le_liminf_sum` then gives `fixed_cover`, the upper bound Hˢ ≤ 1 for every legal cyclic shift history. The Hausdorff measure convention uses diameter to the power s. No normalization factor for a Euclidean ball is inserted.

The result covers every fixed mask, including the singleton at s=0. Separate scratch checks built witnesses from `tower` for one digit in base two and for {0,3} in base six, then specialized the upper bound. Both passed under the three standard axioms. The corollaries `four_cover` and `six_cover` specialize the exponents to 1/2 and log 2 / log 6. An upper bound alone does not prove positivity, exact dimension or endpoint Fourier decay. The lower and progression arguments are separate modules.
