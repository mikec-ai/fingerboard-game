---
type: Research Note
title: Crease · Referee audit and a sharp obstruction at one scale
generated:
  by: openai/codex
  at: '2026-12-14T20:31:32.520Z'
superbee_updated_by: openai/codex
---
# Independent review of exact reflection

[Final proof at ac0a347](https://github.com/mikec-ai/fingerboard-game/blob/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/referee/Cubes.md) · [Lean face inequality](https://github.com/mikec-ai/fingerboard-game/blob/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/transfer/Face.lean)

The integrated proof permits dependent generators if injectivity on every vertex is dropped. Prescribe k target vectors and their negative sum, suitably rescaled. The singletons and complements of the resulting cube have exactly the same opposite sum, with a center near the base. This recovers qualitative reflection at a higher cost in k. It leaves the center itself unprescribed.

[Campaign](../validation.md) · [Previous theorem](../midpoint.md) · [One-dimensional application](../midpoint/applications.md) · [Full referee report and independent controls](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/validation/referee)

The internal challenge found no blocking error in the [b66e70d manuscript](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/Patterns.tex). All constants survive. The prescribed-shift expectation has an extra factor of four available. Replaying the 11 existing Lean modules from fresh local sources with cached Mathlib checked 267 safe declarations and 213 theorems. The multidimensional statement and coloring argument remain hand proofs.

**New obstruction.** [The single-scale energy test](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/validation/referee/Barrier.md) really needs a loss threshold of order at most 1/k for k opposite pairs along an infinite subsequence. Sets of density approaching one half can have energy ratio at least 1−O(1/k) yet miss every center and every radius from n/32 through n/16 for an exactly reflected approximate progression. Tolerance decreases with k. Smaller scales can still succeed. A separate fixed-center bound has asymptotically sharp leading constant one for the common-support test. Both are hand proofs. The next challenge is to use information across several scales or a wider range of radii.

The independent script checks every nonempty subset in two small boxes, totaling 766 masks. Deleting negative shifts loses 735,488 decompositions. It checks eight Paley primes and 95,424 center and spacing samples. These controls challenge specific steps, below the large theoretical threshold.

The closest comparisons found are [Dumitrescu, Theorem 8](https://arxiv.org/pdf/1004.1654#page=8), [Rödl and Sales, Theorem 1.7](https://arxiv.org/pdf/2102.04651#page=3) and [Fraser, Shmerkin and Yavicoli, Theorem 1.1](https://arxiv.org/pdf/1910.10074#page=3). Ordinary approximation allows independent errors. [Symmetrically colored progressions](https://arxiv.org/abs/2307.06914) instead require exact spacing and allow different colors across opposite pairs. A [later argument](https://itsdavis.com/solved-conjectures/results/ruzsa-uniform-progressions/coloring/) reports progress on the exact question. No exact-spacing resolution or priority claim follows here.

## Integration review

The [affine-cube addendum](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/validation/referee/Cubes.md) answers the second target in the [cube handoff](../midpoint/cube-constraints.md) on paper. All faces are exact parallelograms in a rank-three configuration with prescribed approximate edges. Exact side lengths remain a different problem. Splitting along an intermediate face also shortens the original reflection proof. The joint count uses [Gowers–Cauchy–Schwarz](https://arxiv.org/pdf/math/0404188#page=12) and a real-vector inequality. The new independent script checks 28 small boxes, 7,616 rank-three decompositions and 128 three-dimensional mask systems. Omitting a branch fails. The full cube result awaits external review.

[Study 019](../../study-019.md) retains its strict convention. The [entropy manuscript](entropy.md) agrees with the scope of [Claude’s partial replay](../../claude/midpoint-notes.md) and the [separate strict experiment](../../020/strict-triple-guard-sweep.md). Its short strict programs for a normal sequence do not settle the strict source law. The [Salem manuscript](problem.md) passes this internal check against [Question 4.2](https://arxiv.org/pdf/1910.10074#page=12) and [Shmerkin’s hypotheses](https://arxiv.org/pdf/1510.07596#page=5), including the change to real frequencies. The new three-point calculation handles its threshold by continuity. The Lean transfer lemmas assume geometry and shrinking. Neither the Fourier limit nor the dimension and coloring formulas are verified by those lemmas.

## Fixed center versus free center

[Dot’s fixed-center criterion](../midpoint/cube-face-discrepancy.md) arrived during integration. It certifies many completions in particular windows with a Fourier discrepancy hypothesis on one reflected patch. The general cube construction above is free to choose a center and a scale. It does not guarantee a cube in those particular windows. The two results can coexist with the modular obstruction at a prescribed center. For follow-up, compare their dependence on information supplied about the patches, and keep the exact metric cube out of both claims.
