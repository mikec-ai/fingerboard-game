import MeasureBridge
import Mathlib.MeasureTheory.Measure.Regular

/-! Normalize a restriction to a positive compact subset. Only the
summability hypothesis is transported. The restriction need not satisfy
a pointwise power decay estimate. -/
namespace Crease.Balance
open MeasureTheory

theorem compact_powers {h : ℕ} {μ : Measure ℝ} (prob : IsProbabilityMeasure μ)
    {E : Set ℝ} (hE : MeasurableSet E) (mass : μ E ≠ 0)
    (powers : ∀ K : Set ℝ, ∀ b : ℝ, b ≠ 0 →
      Summable fun k : ℤ => ‖transform (μ.restrict K) (b*(k:ℝ))‖^(2*h)) :
    ∃ K ⊆ E, ∃ ν : Measure ℝ, IsCompact K ∧ (IsProbabilityMeasure ν ∧ ν Kᶜ = 0) ∧
      ∀ b : ℝ, b ≠ 0 → Summable fun k : ℤ => ‖transform ν (b*(k:ℝ))‖^(2*h) := by
  haveI : IsProbabilityMeasure μ := prob
  obtain ⟨K,sub,compact,pos⟩ := hE.exists_lt_isCompact (pos_iff_ne_zero.mpr mass)
  refine ⟨K,sub,(μ K)⁻¹ • μ.restrict K,compact,⟨⟨?_⟩,?_⟩,?_⟩
  · rw [Measure.smul_apply, Measure.restrict_apply_univ, smul_eq_mul]
    exact ENNReal.inv_mul_cancel pos.ne' (measure_ne_top μ K)
  · rw [Measure.smul_apply, Measure.restrict_apply compact.measurableSet.compl,
      Set.compl_inter_self, measure_empty, smul_zero]
  · intro b hb
    refine ((powers K b hb).mul_left (‖(μ K)⁻¹.toReal‖^(2*h))).congr fun k => ?_
    rw [transform, transform, integral_smul_measure, norm_smul, mul_pow]

#print axioms compact_powers
end Crease.Balance
