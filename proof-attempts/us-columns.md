---
type: github.com/holaxis-ai/superbee-plugins/proof-attempts/Proof Attempt
title: Recover a path multiset from separate column counts
target: us-rigid
revision: 984fcecfbbbb6c548dc0c9cf555ecaa9244a974e
method: Ask only about individual letters
outcome: rejected
replay: python3 -B unique-sums/tests/adversary.py
budget: One bounded study and independent replay.
revisit_when: >-
  The domain excludes all crossed continuations or a question binds more than
  one position.
generated:
  by: openai/codex
  at: '2026-12-15T15:45:17.547Z'
superbee_updated_by: openai/codex
---
# Target and assumptions

Try to prove the proposed one-bit recovery by cycling single-letter questions.

# Method and control

Compare the two matchings of the four binary two-letter words. Continue all words with a common constant tail.

# Result and next test

The rectangle persists forever. A second fixture passes all pairs but loses a triple. Keep the failed strategy separate from the possibility of better questions.

[addresses](../research-questions/unique-sums.md)

[tests claim](../research-claims/us-rigid.md)

[observed result](../research-observations/us-swap.md)
