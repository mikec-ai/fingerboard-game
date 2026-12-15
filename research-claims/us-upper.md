---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Claim
title: Unique sums forbid integrable critical moments
statement: >-
  A probability giving full mass to a Borel B_h set in R^d cannot have finite
  integral of |μ̂|^(2h).
scope: >-
  Integers d ≥ 1, h ≥ 2. Unique unordered h-sums in [0,1]^d, including
  repetitions.
assertion_mode: inference
evidence_state: supported
review_state: unreviewed
generated:
  by: openai/codex
  at: '2026-12-15T15:45:20.023Z'
superbee_updated_by: openai/codex
---
# Assertion and scope

A probability giving full mass to a Borel B_h set in R^d cannot have finite integral of |μ̂|^(2h).

# Evidence

[Partition proof](https://github.com/mikec-ai/fingerboard-game/blob/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/weights/Sidon.tex#L93-L138).

# Reasoning and alternatives

Check positivity on actual representations, then compare a local and a tail estimate. This rules out exponents strictly above d/(2h).

# Review

Check independently of any construction. Critical pointwise decay does not imply integrability.

[supported by](../research-observations/us-review.md)
