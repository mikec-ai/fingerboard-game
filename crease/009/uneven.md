---
type: Project Plan
title: Study 009 · Independent uneven-strip audit
generated:
  by: openai/codex
  at: '2026-12-14T02:00:24.129Z'
superbee_updated_by: openai/codex
---
# Independent shortest-route audit for uneven panels

[Study 009](../study-009.md) · [Uniform reference](baseline.md) · [Decision model](../study-008.md)

All marks are fixed M or V, every marked point must bend, and turns move all layers without unfolding. Widths in the exhaustive check are positive integers. The optimization target is the number of turns. Final width and layer order are unconstrained. A single wrong cost, false rejection or unreplayable trace would falsify the implementation claim.

## Independent method

The planner uses contiguous intervals. The reference in `crease/lab/assigned-oracle.mjs` imports nothing. Its state is a bit mask of already bent joints. Set the first panel facing right. Traverse the strip, reversing direction at each set bit and adding signed panel lengths to recover every original vertex. This determines the projected chain up to translation and a global reflection. Mirroring swaps future world senses and preserves the attainable costs.

A candidate hinge is the coordinate of a straight joint. Reject a hinge strictly inside any panel. Otherwise the move bends every straight joint there, provided the forward crossings agree on one sign and the backward crossings agree on its opposite. Existing bends persist. The mask of bent joints can only grow. Build the geometry graph once per consecutive run of identical widths and run breadth-first search for each full word. The first path to the full mask is optimal. Exhaustion means impossibility. The reference rejects more than 12 signs and unsafe total lengths. The tests replay each successful plan using the separate vertex verifier from Study 007.

## Results

Run `node --test crease/lab/assigned.test.mjs` using Node 24.22.3. Five tests passed in about 2.4 seconds locally. Working tree based on 2686b6f with Git blobs 5d47eb2e4b for the independent oracle and de272ea41c for the tests. The solver entry was 4300801f19. Source integration and release checks belong to the lead.

Enumerate 0 through 6 marks in increasing order. Within each length visit every tuple of gaps in lexicographic order over 1,2,3, then all sign words over M,V in that order. Freeze SHA-256 of the decimal optimum, or the literal Infinity, followed by LF for each case. The full digest is `0ccacdbb5f90c2a528adeff1256270d17e5ed6bf103ce8753d29e9c4d08d7345`.

| Minimum turns | Input count |
| --- | ---: |
| 0 | 3 |
| 1 | 18 |
| 2 | 196 |
| 3 | 3,072 |
| 4 | 12,712 |
| 5 | 13,000 |
| 6 | 3,224 |
| Impossible | 135,736 |

All 167,961 cases agreed. All 32,225 positive traces replayed. Removing either outer panel from a nonempty solvable input preserved solvability without raising the optimum in all 64,444 checks. The full-word census overlaps the Study 008 third row and includes three extra strips without marks.

The test adds 360 deterministic inputs at 8–12 marks using a Park–Miller stream seeded at 88129. Per length use 24 groups of one irregular random strip, one solvable strip grown by reversing folds and one blocked parent of a solvable core. The 120 blocked parents have gaps 71,1 before and 2,71 after the core. Oversized ends exclude off-center first turns and the unequal inner margins exclude an exact center. The persistent index rejected each parent, returned the optimal core cost, and yielded an independently replayable subinterval program after translating indices. These are stress cases rather than population estimates.

## Delicate cases

- Equal panel counts need not mean equal physical lengths. On gaps 3,1,1,2 with signs VVM the first turn must move the right flap at index 2. A deliberate side reversal failed replay.
- A geometry can admit an opening yet strand an assignment. On 2,1,1,2 the pattern MVM fails while MMV takes two turns.
- For complexity accounting, a light destination's incoming interval uses its directional radius. At the first unequal gap only one moving side may fit. The two radii then differ by one, so charging the larger radius instead adds at most one slot per active hinge. The grouping argument survives this asymmetry.

This is a bounded computational challenge, separate from a proof of the asymptotic bound, a novelty assessment, or physical validation.
