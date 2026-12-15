---
type: github.com/holaxis-ai/superbee-plugins/proof-attempts/Proof Attempt
title: Use parity checks of the raw prefix
target: us-rigid
revision: 984fcecfbbbb6c548dc0c9cf555ecaa9244a974e
method: Encode one bit of an odd power over a binary field
outcome: checked
replay: >-
  python3 -B unique-sums/tests/bridge.py and tests/adversary.py in the same
  directory
budget: One bounded study and independent replay.
generated:
  by: openai/codex
  at: '2026-12-15T15:45:18.429Z'
superbee_updated_by: openai/codex
---
# Target and assumptions

Recover all multisets including repeats. Use a deterministic schedule reading only completed history.

# Method and control

Divide integer multiplicity differences by the common power of two before a Vandermonde test. Compare to the raw-column control.

# Result and next test

The written proof and the finite tests agree. Alternative full-prefix questions also work. Reopen for a bound on the number of letters each question can read.

[addresses](../research-questions/unique-sums.md)

[tests claim](../research-claims/us-rigid.md)

[observed result](../research-observations/us-prefix.md)

[observed result](../research-observations/us-review.md)

[revises attempt](us-columns.md)
