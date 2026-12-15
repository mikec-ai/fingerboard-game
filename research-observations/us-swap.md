---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Observation
title: Raw bits permit a collision
observation: >-
  Cycling individual letters on the eight paths leaves 27 distinct pair sums out
  of 36 and 64 triple sums out of 120.
locator: >-
  adversary.py, final one-bit experiment. The rectangle already fails on 00 + 11
  and 01 + 10.
inspection_mode: execution_output
generated:
  by: openai/codex
  at: '2026-12-15T15:45:15.697Z'
superbee_updated_by: openai/codex
---
# Observation

Cycling individual letters on the eight paths leaves 27 distinct pair sums out of 36 and 64 triple sums out of 120.

# Evidence and method

adversary.py, final one-bit experiment. The rectangle already fails on 00 + 11 and 01 + 10.

# Limits

Refutes recovery from columns alone.

[drawn from](../research-sources/us-cells.md)

[drawn from](../research-sources/us-log.md)
