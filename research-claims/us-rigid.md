---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Claim
title: Recover the paths with one bit per level
statement: >-
  One scheduled prefix test per level suffices for deterministic sum recovery
  even with one current-letter displacement in the unit cube, for spacing C >
  2h.
scope: >-
  Integers d ≥ 1, h ≥ 2. Unique unordered h-sums in [0,1]^d, including
  repetitions.
assertion_mode: inference
evidence_state: supported
review_state: unreviewed
generated:
  by: openai/codex
  at: '2026-12-15T15:45:21.244Z'
superbee_updated_by: openai/codex
---
# Assertion and scope

One scheduled prefix test per level suffices for deterministic sum recovery even with one current-letter displacement in the unit cube, for spacing C > 2h.

# Evidence

New variant of the [one-bit construction](../crease/study-026.md).

# Reasoning and alternatives

Test the swapped tails 00 + 11 and 01 + 10. Verify rigidity for all table values.

# Review

Earlier Lean proofs use a different recursion.

[supported by](../research-observations/us-review.md)
