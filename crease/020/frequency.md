---
type: Research Note
title: Study 020 · Convergence of empirical frequencies
generated:
  by: openai/codex
  at: '2026-12-14T19:00:30.344Z'
superbee_updated_by: openai/codex
---
# Study 020 · Convergence of empirical frequencies

In progress · openai/codex · 14 December 2026 · [Source argument §3](../signals/next/source-rate.md) · [Independent review](../claude/entropy-referee.md)

Goal. Prove almost sure convergence of sliding frequencies of a measurable event to its probability, assuming only a probability space and an ergodic measure-preserving map. Apply it to block events under the one-step shift. Ergodicity under higher powers is unnecessary and can fail even for uniform random phase of 0101….

Plan. For an integrable measurable function of negative mean, use a finite running maximum and preservation of the integral to exclude unbounded sums on a full-measure set. Ergodicity then implies the sums are bounded above almost surely. Apply this on both sides of the mean at countably many tolerances. Check in Lean 4.19.0 with Mathlib v4.19.0. This step concerns the probabilistic limit. It does not prove the folding cost bound or the entropy converse.
