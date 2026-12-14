---
type: Project Plan
title: Study 015 · Shorter strict packets from positive checkpoints
generated:
  by: openai/codex
  at: '2026-12-14T05:26:50.361Z'
superbee_updated_by: openai/codex
---
# Study 015 · Shorter strict packets from positive checkpoints

[Study](../study-015.md) · [Previous all-layer construction](../014/grid.md) · [Prior no-contact bound](../014/discovery.md) · [Program](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/transfer/packet.mjs) · [Tests](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/transfer/packet.test.mjs)

## Result and scope

For an infinite strip with n consecutive interior marks, integer hinges, all layers and complete resets, the program writes the uniform or alternating word with either initial sign. No earlier tip may coincide with any later hinge in its phase, no exterior point is ever bent and the last sign survives. With m = max(2,⌈log₂ n⌉) the proved cost remains O(m² log m). The improvement over Pebble is the number of actual paid turns in the tested range. A separate short-word construction gives a useful Fibonacci recurrence. Neither recurrence is an optimality claim.

## The smaller packet

As in [the suffix proof](../014/grid.md), work backwards. A known class means all of its sites in 1…n are written by the suffix and end correct. Maintain the stronger invariant that every mark the suffix touches ends correct, even after dropping a class. Any new wrong write must be at a known site, and a new good write either survives or will end correct later.

All coordinates below are relative to the fixed origin floor(2^m/3). The binary digits of one third alternate, so the origin usually leaves room on both sides at dyadic scales. Clipping, rather than this heuristic, guarantees correctness. Start at period P = 2^m with 0 and 1 known. There is at most one actual site per such class. Assign these individually at the very end, ignoring missing sites. Empty words need no turns.

Given a known axis c and known sources x modulo P, gain the classes 2c−x. Use one shared preparation when the distances |c−x| in increasing order have strictly increasing gaps from zero. Ordinarily use center indices k of one parity at a time at c+kP. A full block has center spacing 2P and radius P. **If c+P/2 is also known, process both parities together** with spacing P and radius P/2. Only distances strictly less than the applicable radius are used. The extra preparation bends are then at known axes. In the second case either c or c+P/2 gives the same reflected class modulo P, so for a single source the program tries the two legal representatives and keeps the cheaper plan.

For a dyadic block of r centers, the [shared preparation](../014/discovery.md) in rays.mjs uses 1+log₂ r whole-side turns. From the first hinge the successive offsets are r/2, r/4, …, 1 times the radius. Each old tip projects to the latest hinge or to that hinge plus the latest offset. Every new offset is strictly smaller. The result is distance to the nearest center, with no tip except possibly at distance zero or the radius. Next fold at increasing distances d from the last hinge of preparation, moving the left side. The gaps grow strictly, so all tips created by earlier address folds stay strictly below the next address. Indeed after a gap g the processed portion projecting between the previous and new addresses lies at most g above the new address. The next gap exceeds g, and the unprocessed part remains affine in distance. There are exactly two transverse hits per center, c+kP±d. Choose their opposite signs so that the target gets M and the source gets V. Any previously prepared tip at the radius stays beyond the address sweep.

Clip whole centers by the maximum distance D in that sweep, requiring origin+c+kP±D in 1…n. Each target residue can miss only a constant number of material sites near the ends because D<P. Reserve those sites for individual final repairs. In a run of q usable centers take the largest power of two r≤q from the left. If q>r take the smallest power of two ≥q−r at the right end. The blocks overlap only where the same targets and sources recur. For a block whose new target count is no larger than its turns, reserve just those new sites for individual repair instead. This test bounds the size of every explicit enumeration. All previous setup bends lie between the extreme centers. No outside mark enters the program.

## Why only one sign of each checkpoint persists

A call visit(lo,hi) starts at P = 2^(hi+1) with 0, 2^lo and a sorted list of smaller positive powers known. It exits at 2^(lo+1) retaining 0 and the smaller powers. For length greater than one split off max(1,floor(2(hi−lo)/5)) on the left. Double the starting power repeatedly by reflecting 0 through it until reaching the right child's start. Visit the right child, keeping the left start as an additional checkpoint. Then visit the left child with the original list.

In a unit interval let c=P/4 be the known top power. When c>1 the retained list starts with 1. Call x isolated if x/2 is absent from the list.

