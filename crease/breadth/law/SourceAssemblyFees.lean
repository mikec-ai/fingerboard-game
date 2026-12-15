import CoverFees
import SourceAssemblyCode

/-! A finite Hamming list, with literal fallback paid from its exact
uncovered probability under the source marginal. -/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Finset MeasureTheory
open scoped Classical
noncomputable section

def miss {k : ℕ} (μ : Measure Ω) (D : ℝ) (C : Finset (Pool.Word k)) :=
  ∑ w : Word k, if ∃ v ∈ C, Pool.hamming w v ≤ D*k then 0 else prob μ k w

theorem priced_cover (μ : Measure Ω) [IsProbabilityMeasure μ] {k m W : ℕ}
    {c D a : ℝ} (hk : 0 < k) (hw : k ≤ W) (hc : 0 < c)
    (hcw : (k : ℝ) ≤ c*W) (hm : m ≤ W) (hd : 0 ≤ D) (C : Finset (Pool.Word k))
    (hC : C.card ≤ 2^m) (hh : ∀ v ∈ C, Pool.weight v ≤ c*m)
    (cost : (m:ℝ)+1+W*miss μ D C < k*a) :
    ∃ (ℓ : Pool.Word k → ℕ) (F : Pool.Word k → Pool.Word k),
      (∀ w, 0 < ℓ w ∧ ℓ w ≤ W+1 ∧ Pool.weight w ≤ c*ℓ w) ∧
      (∑ w, 2^(W+1-ℓ w) ≤ 2^(W+1)) ∧
      (∀ w, Pool.hamming w (F w) ≤ D*k) ∧
      (∑ w, prob μ k w * (ℓ (F w):ℝ)) < k*a := by
  obtain ⟨ℓ,F,hℓ,K,dist,ok⟩ := fallback hk hw hc hcw hm hd C hC hh
  refine ⟨ℓ,F,hℓ,K,dist,lt_of_le_of_lt ?_ cost⟩
  have fee : (m:ℝ)+1 = ∑ w, prob μ k w * ((m:ℝ)+1) := by
    rw [← sum_mul,prob_sum_one,one_mul]
  rw [fee,miss,mul_sum,← sum_add_distrib]
  refine sum_le_sum fun w _ => ?_
  have nn : 0 ≤ prob μ k w := measureReal_nonneg
  split
  · rename_i h
    rw [mul_zero,add_zero]
    exact mul_le_mul_of_nonneg_left (by exact_mod_cast ok w h) nn
  · have h : (ℓ (F w):ℝ) ≤ (W:ℝ)+1 := by exact_mod_cast (hℓ (F w)).2.1
    linarith [mul_le_mul_of_nonneg_left h nn,mul_nonneg nn (Nat.cast_nonneg (α:=ℝ) m)]

#print axioms priced_cover
end
end Crease.Entropy.Breadth.Cover
