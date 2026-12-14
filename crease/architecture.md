---
type: Project Plan
title: Crease · Architecture review
generated:
  by: openai/codex
  at: '2026-12-14T02:39:52.781Z'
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

## 009 · Reuse the computed representation

[Study](study-009.md) · [Release](009/architecture.md) · [Dyadic proof review](009/dyadic.md) · [Cut index](009/cuts.md)

- `lab/limits.mjs` prepares directed reaches for fixed signs, using `mixed/linear.ts` for palindrome lengths of gaps. The rolling sign windows pass tests at and across bit boundaries. Both `lab/assigned.mjs` and `lab/cuts.mjs` use it. The vertex oracle and reference optimizer stay independent.
- `lab/dyadic.mjs` handles one-shot and repeated queries. Reconstruction consumes the same saved decisions. The transient sweep rolls back updates. The online version uses `lab/persistent.mjs` for path copying. Single-threshold planning shares the deepest light jumps.
- `mixed/partition.ts` gives the root and parity per mark. Counts, pin edits, minimum peak and cheapest assignment share that representation. A fixed assignment and an unassigned geometry allow different queries. A universal planner class would hide these preconditions.
- `lab/check.mjs` runs a quick or full audit. The three portable pages, three PDFs, log and report are built from the exported source by one command. Keep timed runs separate from ordinary code tests.

## 010 · Share only the cut contract and the independent census

[Study](study-010.md) · [Release](010/architecture.md) · [Checks](010/oracle.md)

- `lab/windows.mjs` prepares a shared query interface from the largest impossible start at each right boundary. Study 009 computes this from fixed signs. Study 010 builds it from visible sections. The baseline computes it with repeated fresh decisions. Independent tests bypass this interface when computing expected answers.
- `lab/vertex-masks.mjs` batches complete words at original vertices across both test suites. It imports no planner, geometry or price logic. `frontier/challenge.mjs` automatically trims failures and preserves the type of discrepancy.
- `frontier/mixed.mjs` owns the visibility scan and merging. `frontier/rank.mjs` adds optional counts, costs and ties with one shared minimizing gap from `frontier/rmq.mjs`. Keep the fast default free of pricing allocations. Reusing the whole-strip parity forest after cutting would preserve invalid relations. The preflight note gives a counterexample.
- A selected revision with Study 010 supplies four viewers and four papers. The driver distinguishes missing files from a historical checkout. Separate TeX output paths protect the two sources called paper.tex. The 2,187-state editor audit is part of a full release. The older 15-row timing preflight was superseded by 18 inputs and three methods.
