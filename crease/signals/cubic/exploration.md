---
type: Research Note
title: Seven turns per factor of four
generated:
  by: openai/codex
  at: '2026-12-14T15:38:59.778Z'
superbee_updated_by: openai/codex
---
# Seven turns per factor of four

[Arbitrary prefixes](../cubic.md) · [Previous odd phase](../batches/exploration.md) · [Independent audit](audit.md)

On the strict infinite integer strip, one phase finishes every odd site of the open interval (0, 4^m) in **7m−15 turns for m ≥ 4**. Even-site ink may need repair. This replaces the quadratic cost of the [previous phase at f959be3](https://github.com/mikec-ai/fingerboard-game/blob/f959be384c6998d2e3fc622fa49cae8638933db3/crease/signals/cross-batch.mjs). At m = 8 the cost drops from 43 to 41. At m = 5 and 6 the new phase costs one extra turn. Keeping the cheaper route at small widths retains the asymptotic gain.

## A transfer from program verification

The obstruction to a short repeating schedule was an old tip meeting a future hinge. Try the hinges 128, 96, 72, 56, 32 on width 256. They respect the sign exchange, yet the tips now include 24, exactly the next intended axis. Repeating the same sign symmetry alone fails.

The technique is abstract interpretation. See [Patrick and Radhia Cousot, POPL 1977, section 6, conditions 6.0 and 6.5](https://cs.nyu.edu/~pmc309/publications.www/CousotCousot-POPL-77-ACM-p238--252-1977.pdf#page=5). In this application, replace a collection of exact tip configurations by the union of their possible locations. A primitive transfer must preserve inclusion. Reflecting each tip pointwise and adjoining the new tip does, provided we first show that the entire union misses the hinge. A collision in a loose union can be spurious. All negative controls below use actual trajectories.

In discovery, a backward search joined individually admissible tip locations across different suffixes. The relaxed search suggested the descent 896, 864, 862, 512. Combining tips admitted by different continuations need not give a legal continuation. The forward argument below checks **one common schedule** on an overestimate of all incoming tips. The paper supplies a method for checking that abstraction. The folding schedule and the sign argument are separate.

## Construction

Write T(i) for binary digit sum modulo two. At odd x put f(x) = T((x−1)/2) = T(x−1). Always fold the right side left. At odd hinges use f(h), where zero means M and one means V. Any sense works at even hinges. Every new hinge h lies strictly below its predecessor and above zero, so its stationary original is a fresh crossing. The first midpoint maps both exterior rays into nonpositive coordinates, where they remain.

1. Begin at W/2 for W = 4^m.
2. For H = W/4 down through 256, dividing H by four each time, put b = H/32. Use the seven hinges below in order.
3. Finish with 96, 72, 66, 65, 32, 24, 18, 17, 8, 7, 3, 1.

```
48b, 36b, 36b−2, 28b, 27b, 27b−2, 16b
```

For m = 1, 2, 3 use respectively (2,1), (8,6,3,1), (32,24,18,17,8,7,3,1). For m ≥ 4 there are m−4 seven-turn stages plus 13 other turns.

## Why nine possible tips suffice

At entry the maximum is 64b. The actual tip set is contained in

```
S(b) = {20b+2, 20b+4, 24b, 32b−4, 32b−2, 32b, 48b−4, 48b−2, 64b}.
```

Immediately after the midpoint only the maximum is present. Starting with the whole bound, the following table lists **all** locations at or above each hinge before its turn. Each listed location is strictly above the axis since b ≥ 8. Replace t by 2h−t at those positions, retain lower positions, and insert h. Duplicate positions merge.

| Hinge | Locations at or above it |
| --- | --- |
| 48b | 64b |
| 36b | 48b−4, 48b−2, 48b |
| 36b−2 | 36b |
| 28b | 32b−4, 32b−2, 32b, 36b−4, 36b−2 |
| 27b | 28b |
| 27b−2 | 27b |
| 16b | 20b+2, 20b+4, 24b, 24b+2, 24b+4, 26b, 27b−4, 27b−2 |

The last row gives exactly S(b/4) after reflection and insertion. At the end this gives S(2) = {42,44,48,60,62,64,92,94,128}. The same bound includes the single midpoint of width 256. The first five closing turns leave positive tips in {2,4,12,14,16,20,22,32}, the next four leave {2,4,8}, and 7,3,1 finish without contact. The shorter base cases check directly.

## Why the signs agree

Until written, an odd original at current coordinate x requires f(x) if forward and the complement if reversed. The reflection x ↦ 2h−x reverses orientation, so it suffices that every moving unwritten odd position remain positive and change f. At the midpoint the odd index complements 2m−1 bits. At a short step rb−2 only rb−1 can move among the odd positions. It lands at rb−3, toggling the lowest bit of its index.

For the other five steps write x = ib+u with u odd in (0,b). The reflection at rb sends the block index i to 2r−1−i and u to b−u. Since b = 2^(2j−5) for H = 4^j, the low index complements 2j−6 bits, an even number. Thus f(u) is unchanged. The block index must change T. The table includes the entire moving interval, even if only part of its last block is occupied.

| r | Moving indices i | T(i) in order | T(2r−1−i) in order |
| ---: | --- | --- | --- |
| 48 | 48…63 | 0110100110010110 | 1001011001101001 |
| 36 | 36…47 | 011001101001 | 100110010110 |
| 28 | 28…35 | 10011001 | 01100110 |
| 27 | 27 | 0 | 1 |
| 16 | 16…26 | 10010110011 | 01101001100 |

All reflected block indices are nonnegative. The remaining finite tail can be checked by looping over odd h < x < p for each successive pair p,h starting at p = 128, checking 2h−x > 0 and f(x) ≠ f(2h−x). An odd hinge writes all odd crossings there. Positions preserve parity, so no even original interferes. After the last hinge no positive unwritten position remains. This argument concerns odd sites only. The [full compiler](../cubic.md) supplies the later repairs.

## Challenge and limits

Run `node crease/signals/cubic-cross.mjs` from the source root. The experiment checks the 48 block pairs, the tip bound on executable stages through m = 26, and strict whole-side ordered-stack replay against repeated letter substitution through m = 9. The costs for m = 1…9 are 2, 4, 8, 13, 20, 27, 34, 41, 48 versus 2, 4, 8, 13, 19, 26, 34, 43, 53. At width 1,024, omitting 286 hits tip 96 and omitting 214 hits tip 24. At width 4,096, changing 65 back to 62 hits tip 62. These failures concern those continuations alone.

A jth turn has at most 2^(j−1) original preimages since each earlier coordinate reflection has at most two inverse branches. Thus k turns even across resets can reach at most 2^k−1 distinct sites. Covering 4^m/2 odd sites requires at least 2m turns. This gives the right order for this subproblem. The best constant and a matching lower bound for the full prefix remain open. Next test whether alternating two different stages can save a turn per pair without losing a common safe tip bound.
