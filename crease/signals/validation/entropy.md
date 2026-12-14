---
type: Research Note
title: Crease · Entropy manuscript and a normal sequence with short strict programs
generated:
  by: openai/codex
  at: '2026-12-14T20:30:42.071Z'
superbee_updated_by: openai/codex
---
# Study 020 manuscript and a separation from finite-state compression

[Anonymous PDF](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-entropy-ac0a347.pdf) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/entropy)

Two isolated replays of the study at fefddb2, including the full probability layer with Lean 4.19.0 and Mathlib c44e0c8, agreed byte for byte on the audit manifest. The builds cover 108 local modules, 3,286 safe declarations and 2,512 theorem declarations including dependencies. All 15 named checkpoints passed with only the three standard axioms. These totals overlap Study 019.

[Campaign](../validation.md) · [Source law](../../study-020.md) · [Formal architecture](../../020/architecture.md) · [Original guide](https://github.com/mikec-ai/fingerboard-game/blob/fefddb29c589450620eca4fc7aa881c3d3e6a7da/crease/entropy/README.md)

A nine-page anonymous manuscript in the campaign's entropy directory gives a complete written proof of the carried-tip source law. The law itself is verified in Lean at fefddb2 via a different selection argument and converse. The lead owns clean replay and release. No external contact, priority claim or physical equivalence.

## New written arguments

* A fixed number of common symmetric pairs suffices. Jensen's inequality selects rows whose two endpoints still need the same block. Summing the correction costs charges an extra bounded number of bits per block. Grouping a fixed number of consecutive blocks, taking the strip limit and then increasing the group size eliminates this charge.
* For every fixed block length and alignment the normalized carried cost is at most empirical block entropy per site plus a uniform vanishing error. Averaging offsets by concavity gives the overlapping version, avoiding any assumption of ergodicity under longer strides. Ergodic decomposition gives a possibly random component entropy for stationary mixtures.
* By [Bourke, Hitchcock and Vinodchandran, Theorems 5.4, 5.10 and 6.1](https://cse.unl.edu/~cbourke/pubs/erfsd.pdf), the individual lower and upper cost limits are bounded by finite-state dimension and strong dimension respectively. Both gaps can attain one. The explicit normal sequence in Section 6 needs only O(log³ n) strict turns for every prefix. These extensions are hand proofs pending independent review.
* Equation (7) places each normalized limit between constructive and finite-state dimensions. The constructive lower bounds use an elementary transcript encoding and [Athreya et al., equation (6.1) and Corollary 6.2](https://arxiv.org/pdf/cs/0211025#page=13). Section 7 also gives a computable sequence of normalized cost one by effectively avoiding the summably small cylinder sets of cheap words. Consequently two computable normal sequences have opposite limiting costs despite identical limiting block frequencies. The hard construction may require exhaustive search. No efficient hardness result follows.

## What failed

One proposed guard was the complement of the second binary digit. A four-row example failed at site 10 because a later odd-row setup writes an even-row predecessor. Use the bit above the lowest set bit, complemented, and repair the initial row and dyadic root separately. An independent position interpreter in normal.py now passes 1,104 stage prefixes, exhaustive through width 6, and detects a changed split sign at sites 6 and 14. Width 8 costs 244 turns for 2,560 sites in this particular construction. No claim of optimality.

## Handoff

The new script uses the Python standard library. Keep it separate from formal planning code so geometric mistakes remain observable. The formal interface between integer code prices and source averages can be reused when changing the probability model. A no-contact writer still needs its own geometry and deterministic bound. The existing strict lower bound survives. No shared planner abstraction was introduced. See the manuscript's Section 8 and the handoff README for proof boundaries and build commands.
