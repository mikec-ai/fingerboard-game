---
type: Project Plan
title: Study 010 · The hidden fold
generated:
  by: openai/codex
  at: '2026-12-14T02:34:52.542Z'
superbee_updated_by: openai/codex
---
# Study 010 · The hidden fold

[Study](../study-010.md) · [Earlier whole-strip repair](../009/repair.md)

Open `/crease/frontier/demo/` with the development server running. To make a standalone file and exercise it offline, run from the repository root with Node 24 and Chromium.

```sh
node crease/frontier/demo/export.mjs /tmp/Hidden.html
node crease/frontier/demo/check.mjs /tmp/Hidden.html
```

## A puzzle with a delayed contradiction

Start with eight panels of widths `3 1 1 2 2 1 1 3`. Their ends run from edge 0 through edge 8. Each interior edge is a numbered mark, and cutting there removes the mark. On the full strip the two outside panels are wider than every panel between them. A successful first fold must align their inner edges at hinge 4. Turning a face reverses each sign relative to the other face.

1. Try **Watch the fold** with `M???V??`. No mirrored pair of fixed signs clashes at hinge 4. Yet mark 1 forces mark 7 to V. Turning next at 6 requires marks 5 and 7 to be opposite, and both now demand V. All 35 proper sections fold. A test for conflicts between the original fixed signs at the first hinge would miss this one.
2. Trim the right panel to get eight compatible sign assignments. Restore the full strip and trim the left panel for sixteen. The asymmetric counts come from the pins, even on this symmetric geometry.
3. One flip repairs the original strip. Eight complete patterns tie at that price. Fixing mark 1 specifically leaves four patterns. These counts refer to completed signs, regardless of how many move sequences realize them.

| Puzzle | Starting marks | Foldable sections | Isolated blocker for the full strip | Fewest flips |
| --- | --- | ---: | --- | ---: |
| 1 | `M???V??` | 35 / 36 | 0–8 | 1 |
| 2 | `M?M????` | 31 / 36 | 0–4 | 1 |
| 3 | `MMMMMMM` | 27 / 36 | 4–8 | 3 |

A dashed square is an inclusion-minimal obstruction. Each proper subsection folds. For an arbitrary blocked selection, **Isolate** chooses the blocker starting farthest right and then ending earliest. Several can fit.

## Boundaries and checks

The sign editor rebuilds two indexes on each change. The first treats M and V as hard pins and counts compatible assignments. The second treats them as preferences costing one to violate and prices a repair on any selected section. The earlier whole-strip repair routine supplies a concrete target and changes only the pinned marks that need flipping. The picture and the prose explain this one fixed geometry. The solver supplies the answers. The animation projects an ideal first-turn alignment, without thickness, force or collision claims.

Offline Playwright checks covered touch at 320, 390, 844 × 390 landscape and 1280 CSS pixels, normal and reduced motion, keyboard exploration, two-sided trims, blocker isolation, edits, repair and reset. The check enumerates all possible completions of each of the 36 displayed cuts across presets and sampled edits using the independent vertex-chain oracle. It separately prices the selected blocked cuts by enumerating even the words that violate pins. It replays the displayed solutions at 4, 6 and 7. No network requests or horizontal overflow occurred. These checks establish browser behavior on emulated viewports. Real-device readability and human comprehension remain open.

## Why the same pair keeps turning up

In **Scale**, start at eight panels and choose **Inner**. Widths descend from four to one and climb back to four. Marks 3 and 5 must disagree in each of three centered spans. Now choose **Outer**. Marks 1 and 7 appear together only once. This is the repetition eliminated by keeping the existing links when a span grows.

For 2k panels and all marks free, the pair at distance d from the center occurs in k − d centered spans, for d from 1 through k − 1. The sum is k(k − 1)/2, but there are only k − 1 distinct links. These are counts of mirrored pairs and sign-class joins. They do not measure elapsed time.

The browser calls `mixedIndex` through 65,536 panels. Larger slider stops use exact formulas for this family, and the drawing becomes schematic above 64 panels. The million-panel stop gives 500,000,500,000 foldable sections and 2^500,000 completed full-strip assignments. The 124,999,750,000 pair occurrences reduce to 499,999 distinct links. The separate Node test in `crease/frontier/structure.test.mjs` exercises the real index at this size.

The timing disclosure reads the six 4,096-panel builds in `crease/frontier/timings.json`, comparing the mixed index against the faster median of sliding and adaptive scans for each input. In this archive the mixed index loses on equal, nested and repaired strips. It wins on blocked, islands and short strips. Neither the timing samples nor the slider estimate a million-panel runtime.

For the full interactive audit, run `node crease/frontier/demo/check.mjs /tmp/Hidden.html --full`. Scale checks include the live-to-formula boundary, inner/middle/outer traces, the archive values and losses. The optional pass also cycles through all 2,187 editor states on the desktop viewport. It compares the displayed completion or suggested minimum-flip patch against the eight fully assigned words admitted by the independent vertex search. Exactly 651 states need no edit. The full run passed.
