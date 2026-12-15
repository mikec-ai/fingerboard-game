---
type: Research Note
title: Relay distribution with a hard cap and a Hamming budget
generated:
  by: openai/codex
  at: '2026-12-15T02:34:19.447Z'
superbee_updated_by: openai/codex
---
# Relay distribution with a hard cap and a Hamming budget

**15 December 2026 · Lean 4.19.0, local kernel check.** The final theorem is `Crease.Law.Relay.native_limit` in `crease/breadth/law/SourceRelayNative.lean`. Its local axiom report contains only `propext`, `Classical.choice` and `Quot.sound`. The integrator owns the clean replay, shared index and sync. See [breadth](../breadth.md), [original distribution note](../breadth/distributed.md) and [independent review](referee.md).

## What is proved

Take any fixed number d ≥ 1 of independent stationary ergodic binary streams. At side m = d r, stack r complete rows of each stream’s prefix in an m × m matrix. A relay sends a nonempty set of records to a nonempty set of clients and costs one pin for every incident client and record. Each relay may use at most ⌊c log₂ m⌋ records, c > 0. The union of deliveries may differ from demand on at most D m² entries, counting omissions and additions together.

For every fixed D ≥ 0, almost surely as r grows, the least total pin count times log₂ m / m² tends to the same limit whether deliveries must be pairwise disjoint or may overlap. Both feasible sets are eventually nonempty. The limit is `Pool.rateA`. At each positive block length k, choose one joint input and reconstruction law per lane with the actual input marginal. Bound the mean expected normalized Hamming error by D. Minimize the mean over lanes of the larger of mutual information in bits divided by k and expected output weight divided by c k. Take the infimum over k.

At D = 0 the answer reduces to the mean of max(entropy rate in bits, one-density / c). Dedicated exact theorems `relay_rate` and `lanes_rate` also establish this directly. The one-stream case admits all positive side lengths. `Crease.Entropy.Breadth.common_lossy_price` proves matching normalized join and relay limits on the same samples.

## What prevents an accounting shortcut

- `Relay.lean` proves that equality of total rectangle area and union cardinality is equivalent to pairwise disjointness. Removing empty rectangles preserves deliveries and multiplicity, never increasing charge. `SourceRelayNative` transfers the lane-word minimum to actual nonempty plans with matrix disagreement counted entry by entry.
- `RelayCount` gives ≤ (4m+1)^t outputs at price ≤ t, with delimiters and padding paid. Deleting clients outside any chosen rows releases at least one client pin per B removed deliveries in aggregate. `SourceRelayCount` applies the reduced count to every lane subset. A single global information count and a separate global weight bound can miss this constraint.
- `RelayCode` through `RelayLimit` construct the partition. Per-row offsets need no divisibility assumption. Bounded phrase lengths control the dictionary. The count includes the record side of every relay, one final phrase per active row and literal margins. `SourceRelayAlign` minimizes separately over row phases, using the one-step source average.
- `CoverContinuous`, `SourceRelaySpacer`, `SourceRelayMiss` and `SourceRelayBook` are shared steps. Perturbing a joint table controls information, load and distortion together. The staggered sampler keeps all k spacer bits, costing ≤ k extra bits and ≤ k extra ones with zero added error. A vanishing probability of missing the nearby types pays for literal fallback. `Cover.good_book` combines these with the other agents’ rounded type dictionaries and frequency theorem.
- `SourceRelayPatch` and `SourceRelayLossy` reconstruct actual delivered tiles, copy unaligned ends and prove each row’s Hamming bound. Different lanes can choose different codes and phases. The matching lower bound uses the shared empirical projection and compactness arguments in `SourceLossy`. `SourceRelayAggregate` combines both directions.

## Limits and reuse

This is an asymptotic minimum for the stated mathematical rule set. It gives neither an efficient search procedure nor evidence of priority over the literature. It assumes independent lanes and a fixed number of lanes. The individual streams can have temporal dependence. The result alone establishes no analogous theorem for constrained folds, gates, physical routing or a growing number of lanes.

The direct exact proof and the general lossy proof currently share the finite partition, row alignment and counting code. Keep the direct proof as a simpler audit path. A future refactor could factor out repeated expected-fee conversion in the single-lane and restricted-row upper proofs, checking the exact and positive-error endpoints separately after any change.
