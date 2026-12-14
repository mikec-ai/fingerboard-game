import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity.Basic
import Mathlib.Tactic.Ring

/-!
Left endpoints of equal cells. The parent index p i and child index a
give one integer label at denominator P * M. We use the negative sign
in the Fourier phase, with false for cosine and true for sine.
-/
namespace Crease.Balance
open Real

variable {P M N : ℕ}

private noncomputable def speed (p : Fin N → Fin P) (i : Fin N) (a : Fin M) : ℝ :=
  -(2 * π) * (((p i).val * M + a.val : ℕ) / ((P * M : ℕ) : ℝ))

noncomputable def wave (p : Fin N → Fin P) (i : Fin N) (a : Fin M) (b : Bool) (x : ℝ) : ℝ :=
  if b then sin (speed p i a * x) else cos (speed p i a * x)

/-- These are precisely the two components of the Fourier character. -/
theorem wave_character (p : Fin N → Fin P) (i : Fin N) (a : Fin M) (x : ℝ) :
    Complex.exp (((-(2 * π) * (((p i).val * M + a.val : ℕ) /
      ((P * M : ℕ) : ℝ)) * x : ℝ) : ℂ) * Complex.I) =
    (wave p i a false x : ℂ) + (wave p i a true x : ℂ) * Complex.I := by
  rw [Complex.exp_mul_I]
  simp [wave, speed]

theorem wave_bound (p : Fin N → Fin P) (i : Fin N) (a : Fin M) (b : Bool) (x : ℝ) :
    |wave p i a b x| ≤ 1 := by
  unfold wave
  split
  · exact abs_sin_le_one _
  · exact abs_cos_le_one _

/-- A local use of the Taylor remainder avoids importing differential
calculus for the standard Lipschitz estimate. -/
private theorem small_sine (x : ℝ) : |sin x| ≤ |x| := by
  have aux (y : ℝ) (hy : 0 ≤ y) : |sin y| ≤ y := by
    rcases le_total y 1 with h|h
    · have s := le_of_abs_le (sin_bound (show |y| ≤ 1 by rwa [abs_of_nonneg hy]))
      rw [abs_of_nonneg hy] at s
      rw [abs_of_nonneg (sin_nonneg_of_nonneg_of_le_pi hy (by linarith [two_le_pi]))]
      linarith [pow_le_pow_of_le_one hy h (show 3 ≤ 4 by decide), pow_nonneg hy 3]
    · exact (abs_sin_le_one y).trans h
  rcases le_total 0 x with h|h
  · simpa only [abs_of_nonneg h] using aux x h
  · simpa only [abs_of_nonpos h, sin_neg, abs_neg] using aux (-x) (neg_nonneg.mpr h)

/-- The length of a chord on the unit circle is at most its arc length. -/
theorem chord (t : ℝ) : ‖Complex.exp ((t:ℂ) * Complex.I) - 1‖ ≤ |t| := by
  apply (sq_le_sq₀ (norm_nonneg _) (abs_nonneg _)).mp
  rw [Complex.sq_norm, Complex.normSq_sub, ← Complex.sq_norm,
      Complex.norm_exp_ofReal_mul_I, Complex.normSq_one, map_one,
      mul_one, Complex.exp_ofReal_mul_I_re, sq_abs]
  have twice := cos_two_mul' (t / 2)
  rw [show 2 * (t / 2) = t by ring] at twice
  have h := sq_le_sq.mpr (small_sine (t / 2))
  linarith [sin_sq_add_cos_sq (t / 2)]

private theorem trig_lip (b : Bool) (x y : ℝ) :
    |(if b then sin x else cos x) - (if b then sin y else cos y)| ≤ |x - y| := by
  have half : 2 * |sin ((x-y)/2)| ≤ |x-y| := by
    have h := small_sine ((x-y)/2)
    rw [abs_div, abs_of_pos (by norm_num : (0:ℝ) < 2)] at h
    linarith
  cases b
  · simp only [Bool.false_eq_true, if_false, cos_sub_cos, abs_mul, abs_neg,
      abs_of_pos (by norm_num : (0:ℝ) < 2)]
    rw [mul_right_comm]
    exact (mul_le_of_le_one_right (by positivity) (abs_sin_le_one _)).trans half
  · simp only [if_true, sin_sub_sin, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
    exact (mul_le_of_le_one_right (by positivity) (abs_cos_le_one _)).trans half

private theorem child_lt (p : Fin N → Fin P) (i : Fin N) (a : Fin M) :
    (p i).val * M + a.val < P * M :=
  (Nat.add_lt_add_left a.isLt _).trans_le
    (by rw [← Nat.succ_mul]; exact Nat.mul_le_mul_right M (p i).isLt)

theorem wave_period (p : Fin N → Fin P) (i : Fin N) (a : Fin M) (b : Bool) :
    Function.Periodic (wave p i a b) ((P*M : ℕ):ℝ) := by
  intro x
  have hQ : ((P*M : ℕ):ℝ) ≠ 0 :=
    Nat.cast_ne_zero.mpr (Nat.zero_lt_of_lt (child_lt p i a)).ne'
  have step : speed p i a * ((P*M : ℕ):ℝ) =
      -(((p i).val * M + a.val : ℕ) : ℝ) * (2 * π) := by
    rw [speed, mul_assoc, div_mul_cancel₀ _ hQ]
    ring
  unfold wave
  rw [mul_add, step, neg_mul, ← sub_eq_add_neg, sin_sub_nat_mul_two_pi, cos_sub_nat_mul_two_pi]

theorem wave_lip (p : Fin N → Fin P) (i : Fin N) (a : Fin M) (b : Bool) (x y : ℝ) :
    |wave p i a b x - wave p i a b y| ≤ (2*π)*|x-y| := by
  have cell := child_lt p i a
  have rate : |speed p i a| ≤ 2 * π := by
    rw [speed, abs_mul, abs_neg, abs_of_pos (show 0 < 2 * π by positivity),
      abs_of_nonneg (by positivity)]
    exact mul_le_of_le_one_right (by positivity)
      ((div_le_one (Nat.cast_pos.mpr (Nat.zero_lt_of_lt cell))).mpr (by exact_mod_cast cell.le))
  refine (trig_lip b (speed p i a * x) (speed p i a * y)).trans ?_
  rw [← mul_sub, abs_mul]
  exact mul_le_mul_of_nonneg_right rate (abs_nonneg _)

#print axioms wave_character
#print axioms wave_bound
#print axioms wave_period
#print axioms wave_lip
#print axioms chord
end Crease.Balance
