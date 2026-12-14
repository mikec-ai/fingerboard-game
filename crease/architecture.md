---
type: Project Plan
title: Crease · Architecture review
generated:
  by: openai/codex
  at: '2026-12-14T01:06:41.579Z'
superbee_updated_by: openai/codex
---
# Architecture review

[Atlas](atlas.md) · [Milestone](foundation.md) · [Grooming](grooming.md)

## At each handoff

The architecture owner checks what the studies actually share. Name the model, identity of a state, valid moves, objective and verification path before reusing logic. Assign one owner per shared file. Extract only a repeated responsibility with a direct test. Keep the reference search and verifier free of planner dependencies. Report evidence and unresolved decisions to the lead for one integrated sync.

## 14 December 2026 · Reproducible inputs

Five loops across the census, capacity probe, spacing probe and shared-cache tests generated the same M/V words using two different binary encodings. They now use lazy iterators in `crease/patterns.mjs`. Single-length streams preserve per-length setup. A second iterator visits increasing lengths, with M first at each branch. Each study still chooses its own bound. Neither solver decisions nor expected results enter the shared code. The oracle and Lean comparison retain their independent enumeration.

Tested against source based on `b0244b6` with `npm run test:crease`. Type checking and 21 tests passed. The new tests check alphabet, strict ordering, cardinality at each length through 12, invalid bounds and lazy access at 64. The frozen 8,190-strip census and 90,114 opening checks reproduced SHA-256 `f0601f584b3625795e6aa15be12f72eae502308968f3ff45e58730938b214a0d`. Streaming allows a prefix at 64. Exhaustive work remains exponential.

## Next checks

- Implemented in 19aefbe. The Chromium test compares the viewer’s evidence text against the frozen totals. This avoids bundling study data but couples the test to visible wording. If more studies appear, generate a compact summary at build time instead.
- Keep capped folds separate from the A1 planner. Identical surviving intervals can carry different bend loads. Share a program format only after specifying how a verifier identifies the model and its cap.
