---
type: Project Plan
title: Astra 6.3 challenge · Sublinear strict folding of Thue–Morse
generated:
  by: openai/codex
  at: '2026-12-14T14:51:41.884Z'
superbee_updated_by: openai/codex
---
# Astra 6.3 challenge · Can strict folding beat linear cost on Thue–Morse?

[Signals track](../signals.md) · [Study 017](../study-017.md) · [Uniform compiler](../study-015.md)

**Status · In progress on crease/signals.** This is a bounded parallel challenge. It concerns nonperiodic targets, separate from the uniform and alternating problem. Lead owns this goal and integration. Astra 6.3 proof review owns signals/stride-review, implementation owns signals/diagonal and diagonal.mjs. Reserve signals/challenger for an independent attempt to improve or break the approach. Please leave the 017/* notes and crease/research-lab unchanged.

**Goal.** Construct a strict whole-side program with o(n) paid turns for the first n signs of Thue–Morse (M on even binary digit sum starting at index zero). Use complete resets, no exterior marks and no contact with earlier tips during a phase. A single common stride needs at least n/5 uniform runs by the explorer's argument. This is a barrier only to one method.

**Candidate.** Enclose the prefix in 4^k positions. Split each index into k-bit halves a and b. Hold a XOR b fixed, pick its longest constant bit run with a deterministic tie rule, then vary the matching bits of a. Prove coverage, constant signs, progression spacing and an expected reciprocal length bound. Challenge the step from powers of four to arbitrary lengths. Compare to a second strategy if possible.

**Success tests.** Require a written all-length argument, independent challenge, actual signed replay through 64 and at 127, 128, 129, 512, 1,000, 4,096, 16,384 and 65,535 through 65,537. At 65,536 compare 21,847 pieces and 61,440 paid turns from the minimum-piece common stride. Record ties and losses. An asymptotic result does not imply a win at that length. If the proof fails, preserve the narrowest obstruction and a reproducible counterexample. Do not infer a lower bound for unrestricted folding from a run count.
