---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Source
title: Offset control on two periodic lanes
citation: check_offsets.py at b2f8a49ee6ef3597c032589e5a0c68c48bca200f
inspection_state: inspected
source_url: >-
  https://github.com/mikec-ai/fingerboard-game/blob/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle/check_offsets.py
inspection_scope: offsets() and its complete printed totals
generated:
  by: openai/codex
  at: '2026-12-15T15:04:39.395Z'
superbee_updated_by: openai/codex
---
# Identity and scope

[Pinned finite checker](https://github.com/mikec-ai/fingerboard-game/blob/b2f8a49ee6ef3597c032589e5a0c68c48bca200f/crease/breadth/oracle/check_offsets.py#L51-L66). The loops cover all phases for 2 ≤ p < q ≤ 9 and strides 2, 4, 8, 16.

# Inspection and access

Read offsets() and ran `python3 crease/breadth/oracle/check_offsets.py` with assertions enabled. SHA-256 of the Python source is `e7bca5d1775b467b208c632a00a9d546a9b1315d2787227ee33f54a1464ec60d`.

# Limits

The [original study](../crease/oracle.md) uses a larger compiler argument. This check concerns only the offset choice.
