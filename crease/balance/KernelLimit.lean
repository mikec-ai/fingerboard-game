import Increment

/-! The Fourier correction for a shrinking uniform cell at fixed frequency. -/
namespace Crease.Balance
open Filter Topology

/-- Even if the first few grid sizes vanish, the cell coefficient tends to
one at each fixed real frequency as the grid sizes diverge. -/
theorem kernel_tendsto (Q : ℕ → ℕ) (h : Tendsto Q atTop atTop) (x : ℝ) :
    Tendsto (fun n => kernel (Q n) x) atTop (𝓝 1) := by
  by_cases hx : x = 0
  · simp only [kernel, if_pos hx]
    exact tendsto_const_nhds
  let z (n : ℕ) := ((-(2 * Real.pi) * (1 / (Q n:ℝ)) * x : ℝ) : ℂ) * Complex.I
  have hinv : Tendsto (fun n => 1 / (Q n:ℝ)) atTop (𝓝 0) := by
    simp only [one_div]
    exact tendsto_inv_atTop_zero.comp (tendsto_natCast_atTop_atTop.comp h)
  have hz : Tendsto (fun n => ‖z n‖) atTop (𝓝 0) := by
    simpa only [z, mul_zero, zero_mul, Complex.ofReal_zero, norm_zero] using
      ((((hinv.const_mul (-(2 * Real.pi))).mul_const x).ofReal).mul_const Complex.I).norm
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_ hz
  filter_upwards [h.eventually (eventually_gt_atTop 0), (tendsto_order.mp hz).2 1 zero_lt_one]
    with n hn hsmall
  have hne : z n ≠ 0 := by
    unfold z
    exact mul_ne_zero (Complex.ofReal_ne_zero.mpr (mul_ne_zero
      (mul_ne_zero (neg_ne_zero.mpr (by positivity)) (by positivity)) hx))
      Complex.I_ne_zero
  rw [kernel, if_neg hx, phase, Nat.cast_one]
  change ‖(Complex.exp (z n) - 1) / z n - 1‖ ≤ ‖z n‖
  rw [div_sub_one hne, norm_div, div_le_iff₀ (norm_pos_iff.mpr hne), ← sq]
  exact Complex.norm_exp_sub_one_sub_id_le hsmall.le

/-- The fixed-frequency hypothesis is essential. A frequency that follows
the shrinking grid gives zero at every positive scale. -/
theorem kernel_at_grid (Q : ℕ) (h : 0 < Q) : kernel Q Q = 0 := by
  have hq : (Q:ℝ) ≠ 0 := Nat.cast_ne_zero.mpr h.ne'
  rw [kernel, if_neg hq, phase, Nat.cast_one, mul_assoc, one_div, inv_mul_cancel₀ hq,
    mul_one, Complex.ofReal_neg, Complex.ofReal_mul, Complex.ofReal_ofNat, neg_mul,
    Complex.exp_neg, Complex.exp_two_pi_mul_I, inv_one, sub_self, zero_div]

#print axioms kernel_tendsto
#print axioms kernel_at_grid
end Crease.Balance
