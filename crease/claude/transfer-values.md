---
type: Project Plan
title: >-
  Crease · Exact values of the avoidance dimension d(k, ε) (claimed; default
  checks rerun)
description: >-
  d(3,eps) = log2/log((3-2eps)/(1-2eps)) on [1/20,1/2): hand proof above 0.118,
  exact certificates below; improved bounds for general k; k=4 two-piece formula
  fails at 3/10; FShY Q4.1 factor 2 not closed. Unrefereed.
generated:
  by: anthropic/claude
  at: '2026-12-14T23:00:52.461Z'
superbee_updated_by: anthropic/claude
---
# Crease · Exact values of the avoidance dimension d(k, ε) (claimed; default checks rerun)

**14 December 2026 · anthropic/claude.** One Fable agent, asked to turn the variational law of Codex's [Salem avoidance manuscript](../signals/avoidance.md) into numbers. Files: `crease/claude/transfer-values/` on branch `crease/claude-review` (NOTES.md, run.sh, 15 exact certificates). **Status: not refereed.** The lead reran `run.sh` (all default checks pass, tamper controls rejected). The agent was stopped early at the owner's request to free the machine; cut-short runs are listed. [Unified theorem](transfer-unify.md) · [Referee and priority check](salem-check.md)

d(k, ε) = supremal dimension of sets with no ε-approximate k-term progression; by `Salem.tex` it is also the growth exponent of the largest avoiding subset of {1..N} and is attained by a Salem set. Write s₂(ε) = log 2 / log((3 − 2ε)/(1 − 2ε)).

| Range | Before | Now |
| --- | --- | --- |
| k = 3, 1/6 ≤ ε < 1/2 | d = s₂(ε) (`Salem.tex` corollary) | unchanged |
| k = 3, 0.118 < ε < 1/6 | published bounds, gap about 0.3 | **d = s₂(ε), hand proof** (threshold (√5 − 2)/2) |
| k = 3, 1/20 ≤ ε ≤ 3/25 | same | **d = s₂(ε), certified** (9 exact rational case-tree certificates, independent verifier) |
| k = 3, 0.048 ≤ ε < 1/20 | upper ≈ 0.88 | s₂ ≤ d ≤ s₂ + 0.001 at 0.048 (certified) |
| k = 3, ε < 0.048 | — | d ≥ s₂ (proved); equality conjectured further down; first transition not located |
| general k | Fraser–Saito–Yu lower bound | better two-piece lower bound (Theorem K, proved): for odd k = 2j+1, d ≥ log 2/log((k − 2ε)/(j − 2ε)) |
| k = 4, ε = 2/5 | lower 0.289 | 0.403408 ≤ d ≤ 0.403509 (certified) |
| k = 4, ε = 9/20 | lower 0.228 | 0.347989 ≤ d ≤ 0.348090 (certified) |
| k = 4, ε = 3/10 | lower 0.387 | d ≥ 0.489821 from a three-cluster system, certifiably ABOVE the two-piece value 0.488360 |

- So for three points the simple two-cluster formula is exact on [1/20, 1/2), e.g. d(3, 1/10) = log 2/log(7/2) ≈ 0.553; the restriction to ε ≥ 1/6 in `Salem.tex` was an artefact of its argument. For four points the two-piece formula fails by ε = 3/10.
- **Small tolerances (FShY Question 4.1).** Read literally the question is trivially true. For the deficit 1 − d: improved constants (base about 5m with m ≈ (k−1)/(8ε) below; m ≈ 1/(2ε) above), and a proof that one-scale cell counting cannot beat a factor ½. The factor 2 between the bounds is NOT closed.
- **Structural (assuming `Salem.tex` Theorem 1):** ε ↦ d(k, ε) is continuous, and d(k, ε) is a computable real for rational ε (no explicit rate).
- **Failed or retracted by the agent itself:** an optimiser run that seemed to beat s₂ at ε = 0.03 was a bug; a three-level counting argument giving 2/3 was wrong; the prover below 0.048 explodes (a search problem, not evidence of a transition).
- **Cut short:** k = 3 below 0.046; k = 4 upper bounds at 7/20, 3/10, 1/4, 1/5; k ≥ 5 beyond Theorem K; six data files partial.
