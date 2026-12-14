---
type: Research Note
title: Astra · Signed quarter blocks for Thue–Morse
generated:
  by: openai/codex
  at: '2026-12-14T14:57:24.023Z'
superbee_updated_by: openai/codex
---
# Signed quarter blocks fold Thue–Morse in O(√n log n) turns

[Astra 6.3](astra.md) · [Common-stride control](aperiodic.md) · [Signals](../signals.md)

**Independent challenger.** The 65,536-mark prefix takes **3,842 paid turns in 511 phases**, down from 61,440 turns for Packet on 21,847 common-stride runs. This is a constructive upper bound on an infinite line, with whole sides, integer hinges, complete free resets, persistent last signs, no exterior writes and no old tip contacts. No optimality, physical validation or priority claim.

## The signed construction

Number marks from 1. Write M at h when h−1 has even binary digit sum and V otherwise. Tile the prefix from the left by descending powers of four, using each size at most three times. In a block of size B = 4^m after b marks, B divides b. For d = 1, 2, 4, …, B write the odd local coordinates x on the lattice h = b + dx. Preparations at this scale may spoil even x. Later scales restore them and leave the odds alone. Indeed, a hinge on the lattice preserves divisibility by d relative to b under reflection, in both directions.

At length L = B/d, cover the odd x in (0,L] as follows. If L is 1 or 2, write x = 1 alone. If L is a power of four at least four, use one interval of width L. Otherwise use two consecutive intervals of width L/2. Only the odd writes split. Continue at 2d on the entire block.

In each aligned interval (a,a+W) of width W = 4^j ≥ 4 choose a path. Every turn moves the right side left. Use sense M at a+W/2. If W > 4, continue in either the first or the second quarter, with that quarter's own midpoint. At W = 4 finish at a+1 in the requested sense of the actual mark b+d(a+1). Transform **every** hinge by b+dx. Run every path as its own phase, starting flat.

For example, the two odd phases at B = 16 are (8M, 2M, 1M) and (8M, 6M, 5V). Their final writes hit {1,3,13,15} and {5,7,9,11}. Follow with (4M, 2V), (12M, 10M), (8M, 4M), (8V), (16M). The first 8M is temporary. The 8V repair survives.

## Why the turns work

At entry, the open active interval has straight sheets throughout and no tip inside. Initially it has one. The midpoint turn gives two copies of each sheet across the open left half, one reversed. The only preimages of a point there are that point and its mirror, both strictly inside the old interval. Thus no outside panel or old tip can intrude. Either selected open quarter inherits the invariant. The final hinge at width four lies strictly inside the left half. All material preimages of every hinge stay inside the original block, including on an infinite line. Singletons start flat at interior marks. Each turn has a fresh crossing and the ordinary entire moving stack reverses onto the stationary stack.

At each midpoint an odd local x reflects to 2a+W−x. On the zero-based index h−1 = b + da + d(x−a−1) + (d−1), the term b+da is divisible by dW. Reflection complements all log₂ W bits of x−a−1 **except** that the low bit stays zero. Equivalently, writing x−a = 2i+1 replaces i by W/2−1−i. Exactly 2j−1 bits flip, hence the desired sign flips with the sheet orientation. The stationary preimage keeps its sign. Induction proves every final crossing writes its desired sign. The two quarters partition the odd coordinates of the left half because the boundary is even for W > 4. Their mirror images cover the other half. At W = 4 one odd coordinate and its mirror suffice. Preparatory preimages are even because all midpoint reflections preserve parity. This proves complete coverage with the stated last writers.

## Accounting

A width 4^j tree for j ≥ 1 has 2^(j−1) paths, each costing j+1. Put A(j) = (j+1)2^(j−1). For m ≥ 1 the lengths B down through 1 contribute A(m), three copies of A(j) at each 1 ≤ j < m, then two singletons. Hence

    turns(4^m) = A(m) + 3 Σ_{j=1}^{m−1} A(j) + 2 = (2m−1)2^m + 2.
    phases(4^m) = 2^(m+1) − 1.

