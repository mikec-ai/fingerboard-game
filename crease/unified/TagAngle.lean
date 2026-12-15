import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-! The translation uses a finite grid of size Q² and n independent
uniform draws. At every frequency in the annulus the angle is small,
yet the normalized geometric sum decays faster than any fixed power. -/
namespace Crease.Transfer
open Filter Topology

private theorem angle_test {q n m R u c d δ : ℝ}
    (hq : 0 < q) (hn : 1 ≤ n) (hm : 0 < m) (hr : 0 < R) (hc : 0 < c) (hd : 0 < d)
    (lo : c * R ≤ |u|) (hi : |u| ≤ d * R)
    (small : Real.log m + Real.log d + Real.log R ≤ Real.log (1/2) + 3 * Real.log q)
    (gain : Real.log 4 - Real.log c + 2*n + Real.log q ≤ (1-δ) * Real.log R) :
    let θ := u / (n^2 * q^2 * q)
    0 < |θ| ∧ m * |θ| ≤ 1/2 ∧ 4 / (q^2 * |θ|) ≤ R ^ (-δ) := by
  have pn : 0 < n := zero_lt_one.trans_le hn
  have den : 0 < n^2 * q^2 * q := by positivity
  have pu := (mul_pos hc hr).trans_le lo
  have ptr := div_pos pu den
  have base : 0 < q^2 * (|u| / (n^2 * q^2 * q)) := mul_pos (pow_pos hq 2) ptr
  have left := Real.log_le_log (mul_pos hc hr) lo
  have right := Real.log_le_log pu hi
  rw [Real.log_mul hc.ne' hr.ne'] at left
  rw [Real.log_mul hd.ne' hr.ne'] at right
  dsimp only
  rw [abs_div, abs_of_pos den]
  refine ⟨ptr, ?_, ?_⟩
  · rw [← Real.log_le_log_iff (mul_pos hm ptr) (by norm_num : (0:ℝ) < 1 / 2),
        Real.log_mul hm.ne' ptr.ne', Real.log_div pu.ne' den.ne',
        Real.log_mul (by positivity) hq.ne', Real.log_mul (by positivity) (by positivity),
        Real.log_pow, Real.log_pow, Nat.cast_ofNat]
    linarith only [right, small, Real.log_nonneg hn]
  · rw [← Real.log_le_log_iff (div_pos (by norm_num) base) (Real.rpow_pos_of_pos hr _),
        Real.log_div (by norm_num) base.ne', Real.log_mul (by positivity) ptr.ne',
        Real.log_div pu.ne' den.ne', Real.log_mul (by positivity) hq.ne',
        Real.log_mul (by positivity) (by positivity), Real.log_pow, Real.log_pow,
        Nat.cast_ofNat, Real.log_rpow hr]
    linarith only [left, gain, Real.log_le_self pn.le]

/-- On a full frequency annulus, all selected angles meet the hypotheses
of the geometric sum bound, uniformly for each fixed moment order m. -/
theorem grid_angle_decay {j Q : ℝ → ℕ} {α : ℝ} {m : ℕ} (hm : 0 < m)
    (high : α < 1)
    (steps : Tendsto j atTop atTop)
    (cost : Tendsto (fun R => (j R : ℝ) / Real.log R) atTop (𝓝 0))
    (lower : ∀ᶠ R in atTop, (1/2) * Real.log R ≤ Real.log (Q R))
    (upper : ∀ᶠ R in atTop, Real.log (Q R) ≤ α * Real.log R) (A : ℝ) :
    ∀ᶠ R in atTop, 0 < Q R ∧ 0 < j R ∧
      ∀ ξ : ℝ, R / 2 ≤ |ξ| → |ξ| ≤ 3 * R →
      let H := (Q R)^2
      let θ := -2 * Real.pi * ξ / ((j R : ℝ)^2 * (H:ℝ) * (Q R:ℝ))
      0 < |θ| ∧ (m:ℝ) * |θ| ≤ 1/2 ∧ (4 / ((H:ℝ) * |θ|))^(j R) ≤ R ^ (-A) := by
  let δ := (1 - α) / 2
  have hδ : 0 < δ := by unfold δ; linarith
  have shrink := Real.tendsto_log_atTop.const_div_atTop
    (Real.log m + Real.log (6 * Real.pi) - Real.log (1/2))
  have overhead := (Real.tendsto_log_atTop.const_div_atTop (Real.log 4 - Real.log Real.pi)).add
    (cost.const_mul 2)
  rw [mul_zero,add_zero] at overhead
  have sample : Tendsto (fun R => δ * (j R:ℝ)) atTop atTop :=
    (tendsto_natCast_atTop_atTop.comp steps).const_mul_atTop hδ
  filter_upwards [steps.eventually (eventually_gt_atTop 0), lower, upper,
    eventually_gt_atTop 1, shrink.eventually (gt_mem_nhds (by norm_num : (0:ℝ) < 1/2)),
    overhead.eventually (gt_mem_nhds hδ), sample.eventually (eventually_ge_atTop A)]
    with R hj lo hi hr small budget many
  have logR := Real.log_pos hr
  have hq : 0 < Q R := by
    by_contra! neg
    rw [Nat.eq_zero_of_le_zero neg, Nat.cast_zero, Real.log_zero] at lo
    linarith only [lo, logR]
  have ok := (div_lt_iff₀ logR).mp small
  rw [← mul_div_assoc, ← add_div] at budget
  have pay := (div_lt_iff₀ logR).mp budget
  refine ⟨hq,hj,?_⟩
  intro ξ hlo hhi
  dsimp only
  rw [Nat.cast_pow]
  have lowerU : Real.pi * R ≤ |(-2:ℝ) * Real.pi * ξ| := by
    rw [abs_mul, abs_mul, abs_neg, abs_of_pos (by norm_num), abs_of_pos Real.pi_pos]
    linarith only [mul_le_mul_of_nonneg_left hlo Real.pi_pos.le]
  have upperU : |(-2:ℝ) * Real.pi * ξ| ≤ (6 * Real.pi) * R := by
    rw [abs_mul, abs_mul, abs_neg, abs_of_pos (by norm_num), abs_of_pos Real.pi_pos]
    linarith only [mul_le_mul_of_nonneg_left hhi Real.pi_pos.le]
  obtain ⟨p,admit,factor⟩ := angle_test (δ := δ) (Nat.cast_pos.mpr hq)
    (Nat.one_le_cast.mpr hj) (Nat.cast_pos.mpr hm) (zero_lt_one.trans hr) Real.pi_pos
    (by positivity) lowerU upperU (by linarith only [lo,ok])
    (by unfold δ at *; linarith only [hi,pay])
  refine ⟨p, admit, (pow_le_pow_left₀ (by positivity) factor (j R)).trans ?_⟩
  rw [← Real.rpow_mul_natCast (zero_le_one.trans hr.le)]
  apply Real.rpow_le_rpow_of_exponent_le hr.le
  linarith only [many]

#print axioms grid_angle_decay
end Crease.Transfer
