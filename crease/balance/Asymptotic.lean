import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! The subexponential loss in a Behrend seed is dominated by any
fixed positive loss of dimension, including the change of grid size. -/
namespace Crease.Balance

/-- For sufficiently large seed scale, the ratio for 2K children out of
14N exceeds any prescribed s < 1 whenever K meets the Behrend bound. -/
theorem large_seed (s : ℝ) (hs : s < 1) :
    ∃ N : ℕ, 2 ≤ N ∧ ∀ K : ℕ,
      (N:ℝ) * Real.exp (-4 * Real.sqrt (Real.log N)) ≤ K →
      s < Real.log ((2*K:ℕ):ℝ) / Real.log ((14*N:ℕ):ℝ) := by
  have delta : 0 < 1-s := sub_pos.mpr hs
  have h14 : 0 < Real.log 14 := Real.log_pos (by norm_num)
  let B := (4 + Real.log 14) / (1-s) + 1
  have big : 1 < B := by unfold B; exact lt_add_of_pos_left _ (by positivity)
  obtain ⟨N,hN⟩ := exists_nat_gt (Real.exp (B^2))
  have N1 : 1 < (N:ℝ) :=
    lt_trans (Real.one_lt_exp_iff.mpr (by positivity)) hN
  have N0 : 0 < (N:ℝ) := zero_lt_one.trans N1
  have hl := (Real.lt_log_iff_exp_lt N0).mpr hN
  let t := Real.sqrt (Real.log N)
  have tt : t^2 = Real.log N := Real.sq_sqrt (Real.log_pos N1).le
  have ht : B < t := by
    have : 0 ≤ t := Real.sqrt_nonneg _
    nlinarith
  have scale : 4 + Real.log 14 < t * (1-s) := by
    apply (div_lt_iff₀ delta).mp
    exact lt_trans (lt_add_of_pos_right _ zero_lt_one) ht
  have loss := mul_lt_mul_of_pos_left scale (zero_lt_one.trans (big.trans ht))
  have spare := mul_le_mul_of_nonneg_right (hs.trans (big.trans ht)).le h14.le
  have budget : s * (Real.log 14 + Real.log N) < Real.log N + -4*t := by
    rw [← tt]
    nlinarith
  refine ⟨N, by exact_mod_cast N1, fun K hk => ?_⟩
  rw [Nat.cast_mul, Nat.cast_mul, Nat.cast_ofNat, Nat.cast_ofNat]
  apply (lt_div_iff₀ (Real.log_pos (by linarith : 1 < (14:ℝ) * N))).mpr
  rw [Real.log_mul (by norm_num) N0.ne']
  apply budget.trans_le
  have bound := Real.log_le_log (by positivity : 0 < (N:ℝ) * Real.exp (-4 * t))
    (show (N:ℝ) * Real.exp (-4*t) ≤ 2 * K by linarith [Nat.cast_nonneg (α:=ℝ) K])
  rw [Real.log_mul N0.ne' (Real.exp_pos _).ne',Real.log_exp] at bound
  exact bound

#print axioms large_seed
end Crease.Balance
