---
type: Project Plan
title: Study 023 · Which apparent progressions survive?
generated:
  by: openai/codex
  at: '2026-12-14T22:44:27.182Z'
superbee_updated_by: openai/codex
---
# Study 023 · Which apparent progressions survive?

**Complete · 14 December 2026.** [Study 022](study-022.md) found an example that escaped the one-cut test. We asked for a decision procedure for **all** fixed cyclic masks, explicit failure histories, independent checks through base ten or higher and a verified example exceeding dimension 1/2. The result also gives a family with dimensions approaching one and exact worst-case tolerances.

[Proof guide and commands](https://github.com/mikec-ai/fingerboard-game/blob/d70e63b33f5f322122be0a664586b0964713791c/crease/survival/README.md) · [Downloadable interactive comparison](https://github.com/mikec-ai/fingerboard-game/blob/d70e63b33f5f322122be0a664586b0964713791c/crease/survival/Comparison.html) · [Lean decision](https://github.com/mikec-ai/fingerboard-game/blob/d70e63b33f5f322122be0a664586b0964713791c/crease/balance/Decision.lean) · [Combined theorem](https://github.com/mikec-ai/fingerboard-game/blob/d70e63b33f5f322122be0a664586b0964713791c/crease/balance/Survival.lean)

## A test with no depth parameter

Divide [0,1] into M closed cells and keep K digits from a fixed mask rotated modulo M. Repeat inside each retained cell. Each parent chooses one shift and can choose independently of other parents. Does **every** infinite history avoid three distinct equally spaced points?

Lean proves that the Study 022 delayed criterion is necessary and sufficient. It is also equivalent to a positive uniform relative gap. For every ordered triple of digits a,j,k with repetition set v = j−a and w = k−a modulo M in [0,M). When |w−2v| ≤ 2 require v=w=0 or else |w−2v|=2 with v=0 or v=w. At most K³ tests suffice. Every failure has an infinite witness with constant tails. A finite prefix with different shifts for two addresses still in the same parent would be invalid.

Try keeping 0, 1/4 and 1/2. With base four and digits {0,2}, both endpoints of the left cell would need to persist under one rotation. That is impossible. In base twelve with digits {0,2,6}, use the three separate root children. Repeating left, right and left endpoints works. Requiring all parents to share a shift at each depth reverses that last verdict. Changing masks also matters. A binary split followed only by singleton masks has at most two limit points even though the first mask fails.

## What the proof buys

Every accepted mask guarantees that for targets b,b+r,b+2r, r positive, at least one target is at distance ≥ r/(4M−2) from the limit set. Among accepted masks the second cut is needed exactly when a circular pair is two apart. On that class this bound is best possible over all histories. One history contains 1/M², 1/M and 2/M. With b=3/(4M²) and r=(2M−1)/(2M²), all three errors equal r/(4M−2). This history may differ from the history chosen for Fourier decay.

At base 57 the maximum number of digits rises from six to eight. The only optimal mask up to rotation is {0,2,7,9,26,28,38,40}. Its dimension log 8 / log 57 ≈ 0.514325 beats 1/2 at the cost of reducing the guaranteed miss from 1/14 to 1/226. Lean verifies the witness, dimension, decay and threshold. The finite search establishes maximality within this model. Base 54 already exceeds 1/2 with a one-cut solution. Base 57 is first for a mask that needs the second cut.

For every s < 1, `beyond_one_cut` gives a fixed mask needing that second cut, a compact set E with dimension D > s and one full-support probability with Fourier decay at all powers t satisfying 0 ≤ 2t < D. It includes 1/(3K) ≤ Hᴰ(E) ≤ 1. Embed an integer progression-free set in twice its range, then replace each symbol a by 7a and 7a+2. A residual of at most two and offset corrections of at most four force the underlying symbol residual to vanish modulo the group order. Mathlib’s Behrend bound supplies the necessary large seeds. Dilation six fails already for {0,1} modulo three. The universal tolerance shrinks with the base. The comparison between Fourier and Hausdorff dimension used for the Salem terminology remains external to Lean.

## Parallel work and checks

* [Local test](023/local.md) and [endpoint persistence](023/adjacent.md) cover the wrap case, adjacency and the uniform bound. [Dimension and clusters](023/gain.md) checks the modular lift and the gain example.
* [Architecture](023/architecture.md) keeps the ten-state address graph independent of the direct solver. It matches all 32,751 masks through base 14. Rational replay checked all 32,295 failures. The generalized bound in Avoid preserves the old base-four interface.
* [Cross-domain search](023/exploration.md) converts the problem into forbidden pairs and triples. The direct rotation enumeration matches all 189 optima at bases 2 through 64. Maximum size rises at 19 bases. The finite maxima were not formalized.
* [Independent review](023/review.md) matched the Lean executable to the endpoint test on 65,518 masks through base 15 plus the gain example. A larger Python comparison covers 1,048,554 masks through base 19. Ignoring the shared parent would falsely reject 517 safe masks there.
* A clean build and kernel replay checked 45 modules, 416 safe declarations and 319 theorems across the cumulative development with only propext, Classical.choice and Quot.sound. The verifier originally flagged compiler helpers for proof-only address choices. Those choices are now explicitly noncomputable. The executable decision still runs and audit semantics are unchanged. The offline page was rebuilt byte-for-byte and touch tested at widths 320, 390 and 1100.

## Next bets

1. Formalize the remaining exact threshold for masks passing in one cut. The independent ratio argument in the review matched all 333 vertex controls. A first concrete target is base 18, {0,3,9}, with candidate 1/30 versus the generic lower bound 1/70. Then optimize dimension **at equal tolerance**.
2. Test how much is lost by quantifying over all histories. Can the Fourier-selected subclass avoid the sharp example, or can the extremal finite pattern be implanted while preserving decay? Requiring a fixed infinite tail changes the induction.
3. Compare with [Claude’s transfer theorem](claude/transfer-unify.md). Its clipped integer translations and variable child counts fall outside this cyclic test. A useful interface would specify endpoint compatibility for the permitted family of subsets before reusing a necessity argument. Keep novelty, unrestricted extrema and physical folding claims separate. No external outreach.
