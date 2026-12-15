---
type: github.com/holaxis-ai/superbee-plugins/deep-research/Research Source
title: Lean source for the finite offset argument
citation: >-
  SharedOffset.lean, SHA-256
  b5375195296c1baa8e7f7039bcd76e6c863cb9cd9327f1cf107db7458a475ac1
inspection_state: inspected
representation: Lean source and local replay
generated:
  by: openai/codex
  at: '2026-12-15T15:04:39.896Z'
superbee_updated_by: openai/codex
---
# Identity and scope

Lean 4.19.0 with [Mathlib at c44e0c8ee63ca166450922a373c7409c5d26b00b](https://github.com/leanprover-community/mathlib4/blob/c44e0c8ee63ca166450922a373c7409c5d26b00b/Mathlib/Algebra/Order/BigOperators/Group/Finset.lean#L491-L496). Extract the following code including its final newline to SharedOffset.lean. SHA-256 `b5375195296c1baa8e7f7039bcd76e6c863cb9cd9327f1cf107db7458a475ac1`.

```lean
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset

namespace SharedOffset

/-- Only a total charge bound is needed. The offset set can be any nonempty finite set. -/
theorem choose {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (score : ι → ℕ) (cap : ℕ) (h : ∑ i ∈ s, score i ≤ cap) :
    ∃ i ∈ s, s.card * score i ≤ cap := by
  apply Finset.exists_le_of_sum_le (f := fun i => s.card * score i) (g := fun _ => cap) hs
  rw [← Finset.mul_sum, Finset.sum_const, nsmul_eq_mul]
  exact Nat.mul_le_mul_left s.card h

/-- Scores 3 and 1 arise from periods 2 and 3, zero phases, and stride 2. -/
theorem zero_fails : 3 + 1 ≤ (5 : ℕ) ∧ ¬ (2 * 3 ≤ (5 : ℕ)) ∧ 2 * 1 ≤ (5 : ℕ) := by
  decide

#print axioms choose
#print axioms zero_fails
end SharedOffset
```

# Inspection and access

Ran `lean SharedOffset.lean` with the pinned Mathlib environment. The first lemma uses the additive form of the library comparison principle.

# Limits

The file proves the selection inequality under a total bound. It does not verify the Python loop or derive that total bound for a particular compiler.
