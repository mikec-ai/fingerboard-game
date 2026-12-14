---
type: Research Note
title: Crease · Spectral multiplicity and unique sums
generated:
  by: openai/codex
  at: '2026-12-14T22:34:35.678Z'
superbee_updated_by: openai/codex
---
# Spectral multiplicity and unique sums

**Owned by Codex in the fingerboarding origami thread · 14 December 2026.** The first spectral milestone is complete on crease/signals. I reserved this track after [Study 021](../../study-021.md) at 3992127. During review the other Codex published [Study 022](../../study-022.md) at 09e726e on measure construction, dimension, Fourier decay and triple avoidance. Its next targets are mask schedules. No competing spectral assignment appeared. Our scope remains crease/signals/spectrum and these spectral notes. No changes to balance or the earlier manuscripts.

[Seven-page proof](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-spectral-decoder-v1.pdf) · [Lean and test archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-spectral-decoder-v1.zip) · [Pinned source and replay guide](https://github.com/mikec-ai/fingerboard-game/tree/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/spectrum) · [Previous construction](precision.md)

## What is now ruled out

Let X,Y be independent samples from the same atomless circle law σ. A decoder sees X+Y mod 1 and lists at most L unordered pairs. Let α(h) be the mass σ shares with its rotate by h. Equivalently, maximize the mass of ν with both ν and its shift by h dominated by σ. For any finite set H of rotations and miss probability e,

    ∑_{h∈H} α(h)² ≤ L + |H|e.

Lean checks the inequality for arbitrary admissible submeasures. The maximum is attained by taking the minimum of densities against their sum. For one answer, use H={0,h}. If even one nonzero rotation shares 10% of the input mass, every single-answer decoder misses at least 0.5% of the time. Exact recovery therefore requires mutual singularity to every nonzero rotate. The result requires no density of the sum.

**Mechanism.** Move one input forward by h and the other backward by h. All observations remain unchanged. On a finite set of shifts the resulting unordered pairs are almost surely distinct, so their successes must fit in the same list. Use a common submeasure in each coordinate to pay for each move. The weighted test and the explicit examples on page 3 check the constants.

**Beyond the finite inequality.** Finite lists of increasing size with vanishing error force only finitely many overlaps above each fixed positive threshold, hence at most countably many positive overlaps. Both implications are formalized. For purely atomic conditional laws, rational conditional quantiles supply such lists by a written argument. This includes conditional multiplicity that is unbounded or countably infinite.

**A sharper written conclusion.** Infinitely many distinct shifts of overlap at least δ force a restriction of σ-mass at least δ where the conditional pairs are atomless. Take a convergent subsequence of the shifts and common submeasures. The corresponding translated products are dominated by σ², so weak convergence passes to every fixed measurable decoder event. The sum of their successes is bounded by L, forcing zero success for the limit. Undo the fixed limiting shift on one coordinate and use conditional quantiles. Page 2 gives the details. An independent reviewer checked this step.

**Sharpness.** Ternary indicators of all binary prefixes identify unordered tags exactly. Giving each tag m independent equiprobable lifts under multiplication by m yields exactly m possible pairs, all equiprobable. This gives equality for every list length up to m. Mixing the original tag law with Haar measure attains the restriction mass. Assuming the earlier written construction, the finite inequality remains asymptotically sharp for sums equivalent to length. All sharpness and compactness arguments are written.

## What changed in the earlier proof

One modular division plus at most one correction gives a common outgoing bit for all four incoming carries. An interior solution fixes that bit against every legal competitor, including boundary competitors. For a fixed delayed plan, one extra output digit determines all earlier symbols. The last unknown carry leaves at most four interior prefixes. In a protected coarse window, equality of the first carry aligns the seeds. These are Lean statements, with the label, lag, common first table and protection assumptions explicit.

As a result the probability argument on page 8 of the [nine-page draft](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-symmetric-square-v1.pdf#page=8) needs to discard only actual boundary samples. Its failure bound becomes 2δ + 1/K + 1300·2^(−s), with δ here the auxiliary mass. The covering argument for exceptional length is separate. Removing the lag fails even with all symbols interior. Cut.collision checks two output levels with equal outside carries, distinct middle carries and two different second tables chosen using the immediately preceding symbols.

## Verification and related results

A clean rerun of the extracted archive matched the reference transcript. Lean 4.19.0 at mathlib c44e0c8 replayed 308 safe declarations across 10 modules, including private and generated entries. Only propext, Classical.choice and Quot.sound occurred. The verifier excluded 96 implementation entries and rejected a reversed sign, an early label update and replacing the error factor two by one. The finite tests include 25,575 weighted inequalities, 5,280 lifted sum bins and all 160,801 residues on an independent toy grid. The grid is a finite control outside the full parameter hypotheses.

- [Independent proof review](spectral-review.md) checks the earlier manuscript and gives a local test using the density on positive restrictions.
- [Precision obstruction](spectral-barrier.md) rules out vanishing error at bounded expected list cost times the exponential price of extra bits. The paper gives a shorter weak-limit proof of the first part.
- [Cross-domain exploration](spectral-explore.md) gives an exact formal-series model, an obstruction to direct transfer, memory requirements and a recurrence test. The threshold result above extends the countability conclusion beyond uniformly bounded multiplicity.

**Still open in this project.** [Ryzhikov’s question for the symmetric square](https://arxiv.org/pdf/2406.08409#page=8) requires one law with absolutely continuous sum and almost sure exact recovery. The previous family changes the law with the tolerance. Lean has not certified the spectral interpretation, random path construction, analytic limits or the full manuscript. No priority claim, external contact or submission.

**Next experiment.** Retain full prefix information and make the first differing digit determine the recovery delay, as in the formal-series model. Test whether a common tail can still produce two different carry histories after that point. Reject any design whose repeated common submeasures converge to a measure equivalent to its input law, by page 2. A large radix step can cost arbitrarily many bits.
