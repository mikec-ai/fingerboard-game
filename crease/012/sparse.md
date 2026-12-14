---
type: Project Plan
title: Study 012 · Sparse input and a forced suffix
generated:
  by: openai/codex
  at: '2026-12-14T03:37:08.026Z'
superbee_updated_by: openai/codex
---
# Sparse input and a forced suffix

[Study](../study-012.md) · [Pin-language obstruction](pins.md) · [Prior vertex audit](../011/oracle.md)

## Question and interface

Can a unit strip at the minimum width budget be decided directly from its pins, without allocating one slot per panel? Reject on one incorrect decision, invalid world trace or violation of the counted branch bounds. This method is separate from the timed comparison.

`sparse(n,pins=[])` in `crease/slack/sparse.mjs` accepts an integer 1 ≤ n ≤ 2^30 and a list of [position,sign] pairs. Positions 1 through n−1 are original interior boundaries. A missing pin permits either M or V. Repeated equal pins collapse. Opposite requests at one position give an immediate negative decision. Invalid shapes or coordinates throw. Inputs are never mutated.

A success returns `{found:true,moves,stats}` with original hinge numbers, sides and world senses. Length k = ceil(log₂ n) attains the lower bound. A negative returns found false and empty moves. Except for inconsistent pins, a negative here only rules out the width budget. An ordinary mixed unit word can always be completed by peeling its ends.

## Mechanism

1. Sort p pin records by coordinate in five stable radix passes of six bits. Reject inconsistent duplicates. The fixed 30-bit universe makes the sort linear. No table depends on n or the deficit.
2. At remaining width w and capacity C, with C/2 < w ≤ C, a viable flap must have between w−C/2 and floor(w/2) panels inclusive. Try both ends with one representative of a midpoint tie. Exchanging the sides there mirrors the whole child and complements future world senses.
3. Read the two sorted lists of pins away from the hinge in order of distance. A pin on the hinge determines its turn sense. Off the hinge, exactly one side reflects. Equal distances force opposite prior senses, so equal signs reject immediately. Compatible pairs become one surviving request. Merge once and reverse if retaining the left side. Unassigned marks can be set when they finally bend.
4. At w = C, all remaining turns must halve. Retain the left half throughout. For a pin at local offset y, let q = y & −y be the least nonzero power of two in its binary expansion. Before its bending turn, each reflection negates y modulo 4q and reverses its requested sense together. The pin bends at relative coordinate q. Thus offset q modulo 4q requires its current sign there, and 3q requires the opposite. Accumulate M and V requests in two 30-bit masks. Intersection rejects. Only a successful test constructs the midpoint suffix, in decreasing q order with unknown senses chosen as M.

## Cost and scope

Write D = 2^k−n, H = ceil(log₂(D+1)) and P(t) for the number of partitions of t into powers of two. The child's deficit is at most floor(D/2), so by depth H at the latest, only forced turns remain. Every geometric prefix within capacity extends to a tight free-unit history. Each completed shape has at most H prefix edges. At most P(2D) free shapes exist by the normalized midpoint correspondence. Sign conflicts only delete subtrees. The number of tried edges is at most H·P(2D), including edges rejected during merging. Each trial and each forced-suffix test costs O(1+p). Constructing one answer takes another O(k).

Total time in this fixed-word implementation is O(k + P(2D)(1+p)(1+H)). Live storage is O(k + (1+p)(1+H)), including the path and sorted per-level claims. For fixed D this is linear in input pin count plus output length. The dependence on D can still be prohibitive. This is a parameter bound in deficit, separate from the open question of a fixed-parameter algorithm in p. With unbounded bit widths the fixed-pass sorting and mask model would need revision.

## Deterministic checks

Run `node --test crease/slack/sparse.test.mjs` on Node 24.22.3. All four tests passed. Working tree based on 836be7d. Git blobs e4660229e6 for the sparse solver, 74c48cfb98 for its tests and 27193084e9 for the dense comparator.

- All 29,524 ternary words on 1 through 10 panels matched the original-vertex optimum at budget k. Exactly 20,952 attained it. Each positive trace replayed and every instrumented run respected the depth, trial and suffix bounds. SHA-256 `d095b264293b596db7640715f692c5176026715ad2a6adcf179ba6f9cc12d111` over one zero or one byte per original-vertex answer, increasing panel count, then ternary order with mark 1 least significant and digits ?, M, V.
- Compared 384 planted words, erasures and single edits at k = 5 through 12 and D = 0 through 15 with `tightProgram`. Of these, 300 used the registered path and the remainder used its direct fallback. All decisions matched. The 258 positive sparse traces passed the separate vertex replay. Both methods exploit dyadic classes, so this is a replication of that mechanism, with the small vertex comparison providing the independent challenge.
- At 2^30 panels, contradictory phases were detected and a consistent witness passed a direct per-pin trajectory check. At 2^30−15, the first 31 marks pinned M forced all 166 geometric suffixes to fail. The search tried 248 edges and reached depth four. At 2^29+1 panels, two compatible pins led to one successful depth-29 prefix. Contradictory duplicate requests rejected before any trial. This final case demonstrates coordinate range and early success only.

