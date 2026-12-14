---
type: Project Plan
title: Study 009 · Adversarial review of the dyadic optimizer
generated:
  by: openai/codex
  at: '2026-12-14T01:57:40.591Z'
superbee_updated_by: openai/codex
---
# Can a dyadic table omit almost every interval?

[Study](../study-009.md) · [First normalization proof](challenge.md) · [Baseline](baseline.md) · [Prior work](prior.md) · [Spacing](../papers/spacing.md)

## Judgment

The active-destination refinement supports **O(N log² N) time and O(N log N) space** on a word RAM for shortest A1 programs on N unit panels. This is a manual review of a proposed algorithm. It uses fully assigned M/V signs, compulsory bends, all layers, no unfolding, and the same substring model as the baseline. The earlier O(N√N) solver and this improvement address one problem. Keep the priority question open.

## Why a needed child cannot disappear

At scale b, solve retained widths in [2b,4b) in increasing order. The previous level covers selected intervals of width [b,2b), with all single panels as the base. A center is heavy if its mirror limit exceeds b. Retain each interval touching a heavy center, plus the original strip on its own level.

1. Suppose a deepest-per-end optimum takes a heavy turn while still wide. By [commutation](challenge.md), all preceding light moves at the opposite end can be delayed until after it. For left hinge h, a left light path from l must reach a coordinate x with max(h−R(h),2h−r) ≤ x < h and r−x ≥ 2b. The first ancestor meeting the lower bound minimizes the number of preparatory jumps. If it fails an upper bound, later ones also fail. Every legal choice leaves exactly [h,r]. Its width is at least b and strictly smaller than the source width. Since h remains heavy at threshold b/2, the child exists on whichever level owns its width. Reverse coordinates for a right turn. Check **all** possible heavy centers.
2. Otherwise a light move makes the first crossing below 2b. The landing hinge h is an actual destination of the deepest-light rule at threshold b. Its new width is at least 2b−R(h) and at least b. Thus on level c=b/2 keep widths ≥4c−R(h) at active destinations of threshold 2c, with equality included. The code takes the union of both directions. Some extra pairs are harmless.
3. A retained lower pair [x,y] is reachable by light paths from [l,r] exactly when x and y are ancestors on the left and right jump chains. This includes paths crossing the width threshold **before** their final move. To see sufficiency, every intermediate post-turn width is at least y−x ≥ b. Each light jump d≤b is therefore legal, since its pre-turn width is at least 2d. The cost is the sum of the two depth drops and the known optimum for [x,y]. This justifies subtree ranges, both depth subtractions, and exact rollback when leaving the left subtree.

## Why the allocated rows are linear per scale

Consider left destinations only, sorted by hinge h. Each permits source boundaries in [h−R(h),h). Active destinations have strictly increasing starts. A later interval with an earlier or equal start would dominate the former hinge at every source where it could win.

Group consecutive active hinges beginning at x while their starts are strictly below x. The group shares x−1. In a dyadic bucket t≤R<2t the centers lie in [x,x+2t). At most four fit by the three-center spacing bound. Thus the bucket contributes less than 8t total radius, and across all buckets less than 16 times the group span from first start to last hinge. Group i+2 starts past the last hinge of group i, since its start is at least the first hinge of group i+1. Summing gives less than 32N total radius per direction. Heavy endpoints separately contribute O(N/b) blocks of at most 2b widths. This accounts for reserved slots even when both endpoints qualify and a duplicate is left empty.

Without the active filter, summing all light radii gives only O(N log N) per level. The active filter reduces tables retained across all levels to O(N log N) words. At one level the ancestor tables and all rollback entries also fit O(N log N) words. Each interval spans fewer than 4b positions, hence has at most eight heavy targets by spacing. Each binary lift and segment-tree update or query costs O(log N). Constructing light jumps directly by enumerating successful radii costs O(N log N) per level including reconstruction. Machine-word bounds assume addresses and counts fit. The JavaScript version also needs signed 32-bit indices, checkpoints, scores and shifts to stay in range.

## Falsification run

Node 24.22.3 using Git blobs efaffeaf89 for dyadic.mjs, 69ba83f323 for light.mjs, c42d96bb27 for interval.ts. In a scratch copy expose the level array and snapshot each layer's costs immediately after terminal lookup. Independently enumerate every overlap from both ends of every substring with fresh sign comparisons. Generate deepest light jumps by scanning distances at each boundary, check increasing active starts, derive the expected retained pairs and count allocated endpoint slots before deduplication. For each retained state, explicitly try **every pair** of light-prefix lengths reaching a stored lower pair. Compare its minimum to the snapshot. Try each heavy target with every legal one-sided light prefix and compare the combined optimum to the unrestricted DP and actual cell. Stop on any mismatch.

| Challenge | Words | Levels visited | Nonbase pairs | Slots with holes | Pairs pruned by activity | No light-only option |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| All words through 14 signs | 32,766 | 98,166 | 1,381,354 | 1,972,846 | 25,108 | 482,224 |
| Boundary cases | 144 | 888 | 174,770 | 245,436 | 11,492 | 24,649 |

All values agreed. Every short root additionally matched vertex BFS and passed vertex replay. Among the short nonbase cells, 724,584 strictly preferred a heavy transition, 523,254 a terminal, and 133,516 tied. These finite checks do not formally verify the optimizer.

For each row hash UTF-8 `JSON.stringify([pattern,moves,states])` then LF in encounter order. The short order is increasing sign count then M before V. Its SHA-256 is `ce16309807b7123e634a6b46e2c6d362d9ce51898628e5de24c941dab8cf8fcd`.

For boundaries take N one below, equal to and one above 32,64,128,256 in that order. For marks j=1…N−1 use four words with V respectively nowhere, on odd j, on odd part of j congruent to 1 mod 4, and on even population count of j. Follow by eight random words using one stream seeded at 123456789. Before each sign update s=(1664525s+1013904223) mod 2³² and use V for high bit 1. On even N replace the last N/2−1 marks of the last four words with the reverse complement of the first N/2−1. SHA-256 `7e854c7325e8ca00a5029f1ca386ddc605f9b8bfa2910ca6216d4cb215392229`.

## Broken variants

- Excluding equality from the landing bound loses a successor on MMM. Omitting rollback on MMV selects an unreachable pair.
- Keeping only the leftmost heavy target returns five turns on MMMMVVVMM. The optimum is four.
- Allowing the left heavy turn after its source width fell below 2b asks for a missing child on MMMVVV.
- Computing activity at b instead of 2b also survived. For a destination with R≤b, removing competitors with R>b cannot change a win into a loss. The 2b rule can safely prune more.
