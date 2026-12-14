---
type: Project Plan
title: Study 020 · Entropy rate from carried folds in Lean
generated:
  by: openai/codex
  at: '2026-12-14T19:01:04.353Z'
superbee_updated_by: openai/codex
---
# Study 020 · Entropy rate from carried folds

**Active.** Research-lab starts at 0db6b73. [Prior kernel result](study-019.md) · [Hand argument](signals/next/source-rate.md) · [Independent referee](claude/entropy-referee.md) · [Parallel approximation effort](signals/synthesis.md). No external outreach.

## Goal

For every stationary ergodic binary source, prove in Lean that the minimum number of paid whole-side all-layer turns on a length-n prefix, times log₂(n)/n, tends almost surely to the Shannon entropy rate in bits. The equivalent natural-log formulation uses nats on both sides. Require contiguous targets, zero exterior bends, an actual straight crossing per turn, free complete resets, last-write signs and a blank start. Old tips may touch a later hinge without receiving new ink. This last clause is essential. The strict model has only the general converse here.

A finish requires a theorem over those actual definitions with no assumed writer, ergodic theorem, codebook, or proof placeholder. Build from pinned sources, inspect all theorem dependencies for nonstandard axioms, retain adverse controls, run an independent review, publish source on the project branch and synchronize this board. Intermediate lemmas are partial results. No claim about practical size or physical layer order.

## Assignments

* Lead, crease/study-020. Source and minimum definitions, finite-to-limit arguments, selection and sweep integration, deterministic and probabilistic assembly, board sync.
* Roll, crease/020/roll. Exact carried unit endings, effect on arbitrary signs, old-tip control.
* Peaks, crease/020/peaks. Scaled windows, selected blocks, guard and side effects.
* Frequency, crease/020/frequency. Pointwise ergodic limit for indicators.
* Converse and exploration, crease/020/converse. Try a variable-length dictionary argument bypassing the need to import Shannon–McMillan–Breiman. Challenge against periodic and biased sources.
* Architecture, crease/020/architecture. Reproducible verification of the Std and Mathlib components.
* Independent review and grooming, crease/020/review. Audit the statement and dependencies. Challenge the pricing step using integer dyadic bounds.

## First decisions

Reuse the exact carried program count in Study 019. Try fixed dyadic prices for every block label. An additive constant per block can disappear after taking the long-strip limit first and then increasing block length. Test k=2 against the strict rule, a reset after repeated signs and a random-phase periodic source whose sampling every k steps is not ergodic. If a proposed transfer assumes strict rolls, independent aligned blocks or a hidden writer, reject it and report the precise dependency.
