import MomentIntegral
import Wave

/-! Frequency estimates for the character actually used in the row
integral. The chord estimate comes from the earlier Fourier construction. -/
namespace Crease.Transfer
open MeasureTheory Filter

theorem fourier_bound (μ : Measure ℝ) [IsProbabilityMeasure μ] (x : ℝ) :
    ‖fourierAt μ x‖ ≤ 1 := by
  have bound : ∀ᵐ z ∂μ, ‖charPhase x z‖ ≤ 1 :=
    Eventually.of_forall fun z => (Complex.norm_exp_ofReal_mul_I _).le
  simpa [fourierAt] using norm_integral_le_of_norm_le_const bound

theorem charPhase_lip (x y z : ℝ) (hz : z ∈ Set.Icc (0:ℝ) 1) :
    ‖charPhase x z - charPhase y z‖ ≤ 2 * Real.pi * |x-y| := by
  have factor : charPhase x z = charPhase (x-y) z * charPhase y z := by
    unfold charPhase
    rw [← Complex.exp_add, ← add_mul, ← Complex.ofReal_add, ← add_mul, ← mul_add,
      sub_add_cancel]
  rw [factor, ← sub_one_mul, norm_mul, show ‖charPhase y z‖ = 1 from
    Complex.norm_exp_ofReal_mul_I _, mul_one]
  refine (Crease.Balance.chord (-2 * Real.pi * (x-y) * z)).trans ?_
  rw [abs_mul, abs_mul, abs_mul, abs_neg, abs_of_pos (by norm_num : (0:ℝ) < 2),
    abs_of_pos Real.pi_pos, abs_of_nonneg hz.1]
  exact mul_le_of_le_one_right (by positivity) hz.2

theorem fourier_lip (μ : Measure ℝ) [IsProbabilityMeasure μ]
    (unit : ∀ᵐ z ∂μ, z ∈ Set.Icc (0:ℝ) 1) (x y : ℝ) :
    ‖fourierAt μ x - fourierAt μ y‖ ≤ 2 * Real.pi * |x-y| := by
  have int (ξ : ℝ) : Integrable (charPhase ξ) μ :=
    (integrable_const (1:ℝ)).mono' (charPhase_continuous ξ).aestronglyMeasurable
      (Eventually.of_forall fun _ => (Complex.norm_exp_ofReal_mul_I _).le)
  rw [fourierAt, fourierAt, ← integral_sub (int x) (int y)]
  simpa using norm_integral_le_of_norm_le_const
    (f := fun z => charPhase x z - charPhase y z)
    (unit.mono fun z hz => charPhase_lip x y z hz)

#print axioms fourier_bound
#print axioms fourier_lip
end Crease.Transfer
