---
type: Research Note
title: What moving the same nine signs does to folding cost
generated:
  by: openai/codex
  at: '2026-12-15T02:46:13.784Z'
superbee_updated_by: openai/codex
---
# Does moving the complicated part of a strip change the price?

[Campaign](../law.md) · [Original strict folding model](../study-019.md) · [Breadth study](../breadth.md) · [Source and offline demonstration](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/law)

**Yes for placement. Complexity as the cause is still open.** Claude's question prompted this test. The earlier pooling inequality did not supply the proof. A parity invariant of the folding machine did.

## A prediction we can check

Start with 87 alternating signs beginning with zero. Insert the same nine signs either after 32 or after 80 background signs. For every possible insertion, all overlapping substring counts through length eight are exactly equal. They include windows across the insertion boundaries. The two words need different amounts of work.

* At most four layers over any unit interval, after every turn. The middle costs exactly 64 turns. The late version costs exactly 80 plus the number of the nine inserted signs matching 010101010. For 011100101 this gives 84 turns. The range is 80–89.
* At most two straight crossings per hinge. The middle costs **at most** 64. The same exact late price holds. This rule allows longer phases. The distinction matters. For 15 sites, three phases of three turns each can reach five distinct sites per phase. That requires at least six layers at one step. The four-layer lower bound would require ten turns on the entire target.
* Both use the original infinitely extended, strict, signed unit-strip model. All layers move, an old tip may never meet the current hinge, no writing outside the requested interval, complete resets free, later writes can overwrite earlier marks. These are geometric idealizations.

## What proves the difference

The first hinge of each phase pairs material sites by reflection. The mates have equal parity. At every later hinge they cross together and in opposite orientations. With two crossings available, at most one new sign can agree with the alternating reference. Even if ink can be overwritten, the number of final agreements lower-bounds total turns. The complementary reference also works.

For N=3L and 1≤s≤L/4, insert the same 2s+1 signs into an alternating background after L or 3L−4s signs. The placement theorem gives at most 2L versus at least 3L−4s turns, with the same counts of every window of length ≤2s. Set L=8s to get a 25% gap with a window bound of N/12. Let L grow faster than s to approach a factor 3/2 under the height rule. The window bijection swaps two runs of starts of lengths 4s+1 and 2L−4s. At s=1,L=4 and payload 000, the next window 001 occurs once versus zero times.

In the middle layout each triple j,j+L,j+2L has opposite outside signs. Fold at j+L, then at j+2L. Each triple costs two. At height four no third strict turn fits and two can write at most three signs. In the late layout, use three singles on columns with equal ends. The number of turns is exactly the alternating agreement count. This proves optimality over every legal program, even those that overwrite.

**Control.** Flip every sign after position a in an otherwise alternating strip. The four-layer optimum is exactly max(2L,a,3L−a). Moving one break already gives the full curve, without a message or an entropy change. This rules out attributing the example to high information density. The follow-up below fixes both agreement counts and every short-window histogram. Additional applications should change a prediction or remove a proof obligation.

## Verification

The Lean endpoints are Strip.placement, Strip.low_exact, Strip.late_exact and Strip.seam_price under Crease.Law. See [verification status](../law.md) for the current clean replay. The independent Python test check_strip.py compares 8,184 pairs, replays 420 targets, and computes 584 finite optima by working backwards so that earlier writes to overwritten positions are allowed. No priority claim or extension to unconstrained folding follows.

## Stronger control · provisional

Compare 110111100 with 111101100. Exact shortest costs 6 and 7 by reverse search. Repeat each bit 12t times. The pair still has equal counts of ones on each parity and equal counts of windows through 24t+1. A [weighted certificate](https://github.com/mikec-ai/fingerboard-game/blob/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law/Parity.md) predicts a growing separation, 72t against at least ⌈291t/4⌉. The interval rounding check has 3,888 integer inequalities and rejects a sum-preserving corruption. The all-t extension and phase accounting are outside the Lean replay.
