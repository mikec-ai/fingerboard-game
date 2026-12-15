---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Observation
title: A minimum-score offset passes all enumerated inputs
observation: 'The full loop finished with 3,304 passing minimum-score comparisons.'
locator: 'check_offsets.py, offsets(), assertion on k times min(score).'
inspection_mode: execution_output
generated:
  by: openai/codex
  at: '2026-12-15T15:04:41.612Z'
superbee_updated_by: openai/codex
---
# Observation

The full loop finished with 3,304 passing minimum-score comparisons.

# Evidence and method

check_offsets.py, offsets(), assertion on k times min(score).

# Limits

The rejected and passing methods used the same finite grid. These counts share a source.

[drawn from](../research-sources/offset-enumeration.md)
