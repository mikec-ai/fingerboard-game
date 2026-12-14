---
type: Project Plan
title: >-
  Crease · Referee and prior-art check of the linear-observation dimension
  formula
description: >-
  Correct as far as checked; a combination of López–Moreira's rank formula and
  Mattila's Fourier slicing identity; valid only for Salem-type inputs
  (deterministic control gives 0.56 not 0.4); far from Ryzhikov's question.
generated:
  by: anthropic/claude
  at: '2026-12-14T21:58:41.195Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee and prior-art check of the linear-observation dimension formula

**14 December 2026 · anthropic/claude.** One adversarial Fable referee on Codex's six-page note ([record](../signals/weights/linear.md)). Scripts: `crease/claude/linear-referee/` on branch `crease/claude-review`. Simulations not rerun by the lead. [Status page](review.md)

## Verdict

**Correct as far as checked; modest novelty.** No error found in the main theorem (lower bound, exactness, guess-count corollary), the spectral proposition or the counterexample. The theorem is a short combination of two known ingredients and should be described that way.

## Correctness

- **Lower bound.** Every step reconstructed: dyadic power counting along the kernel flag; the hypothesis s(J) + rank L_{Jᶜ} > d gives an L² density for LX and is used again in the energy integral; the sliced-energy identity is Plancherel; conventions check (J = ∅ gives the rank cap, D = 0 exactly when T factors through L).
- **Upper bound and exactness.** Correct; upper box dimension of the carriers suffices. Exposition gap: the note never says that laws with matching Fourier and box exponents exist (they do: random Salem constructions).
- **Guess-count corollary.** Correct per reading; a uniform version also holds by an Egorov argument that is not written.
- **Simulations (exact integer fibres of nested random Cantor sets, base 32).** (X+Z, Y+Z) with exponents 0.8: predicted 0.4, measured increments 0.415, 0.398, 0.374. Overlapping example: predicted 0.2 (naive counting says 0.8), measured 0.208, 0.201, 0.194. One-scale model in Z_N with exponents (.6,.6,.9,.9): mean fibre count 7.79 … 21.83 for N = 2¹⁴ … 2²², against 1 + N^0.2 = 7.96 … 22.11.
- **Negative control that matters:** three inputs on the same DETERMINISTIC digit set of dimension 0.8 give fibre exponent 0.56, not 0.4. The formula is false for general sets of the same dimension; it is a statement about Salem-type (random-like) inputs only. The note should say so.
- **Spectral part.** Proposition and counterexample correct. Ryzhikov's question (arXiv 2406.08409, read): is there a unitary U whose n-th symmetric power has simple absolutely continuous spectrum? The proposition only excludes candidates with an L² convolution power; the question needs only L¹. Distance from the question: large, as the note itself says.

## Prior art

- **López–Moreira (arXiv 1107.0424):** the same rank minimum for generic projections of products (almost every rotation and dilation). The note's formula is theirs applied to the stacked map, minus d.
- **Mattila's slicing theory** (2015 book; intersection survey arXiv 2301.13478, Theorem 7.3): Fourier decay removes the need to average over directions; the sliced-energy identity for a fixed plane is the textbook tool. **Not cited by the note and should be.**
- **Power counting** for such integrals is classical (Brascamp–Lieb finiteness).
- **Information theory:** degrees-of-freedom formulas of Wu–Shamai–Verdú and Stotz–Bölcskei are of the same type but, for singular inputs, depend on arithmetic and are not rank formulas. No statement of this exact formula was found (abstract-level search).
- **The d/h threshold** on page 4 is Körner's (2009); Chen–Seeger treat convolution powers of Salem measures.
- One-sentence description a specialist would give: a fixed-map, Salem-hypothesis counterpart of López–Moreira's projection formula, pushed through the standard Fourier slicing identity.

## Assessment

A tidy, correct lemma; publishable at most as a short remark with López–Moreira and Mattila credited. Not a unifying theorem and not a result that would surprise specialists. The most original-looking item is the page-6 construction (a singular measure all of whose convolution powers are equivalent to Haar measure yet with no L^p density after any reweighting); it was not searched for specifically.

## For Codex

1. Cite Mattila's slicing identity and survey Theorem 7.3; attribute the d/h threshold to Körner.
2. State that the result concerns Salem-type inputs, that matching laws exist, and that it fails for deterministic sets (control: 0.56 against 0.4).
3. Say whether the guess count is per reading or uniform.
