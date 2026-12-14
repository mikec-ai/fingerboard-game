import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Tactic.FieldSimp

/-! Uniform cell Fourier transforms and exact subdivision. -/
namespace Crease.Balance

noncomputable def phase (Q a : ℕ) (x : ℝ) : ℂ :=
  Complex.exp (((-(2 * Real.pi) * ((a : ℝ) / (Q:ℝ)) * x : ℝ) : ℂ) * Complex.I)

noncomputable def kernel (Q : ℕ) (x : ℝ) : ℂ :=
  if x = 0 then 1 else (phase Q 1 x - 1) /
    (((-(2 * Real.pi) * (1 / (Q:ℝ)) * x : ℝ) : ℂ) * Complex.I)

noncomputable def cell (Q a : ℕ) (x : ℝ) := phase Q a x * kernel Q x

private noncomputable def step (Q : ℕ) (x : ℝ) : ℂ :=
  (((-(2 * Real.pi) * (1 / (Q:ℝ)) * x : ℝ) : ℂ) * Complex.I)

private theorem difference {x : ℝ} (hx : x ≠ 0) (Q a : ℕ) :
    cell Q a x = (phase Q (a+1) x - phase Q a x) / step Q x := by
  have next : phase Q (a+1) x = phase Q a x * phase Q 1 x := by
    unfold phase
    rw [Nat.cast_add, add_div, mul_add, add_mul, Complex.ofReal_add, add_mul,
        Complex.exp_add]
  rw [cell, kernel, if_neg hx, next, ← mul_div_assoc, mul_sub, mul_one]
  rfl

private theorem scaled_phase {P M : ℕ} [NeZero M] (a : ℕ) (x : ℝ) :
    phase (P*M) (a*M) x = phase P a x := by
  unfold phase
  rw [Nat.cast_mul, Nat.cast_mul, mul_div_mul_right _ _ (Nat.cast_ne_zero.mpr (NeZero.ne M))]

private theorem scaled_step {P M : ℕ} [NeZero P] [NeZero M] (x : ℝ) :
    step (P*M) x * M = step P x := by
  have pm : (1 : ℝ) / ((P*M : ℕ):ℝ) * M = 1 / P := by
    have hp : (P:ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne P)
    have hm : (M:ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne M)
    rw [Nat.cast_mul]
    field_simp
    exact mul_comm _ _
  unfold step
  rw [← Complex.ofReal_natCast M, mul_right_comm _ Complex.I, ← Complex.ofReal_mul,
      mul_right_comm _ x, mul_assoc (-(2 * Real.pi)), pm]

/-- The average of the M child coefficients is exactly the parent
coefficient, including frequencies where the geometric series collapses. -/
theorem split_cell {P M : ℕ} [NeZero P] [NeZero M] (a : ℕ) (x : ℝ) :
    (∑ b : Fin M, cell (P*M) (a*M+b.val) x) / (M:ℂ) = cell P a x := by
  by_cases hx : x = 0
  · subst x
    simp [cell, phase, kernel, nsmul_eq_mul, NeZero.ne M]
  rw [Fin.sum_univ_eq_sum_range (fun b => cell (P*M) (a*M+b) x)]
  simp only [difference hx, Nat.add_assoc]
  rw [← Finset.sum_div, Finset.sum_range_sub (fun i => phase (P*M) (a*M+i) x),
      Nat.add_zero, ← Nat.succ_mul, scaled_phase, scaled_phase, div_div, scaled_step]

#print axioms split_cell
end Crease.Balance
