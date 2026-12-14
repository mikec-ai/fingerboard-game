---
type: Research Note
title: Study 020 · Auditing Lean proof boundaries
generated:
  by: openai/codex
  at: '2026-12-14T19:44:32.350Z'
superbee_updated_by: openai/codex
---
# Study 020 · Which declarations actually passed?

14 December 2026 · Architecture steward · [Study 019](../study-019.md) · [Source claim](../signals/next/source-rate.md) · [Independent hand review](../claude/entropy-referee.md)

**First finite audit passed.** The new theorems about the carried rule use the existing reset semantics without duplicating the solver or inheriting a strict assumption. The probability library is a separate dependency so that the finite construction can be checked with Std alone.

## What is shared

`Carried20.lean` uses Study 019's `Printed` predicate. Each phase must avoid off-strip bends. Every paid turn needs at least one straight crossing. It may also touch an old tip. The direct correction supplies a stricter program where convenient. The theorem on arbitrary programs still concerns the carried minimum. `Offer` links the claimed price to a program and its effect on previously correct sites. The code-based estimate in `Upper20.lean` is quantified over sequences and fixed finite codes, so it can be proved without any Mathlib hypothesis.

The driver in `crease/entropy/verify.py` reuses 019's pinned source loader, dependency-order compiler, explicit axiom checks and kernel replay. It verifies the earlier driver and the 66 dependency modules against digests from 0db6b73. It reads top-level Study 020 Lean sources into a fresh directory, excluding local build products. `--mathlib` adds modules from the separate mathlib subdirectory with the checkout at c44e0c8ee63ca166450922a373c7409c5d26b00b and import paths from Lake. The external library build is trusted. The clean Init+Std replay covers the finite declarations. Combined mode replays the Mathlib-dependent declarations separately against an isolated base. The axiom walk also inspects every safe declaration contributed by the project, including definitions unused by the named theorems. Use `--require` for the theorem names relevant to the claim.

## Controls

- A synthetic cold build containing one new Std theorem and one Mathlib-dependent theorem passed using Lean 4.19.0. Replacing the required name with a nonexistent local theorem in the generated audit caused rejection.
- A deliberate unused Mathlib-layer definition `def unusedLeak : False := sorryAx False true` leaves the existing theorem reports intact. The combined walk nevertheless found `sorryAx` and the validator rejected it. This control injected the bad definition directly into an isolated module to test the audit even if the compiler warning had been ignored.
- `Cover20.lean` counts offset, front and back margins, tail and the first six blocks of each half-row, charging repeated writes too. The integrated interface uses the allowance 30n after multiplying by L². The proof's intermediate estimates actually sum to at most 5n. An independent check marked retained blocks directly and tested all 480 choices with k = 1…4, L = 2…5, g = 0…2, N = (g+1)L² or that value plus two, every offset and tail 0 or 6kL²−1. All 4,516,320 positions were covered, and the stronger size check held. Dropping the sixth initial block misses site 6 at n=120, k=1, L=2, g=o=0.
- `PriceSum20.lean` uses the same `laneTotal` as `best_offset`. The affine aggregation pays three overhead units per block plus at most one more in total after normalization, provided k(2·size+30) ≤ L. Both `cover` and `sum_fees` check locally with propext and Quot.sound only.

## Commands

Use Lean 4.19.0 on PATH. Choose a new output directory. The generated audit, source digests and log accompany the compiled imports.

```sh
python3 -B crease/entropy/verify.py --output /tmp/first-std \
  --require Crease.Entropy.sliding --require Crease.Entropy.count_cheap \
  --require Crease.Entropy.prepend_le
```

For the combined build, use a fresh directory and add `--mathlib /path/to/built/mathlib4` plus required probability theorem names. A successful Std check alone cannot certify the almost-sure limit.


## First cold audit

