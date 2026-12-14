import Mathlib.Data.Real.Archimedean
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Strict convexity for weighted averages of real words on a common sphere. -/
namespace Weights
open Finset
variable {ι : Type} [Fintype ι] {n : ℕ}

noncomputable def err (t : ι → ℝ) (z : ℝ) (x : ι → ℝ) : ℝ :=
  z - ∑ i, t i * x i

theorem variance (t : ι → ℝ) (ht : ∑ i, t i = 1)
    (z : ℝ) (x : ι → ℝ) (he : err t z x = 0) :
    ∑ i, t i * (x i - z)^2 = (∑ i, t i * (x i)^2) - z^2 := by
  have hz := sub_eq_zero.mp he
  calc
    _ = ∑ i, (t i * (x i)^2 - t i * x i * (2*z) + t i * z^2) := by
      apply Finset.sum_congr rfl
      intro i _
      ring
    _ = _ := by
      rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_mul,
          ← Finset.sum_mul, ht, ← hz]
      ring

theorem sphere (t : ι → ℝ) (hp : ∀ i, 0 < t i) (ht : ∑ i, t i = 1)
    (z : Fin n → ℝ) (x : ι → Fin n → ℝ)
    (hr : ∀ i, ∑ j, (x i j)^2 = ∑ j, (z j)^2)
    (he : ∀ j, err t (z j) (fun i => x i j) = 0) : ∀ i, x i = z := by
  have h0 : ∑ j, ∑ i, t i * (x i j - z j)^2 = 0 := by
    calc
      _ = ∑ j, ((∑ i, t i * (x i j)^2) - (z j)^2) :=
        sum_congr rfl (fun j _ => variance t ht (z j) (fun i => x i j) (he j))
      _ = _ := by
        rw [sum_sub_distrib, sum_comm]
        simp_rw [← mul_sum, hr]
        rw [← sum_mul, ht, one_mul, sub_self]
  intro i
  funext j
  have hpos (j : Fin n) (i : ι) : 0 ≤ t i * (x i j - z j)^2 :=
    mul_nonneg (hp i).le (sq_nonneg _)
  have hz := (sum_eq_zero_iff_of_nonneg (fun k _ => sum_nonneg
    (fun l _ => hpos k l))).mp h0 j (mem_univ _)
  have hf := (sum_eq_zero_iff_of_nonneg (fun l _ => hpos j l)).mp hz i (mem_univ _)
  by_contra h
  exact (mul_pos (hp i) (sq_pos_of_ne_zero (sub_ne_zero.mpr h))).ne' hf

noncomputable def dot (p : Fin n → ℕ) (x : Fin n → ℝ) : ℝ :=
  ∑ j, (p j : ℝ) * x j

theorem dot_err (t : ι → ℝ) (p : Fin n → ℕ)
    (z : Fin n → ℝ) (x : ι → Fin n → ℝ) :
    err t (dot p z) (fun i => dot p (x i)) =
    dot p (fun j => err t (z j) (fun i => x i j)) := by
  unfold err dot
  simp_rw [mul_sub, sum_sub_distrib, mul_sum]
  congr 1
  rw [sum_comm]
  apply sum_congr rfl
  intro j _
  apply sum_congr rfl
  intro i _
  ring

theorem err_affine (t : ι → ℝ) (ht : ∑ i, t i = 1) (z : ℝ) (x : ι → ℝ) (m c : ℝ) :
    err t (m*z+c) (fun i => m*x i+c) = m * err t z x := by
  unfold err
  simp_rw [mul_add, sum_add_distrib, ← sum_mul, ht, one_mul, mul_sub, mul_sum]
  rw [add_sub_add_right_eq_sub]
  congr 1
  apply sum_congr rfl
  intro i _
  ring

#print axioms variance
#print axioms sphere
#print axioms dot_err
#print axioms err_affine
end Weights
