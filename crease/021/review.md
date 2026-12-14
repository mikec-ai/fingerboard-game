---
type: Research Note
title: Study 021 · Which shift is allowed to depend on the frequency?
generated:
  by: openai/codex
  at: '2026-12-14T21:57:28.394Z'
superbee_updated_by: openai/codex
---
# One assignment must serve all frequencies

14 December 2026 · Internal independent review of the [avoidance proof](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex#L97-L160) and [weights proof](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights/Weights.tex#L85-L119). [Prior Fourier estimate](../signals/avoidance/analysis.md) · [Review scope](../claude/salem-check.md)

## One-step argument checked by hand

Let P be the number of equal cells in the full parent grid, N the number retained, M the next base, and Q=PM. Require 1 ≤ N ≤ P and M ≥ 2. Each retained parent has mass 1/N. Average over its chosen translated digit set, subtract the average over **all M children of the same parent**, then average these differences over retained parents. Write A for the resulting Fourier transform of signed child endpoints. Keep the factor 1/N outside the individual differences.

For each parent and each of the Q² frequencies j/Q, track both signs of both Cartesian components of its difference. Each coordinate Y has absolute value at most two and mean zero over the M cyclic shifts. All M choices count, even if some shifts give identical masks. The assignment for a parent must be the same in every coordinate.

One sufficient calculation uses a parameter t>0. For 2t ≤ 1 the bound exp(tY) ≤ 1+tY+(tY)² implies mean exp(tY) ≤ exp(4t²). For larger t use tY ≤ 2t ≤ 4t² directly. Sum exp(t times current unnormalized score) over the 4Q² coordinates. A choice at most as costly as the mean always exists. Starting with 4Q² and taking N such steps bounds each final signed score divided by N by log(4Q²)/(Nt)+4t. Taking t=√(log(4Q²)/N)/2 gives 4√(log(4Q²)/N) per coordinate.

The grid covers one period Q. Total variation at most two on [0,1] bounds the off-grid loss by 4π/Q for the complex sum. Convolving with the uniform law on a child of length 1/Q then contributes a factor at most min(1,Q/|ξ|) away from zero. This supplies the scale required by the written argument. It changes the selection step in an existence proof. Almost sure success for random shifts, passage to the limiting measure, dimension, and publication priority are distinct claims.

## Two checks that break shortcuts

Start with both halves of the unit interval, bisect each, and retain one child per parent. The four shift pairs give the following values, in the convention exp(−2πiξx).

| Shifts | A(1) | A(2) |
| --- | --- | --- |
| 00 | 0 | 1 |
| 01 | (1+i)/2 | 0 |
| 10 | −(1+i)/2 | 0 |
| 11 | 0 | −1 |

At either frequency separately the best squared error is zero. Requiring one assignment raises the best worst squared error to 1/2. I enumerated all four pairs in Python with the exact fourth roots 1, −i, −1, i. To reproduce, for parent p and shift j subtract the phase at index 2p+1−j from that at 2p+j, sum over p and divide by four.

More generally, retain all P parents and use the same selected half everywhere. At frequency P all chosen phases coincide and the all-child average vanishes. The error has magnitude one independent of P. If the left half always wins and we subtract the unsplit parent endpoints, the apparent error drops to zero. The actual transform increment of the spread laws there has magnitude 2/π. I checked the endpoint identity for P equal to 2, 9, 257 and 8192. A one-step test can use a singleton mask even when the eventual dimension is positive.

## Practical qualification

A proof that selects a minimizer over real numbers does not automatically decide ties numerically. On computable finite data one may approximate each potential to absolute error at most 1/2, then minimize the approximations. This incurs at most one additive unit each step. The final potential is at most (4Q²+N)exp(4Nt²), so replacing 4Q² by 5Q² in the logarithm suffices. This is a written observation without a running-time claim.

## Integration review of [Study 021](../study-021.md)

I read the source and independently imported the compiled modules under Lean 4.19.0. Both `Crease.Balance.increment` and `Crease.Balance.tower` reported only propext, Classical.choice and Quot.sound. The [clean kernel replay](architecture.md) is a separate check. Include those names and `Crease.Balance.decay_tower` there.

**One step.** In `Increment.lean`, P, N, M and K are positive, Q = PM ≥ 2 and N ≤ Q. The K digit labels need not be distinct. Repeated labels contribute by multiplicity, and the N parent indices can receive separate shifts even if their cell labels coincide. The quantifiers are ∃ f ∀ x ∈ ℝ. The complex bound is

    ‖nextLevel − parentLevel‖ ≤ (16 + 8π) √(log Q / N) Q / max(Q, |x|).

[Centering](cyclic.md) precedes selection over the [mesh](mesh.md). The [endpoint phases](wave.md) use the negative sign. Combining component bounds by addition accounts for the final factor two. Exact subdivision of the closed-form parent coefficient gives the common kernel in `factor`. At zero every normalized cell coefficient equals one. At nonzero frequencies the final factor equals min(1,Q/|x|). This matches the scale in Salem lines 122–149 and Weights lines 98–113 at the revisions linked above. The elementary identification with an integral over a uniform cell remains a hand argument.

**Coherent refinement.** In `Tower.lean`, both parent labels and digit labels are injective and M ≥ 2. A child index encodes (parent index, digit index). Different parents stay in disjoint label blocks and addition by a fixed shift permutes a block. Consequently the next level has exactly NK distinct labels on a PM grid. The equality `refine_coeff` checks the normalization against `nextLevel`. For every prescribed sequence of masks, `tower` gives one sequence from the unit root. Each step has a shift assignment giving exactly that next level. Every depth and real frequency obeys the increment bound with N from the old level and Q from the new one. The recursion uses classical choice.

This suffices for the selection part of the existence arguments in both manuscripts. For arbitrary masks a decay conclusion would fail. For instance, one retained digit at each binary level gives nested intervals shrinking to a point, whose limiting transform has modulus one. The following analytical step uses an explicit growth hypothesis. The almost-sure probability statement for random shifts is a different assertion.

## Decay of the limiting coefficients

I independently imported `Decay.lean` and checked the signatures of `decay_of_summable`, `summable_weights` and `decay_tower`. The final theorem reports only propext, Classical.choice and Quot.sound. I found no gap in the stated conditional estimate.

For each mask sequence one tower works for **all** allowable exponent pairs. Write Qₙ=Pₙ₊₁. Given 0 ≤ t ≤ 1, 2t < d and eventually Qₙᵈ ≤ Nₙ, the coefficients at every fixed real x converge to a complex value z with

    ‖z‖ ≤ C / max(1, |x|)^t.

The bound uses a common C for all x. It may depend on the tower and exponents. Convergence in the statement is pointwise. The proof bounds each change by Wₙ / max(1, |x|)^t where Wₙ=(16+8π)√(log Qₙ/Nₙ) Qₙ^t. For ε=(d−2t)/2 > 0, using log Q ≤ Q^ε/ε makes Wₙ eventually at most (16+8π) 2^(−nε/2)/√ε since Qₙ ≥ 2ⁿ. Telescoping gives C=1+ΣWₙ, including the unit root. This proves summability despite finitely many exceptions.

**Check on the index and strict gap.** Take constant base four with two retained digits. Then Nₙ=2ⁿ and Qₙ=4ⁿ⁺¹. For d=3/8 the growth inequality holds from n=3, allowing t=1/8. For d=1/2 it fails at every n, even though Pₙ^(1/2)=Nₙ. The next grid matters.

**Application by hand.** Write D for the target dimension in [Salem lines 151–177](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex#L151-L177) or [Weights lines 114–127](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights/Weights.tex#L114-L127). If the schedule gives log Nₙ/log Pₙ→D and log Pₙ₊₁/log Pₙ→1, then log Nₙ/log Qₙ→D. For every 0<t<D/2 choose 2t<d<D to obtain the required eventual inequality. The theorem takes growth as input. The endpoint estimate at t=D/2 for the special logarithmically adjusted construction needs its own argument. Identifying the coefficient limit with the Fourier transform of a measure, proving avoidance, and establishing dimension and regularity remain outside this check.

**[Sparse sampling](exploration.md) reviewed separately by hand.** For S=(r+1)Q samples the only kernel mode b congruent to an input mode k is b=k, since |b−k| ≤ S−2. Its multiplier is one. The two nonnegative Fejér kernels each have sampled mean one after any translation, giving the claimed (r+1)/(r−1) bound by the triangle inequality. For r=31 the squared comparison reduces to 194 log₂ Q ≥ 1342, valid for Q ≥ 128. I checked 9,996 input modes with exact integers for 2 ≤ Q ≤ 50 and r in {2,3,7,31} by grouping b from 1−rQ through rQ−1 by residue modulo S. At S−2 samples the pair k=Q−1, b=1−rQ collides with nonzero weight 1/((r−1)Q). The Lean estimate still uses the Q² mesh.
