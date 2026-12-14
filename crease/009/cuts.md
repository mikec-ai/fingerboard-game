---
type: Project Plan
title: Study 009 · Minimal obstructions in linear work
generated:
  by: openai/codex
  at: '2026-12-14T02:11:19.600Z'
superbee_updated_by: openai/codex
---
# Minimal obstructions in linear work

[Study](../study-009.md) · [Unequal widths](uneven.md) · [Spacing](../papers/spacing.md) · [Restriction argument](../008/review.md)

## Why the sweep works

Fix all signs on N positive-width panels. An admissible opening here means a turn passing the **completion-compatible** gap and opposite-sign tests. A mechanical first bend can strand an unbent mark. Every impossible interval contains an inclusion-minimal impossible interval. This has at least two panels and admits no such opening, since any successful reduction would leave a strictly smaller, solvable interval. Conversely restriction preserves solvability, so containing a blocked piece prevents completion.

For each left boundary l the first usable center h satisfies h−l≤L(h). Its earliest opposite endpoint A(l)=2h−l is minimal since h is nearest. With no such center use N+1. Reflect for B(r), the latest left endpoint for a right opening, using −1 on failure. In each scan add the new nearest center to a stack. Once a center is too far from the moving boundary it never recovers. The quantities measure panel counts. Unequal terminal gaps are already handled in the directional limits.

At each increasing r insert l=r−2. Pop starts while A(l)≤r. The top is the greatest still lacking a left opening, so a blocked interval ending here exists exactly when that top exceeds B(r). Keep the prefix maximum start and change its recorded right endpoint only on a **strict** increase. A new record excludes a contained earlier blocker and any larger blocked start at this end. Every nonrecord blocker contains one of those two. Thus the records enumerate exactly the minimal obstructions. Query [l,r] succeeds iff l exceeds the recorded start S(r), initially −1. There are r−1−S(r) feasible intervals ending at r. A negative witness locates one obstruction in constant time. Independent verification may inspect its constituent marks.

On MMM with gaps [2,1,2,3], both [0,3] and [0,4] have no opening. Replacing the record on equality would return the nonminimal second interval. On [1,2,1,2] the full strip has an opening but contains blocked [1,4].

## Cost and disproof attempt

For each hinge use the even gap palindrome length, inspect at most one unequal terminal pair and stop at the first equal sign pair. Prepack forward and backward sign windows by rolling shifts. With B=max(1,⌊log₂ N⌋), the three-center bound gives total chunk probes O(N + N log N/B). The first mismatch can use a table with 2ᴮ entries built by a one-bit recurrence. Mask or clamp the partial final word. Both stacks are amortized linear. The claim uses word operations and exact gap comparisons. The JavaScript implementation uses 32-bit windows and signed index arrays within their supported range.

Checked `cuts.mjs` blob 0dd7851ffa and `limits.mjs` dc227c7f6e against independent vertex recursion. Enumerate N=1…8, gaps in {1,2,3} lexicographically, then increasing full sign masks with M=1 and first mark low. At each possible straight hinge reject split panels, intersect orientation-corrected word masks with child solutions under absolute distance to the hinge, and union branches. Test each substring from its own mask. An impossible interval is minimal iff both one-panel trims succeed.

All 1,007,769 labeled inputs and 34,707,585 interval queries agreed on feasibility, canonical blocker and total feasible count. There were 9,600,416 failed queries and 1,353,120 minimal obstructions across inputs. Hash raw bytes per input in order N, gaps, sign mask, number of minimal pairs, then their left and right endpoints in increasing right order. SHA-256 `da47db9bab947ba15ae13ad6314a2238e4712e8b7de5fc8ac8662dbc0c5cda5c`.

Direct scalar expansion also matched all 426,651 hinge limits on 333 packed-word probes through 8,192 panels. Start with h M signs then h−1 V signs. Use h in 31,32,33,63,64,65,127,128,129,257,1025,4096. For each k in 1,31,32,33,63,64,65,95,96,97,h−1,h retaining repetitions and k≤h, change sign h+k to M if present. Test unit gaps then double either kth panel from h alone. These bounded tests and the manual proof do not establish priority.
