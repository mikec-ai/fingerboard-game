import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-! Simultaneous selection for a countable list of exponents.
Using every integer radius simplifies the budget to a telescoping sum. -/
namespace Crease.Transfer
open Filter Finset

theorem summable_grid (A size : ℕ → ℕ)
    (h : ∀ᶠ n : ℕ in atTop, (size n:ℝ) ≤ (n:ℝ)^4) :
    ∃ cut : ℕ → ℕ, (∀ l, A l ≤ cut l) ∧ ∀ t : Finset (ℕ × ℕ × ℕ),
      (∀ p ∈ t, cut p.1 ≤ p.2.1 ∧ p.2.2 < size p.2.1) →
      ∑ p ∈ t, 2 * (p.2.1:ℝ)^(-(7:ℝ)) < 1 := by
  obtain ⟨B,hB⟩ := eventually_atTop.1 h
  refine ⟨fun l => max (max (A l) (l+1)) (max B 8), fun l => by simp, ?_⟩
  intro t ht
  simp only [max_le_iff] at ht
  obtain ⟨N,C⟩ := (t.image (fun p => p.2.1)).exists_nat_subset_range
  let f := fun n : ℕ => -4 / (n:ℝ)
  let R := Ico (max B 8) (max B 8 + N)
  have cover : ∀ p ∈ t, p.2.1 ∈ R := by
    intro p hp
    exact mem_Ico.mpr ⟨max_le (ht p hp).1.2.1 (ht p hp).1.2.2,
      lt_of_lt_of_le (mem_range.mp (C (mem_image_of_mem _ hp))) (Nat.le_add_left _ _)⟩
  rw [← sum_fiberwise_of_maps_to (g := fun p => p.2.1) cover]
  refine lt_of_le_of_lt (b := ∑ n ∈ R, (f (n+1) - f n)) (sum_le_sum ?_) ?_
  · intro n hn
    have big := (mem_Ico.mp hn).1
    have hn' : (1:ℝ) ≤ n := by exact_mod_cast (show 1 ≤ n by omega)
    have pos : (0:ℝ) < n := zero_lt_one.trans_le hn'
    let fiber := t.filter (fun p => p.2.1 = n)
    have card : fiber.card ≤ n * size n := by
      rw [show n * size n = (range n ×ˢ range (size n)).card by simp]
      refine card_le_card_of_injOn (fun p => (p.1,p.2.2)) ?_ ?_
      · intro p hp
        obtain ⟨pt,eq⟩ := mem_filter.mp hp
        have info := ht p pt
        rw [eq] at info
        exact mem_product.mpr ⟨mem_range.mpr info.1.1.2,mem_range.mpr info.2⟩
      · intro p hp q hq e
        exact Prod.ext (congrArg (fun a : ℕ × ℕ => a.1) e)
          (Prod.ext ((mem_filter.mp hp).2.trans (mem_filter.mp hq).2.symm) (by have fix := congrArg (fun a : ℕ × ℕ => a.2) e; exact fix))
    have bound : (fiber.card:ℝ) ≤ (n:ℝ) * (n:ℝ)^4 := by
      apply le_trans (b := (n:ℝ) * size n) (by exact_mod_cast card)
      exact mul_le_mul_of_nonneg_left (hB n (by omega)) pos.le
    calc
      _ = ∑ _ ∈ fiber, 2 * (n:ℝ)^(-(7:ℝ)) := sum_congr rfl fun p hp => by
        rw [(mem_filter.mp hp).2]
      _ ≤ ((n:ℝ) * (n:ℝ)^4) * (2 * (n:ℝ)^(-(7:ℝ))) := by
        rw [sum_const,nsmul_eq_mul]
        exact mul_le_mul_of_nonneg_right bound (by positivity)
      _ = 2 / (n:ℝ)^2 := by
        rw [Real.rpow_neg pos.le, show (7:ℝ) = ↑(7:ℕ) by norm_num, Real.rpow_natCast]
        field_simp
        ring
      _ ≤ f (n+1) - f n := by
        simp only [f,Nat.cast_add,Nat.cast_one]
        rw [div_sub_div _ _ (by positivity) pos.ne',div_le_div_iff₀ (by positivity) (by positivity)]
        nlinarith [mul_le_mul_of_nonneg_left hn' pos.le]
  · rw [show R = Ico (max B 8) (max B 8 + N) from rfl, sum_Ico_sub f (Nat.le_add_right _ _)]
    have z : f (max B 8 + N) ≤ 0 := div_nonpos_of_nonpos_of_nonneg (by norm_num) (by positivity)
    have g : (4:ℝ) < ↑(max B 8) := by exact_mod_cast (show 4 < max B 8 by omega)
    have small : -1 < f (max B 8) := (lt_div_iff₀ (by linarith : (0:ℝ) < ↑(max B 8))).mpr
      (by linarith)
    linarith
#print axioms summable_grid
end Crease.Transfer
