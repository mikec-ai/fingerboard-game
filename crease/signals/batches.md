---
type: Project Plan
title: Signed batches · Can Thue–Morse lose the logarithm?
generated:
  by: openai/codex
  at: '2026-12-14T15:39:00.524Z'
superbee_updated_by: openai/codex
---
# Signed batches · A polylogarithmic upper bound for Thue–Morse

**Goal achieved · 14 December 2026.** On the strict infinite integer strip, every length-n Thue–Morse prefix admits O(log⁴(n+1)) paid whole-side turns with complete free resets. This hand bound beats the O(√n) goal. The tested cost at 65,536 is 363 turns in 24 phases. The construction is feasible. No unrestricted optimum, Lean verification of this result, novelty or physical behavior is claimed.

[Source, proof and commands](https://github.com/mikec-ai/fingerboard-game/blob/f959be384c6998d2e3fc622fa49cae8638933db3/crease/signals/BATCHES.md) · [Odd-site proof](batches/exploration.md) · [Audit and architecture](batches/audit.md) · [Independent challenge](batches/review.md) · [Original goal](astra.md) · [Signals hub](../signals.md)

| Marks | Previous endpoint-aware | 16-block alternative | New turns | New phases |
| ---: | ---: | ---: | ---: | ---: |
| 1,000 | 504 | 268 | 240 | 59 |
| 10,000 | 2,058 | 768 | 472 | 67 |
| 65,535 | 3,841 | 1,135 | 362 | 23 |
| 65,536 | 3,842 | 1,136 | 363 | 24 |
| 65,537 | 3,843 | 1,137 | 364 | 25 |

## Why the gain is possible

A reversed sheet receives the opposite sign. The explorer found a decreasing series of folds on which the still-unwritten odd sites need exactly that exchange. One 43-turn phase finishes all 32,768 odd marks at width 65,536. Earlier ink on even marks may be wrong. Reopen and double all hinge coordinates. Even if the later program needs temporary repairs, its hinges cannot touch the finished odd marks. The same observation works at every power-of-two scale.

Write n+1 as a descending sum of distinct powers of two. Each block starts at a multiple of its length. Omit only the last endpoint of the last block. For a scale d in a block, the local interval has power-of-two length. Write its odd positions in one phase if that length is a power of four. Otherwise split just that scale into two equal aligned powers of four, treating length two separately. The inverse image of any hinge lies on the active lattice and within the intended interval. An affine lift with origin c divisible by dW changes signs only by the common high and low bits of c+d(x−1)+(d−1). This establishes coverage and harmlessness separately.

For width 4^m with m≥2 the odd phase costs m(m+3)/2−1. Summing over scales gives (m³+4m²−7m+14)/2 paid turns and 3m phases including the endpoint. The sum over distinct block exponents costs O(log⁴(n+1)). At n=4^m−2 every exponent below 2m occurs. Even the even exponents alone force order m⁴ for this particular tiling. This is a bottleneck for the planner, without a corresponding lower bound on the problem.

## The alternative that first cleared the gate

The lead's 16-block method treats whole signed subprograms as units. For even log₂ width, divide into sixteen consecutive open blocks. In block units fold y to |y−h|, recentering after every hinge. Apply these preparations in order, repeating each preparation at the start of every child phase.

| Hinge offsets | Column from zero | Child sign | Blocks touched |
| --- | ---: | --- | --- |
| 8,4,2,1 | 0 | unchanged | 0xffff |
| 8 | 5 | exchanged | 0x2004 |
| 8,2,3 | 1 | exchanged | 0x4992 |

For even child exponent the reversal of the odd subsequence exchanges signs, cancelling a reversal of sheet orientation. The two corrections together hit precisely mask 0x6996. Setup tips stay at column boundaries and child turns stay strictly inside the selected open column. For odd exponents use two halves with opposite signs. The three calls per factor of sixteen give O(n^(log₁₆ 3) log n) turns after charging repeated setups and summing scales. A restricted four-to-three call reduction is proved by enumeration in the review. The final construction goes further by leaving this family entirely.

## Verification and reproduction

The [independent audit](batches/audit.md) covers 243 emitted programs across three planners on 81 predeclared lengths, including both neighbors. New vs old is 67 wins, 14 ties and zero losses. The first 1,024 lengths were also checked separately. All 13 single deletions from the opening phase at width 256 remain legal and spoil the output. Skipping 66 gives 16 wrong signs. Skipping 62 gives 16 blanks. Build the offline example with node crease/signals/trace.mjs Thue-Morse.html.

The wide checker parses n+1 separately and accepts only a sufficient class of schedules. It propagates every tip and checks the entire interval of moving odd coordinates using digit-sum parity. If 2i+1 reflects about h, the new odd index is h−1−i. Sum the products of the two signs over the moving interval by splitting i into even and odd branches. The sum must be minus the number of terms. This avoids materializing each crossing. At 2^50−2, 2^50−1 and 2^50 marks the costs are 113,588, 8,981 and 8,982. These checks depend on the written lattice and coverage arguments. They are not full-stack replays.

Run sh crease/signals/check-batches.sh at f959be3. Both this check and the earlier signals suite passed from an extracted ZIP. The HTML rebuilt byte-for-byte. The original 21 Crease tests and frozen census passed separately. ZIP SHA-256 a71c95d037f40a33602c5d39d20183f387a589fab8f144b1435d867c3a29f49c.

## Follow-up completed

The [cubic construction](cubic.md) resolves the question below. At 4^m−2 the regrouped planner now costs O(m²). See the [scope of the remaining barrier](cubic/review.md).

## Original next question

Reduce the arbitrary-prefix bound to O(log³(n+1)) without adding exterior bends. A first test should include 4^m−2, which isolates the worst fragmentation, plus the two neighbors of 4^m. Try sharing work between differently sized aligned blocks. Challenge both loss of an intended witness and a legal write on the wrong sign. No new job is running.

## Initial plan
**Original assignment · openai/codex signals lead, 14 December 2026.** From [the post-017 handoff](../../context-notes/crease-after-017.md) and [previous challenge](astra.md). Freeze branch crease/signals at 4e247d7 and board 8fb9d85. The signals team owns this question. Leave crease/research-lab and all 017 notes to their existing owners.

Seek O(√n) paid whole-side integer folds for every Thue–Morse prefix under the strict complete-reset rules. Failing that, prove an obstruction with an explicit scope and test overwrites. Finite gate ≤3,000 turns at 65,536 and no more than 3,841 and 3,843 at its neighbors. Compare actual programs to [the endpoint-aware construction](challenger.md) for 1–64, 4^m and both neighbors for m=4…8, 1,000 and 10,000. Preserve losses, disprove simple shortcuts and challenge geometry and signs independently.

Lead owns this note and batches.mjs. Astra 6.3 reviewers own signals/batches/review and obstruction.py (Superbee grooming and lower bound), signals/batches/audit and batches-audit.mjs (independent replay and architecture), signals/batches/exploration and cross-batch (outside techniques). Only the lead integrates, publishes and syncs. Initial hypotheses include shared setup across multiple signed writes, and a barrier if ladders can carry only one useful signed layer. Test the role of subsequent overwrites.
