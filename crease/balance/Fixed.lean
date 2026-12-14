import MeasureSize
import Cover
import Density
import Avoid

/-! The same fixed-mask construction supplies the measure, critical
Hausdorff measure estimates, and power decay for all subcritical exponents. -/
namespace Crease.Balance
open MeasureTheory Set Filter
open scoped ENNReal
noncomputable section

def exponent (m : Mask) := Real.log m.K / Real.log m.M

theorem exponent_range (m : Mask) (hk : 1 < m.K) :
    0 < exponent m ∧ exponent m ≤ 1 := by
  have h : m.K ≤ m.M := by
    simpa using Fintype.card_le_of_injective m.digit m.digit.injective
  have hb := Real.log_pos (Nat.one_lt_cast.mpr m.base)
  exact ⟨div_pos (Real.log_pos (Nat.one_lt_cast.mpr hk)) hb,
    (div_le_one hb).mpr (Real.log_le_log (Nat.cast_pos.mpr m.nonempty)
      (Nat.cast_le.mpr h))⟩

theorem fixed_size (m : Mask) (hk : 1 < m.K) (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) :
    (3 * (m.K:ℝ≥0∞))⁻¹ ≤ Measure.hausdorffMeasure (exponent m) (limitSet a) ∧
    Measure.hausdorffMeasure (exponent m) (limitSet a) ≤ 1 := by
  have hp : 0 < (m.K:ℝ≥0∞) := Nat.cast_pos.mpr m.nonempty
  exact ⟨content_lower (closed_limitSet a).measurableSet
    (carries_path (masks := fun _ => m) step) (pos_iff_ne_zero.mpr (mul_ne_zero (by norm_num) hp.ne')) (by finiteness)
    (fixed_density m hk a start step), fixed_cover m a start step⟩

theorem fixed_tower (m : Mask) (hk : 1 < m.K) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) ∧
      IsCompact (limitSet a) ∧ limitSet a ⊆ Icc (0:ℝ) 1 ∧
      Carries (limitSet a) (pathLaw a) ∧
      ∀ t : ℝ, 0 ≤ t → 2*t < exponent m → PowerDecay (pathLaw a) t := by
  obtain ⟨a,start,step,compact,unit,law,_,decay⟩ := measure_tower (fun _ => m)
  refine ⟨a,start,step,compact,unit,law,fun t ht gap => ?_⟩
  obtain ⟨d,lt,hd⟩ := exists_between gap
  exact decay t d ht (by linarith [(exponent_range m hk).2]) lt
    (fixed_growth m a start step hd)

#print axioms fixed_size
#print axioms fixed_tower
end
end Crease.Balance
