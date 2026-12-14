---
type: Project Plan
title: Study 012 · Conditional triangular phase cost
generated:
  by: openai/codex
  at: '2026-12-14T03:49:48.867Z'
superbee_updated_by: openai/codex
---
# Study 012 · Conditional triangular phase cost

[Study](../study-012.md) · [Separate budget theorem](proof.md) · 14 December 2026

**Machine-checked arithmetic, conditional on the phase model.** For a phase costing k ≥ 1 that changes the number of wrong marks from L to M, let d be its positive net reduction, or zero when the count stalls or rises. Assume d ≤ 2^(k−1) and d ≤ M+1. The Lean relation `Run L R c` concatenates such phases and adds their costs. Under exactly these assumptions, `Crease.Potential.lower` proves that every run from 2^m−1 wrong marks to zero costs at least m(m+1)/2. The result includes m = 0. The second inequality is essential. With only the capacity condition, seven marks could disappear in one four-fold phase, below the claimed six.

## A short argument without fractions

Scale the weight of index i in the band 2^s ≤ i < 2^(s+1) to (s+1)·2^(K−s) for s ≤ K. Above the last band keep the weight constant. K can be chosen after the run, for example m plus the total cost. This avoids placing any bound on intermediate counts.

A positive reduction d removes the window of weights on [M+1,M+d+1). The cover assumption lets us slide the window left to [d,2d) without reducing its sum. Write A(d) for this new sum. Advancing d by one removes weight W(d) and adds W(2d)+W(2d+1). The latter pair always weighs at least W(d), including after saturation. Thus A(d) ≤ A(2^(k−1)) = k·2^K. Summing the phase bounds and cancelling the common factor gives the result.

* `sharp` constructs an abstract chain attaining the bound, removing one complete band at a time. From seven marks, the counts go 7 → 3 → 1 → 0 with costs 3, 2, 1.
* `at_least` also applies to any initial count at least 2^m−1. `partial_band` adds r(m+1)/2^m to the triangular lower bound when at least r further marks are present and 0 ≤ r ≤ 2^m. It keeps the fractional term by multiplying through by 2^m.

## Reproduction and remaining obligation

Standalone supplement `Potential.lean`, SHA-256 `42070f2d6617e8be6037a3637702500df9ee16c39498b6dd03ad011961a64987`. Run `lean Potential.lean` with Lean 4.19.0 and Std. All 13 printed theorems report only propext and Quot.sound. No project imports are needed. The geometric task remains to prove the two inequalities for every admissible phase and an actual construction attaining the cost. Abstract sharpness alone does not establish geometric feasibility.
