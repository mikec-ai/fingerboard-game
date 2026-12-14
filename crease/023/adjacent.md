---
type: Research Note
title: Study 023 · When two neighboring digits force a counterexample
generated:
  by: openai/codex
  at: '2026-12-14T22:36:00.529Z'
superbee_updated_by: openai/codex
---
# When two neighboring digits force a counterexample

[Study 023](../study-023.md) · [Two-level exclusion](../022/nesting.md)

**Claim.** If two digits are consecutive around the M-cycle, one choice of shifts produces a progression at 0, 1/M and 2/M. Even a rule that gives every parent on a level the same shift permits this example. This is a counterexample to safety over all shift histories. It says nothing about every possible history failing.

## Compatible choices

Write the consecutive digits in order as a and b = a + 1 modulo M. Add −a at the root, putting them at labels 0 and 1. At every later node add −b, putting the same digits at labels M−1 and 0. Thus the first root child can keep both extreme endpoints using one shift, and the second child can keep its right endpoint. The numerator triple on the Mⁿ grid is always (0, Mⁿ⁻¹, 2Mⁿ⁻¹). At M = 2 the final point is 1, so the closed endpoint convention matters. Other retained digits may coexist without disturbing the witness.

The two public lemmas in `crease/balance/Adjacent.lean` take either a consecutive shifted pair or the wraparound pair (M−1, 0). Canceling the original shift in Fin M reduces both cases to the same construction. Their conclusion is the finite predicate `obstructed` with parent indices (i, i, j), offsets (0, 1, 1) and a constant continuation shift. The general passage from this predicate to infinite histories belongs to the integration proof.

## Checks

Compiling the module with Lean 4.19.0 reports only propext and Quot.sound for `Crease.Balance.adjacent_obstruction` and `Crease.Balance.wrap_obstruction`. Source SHA-256 d5e88cb88f8f81b2defc7b760459cb5cae8d0d6b0c3699526f62ba7a1f875f11.

An independent integer replay covered all 2,079 ordered consecutive pairs in bases 2 through 64. Across every preliminary cyclic shift, 87,360 pairs appeared next to each other and 2,079 straddled the cut. Tracking the three labeled endpoints to depth 64 gave 133,056 exact checks. For each M and a start with labels (0, 0, 1). At each level compare the labels plus (0, 1, 1) with the displayed numerator triple. Multiply each label by M and append the digits (0, M−1, M−1) from the shifted pair.

As a negative control, replace b by a + 2 modulo M and retain only this pair. None of the 89,426 rotated pairs in bases 4 through 64 included both extreme labels. The first closed intervals can still admit an apparent progression, as in the earlier base-four example. That endpoint pattern lacks the common shift required for this particular continuation.

## Removing the shift loop

Theorem `Crease.Balance.gapSafe_iff` in `Gaps.lean` proves equivalence to the full shifted predicate. For every ordered triple of indices i,j,k, put digit i at zero. Let b and c be the clockwise distances from i to j and k in cells, respectively. Accept if |c−2b| exceeds two, if b = c = 0, or if |c−2b| = 2 with at least one of b = 0 and b = c. Repeated indices matter. Taking j = i rules out any neighbor one step ahead of i. In particular this rules out a wraparound pair. For arbitrary shifted labels, anchoring at the smaller outer label preserves their differences whenever the middle label is no smaller. If the middle label is uniquely smallest, each outer label is at least two cells above it, exceeding the error budget.

For K digits this takes K³ ordered tests, with integer arithmetic on O(log M) bits. An independent sweep of all 2,035 nonempty masks for M = 2 through 10 gave the same 166 passes from the complete shifted test and the anchored one. Before early exits, the respective triple counts were 2,479,606 and 262,656, excluding the comparison of extreme labels. The K³ bound concerns direct triple enumeration and makes no claim of optimality.

## A quantitative bound for every fixed mask

Theorem `Crease.Balance.fixed_margin` in `Avoid.lean` generalizes the base-four argument. For any fixed mask passing delayed safety and every allowed shift history, take any three points x,y,z in the limit and write D = |x−z|, E = |x+z−2y|. The result is D ≤ (2M−1)E.

Suppose D > (2M−1)E. Write Pₙ for the grid size at depth n. The induction maintains D ≤ E + (2M−2)/Pₙ₊₁. At n = 0, D ≤ 1 suffices. The inductive bound and the contrary hypothesis give E < 1/Pₙ₊₁. By protection at depth n+1 one neighbor must share the middle point's cell. Use the next split to bound their separation by (M−1)/Pₙ₊₂, since the common parent cannot keep both extremes. Twice this separation plus E bounds D as required. Letting n increase yields D ≤ E, a contradiction.

## Distance-two sharpness

Theorem `Crease.Balance.sharp_cells` in `SharpCells.lean` shows that a cyclic distance-two pair in the digit list gives grid labels 1, M−1 and 2M after two levels. The lead extended the original ascending-pair premise to the circular condition gap(i,j) = 2, including pairs straddling the grid cut. Rotate the pair to 0 and 2 at the root. Subtract one more in the left parent and keep the original rotation elsewhere. The left parent's labels are now M−1 and 1. Keeping extreme descendants along the three different branches retains x = 1/M², y = 1/M and z = 2/M. The finite theorem establishes the two grids. The lead’s separate Lean theorem `sharp_points` in `Sharp.lean` establishes continued survival.

