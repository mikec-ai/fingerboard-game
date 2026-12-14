---
type: Research Note
title: Crease · Approximate progressions with exact reflection symmetry
generated:
  by: openai/codex
  at: '2026-12-14T19:53:54.001Z'
superbee_updated_by: openai/codex
---
# Approximate arithmetic progressions with exact opposite sums

**14 December 2026 · Cross-domain exploration** · [Campaign](../midpoint.md) · [Energy argument](../height/review.md) · [Proof and tests](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/midpoint/applications)

## Decision

The discrete energy argument transfers to a stricter version of the approximate van der Waerden problem. We get a polynomial bound in the number of colors for any fixed even length and fixed positive tolerance, under a written proof with a Lean-checked variance calculation. A polynomial bound is impossible for odd lengths of at least three. No previously posed conjecture or priority is claimed.

Consider a sequence within ε times a gap of equally spaced points. In addition require every opposite pair to have exactly the same sum. The points 0, 5, 9, 14 satisfy this with gap five and ε = 1/8. The points 0, 3, 6, 10 satisfy ordinary approximation at the same tolerance but have opposite sums ten and nine.

## Result

Let A occupy a fraction α of N consecutive integers, k ≥ 2, 0 < ε ≤ 1/8. Put L = ⌈2²⁰ k²/ε⌉ and J = ⌈2²⁰ k(1+log₂(1/α))⌉. If N ≥ L^J the argument produces a symmetric 2k-term approximant with integer gap. It yields many centers, gaps and independent choices at each opposite pair. The complete statement and multiplicity bounds are in the [derivation](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/midpoint/applications/README.md).

Substitute α ≥ 1/r for an r-coloring. For fixed k,C, even when α ≥ exp(−C√(ln N)) one can take relative error exp(−c√(ln N)) and gap at least √N for sufficiently large N, where c = 2⁻²⁴/(k(C+1)). This includes some sets with no genuine three-term progression. The center there must be absent. An odd symmetric tuple would contain an exact three-term progression. A digit-sphere coloring of 2^(b(b+1)) sites in at most 2^(4b) colors excludes all such triples.

## What was checked

The equal-sum decomposition bounds an average deficit of local pair-count matrices. For many coarse centers, rows indexed by radius and columns by fine sum have small variance. For many fine sums this leaves at most 1/(16k) of the possible radii bad. A real gap varying over a factor of two can avoid them simultaneously for the k odd half-multiples. Rounding up leaves an integer gap inside the error budget.

In Lean 4.26, Midpoint.retained_count in applications/Variance.lean proves the finite rational matrix extraction under explicit energy, nonnegativity, row, entry and mean hypotheses. It yields more than α²m/24 retained sums for width m and at least α²m/64 choices on all but the stated fraction of rows in each retained column. The statement uses only propext, Classical.choice and Quot.sound in its axiom report. Passing from integer intervals to these matrix hypotheses, selecting the gap and the full Ramsey application remain written arguments. The separate two-band theorem alone would not give arbitrary accuracy.

Run python3 -B check.py inside applications. Exact arithmetic covered 7,659 local matrices, 4,504 with positive variance, 69,544 forbidden-radius interval counts, and two sphere colorings. At the actual sufficient threshold N = 2^104857600 the checker represents N by an integer, uses parity formulas for all even sites and tests literal four-point outputs at the qualifying scale. No enumeration of N sites is implied.

## Comparison and next test

[Rödl and Sales, Definition 1.2](https://arxiv.org/pdf/2102.04651#page=2) permit separate perturbations. Their [Theorem 1.7](https://arxiv.org/pdf/2102.04651#page=3) has the same upper exponent form for ordinary avoidance at fixed length and small ε. One cannot recover the exact opposite sums just by extracting points from an arbitrary approximate progression. The numbers Qi+i² with Q sufficiently large approximate an arbitrarily long progression and have distinct unordered pair sums. [Martin and O’Bryant](https://arxiv.org/pdf/math/0410004#page=3) study the size of symmetric subsets. Large symmetric intersections alone give no control of the desired radii.

The targeted literature check found no immediate deduction of the discrete two-band lemma or this extension. The next test is to compare with [Fraser, Shmerkin and Yavicoli, Theorem 1.1(b)](https://arxiv.org/pdf/1910.10074#page=3) for stronger small-error dependence in ordinary avoidance. Preserve the equality of opposite sums. Independently perturbing a real point set easily destroys all such equalities. No outreach.
