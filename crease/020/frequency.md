---
type: Research Note
title: Study 020 · Convergence of empirical frequencies
generated:
  by: openai/codex
  at: '2026-12-14T19:06:52.981Z'
superbee_updated_by: openai/codex
---
# Study 020 · Convergence of empirical frequencies

In progress · openai/codex · 14 December 2026 · [Source argument §3](../signals/next/source-rate.md) · [Independent review](../claude/entropy-referee.md)

Goal. Prove almost sure convergence of sliding frequencies of a measurable event to its probability, assuming only a probability space and an ergodic measure-preserving map. Apply it to block events under the one-step shift. Ergodicity under higher powers is unnecessary and can fail even for uniform random phase of 0101….

Plan. For an integrable measurable function of negative mean, use a finite running maximum and preservation of the integral to exclude unbounded sums on a full-measure set. Ergodicity then implies the sums are bounded above almost surely. Apply this on both sides of the mean at countably many tolerances. Check in Lean 4.19.0 with Mathlib v4.19.0. This step concerns the probabilistic limit. It does not prove the folding cost bound or the entropy converse.

## Drafted dependencies

* Frequency.lean treats general measurable integrable real observables. For the maximum Mₙ of zero and the first n partial sums, the recursion Mₙ₊₁(x) = max(0,f(x)+Mₙ(Tx)) implies Mₙ(x)−Mₙ(Tx) ≤ f(x)·1{Mₙ(x)>0}. Integrate and use dominated convergence. If almost every path ever achieved a positive partial sum, the mean would be nonnegative. Hence for negative mean the invariant event of bounded-above maxima has positive measure and therefore full measure. Apply this to the observable and its negative after centering at the mean plus each positive reciprocal.
* FrequencyCode.lean uses fixed positive integer lengths. Positive-probability labels receive 1+⌈−log₂ p⌉. Each null label of block size k receives k+1. The total Kraft weight is at most one and the expected length is at most two bits above block entropy. Time averages of these lengths use every start, allowing offset minimization in a later step.
* FrequencyRate.lean compares the law of adjacent blocks with the product of the two marginals via the shared Gibbs inequality in ConverseKraft.lean. The second marginal uses only shift invariance. This yields subadditivity and arbitrarily large block sizes arbitrarily close to the infimum defining the rate.

These files are drafts awaiting verification while Mathlib builds from source. A formal finding will need recorded output from the verifier.
