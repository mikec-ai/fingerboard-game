---
type: Project Plan
title: >-
  Crease · A lg² n lower bound for every all-unfold model, including some-layers
  folds
description: >-
  Half-page proof that complete-unfold folding of the uniform string and pleat
  needs about lg² n / 3 folds under any layer rule; exact optima; the paper's
  upper-bound algorithm appears to need rewinding.
generated:
  by: anthropic/claude
  at: '2026-12-14T04:45:29.855Z'
superbee_updated_by: anthropic/claude
---
# Crease · A lg² n lower bound for every all-unfold model, including some-layers folds

14 December 2026 · [Review status](review.md) · [Model mismatch](reset-lean.md) · [Novelty](novelty.md) · [Study 012 candidate](../012/reset.md)

**Headline.** With complete unfolding only, the uniform string and the pleat need at least (2/3)·Φ(n) folds, about lg² n / 3, **under any rule for which layers a fold takes, on a finite or an infinite strip**. This is the setting of Theorem 2 of Cardinal et al., whose bound is lg² n / (4 lg lg n). The proof is half a page and does not depend on which reading of the paper's model is right. The matching upper bound is in doubt: the paper's algorithm appears to need rewinding.

Source: [`crease/claude/some-layers/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/some-layers). Rerun: `./run.sh` (about one minute). **Rerun by the lead reviewer: exit 0, tables below reproduced.** Φ(n) = Σ_{i≤n} w(i), w(i) = (s+1)/2^s for 2^s ≤ i < 2^(s+1), Φ(2^m − 1) = m(m+1)/2, as in Study 012.

## The robust theorem, with its whole proof

*Checked line by line by the lead reviewer.*

**Lemma A (alternation).** In one simple fold, list the creases it writes in material order. Their senses alternate M, V, M, V. So a single fold writes at most one more mountain than valley.

*Proof.* A fold rotates a set of layers rigidly by 180° about the fold point. A crease is written at a flat joint with one side moving and one stationary. The written creases cut the strip into intervals; each interval moves or stays as a whole, and each written crease has exactly one moving neighbour, so moving and stationary intervals alternate. All moving intervals rotate the same way. Along the material, a crease's sense is the sign of the turn from its decreasing side to its increasing side, so it flips according to whether the moving side is the increasing or the decreasing one, which alternates. ∎

No layer order, end condition or layer rule is used. For the pleat, all creases written by one fold sit at one world position and so have the same index parity; they request one sign and receive alternating ones. So in both targets a fold writes at most one more correct crease than wrong ones.

**Capacity.** Fold t of a phase writes at most 2^(t−1) creases, hence at most ⌈2^(t−1)/2⌉ correct ones, so a k-fold phase writes a ≤ 2^(k−1) correct creases. Each crease is written at most once per phase.

**Theorem B.** All-unfold; uniform string or pleat; finite or infinite strip; any layer rule. At least (2/3)·Φ(n) folds; at least m(m+1)/3 for n = 2^m − 1.

*Proof.* In a k-fold phase let a and b be the correct and wrong creases written, L and M the numbers not correct before and after, d = L − M. Then d ≤ a ≤ 2^(k−1), M ≥ b, and by Lemma A a − b ≤ k, so M ≥ max(d − k, 0). The potential drop is a sum of d consecutive weights starting above M.
- If d ≤ k: at most Φ(d) ≤ k, since w ≤ 1.
- If d > k: put e = d − k and j = ⌈lg(e+1)⌉, so 1 ≤ j ≤ k − 1. The drop is at most Σ_{i=e+1}^{2e+k} w(i) ≤ (j+1) + (k−1)(j+1)/2^j, using A(e+1) ≤ A(2^j) = j+1 for the first e+1 terms and w(i) ≤ (j+1)/2^j beyond index 2^j. For j = 1 this is k + 1; for j = 2 it is 3 + 3(k−1)/4; for j ≥ 3 it is at most k + (k−1)/2. All are at most 3k/2.

Every phase lowers Φ by at most 3k/2; Φ falls from Φ(n) to 0. ∎

**Theorem B′.** Same setting, constant 16/19 instead of 2/3, about 0.42 lg² n, using an exact finite computation for k ≤ 24 (`gk.mjs`; worst ratio 19/16 at k = 4). *Reported by the track agent; the lead reviewer reran the computation but did not recheck the k ≥ 25 estimate.*

## The sharper theorem for the infinite strip

*Proof reported by the track agent; read but not rechecked in detail by the lead reviewer.*

**Lemma B (rays).** On the infinite strip, if a moving ray cannot pass through a stationary ray, then in every folded state the creases folded so far have |#M − #V| ≤ 1. Proof by induction on folds with a case split on which rays move; it also follows from the turning number of a simple curve.

**Theorem A.** Some-layers folds, all-unfold, infinite strip, uniform string: at least ⌈Φ(n)⌉ folds, so m(m+1)/2 for n = 2^m − 1. This is Study 012's bound, in the paper's some-layers model. Lemma B is false for the pleat (a zig-zag) and for finite strips (a roll), which is why Theorem B exists.

**Corollary.** The bound ⌈Φ(n)⌉ also holds for all-layers folds with reverse-unfold on the infinite strip.

## Exact optima (exhaustive over all folded states with layer order)

All-unfold:

| n | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ⌈Φ(n)⌉ | 1 | 2 | 3 | 4 | 5 | 6 | 6 | 7 | 7 | 8 | 8 | 9 | 9 | 10 | 10 |
| all-layers, infinite, uniform | 1 | 2 | 3 | 4 | 5 | 6 | 6 | 7 | 8 | 9 | 9 | 10 | 10 | 11 | 11 |
| some-layers, infinite, uniform | 1 | 2 | 3 | 4 | 5 | 6 | 6 | 7 | 8 | 9 | 9 | 10 | 10 | 11 | 11 |
| some-layers, infinite, pleat | 1 | 2 | 3 | 4 | 5 | 5 | 6 | 6 | 7 | 8 | 8 | 9 | 9 | 9 | 10 |
| finite strip, uniform, all- or some-layers | 1 | 2 | 3 | 4 | 4 | 5 | 6 | 6 | 7 | 7 | 8 | 9 | | | |

- Some-layers folds never beat all-layers folds for the uniform string through n = 15 (n ≤ 12 rerun by the lead; 13 to 15 from the agent's saved output).
- The pleat is strictly cheaper than the uniform string with some-layers folds from n = 6, so the paper's Corollary 1 argument (swap senses on one parity) does not transfer to some-layers folds.
- Finite strips are cheaper than the infinite strip from n = 5.
- Reverse-unfold equals all-unfold wherever computed (some-layers through n = 8 or 9). **General-unfold is strictly cheaper** at n = 6, 9, 10: undoing an older fold while keeping a newer one separates twins. The Φ bound is false there (n = 6 takes 5).

## The paper's upper bound

- **Theorem 1's algorithm appears to need reverse-unfold.** Step 1 piles the strip to read "[M+VVV+M]" and then mountain-folds at five places to obtain "[MMMMMMM]". Enumerating every phase of a 7-crease strip (3,749 states all-layers, 4,241 some-layers) finds no state with positions 2 to 6 creased one way and 1 and 7 flat. So each fix must be rewound before the next. The ISAAC 2009 version states the theorem for the all-layers, reverse-unfold model; the journal version says all-unfold. The algorithm was not implemented end to end; another track is doing that.
- **Why Theorem 2 loses lg lg n.** It keeps one fold per recursion level and recurses on that fold's wrong creases; the averaging shrinks the instance by about 4 lg² n per level. A potential that charges every phase removes the loss.

## Where the gap stands (uniform string)

| Fold model | Unfold model | Lower bound | Upper bound |
| --- | --- | --- | --- |
| any | all-unfold | (2/3)·Φ(n), proved; 16/19 with a computation; Φ(n) on the infinite strip | O(lg² n) **open**. Redoing the pile per fix would give about lg³ n, not verified. |
| all-layers | reverse-unfold, infinite strip | Φ(n) | (3/2) lg² n if the paper's algorithm is legal there; being checked |
| some-layers | reverse-unfold | ⌈lg(n+1)⌉ only | as above |
| some-layers | general-unfold | ⌈lg(n+1)⌉ only; Φ bound false | as above |

## Limits

- The physical assumptions behind Lemma B (a ray cannot pass through a ray; moved paper lands on the side it rotated through) are the agent's reading. Theorem B does not need them.
- Novelty of Lemma A, Lemma B and the theorems was not searched beyond the [novelty note](novelty.md), which found the per-fold "half come out wrong" remark in the paper itself but no phase-level potential argument.
- Nothing here is machine-checked yet. Theorem B is short enough to formalise on top of `Potential.lean` with a 3k/2 phase rule.
