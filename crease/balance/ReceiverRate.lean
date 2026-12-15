import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! A large finite alphabet can absorb a constant cost incurred **after**
the choice of the single-digit alphabet. -/
namespace Crease.Balance
noncomputable section

/-- Choose k first, so the growth factor k beats the grid cost (4k)^(hd). -/
private theorem receiver_base {h : ℕ} (hh : 0 < h) {d : ℝ} (hd : d < 1 / (h:ℝ)) :
    ∃ k : ℕ, 2 ≤ k ∧ (((4*k)^h:ℕ):ℝ)^d < k := by
  have hp : 0 < 1 - h*d := by
    rw [mul_comm]
    exact sub_pos.mpr ((lt_div_iff₀ (Nat.cast_pos.mpr hh)).mp hd)
  obtain ⟨k,hk⟩ := exists_nat_gt (max 1 (((4:ℝ)^(h*d))^((1-h*d)⁻¹)))
  obtain ⟨hk₁,hk₂⟩ := max_lt_iff.mp hk
  have pos := zero_lt_one.trans hk₁
  have bound := (Real.rpow_inv_lt_iff_of_pos (by positivity) pos.le hp).mp hk₂
  refine ⟨k, Nat.one_lt_cast.mp hk₁, ?_⟩
  rw [Nat.cast_pow, Nat.cast_mul, Nat.cast_ofNat, ← Real.rpow_natCast_mul (by positivity),
    Real.mul_rpow (by norm_num) pos.le]
  refine (mul_lt_mul_of_pos_right bound (Real.rpow_pos_of_pos pos _)).trans_eq ?_
  rw [← Real.rpow_add pos, sub_add_cancel, Real.rpow_one]

/-- Repeat enough independent columns to pay any fixed overhead C. -/
private theorem receiver_columns {k B : ℕ} {d : ℝ} (hB : 0 < B)
    (gain : (B:ℝ)^d < k) (C : ℕ) (hC : 0 < C) :
    ∃ n : ℕ, 0 < n ∧ ((C * B^n:ℕ):ℝ)^d < (k^n:ℕ) := by
  have pos : 0 < (B : ℝ) := Nat.cast_pos.mpr hB
  have ratio := (one_lt_div (Real.rpow_pos_of_pos pos _)).mpr gain
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt ((C:ℝ)^d) ratio
  have more := hn.trans_le (pow_le_pow_right₀ ratio.le (Nat.le_succ n))
  rw [div_pow, lt_div_iff₀ (by positivity)] at more
  refine ⟨n+1, Nat.succ_pos _, ?_⟩
  rw [Nat.cast_mul, Nat.cast_pow, Nat.cast_pow, Real.mul_rpow (by positivity) (by positivity),
    ← Real.rpow_natCast_mul pos.le, mul_comm _ d, Real.rpow_mul_natCast pos.le]
  exact more

/-- The order of choices allows L and R to depend on k. -/
theorem receiver_rate {h : ℕ} (hh : 2 ≤ h) {d : ℝ} (_hd : 0 < d)
    (hd' : d < 1 / (h:ℝ)) :
    ∃ k : ℕ, 2 ≤ k ∧ ∀ L R : ℕ, 0 < L → 0 < R → ∃ n : ℕ, 0 < n ∧
      let N := L*k*((4*k)^h)^n
      ((R*N:ℕ):ℝ)^d < (k^n:ℕ) ∧ ((k^n:ℕ):ℝ) ≤ ((R*N:ℕ):ℝ)^(1 / (h:ℝ)) := by
  have hpos : 0 < h := by omega
  obtain ⟨k,hk,gain⟩ := receiver_base hpos hd'
  have kpos : 0 < k := by omega
  refine ⟨k,hk,?_⟩
  intro L R hL hR
  have pos : 0 < R*(L*k) := by positivity
  obtain ⟨n,hn,win⟩ := receiver_columns (by positivity) gain _ pos
  rw [mul_assoc R] at win
  refine ⟨n,hn,win,?_⟩
  rw [one_div, Real.le_rpow_inv_iff_of_pos (by positivity) (by positivity)
    (Nat.cast_pos.mpr hpos), Real.rpow_natCast]
  have small : (k^n)^h ≤ R * (L*k*((4*k)^h)^n) := by
    rw [← mul_assoc R, ← pow_mul, Nat.mul_comm n h, pow_mul]
    exact (Nat.pow_le_pow_left (Nat.pow_le_pow_left (by omega : k ≤ 4*k) h) n).trans
      (Nat.le_mul_of_pos_left _ pos)
  exact_mod_cast small

#print axioms receiver_rate
end
end Crease.Balance
