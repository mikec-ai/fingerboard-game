import PoolLaw

/-!
Charge one extra bit to distinguish selected blocks from literal fallback.
The length belongs to the output word, even when several inputs select it.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Finset
open scoped Classical
noncomputable section

private theorem weight_le {k : ℕ} (w : Pool.Word k) : Pool.weight w ≤ k := by
  have h : Pool.weight w ≤ ∑ _i : Fin k, (1:ℝ) :=
    sum_le_sum fun i _ => by split <;> simp
  simpa using h

theorem fallback {k m W : ℕ} {c D : ℝ} (hk : 0 < k) (hw : k ≤ W) (hc : 0 < c)
    (hcw : (k : ℝ) ≤ c*W) (hm : m ≤ W) (hd : 0 ≤ D) (C : Finset (Pool.Word k))
    (hC : C.card ≤ 2^m) (hh : ∀ v ∈ C, Pool.weight v ≤ c*m) :
    ∃ (ℓ : Pool.Word k → ℕ) (F : Pool.Word k → Pool.Word k),
      (∀ w, 0 < ℓ w ∧ ℓ w ≤ W+1 ∧ Pool.weight w ≤ c*ℓ w) ∧
      (∑ w, 2^(W+1-ℓ w) ≤ 2^(W+1)) ∧
      (∀ w, Pool.hamming w (F w) ≤ D*k) ∧
      (∀ w, (∃ v ∈ C, Pool.hamming w v ≤ D*k) → ℓ (F w) ≤ m+1) := by
  let ℓ (w : Pool.Word k) := if w ∈ C then m+1 else W+1
  let F (w : Pool.Word k) :=
    if h : ∃ v ∈ C, Pool.hamming w v ≤ D*k then h.choose else w
  refine ⟨ℓ,F,?_,?_,?_,?_⟩
  · intro w
    unfold ℓ
    split
    · rename_i h
      refine ⟨by omega,by omega,?_⟩
      push_cast
      linarith [hh w h]
    · refine ⟨by omega,le_rfl,?_⟩
      push_cast
      linarith [weight_le w]
  · have pt (w : Pool.Word k) :
        2^(W+1-ℓ w) ≤ (if w ∈ C then 2^(W-m) else 0) + 1 := by
      unfold ℓ
      split <;> simp
    apply (sum_le_sum (s := univ) (fun w _ => pt w)).trans
    rw [sum_add_distrib, ← sum_filter]
    have hc' : C.card * 2^(W-m) ≤ 2^W := by
      apply (Nat.mul_le_mul_right _ hC).trans
      rw [← pow_add,Nat.add_sub_of_le hm]
    have hs : (univ.filter (fun w => w ∈ C)) = C := by ext; simp
    rw [hs,sum_const,sum_const,card_univ,Fintype.card_fun,Fintype.card_fin,
      Fintype.card_bool,Nat.nsmul_eq_mul,Nat.nsmul_eq_mul,mul_one,pow_succ]
    have hi := Nat.pow_le_pow_right (show 0 < 2 by decide) hw
    omega
  · intro w
    unfold F
    split
    · rename_i h
      exact h.choose_spec.2
    · rw [Pool.hamming_self]
      exact mul_nonneg hd (Nat.cast_pos.mpr hk).le
  · intro w h
    unfold F
    rw [dif_pos h]
    exact le_of_eq (if_pos h.choose_spec.1)

end
end Crease.Entropy.Breadth.Cover
