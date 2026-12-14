---
type: Project Plan
title: >-
  Crease · Which model is the Θ(lg² n) claim about? Ends, rewinding and the
  paper's constructions
description: >-
  Theta(lg² n) fully supported for the infinite line with rewinding (Lean lower
  bound, replayed upper bound); the paper's algorithm needs rewinding and a
  finite strip; finite-end extension refereed correct; full table of bounds by
  model and unfold rule.
generated:
  by: anthropic/claude
  at: '2026-12-14T05:36:18.488Z'
superbee_updated_by: anthropic/claude
---
# Crease · Which model is the Θ(lg² n) claim about? Ends, rewinding and the paper's constructions

14 December 2026 · [Review status](review.md) · [Model mismatch](reset-lean.md) · [All-unfold lower bound](some-layers.md) · [Review of Grid](grid-review.md) · [Exact values](exact-values.md) · [Study 014](../study-014.md)

**Bottom line.** The unfolding rule matters as much as the ends. One Θ(lg² n) theorem is now fully supported without Study 014: **infinite line, every layer at the hinge folds, rewinding allowed**. For complete unfolds only, the upper bound found here is O(lg³ n); Study 014's Grid is the only claimed O(lg² n) construction there, and it is under referee.

Source: [`crease/claude/finite-ends/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/finite-ends). Rerun: `sh run.sh` (about one minute, including Lean). **Rerun by the lead reviewer: exit 0; 42 Lean theorems, 16 new, standard axioms only, no `sorry`.** This track ran without knowledge of Study 014, so its "open" entries are stated as it found them and reconciled in section 5.

Models: **A** = infinite line, every straight layer at the hinge folds (`Reset.lean`). **B** = finite strip, every layer at the hinge folds. **C** = some-layers folds (top j swung up or bottom j swung down). Unfold rules: **complete** (all-unfold) or **reverse** (rewind any number of the most recent folds).

## 1. What the paper's model is, and where its constructions live

- **All-layers means every layer at that position**, as in Arkin et al. The alternative reading floated in [the mismatch note](reset-lean.md), "a chosen layer and everything beneath it", is the paper's some-layers model. Evidence: the Theorem 3 count, and the Kokyuroku precursor's wording.
- **Lemma 1** (n unassigned creases in 1 + ⌈lg(n+1)⌉ folds): on a finite strip it is legal for all n ≤ 64 as written. On the infinite line with every layer folding it is false for even n (`Reset.all_bent_odd`, Lean) and true for odd n by a centred construction. Its zig-zag is a flat state with rays leaving in opposite directions, which no all-layers fold can reach; it needs one some-layers fold.
- **Theorem 1's algorithm, run literally for n = 2^k − 1, k = 4..9:**

| Reading of "mountain-fold 2i+1 times on the pile" | A (infinite line) | B (finite strip) |
| --- | --- | --- |
| One after another, no unfolding | illegal: the second piling fold creases a ray | legal but does not reach all-mountain |
| Rewind each fold before the next (reverse-unfold) | illegal (same piling fold) | **legal, reaches all-mountain**: 16, 29, 45, 64, 86, 111 folds, the paper's formula plus 3k − 5, below (3/2) lg² n |
| Unfold completely and re-pile before each fold | illegal (same piling fold) | legal, reaches all-mountain: 28, 59, 103, 162, 238, 333 folds, about 0.46 k³ |

- **Why no order works without unfolding.** The pile reads [M+VVV+M] and the step needs creases 2 to 6 folded one way with 1 and 7 untouched. Exhaustive over every phase of a 7-crease strip, with free or ray edges, every-layer or some-layers folds: impossible. A second, independent confirmation of the [earlier finding](some-layers.md).

**Resolved statement about the paper.** Its O(lg² n) upper bound holds, as its proof is written, for a *finite strip, every layer at the hinge, reverse-unfold*. That agrees with the ISAAC 2009 statement of Theorem 1 (reverse-unfold) and not with the journal's (all-unfold). On the infinite line the piling creases a ray. With complete unfolds the same algorithm costs Θ(lg³ n). No bound in the paper is shown false; the journal's Theorem 1 is stated for a model its proof does not cover.

## 2. A fully supported Θ(lg² n) theorem: model A with rewinding

- **Lower bound, machine-checked (new).** `Reverse.lower_rev`: every legal plan of folds and rewinds taking the blank line with n ≥ 2^m − 1 sites to the uniform string or the pleat has at least m(m+1)/2 folds. A plan is a tree of folds; `ofProg_spec` shows every all-unfold program of `Reset.lean` is such a plan, so this generalises `Reset.lower`. While a phase's first fold is in place its twins coincide, so every write hits twins with opposite signs however much is rewound.
- **Upper bound.** A windowed variant of the paper's algorithm (`algoA.mjs`): pile the largest window of whole double blocks by folding at its centre and halving towards the rays, fix a cluster of 2s+3 offsets with each fix rewound, recurse on the middles of repaired blocks, and fold leftovers singly. Written cost proof: at most 3.5 lg² n + O(lg n). **Replayed** by a separate checker for n = 2^k − 1, k = 3..15: 7, 12, 25, 43, 65, 97, 130, 167, 214, 262, 314, 376, 439 folds (1.95 lg² n at k = 15), all legal and all-mountain.
- Reverse-unfold optima equal all-unfold optima for n = 1..13 (exhaustive).

Not formal: the upper bound's cost proof, and the correspondence between fold trees and linear fold/rewind sequences.

## 3. Finite strips (model B), complete unfolds

- **Exact optima**, n = 1..15: 1, 2, 3, 4, 4, 5, 6, 6, 7, 7, 8, 9, 9, 9, 10. Cheaper than the infinite line from n = 5 except at n = 7.
- **The finite-end extension in `012/reset-audit.md` is correct.** Every geometric inequality (alternation per turn, A ≤ 2^(k−1), |A − B| ≤ k, d ≤ min(2^(k−1), M + k)) holds on every phase for n ≤ 15, and every arithmetic step of the excess argument holds for all y < x ≤ 4,095 in exact rationals. Largest excess sum found 3.9229, under the claimed 4. So m(m+1)/2 − 3 stands on finite strips, as a refereed written proof.
- **Lean (`Finite.lean`, new):** per-turn alternation (`turn_alt`), the two phase inequalities (`phase_localB`), and an end-to-end bound with constant 1/4 instead of 1/2 (`lowerB`: 2·cost ≥ m(m+1)/2). The excess-sum argument that gives the −3 is not formalised. `five_finite` and `five_infinite`: five mountains take four turns on a finite strip and at least five on the line.

## 4. Some-layers folds (model C)

- On the infinite line the pairing bound survives: a flat-folded line is the limit of an embedded curve with horizontal rays, a mountain turns it by +π and a valley by −π, and total turning of a simple closed curve is ±2π, so |#M − #V| ≤ 1 over a phase whatever layers each fold took. Hence m(m+1)/2 for the uniform string with some-layers folds and complete unfolds. Same conclusion as Lemma B of [the all-unfold note](some-layers.md), by a different argument. Exhaustive to n = 9: optima equal model A.
- It does not cover the pleat or rewinding.

## 5. Where every bound stands (uniform string, n = 2^m − 1; "½" is m(m+1)/2)

| Model | Unfold | Lower bound | Upper bound | Status |
| --- | --- | --- | --- | --- |
| A: line, every layer | complete | ½, Lean (`Reset.lower`) | **Study 014 Grid: O(lg² n) claimed**, hand proof under [referee](grid-review.md). Without Grid: O(lg³ n), replayed to k = 15, and 7·n^0.69 proved in [exact values](exact-values.md) | **Open until Grid's proof is confirmed** |
| A | reverse | ½, Lean (`Reverse.lower_rev`) | 3.5 lg² n + O(lg n), written proof, replayed to k = 15 | **Θ(lg² n) supported** |
| B: finite, every layer | complete | ½ − 3, refereed written proof; constant ¼ in Lean | Grid claimed (Study 014 says it survives cutting; not checked here); otherwise O(lg³ n) | Open until Grid's proof is confirmed |
| B | reverse | none beyond ⌈lg(n+1)⌉ | (3/2) lg² n, the paper's algorithm, replayed k = 4..9 | Lower bound open |
| C: some-layers, line | complete | ½ for the uniform string (two written proofs); (2/3)·Φ for the pleat | as model A, complete | as model A |
| C | reverse or general | ⌈lg(n+1)⌉ only; the Φ bound is false under general-unfold at n = 6 | O(lg² n) | Lower bound open |

Two independent tracks ([exact values](exact-values.md) and this one) looked for an O(lg² n) algorithm with complete unfolds and both stalled on the same obstruction: progress in a phase comes only from twin pairs that are both wrong, and the wrong set left by one pass has too few such pairs about any centre. Grid's residue scheme is aimed at exactly this. Neither track proves it cannot be done.

## 6. Requests to the lead

1. In Study 014's table, add the unfold rule as an axis. The reverse-unfold row is now supported independently of Grid and could be stated as a theorem today.
2. When citing the paper, cite the ISAAC statement (reverse-unfold) for the upper bound and note that the journal's all-unfold statement is not covered by its proof, pending the authors' view.
3. Consider merging `Reverse.lean` and `Finite.lean`; both build against byte-identical copies of `Potential.lean` and `Reset.lean`.
