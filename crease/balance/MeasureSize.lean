import MeasureBridge
import Mathlib.MeasureTheory.Measure.Hausdorff

/-! A small-set mass bound gives a lower Hausdorff measure bound with
its constant. This step is independent of digits and of Fourier analysis. -/
namespace Crease.Balance
open MeasureTheory
open scoped ENNReal

theorem content_lower {s : Set ℝ} {μ : Measure ℝ} {d : ℝ} {C : ℝ≥0∞}
    (hs : MeasurableSet s) (law : Carries s μ) (hc : 0 < C) (hf : C ≠ ⊤)
    (bound : ∀ u : Set ℝ, EMetric.diam u ≤ 1/2 → μ u ≤ C * EMetric.diam u ^ d) :
    C⁻¹ ≤ Measure.hausdorffMeasure d s := by
  letI : IsProbabilityMeasure μ := law.1
  have total : μ s = 1 := by
    simpa only [law.2.1,add_zero,measure_univ] using measure_add_measure_compl (μ := μ) hs
  have h : C⁻¹ • μ ≤ Measure.hausdorffMeasure d := by
    apply Measure.le_hausdorffMeasure d _ (1/2) (by norm_num)
    intro u hu
    rw [Measure.smul_apply, smul_eq_mul, ENNReal.inv_mul_le_iff hc.ne' hf]
    exact bound u hu
  have l := Measure.le_iff.mp h s hs
  simpa only [Measure.smul_apply,smul_eq_mul,total,mul_one] using l

#print axioms content_lower
end Crease.Balance
