---
type: Research Note
title: Study 026 · One finite table controls a signed Fourier moment
generated:
  by: openai/codex
  at: '2026-12-15T01:21:16.806Z'
superbee_updated_by: openai/codex
---
# One finite table controls a signed Fourier moment

**15 December 2026 · [Study 026](../study-026.md).** This replaces the singleton count in the [initial transfer proposal](../025/unification.md). It uses finite uniform choices throughout the active row. No smooth density or independence of prefix labels enters the checked estimate.

Let r be the number of past fresh indices. Each word w selects one index from each of r alphabets of sizes Lᵢ>0. Write P=∏ Lᵢ. Fix any complex coefficients b(w) of modulus at most one. Independently for each (i,a), select a uniform tᵢₐ from a finite nonempty set. Apply a unit phase v to this choice. For a positive integer m suppose the absolute average of vⁿ is at most ε for every integer n with 0<|n|≤m. Then

    Z = (1/P) ∑_w b(w) ∏ᵢ v(tᵢ,wᵢ)
    average |Z|^(2m) ≤ ε + (m!)^r / P^m.

The factorization is valid even for coefficients that depend arbitrarily on all rows held fixed during this average. A coefficient depending on the selected table would violate the hypothesis. In the path construction, condition on each fresh prefix w and integrate the phase with just this row removed. All arithmetic tags and later rows read indices only. The resulting b(w) is bounded and fixed as t varies.

## What Lean checks

All theorem names are in Crease.Transfer in the crease/unified folder.

* MomentCount.lean, `match_column` and `signed_match_count`. Expand with m positive and m conjugate words. A surviving term has equal multiplicities for each index in each column. For any of P^m positive lists, matching fibers permits a permutation of that list in each column, giving at most (m!)^r negative lists. The permutations need not agree across columns.
* MomentBound.lean, `normalized_moment_bound`, `charge_bound` and `table_moment_bound`. Every other term has a nonzero signed multiplicity of magnitude at most m. Just one small factor suffices.
* MomentExpansion.lean and MomentFinite.lean, `row_moment_expansion`, `row_factorization`, `row_average_expansion` and `finite_row_moment`. These prove the actual signed expansion and the product average over every table, without assuming an expansion or independence identity.
* MomentGrid.lean, `grid_phase_bound` and `finite_row_grid_bound`. Take t uniform on j independent integers from 0 to H−1, with H>0. Set v(t)=exp(iθ∑ tₖ). At 0<|θ| and m|θ|≤1/2 one can take ε=(4/(H|θ|))^j. The Taylor remainder implies |exp(inθ)−1|≥|θ|/2 in this range. The geometric progression gives the one-sample bound, and the finite product gives its j-th power.

## Applying the estimate

For zero-based row r≥1 choose j=r, H=Q(r+1)² and θ=−2πξ/(r² H Q(r+1)). This is exactly the average of r translations, each generated as the mean of j grid samples in [0,1). With 0<η<1/2, Q(r+1)=R^(1−η+o(1)), r→∞ and r=o(log R), frequencies of size R have |θ|→0 while H|θ|=R^(η+o(1)). Thus ε falls below any fixed inverse polynomial eventually. Meanwhile log((m!)^r)=o(log R) for fixed m.

## From an infinite path law to the finite polynomial

MomentIntegral.lean proves `uniform_word_average`, `hasRowForm_of_integral` and `hasRowForm_of_affine`. For each measurable prefix cylinder of probability 1/P, integrate the remaining phase over the cylinder and multiply by P. Its modulus is at most one. These coefficients are chosen before any replacement row, so they give exactly the finite expansion of the Fourier transform of a pushforward law.

MomentTower.lean proves `grid_point_affine` and `grid_bit_row` for the concrete infinite one-bit expansion. Replacing one row changes just one term of the summable series. Subtract the point obtained by setting the same row to zero. The difference is precisely the sum of all corresponding grid numerators divided by r² H Q(r+1). This derives the needed independence of the coefficients from the actual path formula.

MomentContinuity.lean proves `grid_point_continuous` and `grid_fourier_continuous`. For a fixed path, agreeing on the first n rows limits the change to the closed-cylinder width 1/Q(n). Dominated convergence with bound one gives continuity of the transform in the table.

MomentSelection.lean proves `grid_table_selection` using the separate compactness argument in Selection.lean. Each continuous test supplies its active-row representation and an angle in range. If finite sums of the moment bounds divided by the corresponding thresholds to the power 2m stay below one, there is a common infinite table meeting every threshold. No independence of different tests is needed. The schedule, mesh budgets and global decay statement are handled separately. There is no endpoint power estimate.

**Check.** An isolated clean Lean 4.19.0 replay of the 20-module dependency closure of MomentContinuity.lean using the Study 025 verifier and pinned Mathlib accepted 177 safe declarations including 128 theorems with only propext, Classical.choice and Quot.sound. It required grid_table_selection, grid_bit_row and grid_fourier_continuous. An earlier pass on the finite part exposed an unwanted compiler specialization axiom in the integer multiplicity function. Marking that function explicitly noncomputable removed it. See the study report for the combined replay.
