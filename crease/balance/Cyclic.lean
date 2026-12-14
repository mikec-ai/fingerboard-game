import Mathlib.Data.Real.Basic
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Algebra.Ring.Periodic
import Mathlib.Data.Fintype.BigOperators

/-!
For a fixed parent the reference distribution averages all M children.
The competing distribution averages a list of K digits after one cyclic
shift. For each individual digit, running through all shifts is a
permutation of the children. Hence the signed discrepancy for a probe
averages to zero, even if some of the K digits are repeated.
-/

namespace Crease.Balance

variable {N M K : ℕ} [NeZero M] [NeZero K]
  (digit : Fin K → Fin M) (probe : Fin N → Fin M → Bool → ℝ → ℝ)

/-- The change for one parent, before weighting by its mass. -/
noncomputable def delta (i : Fin N) (j : Fin M) (b : Bool) (x : ℝ) : ℝ :=
  (∑ k, probe i (digit k + j) b x) / K - (∑ a, probe i a b x) / M

private theorem mean_bound {n : ℕ} [NeZero n] (f : Fin n → ℝ) {B : ℝ}
    (h : ∀ i, |f i| ≤ B) : |(∑ i, f i) / n| ≤ B := by
  have hn : 0 < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (NeZero.ne n))
  rw [abs_div, abs_of_pos hn, div_le_iff₀ hn]
  calc
    _ ≤ ∑ i, |f i| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _ : Fin n, B := Finset.sum_le_sum (fun i _ => h i)
    _ = _ := by rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_comm]

theorem delta_bound (bound : ∀ i a b x, |probe i a b x| ≤ 1) :
    ∀ i j b x, |delta digit probe i j b x| ≤ 2 := by
  intro i j b x
  rw [delta, ← one_add_one_eq_two]
  exact (abs_sub _ _).trans (add_le_add
    (mean_bound _ (fun k => bound i (digit k + j) b x))
    (mean_bound _ (fun a => bound i a b x)))

theorem delta_zero : ∀ i b x, ∑ j, delta digit probe i j b x = 0 := by
  intro i b x
  have perm (k : Fin K) :
      ∑ j, probe i (digit k + j) b x = ∑ a, probe i a b x :=
    Fintype.sum_equiv (Equiv.addLeft (digit k)) _ _ (fun _ => rfl)
  unfold delta
  rw [Finset.sum_sub_distrib, ← Finset.sum_div, Finset.sum_comm]
  simp only [perm, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  rw [mul_div_cancel_left₀ _ (Nat.cast_ne_zero.mpr (NeZero.ne K)),
      mul_div_cancel₀ _ (Nat.cast_ne_zero.mpr (NeZero.ne M)), sub_self]

omit [NeZero M] [NeZero K] in
theorem delta_period {Q : ℝ} (period : ∀ i a b, Function.Periodic (probe i a b) Q) :
    ∀ i j b, Function.Periodic (delta digit probe i j b) Q := by
  intro i j b x
  simp only [delta, fun a => period i a b x]

theorem delta_lip {C : ℝ}
    (lip : ∀ i a b x y, |probe i a b x - probe i a b y| ≤ C * |x - y|) :
    ∀ i j b x y, |delta digit probe i j b x - delta digit probe i j b y| ≤
      2 * C * |x - y| := by
  intro i j b x y
  unfold delta
  rw [sub_sub_sub_comm, ← sub_div, ← sub_div, ← Finset.sum_sub_distrib,
      ← Finset.sum_sub_distrib, mul_assoc, two_mul]
  exact (abs_sub _ _).trans (add_le_add
    (mean_bound _ (fun k => lip i (digit k + j) b x y))
    (mean_bound _ (fun a => lip i a b x y)))

#print axioms delta_bound
#print axioms delta_zero
#print axioms delta_period
#print axioms delta_lip

end Crease.Balance
