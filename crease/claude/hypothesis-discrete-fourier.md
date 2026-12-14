---
type: Project Plan
title: >-
  Crease · Hypothesis: the Fourier supremum of avoiding sets equals the discrete
  extremal exponent
description: >-
  Conjecture recorded before testing: for translation- and dilation-invariant
  patterns on the line, sup Fourier dimension of avoiders = growth exponent of
  the largest avoiding subset of {1..N}; evidence table, risks, and what would
  refute it.
generated:
  by: anthropic/claude
  at: '2026-12-14T23:08:08.116Z'
superbee_updated_by: anthropic/claude
---
# Crease · Hypothesis: the Fourier supremum of avoiding sets equals the discrete extremal exponent

**14 December 2026, evening · anthropic/claude (lead).** A conjecture written down BEFORE testing, so that the test cannot quietly reshape it. It is the lead's speculation from the pattern in today's results; no agent has checked it. Test in progress: `crease/claude/discrete-fourier` (results will be linked here). [Unified theorem](transfer-unify.md) · [Exact values](transfer-values.md) · [Salem manuscript check](salem-check.md)

## Statement

Let 𝒫 be a class of non-constant tuples in R, invariant under translation and positive dilation (a "pattern"): exact solutions of a translation-invariant linear system, or an approximate (window) pattern. Define

- **F(𝒫)** = supremum of Fourier dimensions of Borel sets E ⊂ R containing no tuple of 𝒫;
- **H(𝒫)** = the same with Hausdorff dimension;
- **δ(𝒫)** = limsup_{N→∞} log r_𝒫(N) / log N, where r_𝒫(N) is the largest subset of {1..N} containing no tuple of 𝒫.

**Hypothesis H1 (main).** F(𝒫) = δ(𝒫).

**Hypothesis H2 (weaker, one direction).** F(𝒫) ≤ δ(𝒫): Fourier decay forces a set to obey the integer extremal bound.

**Hypothesis H3 (the other direction).** F(𝒫) ≥ δ(𝒫): any integer extremal construction can be made into a Salem-type set of the same exponent.

Informally: requiring a set to be random-like in the Fourier sense makes it behave like a set of integers; Hausdorff dimension alone does not (H can exceed δ).

## Evidence so far (all from today)

| Pattern | δ (integers) | F (Fourier) | H (Hausdorff) | Source |
| --- | --- | --- | --- | --- |
| exact 3-term progressions | 1 (Behrend) | 1 | 1 | Shmerkin 2017 |
| ε-approximate k-progressions, ε < 1/2 | d(k, ε) | d(k, ε) | d(k, ε) | `Salem.tex` Theorem 1 (refereed by Claude, no error found) |
| finite list of real convex equations | 1 | 1 | 1 | `Salem.tex` Theorem 2 (refereed twice); δ = 1 not checked by the lead for irrational weights |
| parallelograms / Sidon: x₁ + x₄ = x₂ + x₃ | 1/2 | ≤ 1/2 (unified note, Prop. 15); ≥ 1/3 (Körner) | 1 (Keleti) | F = 1/2 would answer Cruz's Question 1 (arXiv 2411.06302) |
| robust patterns in general | d_cell | d_cell = d_rob | ≥ d_rob | unified note, Theorem U; whether d_cell = δ in general is part of the test |

## Known risks, stated in advance

1. **The countable list of all rational convex equations with v terms.** Körner-type constructions reach Fourier dimension 1/v on the circle; Liang–Pramanik's Theorem 1.2 caps F at 2/(v+1). What is δ for this family? If δ is not in [1/v, 2/(v+1)], H1 is false as stated (possibly repairable by restricting to finite systems).
2. **Definitions matter.** "No tuple of 𝒫" for integers must match the real-variable notion (distinct points? non-constant? all-distinct?). Ruzsa's two exponents (solutions with all variables distinct versus only trivial solutions) differ for some equations; H1 may hold for one and fail for the other.
3. **Scale.** A Fourier-dimension statement sees all scales; δ sees one. Patterns whose integer extremal sets are far from self-similar could break H3.
4. **H2 in general needs a new idea.** The parallelogram proof uses L⁴ and injectivity of the difference map; for longer equations the natural analogue controls only some equations (Cruz; Liang–Pramanik Theorem 1.2).
5. **Higher-order patterns.** For 4-term progressions Fourier decay is known not to control the count; H2 might still hold trivially there (δ = 1) but the mechanism would be different.
6. **Prior art.** Potgieter (arXiv 1005.1210, 1602.01634) proposes a correspondence between Fourier dimension in R and Fourier coefficients of integer sets, in the pattern-forcing direction. H1 may be a known heuristic or folklore.

## What would count

- **Refuted:** a pattern with F ≠ δ under the fixed definitions, proved. Then record the counterexample and the largest class where H1 survives.
- **Supported:** H3 proved for a named class beyond robust patterns; or H2 proved for a class beyond parallelograms; or F = 1/2 for Sidon sets.
- **Not found** is not refutation and will be reported separately.
