import Source20
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity.Basic
import Mathlib.Tactic.Ring

/-!
A fixed number of added turns and a fixed left extension do not change
the exponential rate of a family of affordable words. The same threshold
works for every turn budget satisfying the original rate bound.
-/
namespace Crease.Entropy
open Filter Real
open scoped Topology

theorem speed {a b : ℝ} (ha : 0 ≤ a) (hab : a < b) (m : ℕ) :
    ∀ᶠ n : ℕ in atTop, ∀ t : ℕ, (t : ℝ)*Real.log n/(n : ℝ) ≤ a →
      Real.log 2 + ((t+m : ℕ):ℝ)*Real.log (8*((n+m : ℕ):ℝ)) ≤ b*((n+m : ℕ):ℝ) := by
  let C := log 2 + (m:ℝ)*log 16
  have hnat : Tendsto (fun n : ℕ => (n:ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have ln : Tendsto (fun n : ℕ => log n) atTop atTop := tendsto_log_atTop.comp hnat
  have sub : Tendsto (fun n : ℕ => log n / (n:ℝ)) atTop (𝓝 0) :=
    isLittleO_log_id_atTop.tendsto_div_nhds_zero.comp hnat
  have lim : Tendsto (fun n : ℕ =>
      a + (a/log n)*log 16 + (m:ℝ)*(log n / (n:ℝ)) + C/(n:ℝ)) atTop (𝓝 a) := by
    simpa only [zero_mul,mul_zero,add_zero] using
      (((tendsto_const_nhds (x:=a)).add ((ln.const_div_atTop a).mul_const (log 16))).add
        (sub.const_mul (m:ℝ))).add (hnat.const_div_atTop C)
  filter_upwards [lim.eventually_le_const hab, hnat.eventually_gt_atTop 1,
    eventually_ge_atTop m] with n hm hn hmn
  intro t ht
  have hn' : 0 < (n:ℝ) := zero_lt_one.trans hn
  have hmn' : (m:ℝ) ≤ n := Nat.cast_le.mpr hmn
  have tl : (t:ℝ)*log n ≤ a*n := (div_le_iff₀ hn').mp ht
  have tb : (t:ℝ) ≤ a/log n*n := by
    rw [div_mul_eq_mul_div]
    exact (le_div_iff₀ (log_pos hn)).mpr tl
  have log16 : 0 ≤ log 16 := log_nonneg (by norm_num)
  have large : log (8*((n:ℝ)+m)) ≤ log 16 + log n := by
    rw [← log_mul (by norm_num : (16:ℝ) ≠ 0) hn'.ne']
    exact log_le_log (by positivity) (by linarith only [hmn'])
  rw [Nat.cast_add,Nat.cast_add]
  calc
    _ ≤ log 2 + ((t:ℝ)+m)*(log 16 + log n) :=
      add_le_add le_rfl (mul_le_mul_of_nonneg_left large (by positivity))
    _ = t*log n + t*log 16 + m*log n + C := by unfold C;ring
    _ ≤ a*n + (a/log n*n)*log 16 + m*log n + C :=
      add_le_add (add_le_add (add_le_add tl (mul_le_mul_of_nonneg_right tb log16))
        le_rfl) le_rfl
    _ = (a + (a/log n)*log 16 + (m:ℝ)*(log n / (n:ℝ)) + C/(n:ℝ))*n := by
      rw [add_mul, add_mul, add_mul, div_mul_cancel₀ _ hn'.ne',
        mul_assoc (m:ℝ), div_mul_cancel₀ _ hn'.ne', mul_right_comm (a/log n)]
    _ ≤ b*n := mul_le_mul_of_nonneg_right hm hn'.le
    _ ≤ b*((n:ℝ)+m) := mul_le_mul_of_nonneg_left
      (le_add_of_nonneg_right (Nat.cast_nonneg _)) (ha.trans hab.le)

#print axioms speed
end Crease.Entropy
