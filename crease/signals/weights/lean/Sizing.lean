import Sphere

/-! A bounded integer projection gives a common scale, shift and base for
all words in a real box. No normalization of the weights is needed here. -/

namespace Weights
open Finset

theorem size_control {n b : ℕ} (p : Fin n → ℕ) (hp : ∀ i, p i < b^n)
    (δ H α : ℝ) (hd : 0 < δ) (hh : 0 < H) (ha : 0 < α) :
    ∃ (L c K : ℝ) (M : ℤ), L * (δ/4) = 8 ∧ 0 < L ∧ 0 < K ∧
      K < (M:ℝ) ∧ K < (M:ℝ)*α ∧
      (M:ℝ) ≤ (64/δ * (n:ℝ) * ((b:ℝ)^n) * H + 2) * (1 + 1/α) + 2 ∧
      ∀ w : Fin n → ℝ, (∀ j, |w j| ≤ H) →
        0 ≤ ⌊L * dot p w + c⌋ ∧ (⌊L * dot p w + c⌋ : ℤ) + (1:ℝ) ≤ K := by
  let L := 32 / δ
  let c := L * ((n:ℝ) * ((b:ℝ)^n * H))
  let K := 2 * c + 2
  let M : ℤ := ⌊K * (1 + 1/α)⌋ + 1
  have hL : 0 < L := div_pos (by norm_num) hd
  have hb : 0 ≤ (b:ℝ)^n := pow_nonneg (Nat.cast_nonneg b) n
  have hc : 0 ≤ c := mul_nonneg hL.le
    (mul_nonneg (Nat.cast_nonneg n) (mul_nonneg hb hh.le))
  have hK : 0 < K := by unfold K; linarith
  have hM : K * (1 + 1/α) < (M:ℝ) := by
    unfold M
    rw [Int.cast_add, Int.cast_one]
    exact Int.lt_floor_add_one _
  refine ⟨L, c, K, M, ?_, hL, hK, ?_, ?_, ?_, ?_⟩
  · unfold L
    rw [← mul_div_assoc, div_mul_cancel₀ _ hd.ne']
    norm_num
  · rw [mul_add, mul_one] at hM
    exact (lt_add_of_pos_right _ (mul_pos hK (one_div_pos.mpr ha))).trans hM
  · have h := mul_lt_mul_of_pos_right hM ha
    have eq : (1 + 1/α)*α = α + 1 := by rw [add_mul, one_mul, div_mul_cancel₀ _ ha.ne']
    rw [mul_assoc, eq, mul_add, mul_one] at h
    exact (lt_add_of_pos_left _ (mul_pos hK ha)).trans h
  · have h : 64/δ * (n:ℝ) * ((b:ℝ)^n) * H + 2 = K := by
      unfold K c L
      ring
    rw [h, show (M:ℝ) = (↑⌊K * (1 + 1/α)⌋ : ℝ) + 1 by
      unfold M; rw [Int.cast_add, Int.cast_one]]
    linarith [Int.floor_le (K * (1 + 1/α))]
  · intro w hw
    have hdw : |dot p w| ≤ (n:ℝ) * ((b:ℝ)^n * H) := by
      calc
        _ ≤ ∑ i, |(p i : ℝ) * w i| := abs_sum_le_sum_abs _ _
        _ ≤ ∑ _ : Fin n, (b:ℝ)^n * H := by
          apply sum_le_sum
          intro i _
          rw [abs_mul, abs_of_nonneg (Nat.cast_nonneg _)]
          have hi : (p i : ℝ) ≤ ((b^n : ℕ):ℝ) := Nat.cast_le.mpr (hp i).le
          rw [Nat.cast_pow] at hi
          exact mul_le_mul hi (hw i) (abs_nonneg _) hb
        _ = _ := by simp
    have hc' : |L * dot p w| ≤ c := by
      rw [abs_mul, abs_of_pos hL]
      exact mul_le_mul_of_nonneg_left hdw hL.le
    obtain ⟨hl, hr⟩ := abs_le.mp hc'
    constructor
    · exact Int.floor_nonneg.mpr (by linarith)
    · unfold K
      linarith [Int.floor_le (L * dot p w + c)]

end Weights
#print axioms Weights.size_control
