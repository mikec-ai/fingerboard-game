# Every Thue–Morse prefix in O(log³(n+1)) paid turns

A new seven-turn sequence writes odd sites at successively smaller scales. Repartitioning the target at every doubling of the spacing between sites also removes the earlier cost spike two marks below a power of four. **65,534 marks take 638 turns, down from 1,456.** Adding one mark drops the new count to 360.

This is a written upper bound from blank paper. Use integer hinges on the infinite line. Fold a whole side with all layers. A straight crossing receives the chosen sign if forward and the opposite sign if reversed. A hinge must have a fresh crossing and must miss every old tip in the current phase. No exterior point may bend. Complete resets cost nothing and keep each last sign. We count turns, not material writes or planning time. No unrestricted optimality, formal verification, priority or physical validation is claimed.

## Compare actual programs

The control is [f959be3](BATCHES.md). Each intermediate column changes one decision in that planner. The shorter sequence is selected only when it wins. All columns count emitted turns.

| Marks | Earlier | Shorter sequence only | Regrouping only | Both |
| ---: | ---: | ---: | ---: | ---: |
| 1,000 | 240 | 240 | 232 | 232 |
| 10,000 | 472 | 472 | 472 | 472 |
| 43,690 | 835 | 835 | 835 | 835 |
| 52,428 | 898 | 898 | 898 | 898 |
| 65,533 | 1,455 | 1,455 | 821 | 821 |
| 65,534 | 1,456 | 1,456 | 638 | 638 |
| 65,535 | 362 | 360 | 362 | 360 |
| 65,536 | 363 | 361 | 363 | 361 |
| 65,537 | 364 | 362 | 364 | 362 |
| 1,048,574 | 3,378 | 3,338 | 1,214 | 1,172 |
| 2⁵⁰−2 | 113,588 | 80,948 | 17,264 | 10,532 |
| 2⁵⁰−1 | 8,981 | 5,426 | 8,981 | 5,426 |
| 2⁵⁰ | 8,982 | 5,427 | 8,982 | 5,427 |

The strict inverse replay and ordered-stack replay agreed on all 196 programs in the frozen comparison. On 98 lengths the new planner saved turns 19 times and tied 79 times. Totals fell from 14,138 to 11,275. It made **more material writes on 44 lengths**, including 100,952 versus 100,780 at 65,534. The five further lengths 262,142 through 262,145 and 1,048,574 all improved. Large rows above this range use structural checks.

## A single phase for the odd sites

Let T(i) denote binary digit sum modulo two. Mark x needs T(x−1), with zero for M and one for V. For odd x write f(x)=T((x−1)/2)=T(x−1). For W=4^m and m≥4, write all odd sites in (0,W) as follows. Every fold sends coordinates z to h−|z−h|. At each h use the target of its stationary original.

1. Begin at W/2.
2. For H=W/4 down through 256, dividing by four, set b=H/32. Fold successively at 48b, 36b, 36b−2, 28b, 27b, 27b−2, 16b.
3. End at 96, 72, 66, 65, 32, 24, 18, 17, 8, 7, 3, 1.

This takes 1+7(m−4)+12 = **7m−15** turns. At m=5 and 6 the earlier path saves one turn. At m=4 and 7 they tie. The executable keeps the [earlier construction](BATCHES.md) for m≤7, including its three small cases.

**Strict motion.** The axes decrease. Each has a fresh crossing from its stationary original. The midpoint sends both exterior rays to z≤0, where they stay. At the start of each stage all old tips lie in the following set.

    S(b) = {20b+2, 20b+4, 24b, 32b−4, 32b−2, 32b, 48b−4, 48b−2, 64b}

Initially only 64b occurs. In each row reflect the listed tips in the indicated hinge, retain smaller tips, and insert the hinge. Starting with the full set, these are all tips at or above the axis immediately before each step.

| Axis | Tips |
| --- | --- |
| 48b | 64b |
| 36b | 48b−4, 48b−2, 48b |
| 36b−2 | 36b |
| 28b | 32b−4, 32b−2, 32b, 36b−4, 36b−2 |
| 27b | 28b |
| 27b−2 | 27b |
| 16b | 20b+2, 20b+4, 24b, 24b+2, 24b+4, 26b, 27b−4, 27b−2 |

All listed tips are strictly above the hinge since b≥8. The last update gives exactly S(b/4). The operation on sets preserves inclusion, so the same sequence works for every subset. The closing sequence starts inside S(2), including when m=4. Its first five updates leave positive tips among 2,4,12,14,16,20,22,32 and its next four among 2,4,8. The final 7,3,1 are clear. The independent Python check performs the updates symbolically in b for the repeated stage and directly for the ending.

