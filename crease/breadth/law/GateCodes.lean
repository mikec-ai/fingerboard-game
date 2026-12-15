import GateCompiler
import Mathlib.Data.Fintype.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Ring

/-! Histograms supply the group delimiters for both instruction streams.
A histogram of p events grouped by w names costs at most p+w bits.
We count using integer weights instead of choosing binary encodings. -/
namespace Crease.Law.Gate.Version
noncomputable section
open Finset
open scoped Classical

variable {W : Type} [Fintype W] {p : ℕ}

abbrev Quota (W : Type) [Fintype W] (p : ℕ) :=
  {m : W → Fin (p+1) // ∑ w, (m w).val = p}

abbrev Row (m : Quota W p) := (w : W) × Fin (m.val w).val

theorem row_count (m : Quota W p) : Fintype.card (Row m) = p := by
  simpa only [Row,Fintype.card_sigma,Fintype.card_fin] using m.property

private theorem geometric (p : ℕ) :
    ∑ i : Fin (p+1), 2^(p-i.val) ≤ (2:ℕ)^(p+1) := by
  rw [Fin.sum_univ_eq_sum_range (fun i => (2:ℕ)^(p-i))]
  induction p with
  | zero => decide
  | succ p ih =>
    rw [sum_range_succ']
    simp only [Nat.succ_sub_succ_eq_sub,Nat.sub_zero,Nat.pow_succ 2 (p+1)]
    omega

theorem quota_count (W : Type) [Fintype W] (p : ℕ) :
    Fintype.card (Quota W p) ≤ 2 ^ (p + Fintype.card W) := by
  let w := Fintype.card W
  let S := univ.filter (fun m : W → Fin (p+1) => ∑ i, (m i).val = p)
  have same : Fintype.card (Quota W p) = S.card := Fintype.card_subtype _
  let wt (m : W → Fin (p+1)) := ∏ i, (2:ℕ)^(p-(m i).val)
  have fixed (m) (hm : m ∈ S) : (2:ℕ)^p * wt m = 2^(w*p) := by
    have sum := (mem_filter.mp hm).2
    have full : (∑ i : W, p) = w*p := by simp [w]
    have ge (i : W) (_ : i ∈ univ) : (m i).val ≤ p := Nat.le_of_lt_succ (m i).isLt
    have h : p ≤ w*p := sum.symm.le.trans ((sum_le_sum ge).trans full.le)
    rw [show wt m = _ from prod_pow_eq_pow_sum univ (fun i => p-(m i).val) 2,
      sum_tsub_distrib _ ge,sum,full,← pow_add,Nat.add_sub_of_le h]
  have total : ∑ m, wt m ≤ 2^((p+1)*w) := by
    unfold wt
    rw [← Fintype.prod_sum (fun (_:W) (i : Fin (p+1)) => (2:ℕ)^(p-i.val)),
      prod_const,card_univ,pow_mul]
    exact Nat.pow_le_pow_left (geometric _) _
  rw [same]
  apply Nat.le_of_mul_le_mul_right _ (Nat.two_pow_pos (w*p))
  calc
    _ = ∑ _ ∈ S, 2^(w*p) := by simp
    _ = ∑ m ∈ S, 2^p * wt m := sum_congr rfl (fun m hm => (fixed m hm).symm)
    _ = 2^p * ∑ m ∈ S, wt m := (mul_sum _ _ _).symm
    _ ≤ 2^p * 2^((p+1)*w) := Nat.mul_le_mul_left _ ((sum_le_sum_of_subset
          (subset_univ S)).trans total)
    _ = 2^(p + Fintype.card W) * 2^(w*p) := by rw [← pow_add,← pow_add]; unfold w; ring_nf

def quota (n : W → ℕ) (size : ∑ w, n w = p) : Quota W p :=
  ⟨fun w => ⟨n w,Nat.lt_succ_of_le ((single_le_sum (f:=n) (fun _ _ => Nat.zero_le _) (mem_univ _)).trans size.le)⟩,size⟩

abbrev Record (W : Type) [Fintype W] (p : ℕ) (A : Quota W p → Type) :=
  (m : Quota W p) × (Row m → A m)

theorem record_count (A : Quota W p → Type) [∀ m, Fintype (A m)] (k : ℕ)
    (size : ∀ m, Fintype.card (A m) = k) :
    Fintype.card (Record W p A) ≤ 2^(p + Fintype.card W) * k^p := by
  unfold Record
  rw [Fintype.card_sigma]
  simp only [Fintype.card_fun,size,row_count,sum_const,card_univ,nsmul_eq_mul]
  exact Nat.mul_le_mul_right _ (quota_count W p)

end
end Crease.Law.Gate.Version
