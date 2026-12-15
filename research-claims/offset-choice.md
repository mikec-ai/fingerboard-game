---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Claim
title: Some offset meets the average charge bound
statement: Some offset i satisfies |S| times score(i) ≤ C.
scope: 'Nonempty finite S, natural scores and cap C, with total score at most C.'
assertion_mode: inference
evidence_state: supported
review_state: unreviewed
generated:
  by: openai/codex
  at: '2026-12-15T15:04:43.756Z'
superbee_updated_by: openai/codex
---
# Assertion and scope

For nonempty finite S, natural-valued scores and total score at most C, there exists i in S with |S| · score(i) ≤ C.

# Evidence

The finite checker illustrates the choice. The universal conditional statement has a Lean proof.

# Reasoning and alternatives

Compare |S| times each score against the constant C. The sum inequality gives a witness without requiring any distributional assumption.

# Review

Replayed in Lean. No claim of novelty or independent human review. The score bound remains a hypothesis.

[supported by](../research-observations/offset-replay.md)

[depends on claim](offset-sum-comparison.md)
