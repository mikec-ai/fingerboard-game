import Half

/-! Independent check of the conclusion using full mass, a joint
three-target failure witness and the conventional Fourier decay weight. -/
namespace Crease.Balance
open MeasureTheory Set
open scoped ENNReal

theorem referee :
    ∃ (s : Set ℝ) (μ : Measure ℝ),
      IsCompact s ∧ IsProbabilityMeasure μ ∧ μ s = 1 ∧
      dimH s = ENNReal.ofReal (1/2) ∧
      (∀ b r : ℝ, 0 < r → ¬ ∃ f : Fin 3 → ℝ, (∀ i, f i ∈ s) ∧
        ∀ i, |f i - (b + i.val*r)| < r/14) ∧
      ∀ α : ℝ, 0 ≤ α → α < 1/2 → ∃ C : ℝ, ∀ x : ℝ,
        ‖∫ u : ℝ, Complex.exp (((-(2 * Real.pi) * u * x : ℝ) : ℂ) * Complex.I) ∂μ‖ ≤
          C / (1 + |x|)^(α/2) := by
  obtain ⟨s,μ,compact,_,prob,zero,_,dim,_,_,_,avoid,decay⟩ := half_salem
  letI := prob
  have one : μ s = 1 := by
    simpa only [zero, add_zero, measure_univ] using
      measure_add_measure_compl (μ:=μ) compact.isClosed.measurableSet
  refine ⟨s,μ,compact,prob,one,dim,?_,?_⟩
  · rintro b r hr ⟨f,inS,small⟩
    obtain ⟨i,hi⟩ := avoid b r hr
    exact not_lt_of_ge (hi _ (inS i)) (small i)
  intro α hα lα
  have ht : 0 ≤ α/2 := by positivity
  obtain ⟨C,hC⟩ := decay (α/2) ht (by linarith)
  have c0 : 0 ≤ C := by simpa using (norm_nonneg _).trans (hC 0)
  refine ⟨C*2^(α/2),fun x => (hC x).trans ?_⟩
  rw [div_le_div_iff₀ (by positivity) (by positivity), mul_assoc,
    ← Real.mul_rpow (by positivity) (by positivity)]
  refine mul_le_mul_of_nonneg_left (Real.rpow_le_rpow (by positivity) ?_ ht) c0
  linarith [le_max_left (1:ℝ) |x|, le_max_right (1:ℝ) |x|]

#print axioms referee
end Crease.Balance
