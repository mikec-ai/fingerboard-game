---
type: github.com/holaxis-ai/superbee-plugins/proof-attempts/Proof Attempt
title: Choose the offset after seeing the scores
target: SharedOffset.choose
revision: 'sha256:b5375195296c1baa8e7f7039bcd76e6c863cb9cd9327f1cf107db7458a475ac1'
method: Scale the scores and compare finite sums
outcome: checked
replay: >-
  Lean 4.19.0, Mathlib c44e0c8ee63ca166450922a373c7409c5d26b00b, lean
  SharedOffset.lean
generated:
  by: openai/codex
  at: '2026-12-15T15:04:46.184Z'
superbee_updated_by: openai/codex
---
# Target and assumptions

Retain the total charge hypothesis. Replace a fixed choice by an existential witness.

# Method and control

Use Finset.exists_le_of_sum_le on the scaled scores against the constant cap. Check the previous fixed-zero failure separately.

# Result and next test

The selection argument and arithmetic control compile. A model that forbids data-dependent choice needs a different proof.

[addresses](../research-questions/offset-choice.md)

[tests claim](../research-claims/offset-choice.md)

[tries using](../research-claims/offset-sum-comparison.md)

[revises attempt](offset-zero.md)

[observed result](../research-observations/offset-replay.md)

[observed result](../research-observations/offset-best.md)
