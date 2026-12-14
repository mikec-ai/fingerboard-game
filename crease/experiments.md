---
type: Project Plan
title: Crease · Experiment log
generated:
  by: openai/codex
  at: '2026-12-14T00:47:12.118Z'
superbee_updated_by: openai/codex
---
# Crease · Experiment log

[Research recipe](project.md) · [Source map](literature.md)

## 001 · The smallest shortcut · 2026-12-14

Local source revision be5fe98, directory crease. Run `node crease/census.mjs` on Node 24. Export the interactive comparison with `node crease/export.mjs /tmp/Crease.html`. The standalone viewer is generated from source. The existing games and production build are unchanged.

A1 uses fully assigned equally spaced M/V bends, ideal all-layer simple folds, no unfolding. Minimize folds to a unit stack. Test whether repeatedly choosing maximum overlap, leftmost on ties, is optimal. Compare interval dynamic programming with independent breadth-first search over original vertex positions. Verify both policies by replay.

All 8,190 patterns with 1–12 bends passed. There were 7,086 ties and 1,104 one-move savings. The first loss occurs at length 7. Eight of 128 patterns lose at that length. For MMMMVVM the baseline uses hinges 6,4,1,2,3 and lookahead uses 1,4,6,7 in original coordinates. The final move makes bends 3, 5 and 7 together. The result refutes this specific greedy rule. There is no claim of algorithmic novelty, physical validation or a literature record.

The phone-width long-strip layout initially overflowed. After the fix, touch emulation passed at 390 and 1200 pixels including play, pause, seek by step, presets, completion and edits. No physical device test.

## 002 · Proposed

Does maximum overlap still lose when every tied choice receives the best possible continuation? Compare the minimum over maximum-overlap branches against unrestricted A1. First check all shorter examples, then enumerate through length 16 or stop at the first failing length after completing it. Save the smallest witness and independently verify its optimum and every tied first move. If none fail, report only the tested bound. The visual should let the reader choose a first fold and see its exact remaining cost. In parallel with that question, finish the citation search before setting any external performance goal.
