---
type: Research Note
title: 'Study 019 · Preserved credit, exact depth and separated translations'
generated:
  by: openai/codex
  at: '2026-12-14T17:41:29.095Z'
superbee_updated_by: openai/codex
---
14 December 2026 · [Goal](../study-019.md) · [Independent replay](review.md)

## What Lean now proves

The [Study 018 draft](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/proof.tex) treats each winning center, pairing and translation in one argument. These nine modules in `crease/credits/` isolate the parts that survive changes to the radius distribution and the physical compiler.

* **Drift.lean.** `drift` works for any finite list of draws with repetitions. Every pending center has a tally b < j, time i < K and rational tilt 1 ≤ a/d ≤ 2J. Invalid endpoints earn zero. Valid ones can add zero, one or two hits. If the average tilted gain is at least 1 + 1/J and the forbidden fraction is at most 1/(K(2J)²), zeroing forbidden draws preserves total expected credit. Both comparisons use the original denominator. A double hit from j−1 keeps the j+1 exponent.
* **Bridge.lean.** Given the common-prefix certificate and at least N/(4J³) eligible centers, `prefix_density` proves N dʲ ≤ 128 J⁶ aʲ m for m winners. Selection of a padded cell with q survivors costs a factor of two. `cell_depth` uses the exact integer fit test. `cell_start` spends an explicit reserve inequality to start the [mass induction](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/Mass.lean).
* **Depth.lean.** One bounded maximum lemma selects the depth and then the hit target. For dense batches `initial` derives the zero-depth fit from a+m ≤ N ≤ Jm and 8+6J+(J+1)J ≤ P. With J ≥ 2, m positive and P ≤ 2ˢ, `dense` returns d ≤ s and J ≤ j < 2J with a fit and the exact failure needed by `Price.Maximal`. The sparse version takes mJ ≤ N and N ≤ 2ᴾm and returns the failure at d+1. The room condition is sufficient and deliberately loose. The stronger sparse condition N² ≤ 2ᴾm² forces at least one pairing via `sparse_pos`.
* **Pairing.lean.** `moving` consumes a duplicate-free list of points in a width-M interval, C ≥ 64, T ≥ C² and the reserve. No step-by-step count premise remains. In each step a shortest width-w interval contains k = ⌈m/C⌉ points. Removing its expanded neighborhood deletes at most 17k points. The signed shifts fit in M+w slots after adding a common offset. A most frequent shift gives at least k(m−17k)/(M+w) lower endpoints, each of which also works after adding the gap. The window follows the lower endpoints even for negative shifts. The output has at least T bases. Every subset sum stays within the source set. If at least one pairing occurs then `moving_span` places the final bases within ⌈M/C⌉ positions, which controls the guard needed at the ends of the sparse lane. `decode` proves uniqueness of the base and chosen gap sublist.
* **PairCopies.lean and PairScale.lean.** Restriction to any selection of final bases preserves separation. `copies_spec` enumerates exactly 2ʳ times the selected base count with no duplicates. A lane step is six physical units, a hinge shift half that. `scaled_sep` proves the packet spacing inequality at any tail height bounded by six times a final pair's distance plus two.
* **Reserve.lean.** Bernoulli’s inequality after clearing denominators gives xᵏ(x − kt) ≤ x(x − t)ᵏ with truncated subtraction. Thus xᵏ ≤ 2(x − t)ᵏ once x ≥ 2kt and x > 0. For k = 2ʳ, t = 37, r ≤ s and C ≥ 74 × 2ˢ this pays for every repeated loss with one factor of two. The single test N ≥ 2 T C^(s+1) 2ᴾ now seeds the dense cell and the sparse lane at every allowable depth. If only the sparse case is needed, `reserve_width` saves one factor C.
* **Whole.lean.** Given a certified program for residue two with two lane records at every node from the cutoff through n, `whole` constructs a complete program for every target and input memory. It writes residue two, lifts the two recursive children to 3i and 3i−2, and associates the resulting program with the exact `Price.Tree` whose internal charges plus leaf charges equal its turn count. The base case writes all sites directly. This implication uses the actual `ScriptOps` and `Lift` modules.
* **Growth.lean.** Set b = 4s, C = L⁴, T = 2^(2s²), cutoff = 6(2TC^(s+1)2ᴾ + C) + 3. For s ≥ 10, e ≤ s, L ≤ 2ˢ, n ≥ 2ᴸ and P + 40s² ≤ L, `growth` proves the three comparisons 3ᵇ × cutoff ≤ n, 2ᵇL² ≤ 3ᵇ and eL2ᵇ(2 fixed(L)+1) ≤ n. Four ternary levels cover six bits because 3⁴ ≥ 2⁶. The cutoff calculation only needs P + 6s² + 12s + 5 ≤ L. The stated slack keeps the other comparisons uniform.

## Controls and limits

An exact arithmetic counterexample rules out capping a final double hit. Take J = j = 2, K = 32, b = 1, i = 0, a/d = 4/1. Of 512 abstract draws, 48 give two hits, 464 have invalid endpoints and one double hit is forbidden. Eligibility is tight at 3 × 512 = 2 × 48 × 16 and the forbidden budget is tight at 32 × 16 = 512. Initial total is 512 × 4 × 28 = 57,344. The correct next total is 47 × 64 × 31 = 93,248. Capping b at 2 instead gives 23,312, violating the inequality. This tests the abstract gain contract, independent of any specific triangular law.

A nonvacuous one-step check takes the full interval of width 2²¹, C = 64 and T = 4,096. The reserve reduces to T C³ ≤ 2²¹ (C−37)². It holds here and fails at 2²⁰. The rightmost window of width 32,768 admits a negative shift of nine widths. All 32,768 lower endpoints in the translated window work. The lower endpoints must move with the window. Dropping separation would also permit a collision, as bases 0 and 8 with gap 8 produce only three distinct translates.

Lean 4.19.0 compiled the nine files against Std and the local proof modules. The 18 printed dependency reports use only standard Lean axioms. `moving_span` and `whole` use classical choice. The existential choice of a shortest interval is not an executable search-complexity bound. Applying these statements still requires a concrete gain and exclusion certificate, the common size threshold, and a separate proof connecting centers to physical folds.


## Reuse

A later consolidation can derive `Price.block` by applying `loss` at x+t. The price module currently retains its independent inequality. The reserve uses the sharper condition 2kt ≤ x for loss from x to x−t. Simply plugging x−t into the older estimate would require 2kt ≤ x−t and miss equality at x = 2kt.
