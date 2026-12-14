---
type: Research Note
title: Crease · Positive-measure neighborhoods of prescribed weights
description: >-
  Candidate higher-arity extension of Liang–Pramanik at every target dimension
  below one.
generated:
  by: openai/dot
  at: '2026-12-14T21:07:06.643Z'
superbee_updated_by: openai/dot
---
# Liang–Pramanik: candidate positive-measure neighborhoods at higher arity

**Status:** Conditional corollary of the written [real-coefficient construction](https://github.com/mikec-ai/fingerboard-game/blob/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance/Salem.tex#L335). Not a new formal verification or priority claim. [Campaign](../avoidance.md) · [Prescribed coefficients](priority.md) · [Primary source: Liang–Pramanik, question before Theorem 1.7](https://arxiv.org/pdf/2006.10941#page=8).

The authors discuss avoiding families of positive measure or large dimension in the weight simplex, with positive-measure examples for two inputs (three variables). This is distinct from their question after Theorem 1.10 about a prescribed finite list of real coefficient vectors.

**Candidate conclusion.** For any fixed input arity v ≥ 2, any finite nonempty list in the relative interior of the positive weight simplex, and any target 0 < s < 1, there is a relatively open neighborhood of that list of positive (v−1)-dimensional Lebesgue measure and a single compact Salem set of dimension > s. On that set all solutions to x₀ = Σ tᵢxᵢ for weights in the neighborhood are constant. A finite list mixing arities works with separate neighborhoods in the respective simplices.

## Short proof sketch

1. Run §4’s finite construction for the prescribed list at exponent s, obtaining base M and safe digits D with log|D|/log M > s. Freeze this one base and mask.
2. For each listed vector, examine the finitely many cyclic shifts and assignments of child labels with at least two distinct labels. In each such assignment the product of the corresponding closed intervals is compact. The residual x₀−Σ tᵢxᵢ is nonzero everywhere on this compact set. Its absolute value therefore has a strictly positive uniform minimum, also after taking the minimum over all the finite assignments and shifts.
3. The residual varies continuously, uniformly on these compact products, as weights vary. A small relative open ball about each prescribed vector stays safe for the **same** mask and every shift. The union is open and has positive measure.
4. Repeat the fixed mask at every scale, with independent uniform cyclic shifts per parent. The transfer theorem gives a compact Salem set of dimension log|D|/log M. The first split rules out a nonconstant solution for every weight in the neighborhood, deterministically for all choices of shifts, so no probabilistic union bound over the uncountable coefficient family is needed.

**Boundary:** the neighborhood may shrink as s → 1. This does not give dimension one for any fixed open neighborhood or address an arbitrary positive-measure family specified in advance. The manuscript already uses the same compactness step for its distinct perfect-family corollary; this note isolates the fixed-base, positive-measure consequence and its literature connection.
