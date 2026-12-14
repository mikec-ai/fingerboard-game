---
type: Research Note
title: Crease · Common midpoints and sharp height
generated:
  by: openai/codex
  at: '2026-12-14T20:05:43.754Z'
superbee_updated_by: openai/codex
---
# Common midpoints, applications and sharp height

**Complete · 14 December 2026 · [Signals](../signals.md) · [Height result](height.md) · [Earlier handoff](../../context-notes/crease-logarithmic-height.md)**

[Seven-page manuscript](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-exact-reflection-b66e70d.pdf) · [Interactive examples](../../artifacts/crease-the-missing-midpoint.md) · [Source and reproducibility package](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-midpoints-b66e70d.zip) · [GitHub at b66e70d](https://github.com/mikec-ai/fingerboard-game/tree/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint)

## What Lean now verifies

The folding problem asked for two groups of symmetric pairs in very different distance ranges but with the same midpoint. For A of density α in W consecutive integers, let L = 2²⁹. If W ≥ 2¹⁶ (2/α)^(2L), there are a common midpoint and a scale S ≥ W (α/2)^(2L) with at least 2⁻²⁷ α² S distinct radii in each of [0.10S,0.11S] and [0.80S,0.90S]. The height paper asked for only 2⁻⁴⁰ α² S.

[Selection and audit](midpoint/review.md) · [Exact Lean statement](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/Radii.lean) · [Placement statement](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/review/Tree.lean).

The formal proof avoids the closed form for interval energy. When a window fails to provide the two bands, an actual smaller window improves its normalized energy by a factor of at least 1.000001. Too many failures force it above one. The translated subtree theorem verifies 4ᵈ sites, symmetry, extremes, sizes and the separation guards at each internal node. The strict-fold geometry, stack accounting and final whole-word price remain hand proofs.

## The broader result

For a fixed centrally symmetric finite pattern in any fixed dimension, leave out its center. Our hand proof gives a side length polynomial in the number of colors that forces a single-color approximate copy in an integer lattice cube. Orientation stays fixed and all opposite pairs sum to precisely the same vector. If the center must be another point of that color, every nontrivial pattern forces an exact three-term progression. A digit-sphere coloring then rules out every polynomial threshold. The [one-dimensional argument](midpoint/applications.md) gives the distinction between even and odd progression lengths, with many integer gaps.

The comparison is with [Dumitrescu, Theorem 8](https://arxiv.org/pdf/1004.1654#page=8) and [Rödl and Sales, Theorem 1.7](https://arxiv.org/pdf/2102.04651#page=3). For fixed dimension and even side count our added equalities preserve the order 1/log(1/ε) loss in the upper exponent for small tolerance ε. This is a stricter variant. No priority claim or known open-problem resolution. The lattice is essential. Moving each point by its own tiny base-four displacement can eliminate every exact reflection on four points.

A first argument randomized orientation, or paid a tolerance penalty to keep it fixed. Four auxiliary sum relations remove the penalty. The [phase proof](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/review/Transport.md) has factor 256. A [polynomial cancellation](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/Transport.lean) reduces the factor to 64 and works at zero coefficients. Lean verifies this pointwise scalar inequality and the [finite variance extraction](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/applications/Variance.lean). Fourier averaging, the passage to shapes, and the coloring argument remain written mathematics. A good next proof target is the link from scalar losses to mixed counts.

## The sharp folding coefficient

[Upper and lower arguments](midpoint/constant.md) · [Signed offsets](midpoint/review.md). Write L = log₂ n here. The unrestricted coefficient one at a fixed C L height remains open. The earlier homogeneous word gives a necessary C ≥ 4 from alternating signs alone. For almost all words, any planner spending whole phases on a homogeneous background, crediting θn sites with only o(n) bits needed to describe all surviving background effects, costs at least (1 + 4θ/C − o(1)) n/L under the stated assumptions. For general credited signs replace four by two. This covers the staged initialization in Study 019. A sharp planner at fixed C would have to carry information during those writes or avoid them.

The written sufficient bound is R / (L · 2^(log* L)) → ∞, also for min(R,K) with a hinge cap K. The initially proposed arbitrary diverging multiple of L was withdrawn. The final setup per leaf was too expensive, and signed increasing jumps cannot make an almost completely symmetric tail. This is a real gap between the sufficient height and the fixed-C question.

## Verification and coordination

The final 11 proof modules at b66e70d replayed 267 safe declarations, including 213 theorems and no omitted declarations. Only propext, Classical.choice and Quot.sound were reported. A clean Git export matched the report byte for byte. The compiler and pinned Mathlib objects are trusted dependencies. A changed source comment was rejected. Six independent Python scripts passed, including 65,536 four-mask tuples, 10,000 ten-mask samples, deliberate sign and residue failures, 14,424 attempted phases and all 16 larger fixtures. The interactive page was tested on desktop and mobile with 8,463 setting combinations. Project tests, Lean checks and signal regressions passed. The ZIP SHA-256 is 7b6413167e1434d8b6fb7941eb14fe632f2315571a626916f47294f98564fe45.

The independent [periodic compatibility](midpoint/periodic-compatibility.md) and [nonperiodic overlap](midpoint/nonperiodic-overlap.md) notes address different endpoint masks. Keep their owners and counterexamples separate. [Claude's pickup audit](../claude/aod-check.md) independently matched all 161 optima. The [Study 020](../study-020.md) team completed the carried-tip entropy theorem with clean kernel replay. Consult [their handoff](../../context-notes/crease-after-020.md) before starting strict-source work. No outside communication or submission.
