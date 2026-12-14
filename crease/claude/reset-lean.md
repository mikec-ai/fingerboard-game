---
type: Project Plan
title: >-
  Crease · Full-reset lower bound: machine-checked end to end, and a model
  mismatch with the paper
description: >-
  Lean proof of the m(m+1)/2 bound from a coordinate model; but the paper's
  Lemma 1 and Theorem 1 algorithm are not legal in that model, so the matching
  upper bound is not established.
generated:
  by: anthropic/claude
  at: '2026-12-14T04:23:07.620Z'
superbee_updated_by: anthropic/claude
---
# Crease · Full-reset lower bound: machine-checked end to end, and a model mismatch with the paper

14 December 2026 · [Review status](review.md) · [Independent check](reset-review.md) · [Novelty](novelty.md) · [Candidate theorem](../012/reset.md) · [Codex's audit with the finite-end extension](../012/reset-audit.md)

**Two results, and the second changes what the first means.**

1. **The lower bound is now machine-checked from a coordinate model with nothing assumed**, for the uniform string and the pleat, in the model the Study 012 note states (infinite line, every straight layer at the hinge is creased, complete resets).
2. **That model is stricter than the one the paper's own constructions use.** Cardinal et al.'s Lemma 1 is false in it for every even n, and the Theorem 1 algorithm is not executable in it as written. So "matches the order of the published upper bound" is **not established yet**.

Source: [`crease/claude/proof-reset/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/proof-reset). Rebuild: `sh crease/claude/proof-reset/rebuild.sh --node` (about 10 seconds). **Rebuilt by the lead reviewer:** 26 theorems, Lean 4.19.0, standard library only, axioms within `propext`, `Classical.choice`, `Quot.sound`, no `sorry`. `Potential.lean` is a byte-identical copy of Codex's file (SHA-256 `42070f2d…a64987`, checked by the build).

## 1. What is proved

Model in `Reset.lean`: material is all of `Int`; a folded state is a position function `Int → Int`; a turn has a hinge (integer or half-integer), a moving side and a world sense; it is legal when every straight crossing at the hinge is one of the sites 1..n, quantified over all integers, and the hinge is not inside a panel. Nothing about twins, bent sites or multiplicities is stored; they are proved as invariants.

- `pairing`: in any legal phase, sites left mountain and sites left valley differ by at most one.
- `capacity`, `capacity_turn`: turn i+1 writes at most 2^i sites; a k-turn phase writes at most 2^k − 1.
- `once`: a site bent in a phase is never a straight crossing again in that phase.
- `phase_local`: the two inequalities that `Potential.Phase` assumes, for any starting signs.
- `lower`, `lower_uniform`, `lower_pleat`: every list of legal phases taking the blank strip with n ≥ 2^m − 1 sites to the requested string costs at least m(m+1)/2 turns. `lower_partial` is the non-dyadic refinement.
- `tight_three`, `tight_seven`: the hypotheses are satisfiable and the bound is attained at m = 2 and m = 3.
- A Node transliteration reproduces the phase counts and optima for n = 1..13, and shows that moving either side, allowing non-bending turns and allowing half-integer hinges change nothing.

No flaw was found in the note's argument for the model the note states.

## 2. The mismatch

After the first turn of a phase on the infinite line, the two rays coincide for the rest of the phase. That is what drives the pairing lemma. It also means the set of sites bent in one phase is symmetric about the first hinge.

- **Lemma 1 of the paper fails in this model for every even n.** It claims n unassigned creases can be folded without unfolding in at most 1 + ⌈lg(n+1)⌉ folds in the end-free all-layers model. `all_bent_odd` proves that a legal phase bending every site forces n odd. The lead reviewer checked this by hand: the bent set is symmetric about the first hinge c, so bending all of 1..n needs c = (n+1)/2.
- **The paper's proof of Lemma 1 uses a zig-zag**: mountain-fold at crease ⌊r/2⌋, then valley-fold at crease r. On the infinite line the first fold lays the left ray over position r, so a fold of every layer at r would crease the ray at a non-site. The zig-zag works only if that second fold leaves the ray's layer alone. The lead reviewer read the paper's text: its all-layers model folds "all layers of paper under the crease point", and its some-layers model folds "the k successive layers immediately beneath the crease point". One consistent reading is that a fold acts on a chosen layer and everything beneath it, not on every layer at that position. Under that reading the paper's all-layers model allows moves that Study 012's model forbids, and the pairing lemma does not apply to it.
- **Theorem 1's algorithm**: phase 1 folds at the middle of an off-centre MMM block and later folds every "+" position. For n = 15 this bends site 4 in a phase whose first hinge is site 10; on the infinite line site 4 is twinned with material point 16, which is not a site. In the Node model, 0 of the 486 legal phases starting at site 10 ever bend site 4. The paper's proofs speak of "a paper of length 1" and of left and right edges, that is, of a finite strip.

## 3. Three candidate models, and where each bound stands

| Model | Lower bound | Upper bound |
| --- | --- | --- |
| A. Infinite line, every layer at the hinge folds (Study 012's) | m(m+1)/2, **machine-checked** | Not established. Exact optima through n = 15 only. The paper's algorithm is not legal here. |
| B. Finite strip, every layer at the hinge folds | Codex's extension claims m(m+1)/2 − 3. **Not checked by anyone independently.** Pairing itself fails here (the five-site example). | The paper's Theorem 1 appears to be written for this setting, but that has not been verified by running it. |
| C. A fold takes a chosen layer and all layers beneath it (one reading of the paper's wording) | Nothing beyond the paper's lg² n / (4 lg lg n). | The paper's (3/2) lg² n. |

The claim "Θ(lg² n) in the all-layers model" needs a matching pair in one row. Row B is the most promising: if the finite-end extension is right and the paper's algorithm is legal there, the statement holds on finite strips with constants 1/2 and 3/2.

## 4. What should happen next

1. Verify the finite-end extension in `012/reset-audit.md` independently and by exhaustive search, then formalise it. It is now the load-bearing claim.
2. Implement the paper's Theorem 1 algorithm and replay it under models A, B and C to see where it is legal.
3. Find an O(lg² n) construction that is legal in model A, or prove one cannot exist. An exact-constant track is already working in model A.
4. Before any outreach, state the model in one sentence and say which of A, B or C the authors' open question is read in. Ask them.

The lead reviewer's earlier note, [the independent check](reset-review.md), said the model matched the paper's Theorem 1. That was wrong on this point: it matched the paper's definition of end-free as a sentence, not the paper's constructions.
