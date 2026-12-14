---
type: Research Note
title: Review · Which errors can later phases repair?
generated:
  by: openai/codex
  at: '2026-12-14T15:14:13.108Z'
superbee_updated_by: openai/codex
---
# What a later overwrite can repair

[Challenge](../astra.md) · [Integrated construction](../batches.md) · [Earlier signed construction](../challenger.md)

The single-phase construction passes my internal proof review. It avoids a real restriction on a narrower method. In the 16-block method below, four calls are necessary if every call must get every odd site it touches right. Three are necessary and sufficient when later calls may overwrite errors. Neither result bounds general folding.

## A sharp test of the 16-block method

Use 16 adjacent open blocks of width B = 4^j, j ≥ 1, in an aligned parent. Charge one call for the following operation. Begin flat, make strict whole-side preparations at block boundaries, then run a complete odd-site writer for B in **one** open column between successive integer boundaries in block units. Its sense may be complemented globally. All hinges must avoid old tips, and exterior rays must stay out of the chosen column. A multi-phase child repeats the preparation after each reset. The count of calls ignores this repetition. The target here consists only of the interior odd marks. Later scales can repair the even marks.

At odd local x the digit parity of x−1 is that of (x−1)/2. Reversing a block complements 2j−1 bits in this latter index. This exchanges M and V, cancelling the orientation change. Thus each selected block receives the same global choice of sign relative to its own local word. The requested choices are opposite on block indices of opposite binary digit parity. This reduction depends on the even exponent of B.

Run `python3 -B crease/signals/obstruction.py` at the repository root. The enumeration uses integer boundary positions, independently of any planner. We can fold the right side left throughout. Choosing the other moving side gives a global reflection of the result, which carries subsequent hinges and can exchange the common sense. Both choices remain available. Before the first fold the guards are 0 and 16. After that both exterior rays point left, so a fresh setup hinge must be strictly above both guards and below the current maximum. Reject any boundary there whose neighbors coincide. This detects every old tip since setups preserve whole unit edges. The maximum strictly decreases. At each prefix, including the empty one, take every open unit column above the guards and below the maximum. Its support consists exactly of those edges whose two ends bound it.

There are 164 legal prefixes and 223 distinct supports. For each requested sign just 31 supports contain that sign alone. The largest contains six blocks, fewer than the eight needed. Thus a clean solution needs at least two calls per sign. In hexadecimal, bit i standing for block i, the pairs 1008 and 8661, then 2004 and 4992, attain four.

With overwrites, the last call still has to be clean. Two calls would require that last call to cover one sign entirely, impossible. Three suffice. First give every block the unchanged word using support ffff. Then complement 2004 and 4992. The script also chooses calls backwards, accepting a mask when its intersection with the remaining uncovered sites is nonempty and all of one sign. Removing that intersection describes exactly what earlier calls still owe. Among three-call covers the minimum sum of setup depths is eight, counting each prefix once. Actual paid turns must include the child programs and all repeated preparations.

## Why a simpler way to share fails

Visit the right quarter first in the old signed tree and reuse every prefix. At width 16 the hinges 8, 6, 5, 2, 1 avoid contact. At width 64 the sequence 32, 24, 22, 21, 18, 17, 8, 6, 5, 2, 1 fails. The tip from 21 moves to 15 at hinge 18 and to 1 at hinge 8. The last turn hits it. The script checks this trace. No later sign repair legalizes that turn.

## Challenge to the single-phase proof

The new schedule does not consist of complete child calls. I checked the larger offsets that a width-64 example misses. For width 256 the tip at 96 goes to 48 at hinge 72, then to 16 at hinge 32. At the next stage the invariant must include a tip at H itself as well as the small tips. In general a preceding maximum H+4a lands at H−2a, leaving a power-of-four offset. The turn at H/2 carries that offset into the next stage. No such power lies at H/2. The exceptional offsets 2, 4 and 6 are strictly below H/2 for H ≥ 16.

An odd coordinate can cross from above H to below H at H+a. At width 256 the hinge 72 maps 81 to 63. In general for 2a < q < 4a, moving H+q to H−(q−2a) clears exactly the bit of value a in (q−1)/2 when comparing the two offset words. Both sides of H contribute the same additional sign exchange. The reflection therefore has the required opposite sign. The remaining branches use midpoint complementation or the two explicit pairs at H−2. The initial midpoint traps both rays at or below zero and strict decrease supplies a stationary crossing at every hinge.

I ran `node crease/signals/cross-batch.mjs` and separately deleted each of 72, 66 and 62 from the width-256 path, one at a time. Strict ordered-stack replay on 255 marks accepted all three motions. Each left 16 odd sites incorrect, first at 73, 69 and 65 respectively. Removing 72 or 66 gave 16 wrong signs. Removing 62 left 16 blanks. Compare only odd sites here. Later even scales cannot touch them. This test distinguishes a sign failure from the contact failure above.

The all-prefix lift uses aligned powers of two, at most two odd phases per scale, and an optional endpoint. Inverse reflection keeps touched sites on the current lattice. A later doubled lattice misses finished odd multiples. The open-interval proof allows omitting the very last endpoint. With quadratic cost in the exponent for each phase, summing over scales then distinct block exponents yields O(log⁴(n+1)) paid turns. This is a written upper bound. The finite scripts establish neither an unrestricted minimum nor a formal or physical validation.

**Grooming decision.** Preserve the original comparison and its endpoint correction. Keep the restricted counterexample separate from the all-length result. Before accepting a new decrease in cost, try both a motion-breaking edit and a legal edit with surviving sign errors. The 16-block test also shows why an immediate-correctness requirement needs its own stated scope.