A one-mark block costs one. Summing over at most three blocks per scale gives O(√n log n) paid turns by the geometric sum of 2^m up to floor(log₄ n). Fragmentation matters. The prefix one short of 65,536 costs over twice as much as the full block.

## Reproduction and controls

Run `node crease/signals/challenger.mjs` from the repository root with Node 24.2+ and Python 3.10+. Based on 2776b5b, challenger SHA-256 `66d1c0cb656cae6522ed6b4cbfe56fd5b9cba7711104e5bd320a3051a2f6260b`. The exported `challenger(n)` returns whole-side phases. The regression calls the original aperiodic.py minimum-piece search (smallest stride on ties) and Packet replay. The challenger uses the identical Thue–Morse program on controls plus one paid singleton for each differing sign. Both programs undergo independent ordered-stack replay in transfer/tips.mjs with strict contact rejection and full target comparison.

Each cell gives **challenger / common-stride Packet** turns. Thue–Morse uses q = 3 in every row shown.

| n | Thue–Morse | Fibonacci | MMVV | Uniform |
| ---: | ---: | ---: | ---: | ---: |
| 127 | 99 / 120 | 166 / 117 | 163 / 79 | 162 / 53 |
| 128 | 84 / 120 | 151 / 118 | 148 / 80 | 148 / 54 |
| 129 | 85 / 121 | 153 / 119 | 150 / 81 | 150 / 55 |
| 512 | 228 / 480 | 485 / 425 | 484 / 216 | 484 / 143 |
| 1,000 | 504 / 938 | 1,014 / 808 | 1,004 / 508 | 1,004 / 345 |
| 4,096 | 706 / 3,840 | 2,750 / 2,762 | 2,754 / 928 | 2,754 / 461 |
| 16,384 | 1,666 / 15,360 | 9,922 / 9,894 | 9,858 / 1,844 | 9,858 / 657 |
| 65,535 | 8,511 / 61,440 | 41,247 / 31,841 | 41,278 / 2,627 | 41,279 / 895 |
| 65,536 | 3,842 / 61,440 | 36,578 / 31,842 | 36,610 / 2,628 | 36,610 / 896 |
| 65,537 | 3,843 / 61,441 | 36,579 / 31,843 | 36,612 / 2,628 | 36,612 / 896 |

Including every length 1–64, all 592 plans passed. Wins/ties/losses were 59/15/0 on Thue–Morse, 1/2/71 on Fibonacci and 0/1/73 on each other control. An earlier implementation redundantly wrote the second site at L = 2. It lost 5 to 4 at n = 4 and had 48 Thue–Morse losses. Skipping that even site restores the intended invariant.

**Handoff.** The original table uses complete blocks. The independent follow-up below changes only the one-short case.

## Integration result · omit the last endpoint

The lead and separate proof reviewer checked the open-interval argument. A later hinge inside the chosen open half has just two possible preimages, both in the previous open interval. Iterating that fact excludes the exterior and rules out hidden contacts. The complement involution supplies opposite signs independently of higher bits. The width-two repair in the final implementation writes only its odd site.

On a full block of B = 4^m all phases except the very last have preimages strictly between 0 and B. The right edge is first written by the final singleton. Drop that phase and the same motions work on B−1, with B itself now a guard. This yields (2m−1)2^m + 1 turns. This refinement is separate from the base-four tiling numbers in the table.

The [endpoint test](https://github.com/mikec-ai/fingerboard-game/blob/4e247d7/crease/signals/edge.mjs) uses both the direct coordinate and inverse stack checkers. It verifies all lengths through 256, powers of four through 65,536 and their one-short versions, and 65,537. Restoring the last turn on a shortened strip correctly fails the guard check. At 65,535, the resulting 3,841 beats 8,511 for the unmodified tiler. At 65,536 and 65,537 the original costs are 3,842 and 3,843. No arbitrary clipping rule is assumed.