**Signs and coverage.** For each unwritten odd site, its desired sign at current position x is f(x) if forward and the opposite if reversed. Each reflection must keep x positive and exchange f. The midpoint complements 2m−1 bits of the odd index. At either short step rb−2 the only odd position that can move is rb−1. Its image rb−3 toggles the low bit of the index.

At the other steps write x=ib+u with u odd in (0,b). Folding at rb sends i to 2r−1−i and u to b−u. The low index complements log₂(b)−1 bits, an even number. Thus it suffices to check T(i) differs from T(2r−1−i) with a nonnegative image index. For each pair (r,end) below, check r≤i<end. These 48 comparisons cover even the partially occupied blocks.

    (48,64), (36,48), (28,36), (27,28), (16,27)

The tail is a fixed finite check. Starting with p=128, take successive tail axes h. For every odd h<x<p verify 2h−x>0 and f(2h−x)≠f(x), then set p=h. At an odd hinge every crossing gets the required sign by the invariant. An already bent site is a tip and cannot be struck again. After hinge 1 no unmarked odd site can remain. At width 65,536 omitting 286 causes a tip collision at 96. Omitting 216 gives legal motion but 4,080 wrong odd signs. Omitting 65 leaves 4,096 odd sites blank.

## Regroup after every doubling

For each d=1,2,4,…≤n set R to floor(n/d) rounded **up to even**. The odd multiples of d to finish now are precisely d,3d,…,(R−1)d. Partition [0,R] greedily into aligned widths 4^j for j≥1 and a possible final width two. Equivalently use the base-four digits of R, with units digit 2 represented by one width-two cell. In each open cell of width W and local origin a, use the odd phase scaled by d and shifted by c=da. Width two needs one turn at c+d. Reset completely between phases.

Every axis is a multiple of d, so a point off that lattice stays off it under reflection. The local guard argument excludes points beyond the cell. Even when the upper endpoint exceeds n, the last possible lattice mark is at most n. Since c is divisible by dW, the fields c, d(x−1) and d−1 in c+dx−1 are disjoint. All local signs therefore acquire the same exchange T(c) XOR T(d−1). Using T(c+dh−1) at the actual hinge implements this. Later scales use multiples of 2d and cannot disturb completed odd multiples of d. Every positive mark has a unique such scale.

At O(log(n+1)) scales there are O(log(n+1)) cells each and O(log(n+1)) turns per cell. This proves the cubic bound. For n=4^m−2 every d≥2 in the construction has R=4^m/d. Only the first scale fragments. The total here and at n=4^m is **O(m²)**.

There is also no regression in paid turns against the earlier planner. At fixed d its larger binary blocks gave aligned cells of the same widths. Each written block endpoint belongs exactly to d equal to its block size since the block origin is divisible by twice that size. Such an endpoint contributes a last width-two cell. The new maximal aligned cells thus merge consecutive old cells. Width four costs two singletons. At each larger width the chosen cost is at most four times the previous one by the formulas for the two schedules. Merging cannot increase cost.

## Where another logarithm would have to come from

Take n=(4^m−1)/3. At d=4^k with 0≤k<m the rounded count is 2 plus the sum of 4^j for j=1,…,m−k−1. Each displayed width occurs as a maximal aligned cell.

Consider planners that charge each flat-start phase to one scale and one contained aligned cell of the above widths. Require each odd multiple at that scale to receive a correct write from a phase charged to a cell containing it. Extra writes are allowed. A smaller aligned cell cannot straddle two maximal cells. The i-th turn in a phase has at most 2^(i−1) original preimages by inverse branching, so q turns including resets can reach at most 2^q−1 distinct sites. Each maximal width 4^j costs at least 2j turns for its 4^j/2 odd sites. Summing over j and k gives Ω(m³) **only under this accounting rule**. An unrestricted program can share required writes across cells or scales. That is the next question.

## Reproduce

Use Node 24.2+ and Python 3.10+ with standard libraries at the repository root.

```sh
sh crease/signals/check-cubic.sh
node crease/signals/cubic-wide.mjs Thue-Morse-Cubic.html
```

Import cubic(n) from cubic.mjs for integers 0 through 2⁵⁰. The result is an array of phases, each containing world turns {h,left,sense}. The mathematical bound has no machine-size restriction. The audit pins the earlier planner's serialized programs by SHA-256. It checks guard, contact, coverage, signs and deliberate mutations. The wide checker reads a separate base-four partition and uses the [moving-interval parity check](BATCHES.md) on the actual emitted turns. It checks sufficient conditions without expanding the full material stack. The comparison page uses these checked outputs.

[Superbee handoff and independent reviews](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/cubic.md)
