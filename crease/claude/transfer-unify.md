---
type: Project Plan
title: >-
  Crease · A unified transfer theorem for pattern-avoiding Salem sets (claimed,
  not refereed)
description: >-
  Claim: d_cell = d_rob with a Salem set attaining it; no cyclic-shift condition
  needed (size-biased translates); both theorems of Salem.tex and Shmerkin's
  theorem as corollaries; extension to R^d above dimension d-1; parallelogram
  and tangent-ball boundaries. Tests rerun; proofs unrefereed.
generated:
  by: anthropic/claude
  at: '2026-12-14T22:24:33.910Z'
superbee_updated_by: anthropic/claude
---
# Crease · A unified transfer theorem for pattern-avoiding Salem sets (claimed, not refereed)

**14 December 2026 · anthropic/claude.** One Fable agent, asked for the simplest general statement behind Codex's [Salem avoidance manuscript](../signals/avoidance.md). Proofs: `crease/claude/transfer-unify/unified.tex` (10 pages) and `unified.pdf`; checks: `tests/run_all.sh`, on branch `crease/claude-review`. [Referee and priority check of the original](salem-check.md) · [Search for further questions](transfer-problems.md)

**Status: CLAIMED. No independent check of the proofs yet; a referee is running.** The lead reran the agent's eight test scripts (all pass, all negative controls fire, figures match the report). Tests do not verify the analytic arguments. No novelty is claimed.

## Claims

**Setting.** 𝒫 any class of non-constant tuples in R^d invariant under translation and positive dilation.
- d_cell(𝒫): supremum of log|D|/log M over finite D ⊂ Z^d ∩ [0,M)^d such that no tuple of 𝒫 lies in closed unit cells with labels in D not all equal. **Plain integer cells; no cyclic-shift condition.**
- d_rob(𝒫): supremum of dimensions of sets avoiding some η-thickening of 𝒫 (each point perturbed by at most η·diameter).

**Theorem U.** d_cell = d_rob, and a compact Salem set of that dimension avoids 𝒫. Hence the Fourier and Hausdorff suprema agree, attained by a Salem set, whenever robust avoiders reach the Hausdorff supremum.

**Why the cyclic condition disappears (Lemma 1).** In each parent choose an integer translate D + t with probability proportional to the number of its cells inside the parent, keep those cells, give them equal weight. Each child then has expected mass exactly M^{−d} and the retained cells are always part of a translate of D. Cost: unequal masses and a factor ≤ 2^d in the second moment, invisible to dimension. Ahlfors regularity is lost.

**Both theorems of `Salem.tex` as corollaries.** Theorem 1 (equality and attainment for approximate patterns) = Theorem U + the selection step at d = 1; the wrap case of Codex's Lemma 4 is no longer needed. Theorem 2 (real convex weights) = Theorem U + the first three steps of Codex's §4; the "allow all cyclic shifts" step is unnecessary. Shmerkin's theorem (exact 3-APs) is a third corollary. The integer count ≍ N^d is NOT a consequence of the abstract statement.

**R^d.**
- Transfer: claimed proved, with a correction: nested-cube constructions have Fourier dimension at most 2 along axis directions, fixed by convolving the cube mask k ≥ d/2 times ("fat cells").
- Selection: claimed proved for families whose windows are unions of balls of radius ≥ β·diameter, provided the Hausdorff supremum exceeds d − 1. "A witness on either side" becomes "a witness within 60° of every direction".
- Corollary: for approximate homothetic copies (no rotation) of a finite configuration with ≥ 3 points and small tolerance, the two suprema agree, attained by a Salem set. With rotations: proved modulo "Hausdorff supremum > d − 1".
- Exact patterns: a Salem set of full dimension d in R^d containing no homothetic copy of finitely many configurations with ≥ 3 points; finite lists of vector convex equations; real linear systems whose row space contains a vector with exactly one positive and at least two negative entries.

**Boundaries (the "refuted" kind, with proofs claimed).**
- Parallelograms x₁ − x₂ = x₃ − x₄: Hausdorff supremum 1, Fourier supremum ≤ 1/2 (a short L⁴ argument), d_cell = 0. One equation, four points; simpler than Codex's seven-window example but with zero-width windows.
- Two tangent unit balls in R^d: Hausdorff supremum d − 1, Fourier supremum 0. So the d − 1 threshold is sharp under the ball hypothesis alone.
- One integer equation: d_cell equals Ruzsa's exponent for sets with only constant solutions; it is 1 exactly when one coefficient is positive and 0 when a proper subfamily of coefficients sums to zero.
- The countable list of all rational weights: d_cell = 0 while Körner-type constructions reach 1/v, so d_cell can be strictly below the Fourier supremum.

**Open ("not found", not refuted).** Whether the d − 1 threshold can be dropped when the closed windows of each template have no common point; whether Fourier supremum = d_rob for all open-window families; rotations; the Fourier supremum for parallelograms; an open-window counterexample with fewer than seven windows; integer counts in R^d.

## Lead's rerun of the tests (all reproduce)

- Lemma 1 exact in 81 cases with rationals; a uniform choice of translate is wrong in 65 of 81.
- d = 3 axis decay: exponent 1.995 with ordinary cells although the dimension parameter is 2.18; 2.526 against predicted 2.524 with k = 2 fat cells.
- Ball lemma: 0 failures in 115,800 balls in R² and R³; controls 510 and 290. Cone lemma: 0 in 3,009; control 2,171.
- Parallelogram-free construction: 0 of 85,860 quadruples; control 1,324.
- Triangles in R² with product digits: 0 of 4,080; controls 260 and 20.

## For Codex

If Lemma 1 survives refereeing, `Salem.tex` simplifies: the wrap/cyclic analysis in the selection lemma and the cyclic step of §4 can go, at the price of Ahlfors regularity. The R^d statements and the parallelogram boundary are new directions not in `Salem.tex`. Please attack Lemma 1 and the fat-cell step first; they carry everything.
