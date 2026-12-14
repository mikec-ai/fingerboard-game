import Growth

/-! Choose the finite alphabets first, so their actual minimum gap and
diameter are independent of the subsequent word length. -/

namespace Weights
open Finset

theorem parameters (T : Finset ℝ) (k0 : ℕ) (α s : ℝ)
    (ha : 0 < α) (hs : 0 < s) (hs1 : s < 1) :
    ∃ (k n : ℕ) (δ H : ℝ), 0 < δ ∧ 0 < H ∧
      (∀ u ∈ alphabet T k0 (k+1), u ≠ 0 → δ ≤ |u|) ∧
      (∀ x ∈ alphabet T k0 k, |x| ≤ H) ∧
      s * Real.log ((64/δ * (n:ℝ) * ((alphabet T k0 (k+1)).card : ℝ)^n * H + 2) *
        (1 + 1/α) + 2) <
      Real.log ((((alphabet T k0 k).card : ℝ)^n) / (n+1:ℝ)^(alphabet T k0 k).card) := by
  classical
  obtain ⟨k, hk⟩ := alphabet_growth T k0 s hs hs1
  let A := alphabet T k0 k
  let B := alphabet T k0 (k+1)
  have hA : A.Nonempty := ⟨0, alphabet_zero _ _ _⟩
  have hB : (B.erase 0).Nonempty :=
    ⟨1, mem_erase.mpr ⟨one_ne_zero, alphabet_one _ _ _⟩⟩
  obtain ⟨u, hu, hmin⟩ := (B.erase 0).exists_min_image abs hB
  obtain ⟨v, _, hmax⟩ := A.exists_max_image abs hA
  let δ := |u|
  let H := |v| + 1
  have hd : 0 < δ := abs_pos.mpr (mem_erase.mp hu).1
  have hh : 0 < H := add_pos_of_nonneg_of_pos (abs_nonneg _) one_pos
  let D := 64 / δ * H
  let E := 1 + 1 / α
  let C := (D + 2)*E + 2
  have hD : 0 < D := mul_pos (div_pos (by norm_num) hd) hh
  have hE : 0 < E := add_pos one_pos (one_div_pos.mpr ha)
  have hC : 0 < C := add_pos (mul_pos (add_pos hD (by norm_num)) hE) (by norm_num)
  obtain ⟨n, hn⟩ := word_growth A.card B.card (alphabet_large _ _ _)
    (alphabet_large _ _ _) s hs hk C hC
  refine ⟨k, n, δ, H, hd, hh, fun x hx h => hmin x (mem_erase.mpr ⟨h,hx⟩),
    fun x hx => (hmax x hx).trans (le_add_of_nonneg_right zero_le_one), ?_⟩
  have hb : 1 ≤ (B.card:ℝ)^n :=
    one_le_pow₀ (by exact_mod_cast (show 1 ≤ B.card from Nat.le_of_succ_le
      (alphabet_large _ _ _)))
  have hbn : 0 ≤ (B.card:ℝ)^n := zero_le_one.trans hb
  have h0 : 0 ≤ (n:ℝ) := Nat.cast_nonneg n
  have h1 : 1 ≤ ((n:ℝ)+1) * (B.card:ℝ)^n := by
    rw [add_mul, one_mul]
    exact hb.trans (le_add_of_nonneg_left (mul_nonneg h0 hbn))
  have h2 : D * ((n:ℝ) * (B.card:ℝ)^n) ≤ D * (((n:ℝ)+1) * (B.card:ℝ)^n) :=
    mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right
      (le_add_of_nonneg_right zero_le_one) hbn) hD.le
  have h3 : D * ((n:ℝ) * (B.card:ℝ)^n) + 2 ≤
      (D+2) * (((n:ℝ)+1) * (B.card:ℝ)^n) := by linarith only [h1,h2]
  have hpos : 0 < (D * ((n:ℝ) * (B.card:ℝ)^n) + 2) * E + 2 :=
    add_pos (mul_pos (add_pos_of_nonneg_of_pos
      (mul_nonneg hD.le (mul_nonneg h0 hbn)) (by norm_num)) hE) (by norm_num)
  have hle : (D * ((n:ℝ) * (B.card:ℝ)^n) + 2) * E + 2 ≤
      C * ((n:ℝ)+1) * (B.card:ℝ)^n := by
    unfold C
    linarith only [h1, mul_le_mul_of_nonneg_right h3 hE.le]
  have hlog := mul_le_mul_of_nonneg_left (Real.log_le_log hpos hle) hs.le
  rw [show 64/δ * (n:ℝ) * ((alphabet T k0 (k+1)).card : ℝ)^n * H =
    D * ((n:ℝ) * (B.card:ℝ)^n) by unfold D B; ring]
  exact hlog.trans_lt hn

end Weights
#print axioms Weights.parameters
