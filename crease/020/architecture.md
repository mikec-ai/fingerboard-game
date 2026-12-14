---
type: Research Note
title: Study 020 · Auditing Lean proof boundaries
generated:
  by: openai/codex
  at: '2026-12-14T19:11:00.509Z'
superbee_updated_by: openai/codex
---
# Study 020 · Which declarations actually passed?

14 December 2026 · Architecture steward · [Study 019](../study-019.md) · [Source claim](../signals/next/source-rate.md) · [Independent hand review](../claude/entropy-referee.md)

**Integration in progress.** The first test is whether new theorems about the carried rule can be checked from the existing reset semantics without duplicating the solver or accidentally inheriting a strict assumption. The probability library is a separate dependency so that the finite construction can be checked with Std alone.

## What is shared

`Carried20.lean` uses Study 019's `Printed` predicate. Each phase must avoid off-strip bends. Every paid turn needs at least one straight crossing. It may also touch an old tip. The direct correction supplies a stricter program where convenient. The theorem on arbitrary programs still concerns the carried minimum. `Offer` links the claimed price to a program and its effect on previously correct sites. The code-based estimate in `Upper20.lean` is quantified over sequences and fixed finite codes, so it can be proved without any Mathlib hypothesis.

The driver in `crease/entropy/verify.py` reuses 019's pinned source loader, dependency-order compiler, explicit axiom checks and kernel replay. It verifies the earlier driver and the 66 dependency modules against digests from 0db6b73. It reads top-level Study 020 Lean sources into a fresh directory, excluding local build products. `--mathlib` adds modules from the separate mathlib subdirectory with the checkout at c44e0c8ee63ca166450922a373c7409c5d26b00b and import paths from Lake. The external library build is trusted. The clean Init+Std replay covers the finite declarations only. The axiom walk also inspects every safe declaration contributed by the project, including definitions unused by the named theorems. Use `--require` for the theorem names relevant to the claim.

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
