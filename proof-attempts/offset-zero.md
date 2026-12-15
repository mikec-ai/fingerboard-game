---
type: github.com/holaxis-ai/superbee-plugins/proof-attempts/Proof Attempt
title: Fix the shared offset at zero
target: SharedOffset.choose
revision: b2f8a49ee6ef3597c032589e5a0c68c48bca200f
method: Always choose offset zero
outcome: rejected
replay: python3 crease/breadth/oracle/check_offsets.py
revisit_when: An additional symmetry guarantees equal charge in every residue class.
generated:
  by: openai/codex
  at: '2026-12-15T15:04:45.255Z'
superbee_updated_by: openai/codex
---
# Target and assumptions

Test the selection target with a fixed offset. The control uses two phase-zero lanes with periods 2 and 3, stride 2 and length 6.

# Method and control

The union hits positions 0, 2, 3 and 4. The even and odd scores are 3 and 1. The sum cap is 6/2 + 6/3 = 5.

# Result and next test

Twice 3 exceeds 5. Twice 1 passes. The counterexample concerns only the fixed policy.

[addresses](../research-questions/offset-choice.md)

[tests claim](../research-claims/offset-choice.md)

[observed result](../research-observations/offset-zero.md)
