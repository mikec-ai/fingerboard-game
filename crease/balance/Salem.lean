import Fixed
import Mathlib.Topology.MetricSpace.HausdorffDimension

/-! Compact progression-free sets with matching Hausdorff and Fourier
exponents. The decay estimates are stated for all subcritical powers. -/
namespace Crease.Balance
open MeasureTheory Set Filter
open scoped ENNReal NNReal
noncomputable section

theorem fixed_dimension (m : Mask) (hk : 1 < m.K) (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) :
    dimH (limitSet a) = ENNReal.ofReal (exponent m) := by
  obtain ⟨lo,hi⟩ := fixed_size m hk a start step
  have pos : 0 < (3 * (m.K:ℝ≥0∞))⁻¹ := ENNReal.inv_pos.mpr (by finiteness)
  let d : ℝ≥0 := ⟨exponent m, (exponent_range m hk).1.le⟩
  have dim := dimH_of_hausdorffMeasure_ne_zero_ne_top (d:=d) (s:=limitSet a)
    (pos.trans_le lo).ne' (hi.trans_lt ENNReal.one_lt_top).ne
  exact dim.trans (ENNReal.coe_nnreal_eq d)

/-- A single compact set and a single probability law for all exponents.
Its critical Hausdorff measure is positive and finite. -/
theorem fixed_salem (m : Mask) (hk : 1 < m.K) (safe : delayedSafe m) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) ∧
      IsCompact (limitSet a) ∧ limitSet a ⊆ Icc (0:ℝ) 1 ∧
      Carries (limitSet a) (pathLaw a) ∧
      dimH (limitSet a) = ENNReal.ofReal (exponent m) ∧
      (3 * (m.K:ℝ≥0∞))⁻¹ ≤ Measure.hausdorffMeasure (exponent m) (limitSet a) ∧
      Measure.hausdorffMeasure (exponent m) (limitSet a) ≤ 1 ∧
      (∀ x ∈ limitSet a, ∀ y ∈ limitSet a, ∀ z ∈ limitSet a,
        x + z = 2*y → x = y ∧ y = z) ∧
      ∀ t : ℝ, 0 ≤ t → 2*t < exponent m → PowerDecay (pathLaw a) t := by
  obtain ⟨a,start,step,compact,unit,law,decay⟩ := fixed_tower m hk
  obtain ⟨lo,hi⟩ := fixed_size m hk a start step
  exact ⟨a,start,step,compact,unit,law,fixed_dimension m hk a start step,lo,hi,
    fun _ hx _ hy _ hz => delayed_avoids (masks := fun _ => m) (fun _ => safe)
      a start step hx hy hz,decay⟩

#print axioms fixed_salem
end
end Crease.Balance
