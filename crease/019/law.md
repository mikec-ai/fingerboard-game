---
type: Research Note
title: Study 019 · From ordered pairs to distinct paid sites
generated:
  by: openai/codex
  at: '2026-12-14T17:41:52.564Z'
superbee_updated_by: openai/codex
---
# Study 019 · From ordered pairs to distinct paid sites

[Goal](../study-019.md) · [Architecture](../architecture.md) · [Independent selector checks](review.md)

## What Lean checks

All files below are in `crease/credits/`. The law is the distribution used to prove a good greedy choice exists. The solver itself is deterministic.

- `Law.lean` draws a width uniformly, then two ordered points with replacement from that width. A draw records the width and absolute difference. Give every width equal total weight. For t distinct widths each at least t and t positive, `excluded` bounds rejected mass by (history length + 3)/t of the original mass. One used width removes at most 1/t. For a fixed first point a, rejected second points lie in an interval of at most 2⌊w/t⌋+1 integers. This handles the diagonal. At J ≥ 257, K = 8J², t = J⁷ and history length below K, `budget` bounds the removed mass times K(2J)² by the full mass. The proof permits arbitrary prior histories of that length.
- `LawSupport.lean` gives a common denominator by taking the product of all squared widths. Each ordered pair appears product/w² times. `support` proves that enumerating each (width, radius) once preserves the possible draws. `legal` consumes chronological choices and prepends each to the history. With N ≥ t^(2t+1) the t widths ⌊N/t^(2i)⌋, i from 1 to t, are large enough. At t ≥ 2 they are distinct. `scales_upper` supplies the averaging condition under J ≥ 257 and t = J⁷. At t ≥ 8 accepted radii are separated by a strict factor greater than t. For C ≥ 2t^(2t+1), `clearance` proves 9(⌈N/C⌉−1)+2 < 6r for each accepted radius r.
- `LawTriangle.lean` proves the triangular multiplicities by adjoining one row and column to the ordered-pair square. The zero radius has multiplicity w and every positive r below w has multiplicity 2(w−r). `triangular_sample` applies to any integer score depending on radius and any per-width copy counts. `lcm_threshold` proves the eligibility decision unchanged when the common denominator is reduced from the product to the lcm. This includes equality at the threshold. `Lane.eligible` uses both reductions. Evaluating one score takes a sum over ∑w radius terms instead of ∑w² ordered pairs or the product-size proof list. This counts terms and makes no claim about integer bit complexity.
- `LawCell.lean` uses the common stable argmax to pick the fullest of C padded cells. For distinct winners in [0,N) and 0 < C ≤ N, the cell width M = ⌈N/C⌉ satisfies CM ≤ 2N and C times the selected count bounds the original count. `cellDepth` applies the density and numeric fit hypotheses from `Bridge` to the actual selected list.
- `LawDistinct.lean` flattens each center's two endpoints for every selected radius. The separation, clearance, same-cell and `Lane.covers` hypotheses imply `distinct` and `sites_covered`. With q centers and k radii the flattened list contains 2kq distinct available sites, at least jq pending. `Recolor.lean` turns the selected labels reusable. For any distinct list of available sites in [0,N), the pending count falls by precisely the number of pending sites in the list, the reusable count increases by the same amount and availability is unchanged everywhere.
- `Margins.lean` takes a Boolean minority mask. `margins` proves that masking m sites at each edge partitions the original minority between the pending sites and a distinct list of at most 2m dropped labels. No site is initially reusable. The statement handles overlapping margins as well as empty lanes.

## Architecture and adversarial checks

The multiset used for expectation and the list of possible choices carry different information. Collapsing them would change scores. With widths [2,8], t = 2 and history [(2,1)], the unrestricted sample excludes 432 of 512 entries, while the unique support excludes only 6 of 10. For F(r) = r²+1 the product and lcm versions sum to 3328 and 832 with respective per-width masses 256 and 64. This small example exercises representation only. It falls outside the large-J theorem.

For N = 10 and C = 3, `most [0,2,8,9] 4 3` keeps cell 0 on the tie. Replacing 2 by 5 selects the padded cell 2. With centers [20,21] and draws [(4,2),(20,17)], `sites` gives [18,22,3,37,19,23,4,38]. On [0,40) with exactly the even labels pending, recoloring changes the two counts from (20,20) to (16,24). With all five labels pending and margins 0, 1, 3, 8, the retained counts are 5, 3, 0, 0. Checked by Lean 4.19.0 evaluation. The 41 printed axiom reports for this group use only propext, Classical.choice and Quot.sound.

`Common.card_le` factors out the distinct-subset counting argument used by exclusion, pairing, masking and recoloring. `Avg.law` reuses `Law.radii` so the diagonal cannot drift between the average and the rejection proof. Preserve the [independent comparison](review.md) as a separate implementation. A different draw distribution can reuse the game and cell logic after supplying its support, admissible mass and average. A different physical model still needs separate proofs that these labels are realized legally and that costs match. These finite lemmas do not establish the asymptotic result or formally verify Python execution.

## Composing physical programs

`ScriptOps.lean` separates program concatenation from how a batch is constructed. Concatenation adds costs, preserves legality and contact freedom, and applies the second program to the first program’s final memory. For the same lane and requested bit, `Paints.append` combines their selected labels. That interface observes only sites congruent to 2 modulo 3. Any other residue classes need their own accounting.

One executable fallback, `direct`, serves both isolated lane sites and the complete terminal case. Each phase has one turn from flat. For any list of in-range integer labels the program is certified and its cost equals the list length. It writes the requested bit at every listed site and preserves every other memory entry. Even duplicates work and are charged separately. `singletons` specializes this to affine lane labels. `terminal` supplies a certified program of exactly n turns for any target, including n = 0. This is a base case only.

Lean evaluated labels [1,3,3] with the target true only at 3. The program cost 3. Sites 1 and 3 ended false and true respectively, and sites 0, 2 and 4 retained their original state both on blank memory and on all-true memory. The eleven printed declaration checks used only standard Lean axioms.

## Finite schedule

`Crease.Credits.schedules` in `ScheduleLimits.lean` needs only `Run`. For J ≥ 257, e ≥ 2, s ≥ 10, 2^(s−1) ≤ L ≤ 2^s, s³ ≤ 2L and

`100(e+1) + (1+8J²) + 2(J⁷)^(2J⁷+1) ≤ s`,

set P = L−40s², C = L⁴ and T = 2^(2s²). The checked arithmetic gives P+40s² ≤ L, e(1+8J²+s) ≤ s², eL ≤ (e+1)P and 6e ≤ L. It proves every field of `Schedule` at any N ≥ 2TC^(s+1)·2^P + C. The cubic bound and 100(e+1) ≤ s imply L ≥ 120s², which pays for the subtraction and the remaining bit requirements. The proof uses propext and Quot.sound. The schedule itself assumes the scale and lane-size bounds, so the remaining integration must supply them.
