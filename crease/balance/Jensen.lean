import Mathlib.Analysis.MeanInequalities
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-! At the critical power, the total child cost of these permitted
splits never exceeds the parent cost.
Weighted AM–GM supplies the supporting line at each permitted mean. -/
namespace Crease.Balance

noncomputable def critical : ℝ := Real.log 2 / Real.log (10/3)

theorem critical_pos : 0 < critical :=
  div_pos (Real.log_pos (by norm_num)) (Real.log_pos (by norm_num))

theorem critical_lt_one : critical < 1 := by
  apply (div_lt_one (Real.log_pos (by norm_num : (1:ℝ) < 10/3))).mpr
  exact Real.log_lt_log (by norm_num) (by norm_num)

theorem critical_scale : (3/10:ℝ) ^ critical = 1/2 := by
  have l : 0 < Real.log (10/3) := Real.log_pos (by norm_num)
  have p : (10/3:ℝ)^critical = 2 := by
    rw [Real.rpow_def_of_pos (by norm_num), critical, mul_div_cancel₀ _ l.ne',
      Real.exp_log (by norm_num)]
  rw [show (3/10:ℝ) = (10/3:ℝ)⁻¹ by norm_num, Real.inv_rpow (by norm_num), p, one_div]

private theorem critical_mean_bound {a b t : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a+b ≤ 2*t) :
    a ^ critical + b ^ critical ≤ 2 * t ^ critical := by
  rcases le_or_gt t 0 with ht | ht
  · have ta : a = 0 := by linarith
    have tb : b = 0 := by linarith
    have tt : t = 0 := by linarith
    simp [ta, tb, tt, Real.zero_rpow critical_pos.ne']
  have hc := critical_pos.le
  have hc' := sub_nonneg.mpr critical_lt_one.le
  have h₁ := Real.geom_mean_le_arith_mean2_weighted hc hc' ha ht.le (by ring)
  have h₂ := Real.geom_mean_le_arith_mean2_weighted hc hc' hb ht.le (by ring)
  apply le_of_mul_le_mul_right _ (Real.rpow_pos_of_pos ht (1-critical))
  rw [add_mul, mul_assoc, ← Real.rpow_add ht, add_sub_cancel, Real.rpow_one]
  linarith [mul_le_mul_of_nonneg_left h hc]

theorem two_widths {a b d : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a+b ≤ 6/10*d) :
    a ^ critical + b ^ critical ≤ d ^ critical := by
  have hd : 0 ≤ d := by linarith
  refine (critical_mean_bound ha hb (t := 3/10*d) (by linarith)).trans ?_
  rw [Real.mul_rpow (by norm_num) hd, critical_scale]
  linarith

theorem four_widths {a b c e d : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (he : 0 ≤ e)
    (h : a+b+c+e ≤ 36/100*d) :
    a ^ critical + b ^ critical + c ^ critical + e ^ critical ≤ d ^ critical := by
  have x := two_widths (d := 10/6*(a+b)) ha hb (by linarith)
  have y := two_widths (d := 10/6*(c+e)) hc he (by linarith)
  rw [add_assoc (a ^ critical + b ^ critical)]
  exact (add_le_add x y).trans (two_widths (by positivity) (by positivity) (by linarith))

#print axioms two_widths
#print axioms four_widths
end Crease.Balance
