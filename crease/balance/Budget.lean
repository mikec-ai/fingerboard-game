import Rating

/-! Exact arithmetic for a proposed rational rating R = p/q.
Signed intermediates retain all deficits, including those below zero. -/
namespace Crease.Balance

def pairBudget (M d p q : ℕ) : Prop :=
  ((p:ℤ) + q) * ((M:ℤ) - d + 1) ≤ ((p:ℤ) - q) * (((d:ℤ) - 1) * M)

def tripleBudget (v w p q : ℕ) : Prop :=
  (q:ℤ) * w ≤ (p:ℤ) * ((((w:ℤ) - 2*v).natAbs:ℤ) - 2)

private theorem pair_cast (M d p q : ℕ) (hq : 0 < q) :
    pairBudget M d p q ↔ pairCost M d ((p:ℝ) / q) := by
  have positive : 0 < (q:ℝ) := by exact_mod_cast hq
  rw [pairBudget, pairCost, div_add_one positive.ne', div_sub_one positive.ne',
    div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_div_iff_of_pos_right positive]
  norm_cast

private theorem triple_cast (v w p q : ℕ) (hq : 0 < q) :
    tripleBudget v w p q ↔ tripleCost v w ((p:ℝ) / q) := by
  have positive : 0 < (q:ℝ) := by exact_mod_cast hq
  rw [tripleBudget, Int.natCast_natAbs, tripleCost, div_mul_eq_mul_div, le_div_iff₀ positive, mul_comm (w:ℝ)]
  norm_cast

def budgetRule (m : Mask) (p q : ℕ) : Prop :=
  0 < q ∧ q ≤ p ∧
  (∀ i j : Fin m.K, 0 < gap m i j → pairBudget m.M (gap m i j) p q) ∧
  (∀ i j k : Fin m.K, 0 < gap m i j → gap m i j < gap m i k →
    tripleBudget (gap m i j) (gap m i k) p q)

private instance decidableBudget (m : Mask) (p q : ℕ) : Decidable (budgetRule m p q) := by
  unfold budgetRule pairBudget tripleBudget
  infer_instance

/-- Reject undefined fractions and ratios below one. -/
def budget (m : Mask) (p q : ℕ) : Bool := decide (budgetRule m p q)

theorem budget_iff (m : Mask) (p q : ℕ) (hq : 0 < q) (hp : q ≤ p) :
    budget m p q = true ↔ rating m ((p:ℝ) / q) := by
  rw [budget, decide_eq_true_eq]
  simp only [budgetRule, rating, hq, hp, true_and, pair_cast _ _ p q hq, triple_cast _ _ p q hq]

#print axioms budget_iff
end Crease.Balance
