---
type: github.com/holaxis-ai/superbee-plugins/proof-attempts/Proof Attempt
title: Average over all coarse levels at once
target: us-decay
revision: 984fcecfbbbb6c548dc0c9cf555ecaa9244a974e
method: One independent uniform vector per level and fresh letter
outcome: checked
budget: >-
  One analytical derivation, an independent attack and deterministic finite
  controls.
generated:
  by: openai/codex
  at: '2026-12-15T15:45:27.531Z'
superbee_updated_by: openai/codex
replay: Read Unique.tex page 4 and run python3 -B unique-sums/tests/moments.py.
---
# Target and assumptions

Take p_i of order (i+1)^i up to factors depending on h. Use one deterministic prefix bit. Randomize only the current letter.

# Method and control

Test δ_i √L_i ≤ 1 up to k−O_d(1) at frequency comparable to Q_k. Count singleton blocks with their small factors. A shared random table is a negative control.

# Result and next test

Checked on paper. A singleton costs δ per occurrence. The weighted column bound (8m/L)^m holds for growing m=k. The dyadic mesh gives a summable bound. Formalize this weighted count next.

[addresses](../research-questions/unique-sums.md)

[tests claim](../research-claims/us-decay.md)

[tries using](../research-claims/us-tables.md)

[observed result](../research-observations/us-review.md)
