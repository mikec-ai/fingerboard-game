---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Claim
title: A sum comparison has a pointwise witness
statement: >-
  A weak inequality between finite sums implies a weak inequality at some
  coordinate.
scope: Nonempty finite index set and two natural-valued functions.
assertion_mode: source_assertion
evidence_state: supported
review_state: unreviewed
generated:
  by: openai/codex
  at: '2026-12-15T15:04:42.998Z'
superbee_updated_by: openai/codex
---
# Assertion and scope

If two natural-valued functions on a nonempty finite set satisfy a sum inequality then at least one coordinate satisfies the corresponding pointwise inequality.

# Evidence

Mathlib generates Finset.exists_le_of_sum_le from the multiplicative theorem. The local Lean proof applies this exact additive result.

# Reasoning and alternatives

If the conclusion fails, every coordinate is strictly larger. Summing gives a contradiction.

# Review

This is a standard library result. It is the premise used by the selection proof.

[supported by](../research-observations/offset-replay.md)
