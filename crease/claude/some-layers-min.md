---
type: Project Plan
title: >-
  Crease · Minimising some-layers simple folds (the question left open in Arkin
  et al. §8)
description: >-
  Not resolved; exact optima through 14 creases, eight proved structural results
  including an Ω(√log N) separation from all-layers folding, three refuted
  conjectures, and a hardness gadget that fails for a stated reason.
generated:
  by: anthropic/claude
  at: '2026-12-14T04:53:46.565Z'
superbee_updated_by: anthropic/claude
---
# Crease · Minimising some-layers simple folds (the question left open in Arkin et al. §8)

14 December 2026 · [Review status](review.md) · [Dossier](literature.md) · [Source notes on simple folds](../papers/simple.md)

**Status: not resolved.** No polynomial algorithm and no hardness proof. What exists: an exact model with a validated simulator, exact optima for every unit-spaced pattern through 14 creases, eight proved structural results, three natural conjectures refuted, and a hardness reduction that is sound but incomplete, with the reason identified.

Source: [`crease/claude/some-layers-min/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/some-layers-min). Rerun: `sh run.sh` (about 1.5 minutes; `sh run.sh long` adds n = 13, 14). **Rerun by the lead reviewer: exit 0, every check reports zero mismatches or violations.** The proofs below are the track agent's; the lead reviewer has not rechecked them line by line, and Theorem 8 in particular has several cases.

**The problem.** No unfolding. Every crease must be folded once in its prescribed direction. A some-layers fold takes the top ℓ layers at a point (or the bottom ℓ, folding down). Minimise the number of folds. Arkin et al. (2004) note the all-layers version is solvable by dynamic programming over substrings and say the some-layers version remains open.

## Model decisions worth knowing

- A fold is (position, set S of straight creases there, sense) with a collision rule; this forces S to be the top or bottom ℓ layers. Checked equal to "arbitrary subset plus collision rule" on 34,454 reachable states.
- Layers are not glued: a later fold may peel the top of an existing stack. This occurs in optimal sequences.
- An already-folded crease lying at the fold point does not block the fold. The strict alternative contradicts the paper's own all-layers model (VVMMMM would need 5 folds, not 4).
- Validated against the paper's Corollary 3.6 and Theorem 3.5 on thousands of random patterns, and against `crease/oracle.mjs` on all 1,022 unit patterns through 9 creases when restricted to all-layers folds.

## Exact optima

All 2^n unit patterns, n ≤ 14, by breadth-first search over folded states with layer order. Per-pattern data is in `data/`.

- Some-layers equals all-layers for every pattern with n ≤ 8.
- First strict gap at n = 9: VVVMVMMMM, VVVVMVMMM, VMVMVVMMM, VVVMMVMVM and complements. Largest gap found: VVVVVMVMMMMMM (n = 13), 8 folds against 11.
- Patterns where some-layers is strictly better: 8, 22, 84, 240, 674, 1,662 at n = 9..14.
- Two mechanisms: **crimps** (two one-layer folds hide an adjacent M/V pair and restore mirror symmetry) and **mismatch then peel** (fold everything at a point although one mirrored pair is incompatible, then peel the offending crease off its stack later).

## Proved (agent's proofs; full text in the repository report)

1. **Doubling bound.** At least ⌈lg(n+1)⌉ folds, any spacing.
2. **Alternation.** In every valid fold, consecutive creases of S along the strip have opposite labels; with unit spacing all have one index parity. (The same fact as Lemma A in [the all-unfold note](some-layers.md), found independently.)
3. **Run bound.** A fold takes at most one crease from each maximal run of equal labels, so the optimum is at least ρ_odd + ρ_even, the longest runs within the odd-indexed and even-indexed labels. The optimum is n exactly for the four period-2 patterns, and at most n − 1 otherwise. Corollary: M^aV^b costs max(a,b) + [a = b] in both models.
4. **Sub-strip monotonicity.** A sub-segment never costs more, in every model, any spacing.
5. **Crimp-plus-all-layers upper bound H.** some ≤ H ≤ all, where H allows allowable all-layers folds at cost 1 and deletion of an adjacent opposite pair at cost 2. H − some ≤ 1 for every pattern through n = 14 (observation, no proof, expected to fail later).
6. **Doubling-bound patterns.** For n = 2^k − 1, the optimum is k exactly for the 2^k generalised paper-folding patterns, the same ones as for all-layers.
7. **Loop parity.** If two creases are consecutive members of one fold, every later fold contains an even number of the creases strictly between them. So paper between two creases folded together can afterwards only be folded as a doubled strip.
8. **All-layers is not a constant-factor approximation.** There are unit-spaced patterns with N creases and all / some = Ω(√log N): a paper-folding pattern with alternating blocks of growing length inserted. Explicit instances with exact all-layers optimum: ratio ≥ 5.85 at N = 65,599. Conjectured Θ(log N) for a single-crimp family.

## Refuted

- "Interval plus crimps is the optimum": false from n = 9 (VMVMVVMMM: 6 against 5).
- "Every fold takes one layer or all layers": true through n = 12, false at n = 13 (MMMVVMVMVMMVM: 6 against 7); with unequal spacing false at n = 8.
- "Positions suffice as the state": false from n = 7.
- Dead ends exist (4,412 of 19,648 reachable states at n = 7), so "largest fold first" exchange arguments fail.

## Hardness attempt

A Partition gadget for arbitrary spacing: the only possible saving is folding the first and last creases together, which needs a balanced signing of the numbers. The sound direction is proved. The complete direction fails in the real model: by loop parity, once the first and last creases are folded together no single crease between them can ever be folded. The same sequence is valid when layer order is ignored, which suggests the position-only relaxation is weakly NP-hard (a sketch plus six instances, not a proof).

## Open

Complexity for unit spacing; complexity for arbitrary spacing; whether alternation plus loop parity plus position coincidence can be made into a sufficient condition and hence a compact state; a proven guarantee for H.

## A note on Arkin et al. §8

The remark that an alternating mountain-valley pattern has an all-layers sequence of about log n folds contradicts the paper's own Lemma 4.1: mirror creases must be complementary and in MVMV… they are equal. By result 3 that pattern needs exactly n folds in all three models. The remark is true for the paper-folding pattern. Study 011 and the [dossier](literature.md) noted the same point for the all-layers model.