1. In one sweep reflect the isolated powers followed by c in zero, giving their negatives. For c≥4 the first two addresses, when present, are 1 and at least 4. Subsequent addresses at least double. A gap to the next power is at least the current power, strictly larger than its incoming gap. This includes the case where the last isolated power is c/2. If c=1 the list is empty and the only address is 1. When c=2 the list is [1], and 1,2 together would touch a tip. First reflect only 2, delaying the reflection of 1 to just after the next step.
2. With both c and −c known, reflect 0 through c to gain P/2 using the smaller radius P/2. Now 0 and P/2 are opposite known axes.
3. Transfer retained positive powers in increasing order, gaining P/2+x. For an isolated x reflect −x through c, since c+x<P/2. Otherwise the translated predecessor P/2+x/2 is already known. Reflect P/2 through it, using the opposite axis x/2 as the additional preparation class. The distance is x/2. Both choices cost one reduced-radius gain per retained power.

Each retained class and its P/2 translate are now known. This permits halving the period. The final c=1 step knows 0, 1, 2, −1 modulo 4, covering the whole strip. Uniform V follows by reversing all senses. The alternating word follows by interchanging the senses at even world hinges, because integer reflections preserve the parity of material coordinates.

At every recursion depth there are at most m ordinary doublings and depth is O(log m), since for lengths at least five both children have length at most 4/5 the parent length. The m−1 base visits carry at most O(log m) checkpoints each. A gain needs at most four dyadic blocks with O(m) turns each, including clipping or substitution by individual repairs. Thus the total is O(m² log m). The missing factor would require reducing either recomputation or the cost of translating all positive checkpoints, beyond these constant-factor changes.

## The short-word recurrence

For 2^k−1 sites equally spaced by an integer stride, number them from 1. A k-turn phase folds successively at indices 2^k−2^(k−1), …, 2^k−1, moving the left side and writing M on increasing crossings. The dyadic half-step condition excludes tip contact. The first center is correct. At level j, from k−2 down to zero, the hinges are the two arms about odd multiples of 2^(j+1) at distance 2^j. Thus exactly the left sites 2^j(1+4i) are wrong. Each resulting progression has length 2^(k−j−2). They are disjoint. Every bend lies in the chosen progression, including when its stride exceeds one.

Repair a progression of length 2^r by applying the same construction to its first 2^r−1 members and one singleton at the end. Therefore T(0)=0 and

    T(k) = k + Σ_{r=0}^{k−2} (T(r)+1) = F_{k+3}−2

with F₀=0 and F₁=1. Subtract consecutive equations to obtain T(k)=T(k−1)+T(k−2)+2 for k≥2. Arbitrary lengths are split greedily into the largest such chunks that fit. Count this alternative before emitting any of it, using the Fibonacci recurrence. Build it only when it beats the previous program. It never needs more turns than separate singleton repairs. The asymptotic bound depends on the other program.

## Reproduce and compare

Run `node --test crease/transfer/packet.test.mjs`. The independent exposed-stack replay rejects contact with any previous tip and checks both rays. All four sign choices run at each n through 128. The fixed-world progression audit checks 2^j−1, 2^j, 2^j+1 and floor(5·2^j/7) for 3≤j≤50 within the supported limit. The test also rejects equal consecutive gaps, since the older progression audit by itself allows those contacts. At n=2^50−1 the transcript has 22,028 progressions covering 7,798,098,397,849,076 fresh writes across phases.

| j, n=2^j−1 | Pebble | Packet | Pebble / Packet |
|---:|---:|---:|---:|
| 5 | 61 | 19 | 3.21 |
| 8 | 285 | 87 | 3.28 |
| 10 | 541 | 231 | 2.34 |
| 14 | 1,367 | 656 | 2.08 |
| 20 | 3,401 | 1,478 | 2.30 |
| 30 | 9,254 | 3,659 | 2.53 |
| 50 | 31,338 | 11,287 | 2.78 |

The first three Packet rows use the short-word alternative. The fixed 2/5 split was selected after comparing several choices on these lengths. There is no held-out claim. The arithmetic above compares paid turns to Pebble separately. The median of the applicable prior no-contact baseline divided by Packet is 2.3420, counting direct assignment as an option. See the [study comparison](../study-015.md).