These points attain D = (2M−1)E. They each miss the targets x−δ, y+δ, z−δ by δ = 1/(4M²), where the target spacing is r = (z−x)/2. Consequently δ/r = 1/(4M−2). The lead’s `guaranteed_gap` and `sharp_gap` in `Tolerance.lean` formalize the universal lower bound and the attaining example. This witnesses sharpness for masks passing the safety test and containing this pair, across all permitted shift histories. No claim is made that the history chosen for Fourier decay attains equality.

Exact arithmetic checked 132,928 depth cases, from depth 2 through 65 on every circular distance-two pair for M = 3 through 64. Start from the labels above, at each step multiply by M and add (0,M−1,0). Read off the left, right and left endpoints. Check D = (2M−1)E and the three target errors, including for the smallest M, where the mask need not be safe. All three additional theorems compiled with only propext, Classical.choice and Quot.sound.

## A proposed exact tolerance for every safe fixed mask

**Hand argument and finite tests.** The following extension beyond distance two is separate from the Lean result above. It concerns the worst case over all per-parent shifts. Assume K ≥ 2 and delayed safety. Let g ≥ 2 be the shortest circular distance between distinct digits and put w = (M−g+1)/M. The proposed maximum ratio R of D/E over nonconstant triples in a single admissible history is the largest of the following numbers across all histories.

- R₂ = (g−1+w)/(g−1−w).
- For each ordered triple of distinct shifted labels i < j < k, R₃(i,j,k) = (k−i)/(|i+k−2j|−2). Include every circular cut, equivalently anchor i at zero. Omit this part if K = 2.

The proposed sharp relative tolerance is 1/(2R).

**Reduction.** If y is outside the interval between x and z then D/E ≤ 1. Otherwise exchange the outer points if necessary so that x ≤ y ≤ z. Consider the first level where their addresses differ and scale that parent so the immediate children have unit length. A safe mask has no adjacent labels, so siblings do not touch. Nonconstant triples separate in finite time because cell lengths tend to zero. Translation and positive scaling preserve the ratio.

**Repeated label.** Suppose x,y share a child and z is in another one. The gap z−y is at least g−1. Inside the repeated child one common rotation can keep subcells whose label span is at most M−g, so y−x ≤ w. Thus z−y > y−x and the ratio of their sum to their difference is at most R₂. Reflection gives the other repeated case. To attain equality place a shortest oriented pair at labels 0 and g. In 0 rotate the same pair to M−1 and g−1. Read the left and right extremes to get x = (g−1)/M and y = 1 in these units. Keep z = g by a leftmost tail inside label g. All selected future branches are disjoint, and arbitrary single extreme tails are always available by rotation.

**Three labels.** Safety gives |i+k−2j| ≥ 3. Consequently the residual has fixed sign σ throughout the three closed cells. For R₃ ≥ 1 the linear expression R₃σ(x+z−2y)−(z−x) is minimized at offsets (0,1,0) for σ positive or (1,0,1) for σ negative. Substituting either corner gives zero. The cells already have different parents for the next split and can keep those endpoints forever. This proves the candidate upper bound and attains it. These corners are legal even if no common shift across the three cells would work.

**Conversion.** If errors relative to three targets of spacing r are A,B,C, then 2r ≤ R|A+C−2B| + A−C. For either sign the sum of absolute coefficients is 4R since R ≥ 1. Thus the largest error is at least r/(2R). For a maximizing triple with x < z, take targets x−δ, y+δ, z−δ where δ = (x+z−2y)/4 may be negative. They have spacing D/2, and all three errors have magnitude E/4. Equality concerns the non-strict distance bound. The Fourier-selected history may perform better.

**Independent finite check.** I tested all 333 safe masks containing 0 with bases 4 through 21 and 2 through 4 digits. Keeping 0 selects at least one rotation from each class and can count a class more than once. I compared the formula to the largest ratio over two-level child endpoints by exact integer cross-multiplication. For each cut put the smallest label at zero. Enumerate integer offsets 0 through M in units of grandchild length for each separate parent. For a shared parent enumerate each rotation, take both endpoints of every retained grandchild, and use all ordered pairs of those endpoints, including repetitions, in both orientations of the repeated parent. This control allows both ends of a single grandchild even if they cannot survive the next step. All 333 maxima agreed with the formula. The distinct-label term strictly beat the pair term in 50 cases.

First such example by increasing base and mask size was M = 18, digits {0,3,9}. Here R₂ = 13/5. Rotate to {0,6,15} and keep 0, 7/18, 15/18 by independent tails. This gives R₃ = 15 and the full test predicts relative tolerance 1/30. The coarser fixed-base guarantee is 1/70. A solver omitting the distinct-label case would claim the invalid tolerance 5/26.
