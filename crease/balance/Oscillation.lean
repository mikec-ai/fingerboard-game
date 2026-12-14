import Wave

/-! The negative Fourier character on the line, with oscillation measured
in its spatial argument at a fixed real frequency. -/
namespace Crease.Balance

noncomputable def tone (x u : ℝ) : ℂ :=
  Complex.exp (((-(2 * Real.pi) * u * x : ℝ) : ℂ) * Complex.I)

theorem tone_norm (x u : ℝ) : ‖tone x u‖ = 1 :=
  Complex.norm_exp_ofReal_mul_I _

theorem tone_continuous (x : ℝ) : Continuous (tone x) := by
  unfold tone
  fun_prop

theorem tone_lip (x u v : ℝ) : ‖tone x u - tone x v‖ ≤ 2 * Real.pi * |x| * |u - v| := by
  have factor : tone x u = tone x (u-v) * tone x v := by
    unfold tone
    rw [← Complex.exp_add, ← add_mul, ← Complex.ofReal_add, ← add_mul, ← mul_add,
      sub_add_cancel]
  rw [factor, ← sub_one_mul, norm_mul, tone_norm, mul_one]
  refine (chord (-(2 * Real.pi) * (u-v) * x)).trans ?_
  rw [abs_mul, abs_mul, abs_neg, abs_of_pos (by positivity : 0 < 2 * Real.pi),
    mul_right_comm]

#print axioms tone_lip
#print axioms tone_norm
#print axioms tone_continuous
end Crease.Balance
