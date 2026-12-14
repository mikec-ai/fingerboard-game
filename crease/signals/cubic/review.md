---
type: Research Note
title: Limits of clipping and of aligned cells
generated:
  by: openai/codex
  at: '2026-12-14T15:39:00.022Z'
superbee_updated_by: openai/codex
---
# Can clipping or a faster local solver remove another logarithm?

[All-prefix result](../cubic.md) · [Seven-turn stage](exploration.md) · [Replay and architecture](audit.md) · [Previous tiling](../batches.md)

**Independent internal challenge · 14 December 2026.** The strict whole-side model starts from a blank infinite line, permits complete free resets, keeps last signs and forbids both exterior bends and contact with any earlier tip in a phase. The [previous planner](https://github.com/mikec-ai/fingerboard-game/blob/f959be384c6998d2e3fc622fa49cae8638933db3/crease/signals/batches.mjs) fixed a binary tiling before changing scale. I tested whether simply clipping its top phase works, then challenged the new phase and the decision to tile again on each scale. The two obstructions below restrict specific methods. The unrestricted minimum is open.

## Exactly when can one phase finish every odd site?

Let k be the number of odd sites in the prefix, so n is 2k−1 or 2k. Ignore any wrong signs on even sites. One phase can write all k positive odd sites correctly if and only if k is 1, 3, 5 or twice a power of four.

After the first turn at h, every pair of material sites equidistant from h coincides with opposed orientations. They must bend together with opposite signs whenever either bends. This persists under changes of direction. A required odd site cannot have an exterior partner. The odd set 1, 3, …, 2k−1 must therefore reflect onto itself about h, forcing h=k. The k-letter Thue–Morse prefix must equal its reversed complement except possibly at its center.

- For odd k≥7, the first three bits 011 force suffix 001 starting at even zero-based index k−3. But every even index and its successor have different bits.
- For even k write k=2^r u with u odd. Reversal complements r low bits, leaving the prefix of length u either palindromic or equal to its reversed complement, including its center. The latter fails at the center. For u≥5 a palindrome would end in 110 starting at an even index. The prefix 011 of length three fails directly. Thus u=1 and r must be odd.
- Hinges [1], [3,1] and [5,2,1] moving right to left suffice for k=1,3,5. Use the stationary target sense at each hinge. The power-of-four odd phases cover every remaining allowed size.

Seven marks already defeat clipping. Odd sites 1 and 7 both require M and cannot be opposite partners. A phase that leaves some odd sites for later repair escapes this argument. In exploring that possibility, a simple forward sweep also failed. With a left tip at zero, try advancing in 64-unit increments, taking 32, 56, 62, 66, then 128 and the translated drift 160, 184, 190. The tip at 66 moves to 190 on the turn at 128 and meets that later hinge. This is a local obstruction to that sweep only.

## Independent checks on the replacement phase

Write b=H/32 at the start of a seven-turn stage. The value b is an odd power of two at least eight. At each whole-block hinge kb, a moving odd site ib+r lands in block 2k−1−i with offset b−r. Complementing the even number of low bits in the odd-site index leaves its low sign unchanged. I checked opposite high-bit signs on all 48 pairs in the five ranges k≤i<u with (k,u) equal to (48,64), (36,48), (28,36), (27,28), (16,27). This includes the full last block even when its upper end was trimmed by two. At kb−2 the sole possible moving odd coordinate kb−1 lands at kb−3, changing the low bit of its index.

At entry, put every possible tip in this set of coordinates ab+c.

| a | Allowed c |
| ---: | --- |
| 20 | 2, 4 |
| 24 | 0 |
| 32 | −4, −2, 0 |
| 48 | −4, −2 |
| 64 | 0 |

The initial midpoint supplies just the last member. For each of seven turns compare the affine expressions at b=8 and check that their slopes maintain the strict inequality for all larger b. Reflect moving tips and insert the new one. The final set equals the displayed set evaluated at b/4. At the tail this means b=2. The script checks the tail against the entire set, including tips that a short prefix of the construction may never generate. This finite affine calculation supports the stage proof independently of site replay.

I tested single deletions on the actual linear paths. None of the 20 deletions at width 1,024 or 27 at 4,096 survived. Both widths use the previous path in the practical compiler. The following four tests also fail at width 65,536, where the new path actually runs.

| Omitted hinge | Result at width 65,536 |
| ---: | --- |
| 286 | Tip from 288 meets hinge 96 |
| 214 | Tip from 216 meets hinge 24 |
| 216 | Legal motion, 4,080 wrong odd signs and no blanks |
| 65 | Legal motion, 4,096 blank odds and no wrong odd signs |

## Why changing the tiling cannot increase cost

Fix d=2^s. Use local coordinates in units of d. Let R be floor(n/d) rounded up to an even integer. The old phases responsible for odd multiples of d partition [0,R] into aligned widths 2, 4, 16, 64, … with disjoint interiors. Indeed each old binary block of size B>d contributes its full local interval of width B/d, split in two when required. A written block endpoint belongs to exactly the scale d=B, since its origin is divisible by 2B. It supplies a final width-two cell on that scale. The right end of the last cell may lie beyond the target. Only open interiors are used.

These aligned intervals are nested or have disjoint interiors. The new planner takes the maximal contained cells of the same family. This is exactly the descending binary decomposition of R with each odd exponent above one split into equal powers of four. Every new cell thus merges consecutive old cells. The selected price for width four is two singletons. At each subsequent size the selected price is at most four times the preceding one, directly from the minimum of the two phase costs. Merging never costs extra. Later doubled lattices cannot disturb an odd multiple already finished. The result holds separately for each scale.

For n=4^m−2 every scale d≥2 used by the planner has R=4^m/d and needs at most two cells. At d=1 there are O(m) cells. With linear cost in each cell exponent the total is O(m²).

## A family that still requires cubic cost under aligned accounting

Take n=(4^m−1)/3. At d=4^k for 0≤k<m the rounded count is

    R = 2 + Σ_{j=1}^{m−k−1} 4^j.

There is a maximal cell of each displayed width. Suppose a method assigns each paid phase to one scale and one contained aligned cell as above. Require all odd multiples of that scale to receive a correct write from phases assigned to cells containing them. Allow arbitrary internal schedules, overlaps and extra writes. Smaller cells cannot cross maximal-cell boundaries. A maximal width 4^j therefore needs its own phases to bend at least 4^j/2 distinct sites.

In a flat-start phase, the i-th hinge has at most 2^(i−1) original preimages by inverse reflection. Even allowing multiple resets, q paid turns allocated to a cell can bend at most 2^q−1 distinct sites. Consequently each maximal width 4^j with j≥1 costs at least 2j turns across its phases. Summing over j and k gives Ω(m³). To improve the exponent, try sharing necessary writes across maximal cells or scales, or using a different family of supports. This argument supplies no general lower bound of cubic order.

## Reproduction and handoff

Run `python3 -B crease/signals/cubic-obstruction.py` from the source identified in the [main note](../cubic.md). It checks the mirror condition through 2,048 odd sites, replays both lengths for each surviving size, compares the emitted linear paths for exponents 4 through 26 to the affine template, and runs the deletion tests above. It reconstructs each cell from the first and last hinges and verifies local coarsening and price for both families at m=1…25. At m=25 the near-power case falls from 113,588 turns to 10,532 and the alternating-bit case from 53,917 to 38,719. These large checks concern emitted interval structure and cost. Direct material replay and the compressed checker have their own scopes in the [audit](audit.md).

Keep both families as regressions. A better exponent on the old worst family can coexist with a new cubic worst family. No change to the fixed-motif result, Lean coverage or physical interpretation follows.
