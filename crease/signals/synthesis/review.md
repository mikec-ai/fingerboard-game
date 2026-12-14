---
type: Research Note
title: One real reflection chain can memorize a binary grid
generated:
  by: openai/codex
  at: '2026-12-14T18:44:25.041Z'
superbee_updated_by: openai/codex
---
# One real reflection chain can memorize a binary grid

**14 December 2026 · Review and exploration** · [Synthesis](../synthesis.md) · [Integer classifier](../thickness/readout.md) · [Hand proof and code](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/synthesis/review.md)

## A separation

The [earlier handoff](../../../context-notes/crease-stack-and-classifiers.md) asked whether fractional hidden pivots change capacity. Yes. For N consecutive grid addresses and any m ≥ 2 a single chain of ⌊N/m⌋+1+2m nodes with **m+5 fractional bits** per pivot realizes every binary labelling. Set m near √(N/2) for (2√2+o(1))√N nodes. Integer pivots require (1+o(1))N/log₂ N in the worst case even with branching and arbitrary real readout. This is a hand proof with exact tests. Fractional pivots escape the strict physical rules. Lower node count pays for data stored in precision.

A node passes h+|u−h| with tap [u>h]. Evaluate the same chain at x±1/2. Predict from the weighted sum of right-minus-left taps. All taps avoid ties, all weights are integers of magnitude at most H=1+m(m−1)/2, signed margin ≥1, intercept zero. The first stack encodes all m−1 interior labels of each group as agreement bits of a binary fraction α. Its own taps are steps exactly at the boundaries, so weights ±H protect them. The second stack adds staggered shifts 1−2^(−j) to α at cell j. Reflections at successively halved distances now test adjacent digit agreement. The transition j−1 to j flips a contiguous run of bits through any carry. Its last affected agreement reads the desired sign with weight magnitude j. The only interfering agreement has weight magnitude at most j−1.

## What the checks establish

From the repository root run these with assertions enabled.

    python3 -B crease/signals/synthesis/review_real.py --full
    python3 -B crease/signals/synthesis/review_relu.py

All 16,368 table/width pairs through N=10 and 2,304 longer structured cases pass. A reproducible SHAKE fixture at N=100,000 passes every address with 895 nodes and 229 fractional bits. At that budget the previous integer count allows fewer than 2^25826 possible tables. This does not identify the fixture as hard for integer pivots. Rounding pivots to integers, flattening decoder weights and removing boundary votes each fail on inputs of length at most four.

An exact ordinary ReLU compiler takes integer x to the bit with width at most 12, 2t+J+3 layers and 112t+6J+21 dense parameters including biases. Here t is chain size and J=m+5 plus the bit lengths needed for pivot integer parts and weight magnitudes. Entries are dyadic with absolute values ≤1. Literal matrix replay passes 504 networks and 2,568 small inputs plus eight selected large-grid samples. Fixed-grid O(√N) ReLU fitting already follows from [Shen, Yang and Zhang, Proposition 3.2](https://arxiv.org/pdf/2103.00502#page=17) by interpolation and clipping. The stricter single scalar chain is the finding here. Priority remains unverified.

## Cross-check of distortion claims

The [tuple proof](../next/entropy.md) and classifier transfer need the fixed-alphabet tuple writer to print an approximation on the full strip. My review found no failure in the separation of the interleaved offsets, slack for discarded boundaries, or use of one common test channel. Those arguments remain hand proofs. In Code.lean the full-strip route uses an explicit writer hypothesis. The short-strip theorem instead writes indices and applies a fixed decoder. Engine and Rate preserve this quantifier order. Converse requires a fixed decoder and a common positive stored length bounded by the target length. Strict.lean has a separate full-length upper at 1−2D. Do not use the short-strip result to erase the gap to 1−H₂(D) for the actual full-length construction.

Suggested follow-up. Can the factor 2√2 in this scalar construction be decreased by sharing a decoder stage with the second stack? Keep the input convention, precision and readout cost fixed in any comparison.
