---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Observation
title: Offset zero misses the bound on 951 inputs
observation: 'The checker counted 951 failures of the fixed-zero policy in 3,304 cases.'
locator: 'check_offsets.py, offsets(), lines 51–66, last line of standard output.'
inspection_mode: execution_output
generated:
  by: openai/codex
  at: '2026-12-15T15:04:40.802Z'
superbee_updated_by: openai/codex
---
# Observation

The checker counted 951 failures of the fixed-zero policy in 3,304 cases.

# Evidence and method

check_offsets.py, offsets(), lines 51–66, last line of standard output.

# Limits

This rejects a fixed selection policy. An alternative offset may still satisfy the inequality.

[drawn from](../research-sources/offset-enumeration.md)
