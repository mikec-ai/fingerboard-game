import Valuation
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.BigOperators

/-! Explicit finite sizes for the paired rank obstruction. -/
namespace Crease.Transfer
open Finset
noncomputable section

private theorem sparse_width {p n : ℕ} {I : Type*} [Fintype I] (hp : 0 < p) (pos : I → ℕ)
    (inj : Function.Injective pos) (width : ∀ j, pos j < n)
    (x : I → Fin p) : ∑ j, (x j).val * p ^ pos j < p ^ n := by
  have subset : univ.image pos ⊆ range n := by
    intro a ha
    obtain ⟨j, _, rfl⟩ := mem_image.mp ha
    exact mem_range.mpr (width j)
  calc
    _ ≤ ∑ j, (p-1) * p ^ pos j := by
      apply sum_le_sum
      intro j _
      have h := (x j).isLt
      exact Nat.mul_le_mul_right _ (by omega)
    _ = ∑ e ∈ univ.image pos, (p-1) * p ^ e := by
      rw [sum_image (fun _ _ _ _ eq => inj eq)]
    _ ≤ ∑ e ∈ range n, (p-1) * p ^ e := sum_le_sum_of_subset subset
    _ < p ^ n := by
      clear subset width
      induction n with
      | zero => simp
      | succ n ih =>
        have le := Nat.mul_le_mul_right (p^n) (show 1 ≤ p from hp)
        rw [one_mul] at le
        rw [sum_range_succ, Nat.sub_mul, one_mul, pow_succ, mul_comm (p^n)]
        omega

/-- The same alphabet of size p^(r*b) in width p^(h*b) serves all h inputs.
The r integer rows distinguish every ordered input vector with repetitions. -/
theorem valuation_alphabet {p h r : ℕ} [Fact p.Prime] (hr : 0 < r)
    (rh : r ≤ h) (hp : h ≤ p) (b : ℕ) :
    ∃ a : Fin (p^(r*b)) ↪ Fin (p^(h*b)), Function.Injective
      (fun (x : Fin h → Fin (p^(r*b))) (k : Fin r) =>
        ∑ i : Fin h, (p : ℤ)^i.val * (i.val : ℤ)^k.val * (a (x i)).val) := by
  let pos (j : Fin r × Fin b) := j.1.val + h * j.2.val
  have hh : 0 < h := hr.trans_le rh
  have residue (j : Fin r × Fin b) : pos j % h = j.1.val :=
    (Nat.add_mul_mod_self_left _ _ _).trans (Nat.mod_eq_of_lt (j.1.isLt.trans_le rh))
  have valid (j : Fin r × Fin b) : pos j % h ∈ range r :=
    mem_range.mpr ((residue j).trans_lt j.1.isLt)
  have inj : Function.Injective pos := by
    intro i j eq
    have low : i.1.val = j.1.val := by rw [← residue i, eq, residue]
    exact Prod.ext (Fin.ext low) (Fin.ext (Nat.mul_left_cancel hh (by unfold pos at eq; omega)))
  have width (j : Fin r × Fin b) : pos j < h*b := by
    have le := Nat.mul_le_mul_left h j.2.isLt
    rw [Nat.mul_succ] at le
    unfold pos
    have lt := j.1.isLt.trans_le rh
    omega
  let E : Fin (p^(r*b)) ≃ ((Fin r × Fin b) → Fin p) :=
    Fintype.equivOfCardEq (by simp [Fintype.card_fun, Fintype.card_prod])
  let a (z : Fin (p^(r*b))) : Fin (p^(h*b)) :=
    ⟨∑ j, (E z j).val * p ^ pos j, sparse_width (hh.trans_le hp) pos inj width (E z)⟩
  have ok : Function.Injective
      (fun (x : Fin h → Fin (p^(r*b))) (k : Fin r) =>
        ∑ i : Fin h, (p : ℤ)^i.val * (i.val : ℤ)^k.val * (a (x i)).val) := by
    intro x y eq
    have same : E ∘ x = E ∘ y := by
      apply valuation_reading hp (range r) pos inj valid
      intro k hk
      have test := congrFun eq ⟨k, by simpa using hk⟩
      simpa only [a, Function.comp_apply, Nat.cast_sum, Nat.cast_mul, Nat.cast_pow] using test
    exact funext (fun i => E.injective (congrFun same i))
  have one : Function.Injective a := by
    intro u v eq
    have consts : (fun _ : Fin h => u) = (fun _ : Fin h => v) := by
      apply ok
      simp only [eq]
    exact congrFun consts ⟨0, hh⟩
  exact ⟨⟨a, one⟩, ok⟩

#print axioms valuation_alphabet
end
end Crease.Transfer
