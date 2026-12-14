import Doubling

/-! The affine correction 9/7 absorbs all bridge rounding errors.
The resulting factor of three in the grid size costs only log 3. -/
namespace Crease.Balance

private theorem bridge_upper (d : ℕ) : 3 * (bridgeWidth d:ℝ) ≤ 4*d + 9 := by
  exact_mod_cast (show 3 * bridgeWidth d ≤ 4*d + 9 by unfold bridgeWidth; omega)

private theorem span_upper (n : ℕ) :
    7 * (spanSize n:ℝ) + 9 ≤ 9 * (10/3:ℝ)^n := by
  induction n with
  | zero => norm_num [spanSize]
  | succ n ih =>
    rw [spanSize,pow_succ,Nat.cast_add,Nat.cast_mul,Nat.cast_ofNat]
    linarith [bridge_upper (spanSize n)]

theorem grid_upper (n : ℕ) :
    ((spanSize n + bridgeWidth (spanSize n):ℕ):ℝ) ≤ 3 * (10/3:ℝ)^n := by
  rw [Nat.cast_add]
  linarith [span_upper n,bridge_upper (spanSize n)]

theorem better_half : (1:ℝ)/2 < Real.log 2 / Real.log (10/3) := by
  have h := Real.log_lt_log (by norm_num : (0:ℝ) < 10/3) (by norm_num : (10:ℝ)/3 < 2*2)
  rw [Real.log_mul (by norm_num) (by norm_num)] at h
  exact (lt_div_iff₀ (Real.log_pos (by norm_num : (1:ℝ) < 10/3))).mpr (by linarith)

/-- A constant factor of three in the grid size disappears in the
exponent as the word length increases. -/
theorem power_growth (K : ℕ) (b : ℝ) (hk : 1 < K) (hb : 1 < b)
    (m : ℕ → ℕ) (hm : ∀ n, 1 < m n) (upper : ∀ n, (m n:ℝ) ≤ 3*b^n)
    (s : ℝ) (hs : s < Real.log K / Real.log b) :
    ∃ n : ℕ, 0 < n ∧ s < Real.log ((K^n : ℕ):ℝ) / Real.log (m n) := by
  let t := max 0 s
  have ht : 0 ≤ t := le_max_left _ _
  have ht' : t < Real.log K / Real.log b :=
    max_lt (div_pos (Real.log_pos (Nat.one_lt_cast.mpr hk)) (Real.log_pos hb)) hs
  have gap : 0 < Real.log K - t * Real.log b :=
    sub_pos.mpr ((lt_div_iff₀ (Real.log_pos hb)).mp ht')
  obtain ⟨n,hn⟩ := exists_nat_gt (t * Real.log 3 / (Real.log K - t * Real.log b))
  have np : (0:ℝ) < n := lt_of_le_of_lt
    (div_nonneg (mul_nonneg ht (Real.log_nonneg (by norm_num))) gap.le) hn
  have grid : 1 < (m n:ℝ) := Nat.one_lt_cast.mpr (hm n)
  refine ⟨n, Nat.cast_pos.mp np, (le_max_right 0 s).trans_lt ?_⟩
  apply (lt_div_iff₀ (Real.log_pos grid)).mpr
  have cost := Real.log_le_log (zero_lt_one.trans grid) (upper n)
  rw [Real.log_mul (by norm_num) (pow_ne_zero n (zero_lt_one.trans hb).ne'), Real.log_pow] at cost
  rw [Nat.cast_pow, Real.log_pow]
  refine (mul_le_mul_of_nonneg_left cost ht).trans_lt ?_
  change t * _ < _
  linarith only [(div_lt_iff₀ gap).mp hn]

/-- Every strictly smaller dimension is exceeded by a finite mask. -/
theorem growth (s : ℝ) (hs : s < Real.log 2 / Real.log (10 / 3)) :
    ∃ n : ℕ, 0 < n ∧ s < Real.log ((2^n : ℕ):ℝ) /
      Real.log ((spanSize n + bridgeWidth (spanSize n):ℕ):ℝ) := by
  refine power_growth 2 (10/3) (by decide) (by norm_num)
    (fun n => spanSize n + bridgeWidth (spanSize n)) ?_ grid_upper s (by simpa using hs)
  intro n
  change 1 < spanSize n + bridgeWidth (spanSize n)
  have := (bridge_space (spanSize n)).1
  omega

#print axioms growth
#print axioms better_half
end Crease.Balance
