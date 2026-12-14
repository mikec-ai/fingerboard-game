---
type: Research Note
title: Odd sites · A single strict phase from signed reflections
generated:
  by: openai/codex
  at: '2026-12-14T15:14:13.342Z'
superbee_updated_by: openai/codex
---
# A single phase for every odd site

[Full-prefix proof and results](../batches.md) · [Independent challenge](review.md)

The [signed quarter construction](../challenger.md) restarts after each final write. Can we instead fold down the entire odd subsequence in one phase? **Yes for width W = 4^m.** At W = 65,536 the odd part alone falls from 1,152 turns in 128 phases to 43 turns in one. Even sites still need repair. This is a hand argument in the strict whole-side model on an infinite strip. It gives neither a minimum nor physical validation.

## Transfer and discovery

Word combinatorics studies reflection with a letter exchange. See [de Luca and De Luca, Pseudopalindrome closure operators in free monoids](https://www.sciencedirect.com/science/article/pii/S0304397506004245) and [Jajcayová, Pelantová and Starosta, Palindromic closures using multiple antimorphisms](https://arxiv.org/abs/1306.6784). Their setting includes Thue–Morse. Here we test reflection with exchange on a suffix of the still active odd positions. Each mirrored pair must want opposite signs since the moving sheet flips. Matching signs after exchange lets a later hinge serve both sites. A word operation alone says nothing about tip contact, the guard rays or cost.

A small search tried decreasing whole-side hinges, tracking vertex coordinates, disallowing old tips and requiring compatible signs for odd marks. Widths 16 and 64 suggested a pattern. At width 256 the extra turns 66 and 62 on either side of 64 revealed the rule below. The schedule and geometric argument are specific to this experiment.

## Local schedule

Work inside (0,W), m ≥ 1. Let T(i) be binary digit sum modulo two and f(x) = T((x−1)/2) at odd x. Use M for zero, V for one. A common exchange of M and V is allowed. Always move the right side left, so a coordinate z becomes h−|z−h| at hinge h. Use f(h) at odd hinges. Even hinges can use either sense. The paths for m = 1,2 are [2,1] and [8,6,3,1]. Otherwise do the following.

1. Fold at W/2.
2. Take H = W/4, W/16, …, 16, dividing by four. In each stage fold at H+a for a = H/2, H/8, …, 2, also dividing by four. Then fold at H−2 and H/2.
3. Finish at 7, 3 and 1.

For width 64 this gives [32,24,18,14,8,7,3,1]. For width 256 prepend [128,96,72,66,62] to that list.

## Why the motion is strict

The hinges decrease strictly. At each one its original stationary material crosses freshly. The initial midpoint sends both exterior rays into z ≤ 0, where they stay. Integer reflections preserve parity. Track the set of old tip positions by applying the same coordinate map and adding the new hinge. Merged tips away from the current hinge are allowed.

At entry to stage H, the maximum is 2H, a tip. Every other tip belongs to {2,4,6} or is a power of four between 16 and H inclusive. Initially there are no others.

- Folding at H+H/2 sends 2H to H. Each subsequent H+a sends the preceding maximum H+4a to H−2a. All other tips lie at or below H. These hinges are clear.
- Immediately before H−2, the maximum is H+2. The other tips are H or at most H−4. Indeed the displaced tips below H have offsets 2a = 4,16,…,H/4, while the inherited tips below H are at most H/4 or 6. Folding at H−2 sends H+2 and H to H−6 and H−4.
- Now H/2 is clear. The newly produced tips in the upper half lie at H minus offsets in {2,4,6} or powers of four from 16 to H/4. Inherited lower tips lie strictly below H/2. Folding at H/2 sends each upper tip to its offset, with the new maximum H/2. This gives the same invariant for H/4.

At the end the only possible tips are 2,4,6,8. The turn at 7 moves 8 to 6. The turn at 3 sends 7,6,4 to −1,0,2. Thus 7,3,1 all avoid contact. For width 16 the first two turns leave tips 4 and 6 before 3,1. Width four has just tip 2 before 1.

## Why the signs agree

Until written, an odd site at position x must want f(x) on a forward crossing and its opposite on a reversed one. A move preserves this rule when each moving unwritten odd coordinate lands on a positive coordinate with opposite f. After the initial midpoint, every step can be checked on the current range alone.

- Reflection inside width D = 4^j about D/2 sends i = (x−1)/2 to D/2−1−i, complementing an odd number of bits. This covers the first fold and each stage ending H/2, as all active positions then lie below H.
- For odd 0 < q < H we have f(H±q) = 1−f(q). On the positive side the index gains a high bit. On the negative side it is complemented in log₂(H/2) bits.
- For a turn at H+a the moving odd positions have form H+q with a < q < 4a and q < H. If q < 2a, reflection replaces q by 2a−q, complementing log₂ a bits in its index, an odd number. If q > 2a, the new offset is negative with magnitude q−2a. Removing 2a clears one bit in the index. The symmetry at H therefore gives opposite signs in both cases.
- At H−2 only offsets −1 and +1 can move among odd positions. They land at −3 and −5 relative to H, with opposite f.
- At 7 write all sites at 7. The only unwritten odd positions left are among 1,3,5. At 3 write 3 and reflect 5 to 1 with opposite f. The last turn writes 1. For width 16 the turn at 6 reflects 7 to 5 with opposite f, then use 3,1. Width four leaves only 1 after the midpoint.

Thus every original odd site is written. A bent site remains a tip and cannot be written again within the phase. Scaling by a positive power of two d and translating by a multiple of dW preserves the argument. Only lattice sites can reach these hinges, by inverse reflection. The material index b+dx−1 splits as b + d(x−1) + (d−1), so the higher and lower bits contribute only a common exchange.

## Reproduction and limits

Run `node crease/signals/cross-batch.mjs` at the repository root. Both the direct coordinate replay and independent ordered-stack replay agree on every mark of the open intervals through m = 8. Strict replay accepts with zero contacts. Changing 14 to 16 at width 64 hits an old tip on turn four. Later overwrites cannot repair an illegal contact. Even-site sign errors are allowed here precisely because later scales rewrite them.

For H = 4^k each stage costs k+2 turns. The initial midpoint and three closing turns add four. Thus A(1) = 2 and A(m) = m(m+3)/2−1 for m ≥ 2, including the separate width-16 path. The measured costs are 2,4,8,13,19,26,34,43. This bound counts paid turns alone. A full-prefix compiler must account for all scales, all blocks and any endpoint separately.

Next try reducing the k intermediate turns while keeping the displaced tips clear of the next stage. Reject a proposed shortcut if the moving odd sites cease to agree after reflection, then test any relaxed alternative with its explicit overwrite schedule.
