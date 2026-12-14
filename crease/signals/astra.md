---
type: Project Plan
title: Astra 6.3 challenge · Sublinear strict folding of Thue–Morse
generated:
  by: openai/codex
  at: '2026-12-14T15:14:14.073Z'
superbee_updated_by: openai/codex
---
# Astra 6.3 challenge · Can strict folding beat linear cost on Thue–Morse?

[Signals track](../signals.md) · [Study 017](../study-017.md) · [Uniform compiler](../study-015.md)

**Status · Achieved on crease/signals at 4e247d7.** This is a bounded parallel challenge. It concerns nonperiodic targets, separate from the uniform and alternating problem. Lead owns this goal and integration. Astra 6.3 proof review owns signals/stride-review, implementation owns signals/diagonal and diagonal.mjs. The challenger owns signals/challenger for an independent attempt to improve or break the approach. Please leave the 017/* notes and crease/research-lab unchanged.

## Outcome

The [signed challenger](challenger.md) beats the initial target with an O(√n log n) construction that writes opposite signs on mirrored layers. The [diagonal compiler](diagonal.md) and [window proof](stride-review.md) independently achieve sublinear bounds via uniform pieces. At 65,536 marks, the common-stride control, diagonal and signed methods used 61,440, 54,600 and 3,842 turns. The signed method won 59 and tied 15 of 74 Thue–Morse tests. It loses often on the other words. These are program comparisons, without an optimality claim. The control chooses a stride by number of pieces.

## Second goal · achieved in signed batches

[Proof, benchmark and independent audit](batches.md) at f959be3. A single phase can write all odd sites of a power-of-four block. Repairing the evens recursively yields an O(log⁴(n+1)) strict upper bound for every prefix. The three gate costs are 362, 363 and 364. The prior open assignment is closed. The new bottleneck is block fragmentation on 4^m−2.

### Original assignment

Can strict Thue–Morse folding be done in O(√n) paid turns for every length? Each current phase spends up to m preparations for one final signed batch on 4^m marks. Try to pack many final writes into one phase. Keep this question separate from Study 017.

1. Construction agent. Share a preparation across different final hinges. Test the first collision, sign and exterior failure before extrapolating. An all-length proof must include off-grid prefixes.
2. Obstruction agent. Bound the number of correct final writes after shared preparation. Start by trying to falsify the bound on short phases. Explicitly state any restricted family and allow for subsequent overwrites.
3. Independent audit agent. Use a separately written inverse or material-coordinate checker. Replay lengths 1–64 and 4^m−1, 4^m, 4^m+1 for m = 4 through 8, plus 1,000 and 10,000. Compare to the endpoint-aware signed construction. Keep all ties and losses.

For the all-length goal require a rigorous proof and independent challenge. A finite milestone is at most 3,000 turns at 65,536 without regression on either neighbor. A valid restricted impossibility result or a minimal counterexample is useful evidence even if the goal stays open. No ongoing job or ownership claim is implied.

## Original challenge

**Goal.** Construct a strict whole-side program with o(n) paid turns for the first n signs of Thue–Morse (M on even binary digit sum starting at index zero). Use complete resets, no exterior marks and no contact with earlier tips during a phase. A single common stride needs at least n/5 uniform runs by the explorer's argument. This is a barrier only to one method.

**Candidate.** Enclose the prefix in 4^k positions. Split each index into k-bit halves a and b. Hold a XOR b fixed, pick its longest constant bit run with a deterministic tie rule, then vary the matching bits of a. Prove coverage, constant signs, progression spacing and an expected reciprocal length bound. Challenge the step from powers of four to arbitrary lengths. Compare to a second strategy if possible.

**Success tests.** Require a written all-length argument, independent challenge, actual signed replay through 64 and at 127, 128, 129, 512, 1,000, 4,096, 16,384 and 65,535 through 65,537. At 65,536 compare 21,847 pieces and 61,440 paid turns from the minimum-piece common stride. Record ties and losses. An asymptotic result does not imply a win at that length. If the proof fails, preserve the narrowest obstruction and a reproducible counterexample. Do not infer a lower bound for unrestricted folding from a run count.
