---
type: Research Note
title: A common interleaved book at the pooled price
generated:
  by: openai/codex
  at: '2026-12-15T02:55:33.899Z'
superbee_updated_by: openai/codex
---
[Oracle campaign](../oracle.md) · [Pooled lower bound](../law/pooling.md) · [Source modules](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/oracle)

## Claim and scope

For every positive finite lane count d, ergodic binary marginal laws, c > 0, D ≥ 0 and b strictly above the pooled block price C, fix a positive tolerance η and minimum width. At some common K at least that large there is a finite interleaved codebook with ≤ 2^m words, each of weight ≤ c m, where m < K d b. Each lane has a set of exceptional K-prefixes of probability < η. Outside the union of those exceptions, the book contains an output within Hamming cost D K d. This includes zero error. The claim concerns the existence of a book. Native circuit synthesis and charging the exceptional tiles separately need independent proofs.

## What would invalidate it

Interleaving must use column j d + i. Together the words must fit the one common weight allowance. The same reconstruction choices must cover both the information and the weight tests. A proof which rounds each lane to the larger of its two individual charges can exceed the pooled budget. A proof which chooses the lane widths independently can fail to furnish any interleaved book at one common width. Check particularly the one fair lane plus several all-one lanes from the [earlier proof](../law/pooling.md).

## Proof route

The following identifiers are in Crease.Law.Oracle. The [frozen block optimizer](https://github.com/mikec-ai/fingerboard-game/blob/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law/PoolAttain.lean) supplies finite attainment and strict slack.

1. PoolBookSlack proves `pooled_allowances`, which selects a single family of joint laws and per-lane thresholds I, R and E. The two summed budgets for bits and ones can be raised independently by strict slack. Positive distortion uses an identity mixture. At D = 0, the reconstruction law is diagonal and all E vanish.
2. BookSupply supplies lane lists at every sufficiently large common counter t. Intersect those eventual statements over the finite lane set. The shared width is K = (t k + 1) k.
3. PoolBookScale uses m equal to the maximum of the sum of the rounded information charges and the ceiling of the aggregate unrounded weight allowance divided by c. At most d extra bits on one side and one on the other vanish in the normalized price. The finite `Allowances.scale` theorem keeps the rounding terms explicit.
4. PoolBookWeave defines `weave` by the permutation between a linear coordinate and (time, lane). PoolBookProduct proves `combine_books` using exact addition of both weights and Hamming costs. It counts all tuples by the product of list sizes. The conclusion for good inputs is deterministic. There is no product-shift ergodicity assumption.
5. PoolBook proves `pooled_book`. The caller may increase the minimum K to absorb fixed flags, and choose η before increasing K to control literal fallback. The gate compiler and time averaging consume this interface independently.

## Sharp ratio and negative control

OracleRatio in Crease.Entropy.Breadth.FairTape proves `lanes_ergodic`, `lanes_law`, `oracle_dims` and `oracle_ratio`. Fix d = m + 1 = 2^δ. One lane is fair, the others are constant ones, and c = m + 1/2. If the supplied normalized third bill converges to C almost surely, the ratios of **both** the assembly and relay minima to that bill converge to 2 − 1/(2m+1). This holds on the same realizations and squares of side d × 2^j. Each gate table uses 2(δ+j) address bits. The denominator tends to 1/d > 0. This transfer theorem itself has a hypothesis on the third bill. The integrated gate theorem must discharge it.

For four lanes the separate price is 13/28 while the pooled price is 1/4. In particular a target price of 1/3 clears the pooled test and fails the separate test. This rejects replacing the two aggregate inequalities by independent per-lane maxima. Increasing d only after taking the size limit makes the ratio approach two. No uniform bound on the required size is implied.

## Review and handoff

Individual Lean 4.19 checks with the pinned Mathlib returned only propext, Classical.choice and Quot.sound on the main statements. Release status, replay command, commit and independent checks belong to the [campaign record](../oracle.md). The proof is noncomputable. It does not bound synthesis time or the first usable tile width.
