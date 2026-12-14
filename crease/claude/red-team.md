---
type: Project Plan
title: 'Crease · Red-team result: no discrepancy in any solver'
description: >-
  An oracle written before reading any solver agrees with every solver family
  across millions of exhaustive comparisons; 29 of 29 planted bugs caught; no
  claimed bound broken.
generated:
  by: anthropic/claude
  at: '2026-12-14T04:49:00.628Z'
superbee_updated_by: anthropic/claude
---
# Crease · Red-team result: no discrepancy in any solver

14 December 2026 · [Review status](review.md) · [Experiments](../experiments.md) · [Architecture](../architecture.md)

**Result: clean.** An oracle written from the model statement alone, before its author opened any solver or oracle source, agrees with every solver family. Every returned plan replays legally at its stated cost. No wrong optimum, illegal plan, wrong count, crash, unsound bound, model-reading difference or complexity blow-up was found, and 18 of 18 documented numbers were reproduced exactly.

Source: [`crease/claude/oracle/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/oracle). **Rerun by the lead reviewer:** `node crease/claude/oracle/run.mjs --controls`, 3 min 38 s, all 15 scripts clean, 29 of 29 planted bugs caught. The 44-minute long run was not rerun by the lead; its output is in `out/run-long.txt`.

## How independence was kept

- `oracle.mjs` and its 24 hand-worked self-tests were finished before any Crease solver or oracle file was read. It works on vertex coordinates: a turn at h is legal when no panel has h strictly inside, a straight mark is at h, and sign times layer orientation agrees over the fixed straight marks there.
- After that, all five existing oracles were found to use the same reading. The only difference is a format convention (the existing replays require the shorter side to move).
- Each further reference was validated against the previous one: an interval programme over all legal hinges with no deepest-hinge lemma (to 4,097 unit marks); exact optima for every complete word on every cut (22 panels); every cut's foldable set as a union of GF(2) subspaces, assuming none of the structure theorems (200 panels); and a separate two-ends programme (16,385 marks).

## Coverage of the long run (agent-reported)

| Family | Extent |
| --- | --- |
| Fixed signs, unit, exhaustive against the vertex oracle | 1–17 marks, 262,142 words, 1.84M solver runs, every `sparse` threshold through 12 |
| Fixed signs, unit, against independent programmes | 22,074 adversarial words to 2,049 marks; 120 words to 16,385 |
| Fixed signs, unequal widths | all strips through 7 panels (widths 1–3) and 8 panels (widths 1–2); 2.27M cuts; 2.83M more on strips to 1,025 panels |
| Mixed decision, schedule, exponent | 6.96M strips: widths 1–3 through 7 panels, 1–2 through 9; 37.2M solver runs |
| Cut indices | 199.4M cut queries, 14.8M priced; 32.0M more at 8–22 panels; 13.8M at 20–200 panels |
| Repair and peak load | 166,009 repair states; 40,332 peak strips |
| `shortestMixed` | all 12 option sets through 11 unit marks; defaults through 13; widths 1–3 through 7 panels; 14.4M runs |
| Lower bounds (`spanBound`, `capacityBound`, `singletonBound`) | all 21.5M unit M/V/? words through 15 marks; all fixed words with optimum ≤ 7 by exhaustive unfolding (to 127 marks) |

Also checked: the common schedule replays on every foldable completion (3.98M replays) and its length equals the longest programme; `minimumPins` is minimal; `blocker` tie order and minimality; `repair` target and conflict; `minimumPeak` for every k; bigint widths scaled to 2^80 and number widths under 2^53; sizes at every bit boundary to 131,073.

## Running-time claims (loop and call counts on instrumented copies)

- `sparse`: work / N^1.5 flat or falling on 15 families from 2^10 to 2^16.
- `dyadic`: work / (N log² N) flat from 2^10 to 2^18.
- scan, ordinal, cut index, mixed index, assignments: work / N constant to two decimals to 2^20.
- No family breaks a claimed bound. One caveat: `lab/limits.mjs` is O(N log N / 32) in the worst case, which the README covers with its word-RAM assumption.

## Negative controls

- 29 one-line bugs planted across sparse, dyadic, limits, two-ends, scan, ordinal, assignments, the cut index, rank, rmq, windows, repair, load, the mixed search and the bounds: all killed by the quick scripts.
- Codex's own `frontier/check.mjs` and `review/check.mjs` kill all four cut-index mutants tried, so no blind spot was found in the existing suite either.

## What the red team got wrong along the way

- Its first cut-index tests were too weak: a real bug mutant in `frontier/mixed.mjs` (the right-hand class representative never learns its sign) survived, because random geometries rarely contain nested visibility windows. A nested-geometry generator fixed that; figures above are for the repaired harness. **Suggestion for the lead:** add nested geometries with few pins to any random cut-index test.
- One equivalent mutant was not proved redundant: the outermost-pair radius test in `mixedIndex`. Worth a look as a possible simplification.

## Not verified

- Fixed-sign optima above 16,385 marks and `shortestMixed` above 22 panels are compared only between Codex's own solvers.
- Infeasible verdicts of the mixed solvers above 200 panels.
- Wall-clock time, memory, the Lean proofs, papers, demos and release tooling were out of scope here (see the [Lean audit](lean.md)).
- The oracle shares the stated model with every other oracle. If that model is not the intended one, no test here would notice.