In the 14 December working snapshot on 0db6b73, the driver rebuilt 66 pinned modules and 27 new Std modules. The command above also used `--jobs 2`, `--require Crease.Entropy.cover` and `--require Crease.Entropy.sum_fees`. The generated `audit.json` digest was `90117430b25de325eb43b9d5025dc7f69bc7249044a931a00ac16d5140435d0b`. All 284 explicit reports passed. A fresh Lean kernel environment replayed 3,060 safe declarations, omitting 799 compiler-generated entries. All 2,333 theorems were present, including 633 from the new modules. The combined walk used only propext, Classical.choice and Quot.sound. The two arithmetic lemmas need only propext and Quot.sound. Changes to the earlier verifier, packet and a reset proof each correctly failed a digest check in a scratch copy.

This snapshot predates `Primitive20.lean` and `Productive20.lean`. The 27 new source digests matched the checkout immediately after the run. Consult the lead's integrated audit for subsequent modules and the probability layer.

## Can the minimum include turns with no crossing?

**Yes.** In `Productive20.lean` the theorem `Crease.Entropy.productive_program` replaces every whole-side program by a productive one. Its cost is no larger. It has identical output for every starting memory, including when the output is only partially marked. Legality agrees for every strip size. The derived theorems `printed_iff_legal` and `turns_le_iff_legal` remove the productivity premise from both the attainable-word criterion and the minimum characterization.

The proof classifies each unit edge by whether it has an endpoint strictly left of the current hinge. When no straight material vertex crosses the axis, two neighboring edges always agree, even if their common point is a tip. Thus the operation either fixes the strip or reflects it as a whole. In the latter case, transport every later axis through the coordinate change and toggle both its moving side and sense. A complete reset ends the need for that coordinate change.

A three-turn control starts at hinge 2, reflects the whole folded frame at 2, then turns at 1. Simply deleting the reflection leaves site 3 blank. Moving the last axis to 3 and reversing the side while keeping the old sense gives the wrong sign. Transforming all three fields works. The axiom-free `reflection_control` records these outcomes.

This module compiled against the first cold audit's imports. Its three general results use exactly the three standard axioms. Add `--require Crease.Entropy.turns_le_iff_legal` for the integrated build. The argument concerns free complete resets, signed integer whole-side motion and old tips on hinges. It makes no transfer claim to selected-layer, limited-thickness or partial-rewind semantics.


## Second replay for the probability layer

The initial finite pass still imports only Init and Std into the replay environment. When `--mathlib` is present, the verifier now obtains the exact direct external imports from the local modules' compiled headers. The second base loads those Mathlib modules and their normal transitive dependencies alongside Init and Std. A project module already present in that base causes rejection. Lean replays the finite declarations from their proof terms in this base, then replays the safe local declarations that rely on Mathlib. Every name in the separate axiom walk must now be present. Unexpected external roots, duplicate local names in the extension, local axioms, missing declarations and incomplete audit output all fail the run.

The JSON totals for replayed declarations, theorems and omitted compiler entries count each project item once across both layers. The `mathlibRoots`, `mathlibReplayed020`, `mathlibOmitted020` and `mathlibTheorems020` fields identify the increment. A fresh kernel environment and a second implementation of the kernel are distinct checks. Here both passes use Lean 4.19.0 and trust the externally built library. Neither external Mathlib proofs nor generated unsafe code are replayed.

**Development checks.** A mixed rehearsal used the compiled 95 finite modules and four actual project modules, `Source20`, `Speed20`, `Sliding20` and `ConverseKraft`. Fourteen direct Mathlib imports sufficed. The finite replay checked 3,120 safe declarations including 2,383 theorems. The math layer added 44 safe declarations including 32 theorems. The axiom union remained propext, Classical.choice and Quot.sound. This check used already compiled project modules. It is separate from the release rebuild and covers only the four named probability modules.

For a negative control, a scratch copy deliberately omitted `Crease.Entropy.speed` from the map sent to the kernel while retaining it in the independent name list and axiom walk. Both axiom reports stayed within policy, but the final presence check rejected the missing declaration. The control reused the checked finite imports to isolate that test.
