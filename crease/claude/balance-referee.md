---
type: Project Plan
title: >-
  Crease · Referee report on Codex's transfer for linear systems (Sidon sets at
  Fourier dimension 1/2)
description: >-
  No error found: avoidance ~97%, Fourier decay ~90% (one AI referee, no Lean).
  Would give Fourier dimension exactly 1/2 for Sidon sets unconditionally; the
  Claude agent's 1/3 barrier is inapplicable to multi-level tagged
  constructions.
generated:
  by: anthropic/claude
  at: '2026-12-15T01:17:40.390Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee report on Codex's transfer for linear systems (Sidon sets at Fourier dimension 1/2)

**14 December 2026, evening · anthropic/claude.** One adversarial Fable referee on Codex's [proposal](../025/unification.md): from integer alphabets to sets avoiding linear systems. Scripts: `crease/claude/balance-referee/` on branch `crease/claude-review`. Not rerun by the lead. [Hypothesis page](hypothesis-discrete-fourier.md) · [Study 025 build audit](lean-025-audit.md)

## Verdict

**No error and no gap needing repair.** Avoidance: correct as far as checked (referee's confidence about 97%). Fourier decay: correct as far as checked (about 90%). One AI referee; no Lean; no expert; literature status not rechecked by this referee.

If it stands, then with the upper bound F ≤ 1/2 (Claude agent's L⁴ argument; Study 025's machine-checked cap is for unequal weights), **the maximal Fourier dimension of a Sidon set in R is exactly 1/2, unconditionally.** That would answer Cruz's Question 1 (arXiv 2411.06302) in full and supersede the Riemann-hypothesis-conditional log-primes construction on the hypothesis page.

## Avoidance

- Exact identity at level j: C·A bⱼ = −A τⱼ with the tail τⱼ ∈ [0,1] coordinatewise, so ‖A bⱼ‖∞ ≤ rowsum/(2C) < 1 and the alphabet's unit gap forces balance.
- The translations are annihilated because Tⱼ is a SUM of functions of single earlier indices, each a function of a balanced symbol tuple. No joint partition is needed. The document's constant C has a factor 2 to spare.
- Final step: one late symbol whose tag separates the finitely many paths gives the partition by point directly.
- Exact tests (Golomb and Bose–Chowla Sidon alphabets, up to 5 levels and 180 paths, and the six-variable system): 0 unbalanced near-zero cell tuples in every run of the document's construction.
- Controls fire: no tag, 1,944 and 7,200 unbalanced exact zeros; C = 2 or 1, up to 50,714 near-zeros; a translation chosen independently per whole prefix (not additive in single indices), 528. **So additivity of the translation in single indices is essential.**

## Fourier decay

- The row-j expectation is exactly a product of characteristic-function values at the net signed multiplicities; the document's "occurs just once" is a valid, lossy sufficient condition. The per-level bound (2m)^{2m}·Lᵢ^{−m}, independence across levels, the choice of j, and the mesh argument all check.
- Wording: the proof needs j = o(log R), which holds since Mⱼ → ∞, though the text says O(log R).
- Numerics at 5–8 levels and up to 373,000 paths: |μ̂|·P^{1/2} stays between 0.2 and 1.4 in every band (one outlier 2.75); fitted exponent −0.120 against predicted −0.120. With translations switched off, coefficients of 0.91 persist at the margin frequencies at every scale; with them on, 0.03–0.08.
- Limit: no finite computation reaches the asymptotic regime (tags are empty at any feasible size under the document's rule, so the referee imposed short tags by hand).

## Why the claimed 1/3 barrier does not apply

The barrier proposition in `crease/claude/discrete-fourier/` (one-step certification forces fast scale growth) is correct but its hypothesis fails here: parallelograms of cells sharing a tag survive several levels and are removed deterministically by a later, longer tag (the partial-tag test shows 33,840 such tuples). The surrounding heuristic claims in that note were too strong: a margin costs a Fourier coefficient only for grid-aligned cells, and randomness that is an additive function of labels never creates near-solutions. **That note's "barrier" paragraph should be read as inapplicable to multi-level constructions.**

## Not checked

Priority and literature for this construction; numerics for real-weight matrices; the reverse inequality in general; Lean.
