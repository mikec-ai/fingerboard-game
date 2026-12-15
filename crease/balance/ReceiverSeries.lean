import MeasureBridge
import Mathlib.Analysis.PSeries

/-! Sampling a power-decaying transform at any nonzero frequency spacing
gives a summable sequence after raising the norm to a sufficient power. -/
namespace Crease.Balance
open MeasureTheory Filter

theorem sampled_power_summable {μ : Measure ℝ} {t : ℝ} (decay : PowerDecay μ t)
    (ht : 0 ≤ t) {p : ℕ} (hp : 1 < t*p) {a : ℝ} (ha : a ≠ 0) :
    Summable (fun k : ℤ => ‖transform μ (a * (k:ℝ))‖^p) := by
  obtain ⟨C,hC⟩ := decay
  have bound := (Real.summable_abs_int_rpow hp).mul_left ((|C| / |a|^t)^p)
  refine bound.of_norm_bounded_eventually _ ?_
  filter_upwards [eventually_cofinite_ne (0:ℤ)] with k hk
  have kn : (k:ℝ) ≠ 0 := by exact_mod_cast hk
  have pos := abs_pos.mpr (mul_ne_zero ha kn)
  have cmp := Real.rpow_le_rpow pos.le (le_max_right 1 _) ht
  have step := (hC (a*k)).trans (div_le_div_of_nonneg_right (le_abs_self C)
    (Real.rpow_nonneg (pos.le.trans (le_max_right 1 _)) t))
  have small := step.trans (div_le_div_of_nonneg_left (abs_nonneg C)
    (Real.rpow_pos_of_pos pos t) cmp)
  rw [Real.norm_of_nonneg (by positivity), Real.rpow_neg (abs_nonneg _),
      Real.rpow_mul_natCast (abs_nonneg _), ← inv_pow, ← mul_pow]
  refine pow_le_pow_left₀ (norm_nonneg _) (small.trans_eq ?_) p
  rw [abs_mul, Real.mul_rpow (abs_nonneg _) (abs_nonneg _), div_mul_eq_div_div,
    div_eq_mul_inv _ (|(k:ℝ)|^t)]

theorem receiver_summable {μ : Measure ℝ} {t : ℝ} (decay : PowerDecay μ t)
    (ht : 1/4 < t) {a : ℝ} (ha : a ≠ 0) :
    Summable (fun k : ℤ => ‖transform μ (a * (k:ℝ))‖^4) :=
  sampled_power_summable decay (by linarith) (by norm_num; linarith) ha

#print axioms sampled_power_summable
#print axioms receiver_summable
end Crease.Balance
