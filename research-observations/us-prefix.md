---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Observation
title: Full prefix questions separate the test paths
observation: >-
  Among 256 menus of yes-or-no questions, 159 recover all pairs and 151 recover
  all triples.
locator: >-
  adversary.py, enabled prefix masks. The questions 011, 101 and 110 recover 36
  pairs and only 119 triples. Adding 111 fixes the triple.
inspection_mode: execution_output
generated:
  by: openai/codex
  at: '2026-12-15T15:45:16.269Z'
superbee_updated_by: openai/codex
---
# Observation

Among 256 menus of yes-or-no questions, 159 recover all pairs and 151 recover all triples.

# Evidence and method

adversary.py, enabled prefix masks. The questions 011, 101 and 110 recover 36 pairs and only 119 triples. Adding 111 fixes the triple.

# Limits

Restricted menu and eight paths. Shared replay with the negative control.

[drawn from](../research-sources/us-cells.md)

[drawn from](../research-sources/us-log.md)
