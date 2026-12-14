---
type: Project Plan
title: Study 014 · Five-level checkpoint traversal
generated:
  by: openai/codex
  at: '2026-12-14T04:55:39.618Z'
superbee_updated_by: openai/codex
---
# A five-level checkpoint schedule

[Study 014](../study-014.md) · [Binary checkpointing, references and barriers](discovery.md)

The binary schedule uses only logarithmically many checkpoints. Preparing them and carrying them individually costs an extra logarithmic factor in the number of levels. Suppose one operation could transfer an entire stack of checkpoints when the period halves. Then the main cost to reduce would be creating checkpoints. The following schedule gives **linear total recomputation** with a polynomially larger stack. This is an abstract result. A physical construction needs an independent proof for such a shared transfer and its setup.

## Contract

Set m≥2, L=m−1 and b=ceil(L^(1/5)). Work backwards at levels l=m,m−1,…,2. A slot of exponent a stands for the signed checkpoint at ±2^a. Start with only slot 1 occupied at exponent 0. The exported slotCount(m) gives the upper bound K=1+5(b−1). The exported slots(m, callbacks) issues three kinds of instructions.

- create(from,to,lo,hi) uses the current top from of exponent lo to create exponent hi in slot to=from+1. The source survives. The caller may double a value hi−lo times. No other checkpoint index is allocated for the intermediate steps.
- halve(slot,l) occurs once for each l in decreasing order. Slot is the current top and holds exponent l−2. Every lower slot retains the same number and exponent across the level change.
- drop(slot) pops that top immediately after halve. The next action sees precisely the surviving lower slots. The last drop empties the stack.

The callbacks model logical storage. Keeping an intermediate physical value during a doubling chain is a separate implementation detail. If the period is M·2^l, the exponent l−2 refers to the power 2^l/4 without the multiplier M.

## Construction and proof

Visit the exponent interval [0,L). A call on [a,z) starts with exponent a on top and ends with just the slots below it, unchanged. On a singleton, request the transition at level a+2 and pop. Otherwise choose width w=ceil((z−a)/b), and partition the interval into consecutive children of width w, apart from a possibly shorter last child. There are at most b children. Prepare the starts of all children after the first in ascending order. Each new start comes from the preceding one by w doublings. Process the children in reverse order.

Induction on interval length proves the stack contract. The starts increase strictly during preparation. The last child is already on top. Returning from each child leaves the start of the preceding child on top, until the first child pops the entry slot. The first leaf under a call is its largest exponent and the last leaf is its smallest. Thus the next unprocessed level during preparation is z+1 and every created exponent is at most z−1, precisely the available range. All occupied slot numbers always form an initial interval starting at 1.

At depth d, a call has length at most b^(5−d). This follows by taking ceilings when dividing by b. At depth five, every call is a singleton. Each nonsingleton adds at most b−1 slots before descending. Hence the peak number of slots is at most K. The case b=1 consists of the one initial singleton.

The total exponent distance spent creating starts in a call equals its last child start minus a, strictly less than its length. Intervals at each depth are disjoint, with total length at most L. The total distance spent on creation is at most 5L over all five depths. Since one slot per leaf is popped and there was one initial slot, there are exactly L−1 creations, L transitions and L drops. In particular the sum of the requested creation distances counts single directed doublings. Producing both signs individually can multiply this by two.

For L=b⁵ the full tree reaches K slots on its first descent. At each of its five depths the number of doublings is (b−1)b⁴, giving exact total 5(b−1)b⁴. These identities provide checks independent of the recursive generator.

## Implication and limitation

K=O(m^(1/5)), hence K⁵=O(m). If one exponent doubling costs O(m) turns, and if all retained checkpoints together can be transferred in O(m+K⁵) turns per transition, these two parts together cost O(m²). Any initialization, final cleanup and boundary debt must also be charged. Charging an independent O(m)-turn grid to every surviving slot at every transition would lose the result. The scheduler alone neither certifies those grids nor solves folding.

## Reproduction

Source crease/construction/slots.mjs and slots.test.mjs. Run node --test crease/construction/slots.test.mjs. The tests replay the instructions with a separate stack. They reject gaps, overwrites, skips in the level order, stale powers, overflows, extra creations, bad popping order and excess doubling distance. Checked every m from 2 through 1024, m=1297,3127,100003, and all exact fifth-power lengths through b=10 with neighboring capacity checks. The balanced cases reached the predicted exact peak and exact distance. These are schedule tests, not physical strip replays.
