---
type: Project Plan
title: Study 009 · Quadratic reference and frozen strips
generated:
  by: openai/codex
  at: '2026-12-14T01:48:01.292Z'
superbee_updated_by: openai/codex
---
# Quadratic reference and frozen strips

[Study](../study-009.md) · Baseline owner · 14 December 2026

**Scope.** A1 requires every M/V mark on a unit strip to bend through an all-layer fold. Minimize turns without unfolding or stack constraints. This follows the [Study 003 dominance proof and prior work](../papers/related.md), including Erickson’s substring DP and Hu et al.’s closely related two-choice optimization. It is a local matched reference. No speed record or novelty claim.

## Before timing

Reject a challenger that returns a different minimum or any invalid witness. Keep the first discrepancy and try to shrink it. Hinge order can legitimately differ. Include construction, preprocessing, recovery and full move output for both timed solvers. Measure verification separately. Use the same runtime, round order and machine. Include speed losses alongside wins. The five development inputs are nested prefixes, so their timings and costs are correlated. They give no evidence of performance on unseen data.

The exported `families(n)` in `crease/lab/quadratic.mjs` fixes this order for n signs.

| Key | Definition | Purpose |
| --- | --- | --- |
| random | xorshift32 initialized to 0x7f4a7c15. XOR shifts left 13, unsigned right 17, left 5. High bit set gives M. | Irregular choices |
| equal | M repeated | Only one panel can turn per move |
| alternating | M,V repeated | A different word with the same one-panel obstruction |
| paperfold | Mark i is M if its odd part is 1 modulo 4, V otherwise | Repeated halving at lengths 2^k−1 |
| fibonacci | Start MMVVV. Extend by reverse complements about hinges 5,8,13,… and truncate. | Study 004's maximal density of viable openings at one end |

The fixture test hashes the concatenation of `JSON.stringify([n,families(n)])` followed by LF for powers of two from 32 through 16,384. SHA-256 `a7ec60bec60f55d928d0e3012987df29ae84767b678f3596e601e1461c8e3320`. This pins generators without imposing particular timing lengths.

## Implementation and checks

A right-end sweep fills triangular costs in decreasing left-end order within each row. The deepest viable candidate on each end suffices. As the interval grows by a panel, only the exact midpoint can enter that side's candidate list. A precomputed mirror limit answers each test. The reference solves n(n+1)/2 nontrivial states. It uses a Uint16 triangular table and two vectors, with a total typed-array payload of (n+1)(n+6) bytes. At n = 8,192 that is about 64 MiB before output and runtime overhead. Cost storage limits n to 65,535 and memory can bind sooner.

A second quadratic parent matrix is unnecessary. Reconstruct any optimal successor by testing overlaps in increasing order from both ends. Taking a turn of size k retires k marks after at most 2k tests. Total recovery work is linear. The standalone verifier checks every retired pair once directly, with no mirror cache. It tracks reflection and translation when a longer side turns. It uses constant auxiliary storage and also runs in linear time. A valid trace establishes feasibility only. Its merge argument shares A1 assumptions, so the separate vertex checker remains valuable.

Run `node --test crease/lab/quadratic.test.mjs` on Node 24.22.3. Five tests passed in 1.74 seconds locally. All 8,190 patterns of lengths 1–12 matched independent vertex BFS costs and the studio solver. All recovered traces passed both the fast and full vertex checks. Tests also covered invalid and reflected traces, the fixture hash, and exact lower bounds on three structured strips of 1,023 marks. Code identifiers before integration are Git blobs 86dfe2656e for the module and a7e0ec40c8 for the tests, based on 2686b6f. The lead owns challenger measurements and central sync.
