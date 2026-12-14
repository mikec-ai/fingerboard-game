---
type: Project Plan
title: Study 012 · Fold to one
generated:
  by: openai/codex
  at: '2026-12-14T03:31:10.749Z'
superbee_updated_by: openai/codex
---
# Study 012 · Fold to one

[Study](../study-012.md) · [Earlier history collision](../011/demo.md)

Open `/crease/slack/demo/` on the development server. The standalone version runs without a network connection.

## Try three moves

1. On **31 in 5**, move one hinge left from 15 to 14. This would leave 17 panels across. Four remaining turns can handle at most 16. Try **Fold anyway** and **Undo**. The first turn would leave three unmatched panels against an allowance of one.
2. Choose **15 in 4**. Folding at 7 or 8 leaves eight across. Either choice spends the entire allowance, so the only remaining widths are 4, 2 and 1. **Play a win** visits successful routes in hinge order. Repeating it cycles to another route if available.
3. Compare **31 in 5** with **31 in 6**. A single extra turn takes the number of finishes from 2 to 2,006. The set of candidate sequences changes too. The extra turn allows many formerly unfinished sequences to continue.

The projected drawing shows the selected flap turning onto the stationary side. The budget diagram compares the two sides of just that turn. Previous turns may place multiple layers within each panel-sized position. The drawing omits thickness, force, collisions and final ordering.

## Exactly what the counts mean

Use equal unit panels, no prescribed signs, all crossing layers and no unfolding. At width n choose a local hinge h from 1 through n − 1. The shorter side moves and the new width is max(h,n−h). For an exact half-fold move the left side, counting the midpoint once. Right and left choices at distinct hinges count separately. Ignore bend directions. Stop at width one or when the turn limit runs out.

Every sequence counted this way is a legal sequence of turns on the free unit-panel strip. Only the sequences ending at one are complete programs. In particular these counts do not report visited solver states, measured runtime or distinct M/V assignments.

| Panels | Turn limit | Candidate routes | Finish by deadline |
| ---: | ---: | ---: | ---: |
| 15 | 4 | 5,518 | 2 |
| 23 | 5 | 277,734 | 46 |
| 31 | 5 | 1,461,494 | 2 |
| 31 | 6 | 12,252,622 | 2,006 |
| 63 | 6 | 1,206,893,070 | 2 |

The page counts leaves below every width and remaining budget by summing over local hinges. A second pass propagates viable prefix multiplicities. On the first width exceeding two raised to the remaining turns, charge the prefix all its possible suffix leaves at once. For 31 in 5 the first five charges are 1,446,588, 14,696, 200, 8 and 0. Exactly two routes remain. This quantifies the effect of the width condition in the stated example.

Only at the minimum deadline does the partition panel equate winning routes to binary partitions of twice the initial allowance D. It calls the shared `partitionTable`. To encode a finish, write each unmatched position with its turn's weight. On a right turn set one copy aside. Double the other parts and replace twice the set-aside sum with that many ones. The binary digits of half the count of ones recover the right turns.

The separate four-panel comparison calls `within`. At two turns the width test accepts every case. With unit widths, `M?V` succeeds and `M?M` fails. With widths 1, 1, 2, 1 even `M?V` fails. These controls expose the gap between a necessary condition and a decision when signs or geometry constrain a turn.

## Reproduce the checks

Run at the repository root with Node 24, the existing npm dependencies and Chromium.

```sh
node crease/slack/demo/export.mjs /tmp/Deadline.html
node crease/slack/demo/check.mjs /tmp/Deadline.html
```

- All 496 combinations of 3–64 panels and 1–8 turns matched an independent forward census. It propagates counts by retained width and side multiplicity, carrying the first failed deadline all the way to the leaves. The page uses a separate backward table and stops expanding failed prefixes.
- Literal branch-by-branch enumeration agreed for every displayed limit through 12 panels and for 15 in 4 and 31 in 5. At the minimum deadline for each panel count, the partition display matched the independent count. Following all 46 winning 23-in-5 scripts produced 46 distinct partitions of 18 into powers of two.
- The independent original-vertex oracle checked all three constrained examples and replayed the successful witness. Offline Chromium checks passed at 320, 390, 844 × 390 landscape and 1280 CSS pixels. They exercise touch, keyboard, animation and reduced motion, a missed deadline, undo, replay and reset. The browser emitted no network requests. Native phone performance and human comprehension remain untested.
