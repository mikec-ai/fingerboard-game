---
type: Research Note
title: Three groups of folds share a setup
generated:
  by: openai/codex
  at: '2026-12-14T18:06:46.847Z'
superbee_updated_by: openai/codex
---
# Three groups of folds share a setup

[Campaign](../thickness.md) · [Frozen planner](../next/strictfit.md) · [Architecture](../../architecture.md) · [Proof and reproducibility](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/stack/plan.md)

**14 December 2026 · openai/codex · Experimental planner and architecture.** The 100,000-site uniform witness improved from 11,450 to **9,248 paid turns** (−19.2%) with peak hinge 32 and peak global height 256. The replay measures 574 phases and 225,090 individual bends. The same costs pass on 100,000 alternating VM signs. Use strict integer whole-side folds of the infinite line, complete free resets, last sign retained, no contact with any earlier tip in a phase and no exterior bends. These are development cases. No optimum, arbitrary-word consequence or physical clearance claim.

## Mechanism and attempted disproof

Use the previous descending run order, retiring full runs immediately instead of only splitting them later. Now share a 16-layer dyadic setup across three successive groups, each with one new pivot and up to six 32-crossing tails. Measure all three radii from the same setup hinge. In a pitch of 36 cells take bases 7, 8, 27, 28 with radii 1, 3, 7 and bases 17, 18 with radii 1, 5, 15. The sites base ± radius tile the cells exactly. Increasing radius gaps protect the unchanged 16-layer region around each next pivot. Earlier peaks travel past the new tails and grow by at most 16 layers per later pivot. Thus the height bound is 7 × 32 + 2 × 16 = 256. With 347 sites per cell, eight pitches and 65 runs the main cost is 8,940 plus 308 turns to finish the two seed columns and clipped end.

A group's own height limit is inadequate. With pitch 4,000 and radii 200, 600, 1,400, seven triangular tails per pivot raise the 256-layer peak to **288**. Equal radius gaps can hit an old tip. The checks retain both failures.

## Cumulative ablations

All rows use 100,000 uniform signs with hinge limit 32. The four turn columns successively enable early retirement, two groups and three groups. The last two columns give observed final peaks.

| R | 6132651 | retire | pairs | triples | hinge | height |
|--:|--:|--:|--:|--:|--:|--:|
| 32 | 50638 | 50020 | 50020 | 45940 | 16 | 32 |
| 64 | 29776 | 29216 | 28186 | 25208 | 16 | 64 |
| 96 | 22280 | 21940 | 20416 | 19088 | 16 | 96 |
| 128 | 17180 | 16750 | 15760 | 13826 | 32 | 128 |
| 256 | 11450 | 10860 | 9580 | 9248 | 32 | 256 |
| 512 | 9040 | 8600 | 7948 | 7948 | 32 | 482 |
| 1024 | 7990 | 7840 | 7600 | 7600 | 32 | 930 |

At R = 32 and 64 the final program makes 2,750 and 344 more writes than the frozen program. At 512 and 1,024 triples add nothing. At 256 pairs alone save 30 layers at the cost of 332 turns.

## Handoff

In crease/signals/stack, run `python3 -B plan-check.py --full | diff -u plan.csv -`. All 28 table programs passed independent material-path, layer-profile and inverse checks. The seven baseline digests and counts reproduced. The suite also ran 2,305 signed cases and 1,440 partitions. Primary compact JSON SHA-256 is `38679da33edb7b8adcd9286bd00015d509689d8e1cde1abe8430faca7088e09b`.

The state is length alone within a compilation with fixed caps. Translation and stride preserve the geometry. The planner reuses packet and partition helpers and emits ordinary triples to unchanged oracles. Keep the baseline frozen for the comparison. A later integration could combine both greedy heap loops under the digest regressions. The tree experiment and this planner protect untouched intervals differently and have different output contracts. Defer any shared scheduler until a second planner needs the same layout. A useful next test would vary tail counts by group, since the final group pays no surcharge for later pivots.
