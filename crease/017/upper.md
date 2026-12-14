---
type: Project Plan
title: Study 017 · Dispersed labels
generated:
  by: openai/codex
  at: '2026-12-14T14:43:47.513Z'
superbee_updated_by: openai/codex
---
# Study 017 · Dispersed labels

[Challenge](../study-017.md) · [Three](../016/price.md) · [Concentration](../016/alternate.md)

## Protocol

Start at 2776b5b. Target a strict quadratic program for the two uniform and two alternating words in the whole-side complete-reset model with all hinges integral and no tip contact. Preserve the distinction between retained certificates and all actual writes. Try dispersed labels whose entire orbit under doubling still permits strict sweeps. Test critical geometric claims or a generator independently. Compare Packet at the frozen sizes when the experiment yields executable complete plans.

## Result

The strict order gap remains. An alternative binary compiler reduces the leading term of the practical schedule at n=2^a−1 to **0.5 a² log₂ a** plus O(a²), against at least 0.72 a² log₂ a minus O(a²) for Study 015 Packet extended mathematically. This says nothing about the optimum. The recursive strict construction of Study 015 still has better asymptotic order. No claim of physical or kernel validation.

### Why the direct route stalled

A dispersed label set with powers of two modulo 2^K−1 is closed under doubling. Strictly increasing sweeps can address many of these powers from zero. But to reflect them about the quarter-period axis, their distances cluster near the quarter period. For any two in the band [3P/16,5P/16] their distances cannot form a two-stop strict sweep directly, since the second would need to exceed twice the first. Extra filler sources are required. Near-origin reflection alone does not give the other lifts modulo P/2. For an alternative try a suffix that grows many complementary labels at each scale before moving the origin. Count all touched sites when testing concentration. No impossibility argument for dispersed methods follows from this failure.

### What did transfer

In the reset model a prepared cell of radius P has centers spaced 2P. The prior practical doubling from a known axis z and known source 0 modulo P covers both parity lists separately. If 0<|z|<P/3, one list suffices. Use signed offsets z and z−sgn(z)P, so the opposite arms both have residue zero. The two unsigned gaps are |z|, P−2|z|. This gives both parity lifts of 2z using one dyadic list. The trick also works for z=±P/4. That gains P/2 before reflecting powers back through zero, allowing a single paired axis for all those reflections. The only missing negative can be skipped via its retained predecessor. A switch of sign on the next top can save one further preparation at a cost in clipping. Test both.

The asymptotic comparison uses exactly the rules of crease/strict/upper.mjs and crease/transfer/packet.mjs. On the dyadic test family, origin −1 fits the complete blocks for positive paired doublings and for individual carries. Comparing the costs to a weighted external path sum leaves O(a²) total slack for any fixed constant split fraction in the code. The proof in upper.tex gives the entropy expression. At fixed fraction 1/2 with one charge per branch this yields 0.5 times a² log₂ a. The earlier Packet doubling charges at least twice as much on the lower branch and uses fraction 0.4. The proposed sweep order never needs old tips.

### Reproduction

Run node --test crease/strict/upper.test.mjs. It prints the rows below from the actual programs, checks 27 lengths with both signs and both pleats using the independent strict signed progression audit, and replays 290 small ordered stacks with each switch policy. Auxiliary checks exercise uncoupled scans. The JavaScript planner stops at 2^50 sites.

Columns below give n, Packet, isolated proposed compiler, minimum. For each frozen j the first three rows use 2^j−1, 2^j, 2^j+1 except the unsupported final successor. The irregular row uses floor(5·2^j/7). The proposed compiler loses on all 12 cases for j≤10 and wins on all 15 cases for j≥14. The portfolio keeps the losses as ties.

```text
n,Packet,proposed,portfolio
31,19,31,19
32,20,32,20
33,21,33,21
22,17,22,17
255,87,157,87
256,88,147,88
257,89,146,89
182,91,159,91
1023,231,270,231
1024,232,256,232
1025,233,263,233
731,249,309,249
16383,656,596,596
16384,657,574,574
16385,657,575,575
11702,997,731,731
1048575,1478,1309,1309
1048576,1479,1275,1275
1048577,1480,1288,1288
748982,2462,1759,1759
1073741823,3659,3159,3159
1073741824,3660,3105,3105
1073741825,3666,3106,3106
766958445,6512,4536,4536
1125899906842623,11287,9561,9561
1125899906842624,11288,9467,9467
804214219173302,21093,14231,14231
```
