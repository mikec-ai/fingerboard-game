import Salem

/-! The fully expanded base-four example. All three approximation errors
are compared with the same prescribed gap. The witnesses may coincide. -/
namespace Crease.Balance
open MeasureTheory Set
open scoped ENNReal

theorem progressions {s : Set ℝ}
    (margin : ∀ x ∈ s, ∀ y ∈ s, ∀ z ∈ s, |x-z| ≤ 7 * |x+z-2*y|)
    (b r : ℝ) :
    ∃ i : Fin 3, ∀ u ∈ s, r/14 ≤ |u - (b + i.val*r)| := by
  by_contra! bad
  obtain ⟨x,hx,px⟩ := bad 0
  obtain ⟨y,hy,py⟩ := bad 1
  obtain ⟨z,hz,pz⟩ := bad 2
  norm_num [abs_lt] at px py pz
  have h := (neg_le_abs (x-z)).trans (margin x hx y hy z hz)
  rcases le_total 0 (x+z-2*y) with pos|neg
  · rw [abs_of_nonneg pos] at h
    linarith
  · rw [abs_of_nonpos neg] at h
    linarith

/-- No mask, growth, separation or analytic hypotheses remain. -/
theorem half_salem :
    ∃ (s : Set ℝ) (μ : Measure ℝ),
      IsCompact s ∧ s ⊆ Icc (0:ℝ) 1 ∧
      IsProbabilityMeasure μ ∧ μ sᶜ = 0 ∧
      (∀ x ∈ s, ∀ r : ℝ, 0 < r → 0 < μ (Metric.ball x r)) ∧
      dimH s = ENNReal.ofReal (1/2) ∧
      (6:ℝ≥0∞)⁻¹ ≤ Measure.hausdorffMeasure (1/2) s ∧
      Measure.hausdorffMeasure (1/2) s ≤ 1 ∧
      (∀ x ∈ s, ∀ y ∈ s, ∀ z ∈ s, x + z = 2*y → x = y ∧ y = z) ∧
      (∀ b r : ℝ, 0 < r → ∃ i : Fin 3, ∀ u ∈ s, r/14 ≤ |u - (b + i.val*r)|) ∧
      ∀ t : ℝ, 0 ≤ t → t < 1/4 → ∃ C : ℝ, ∀ x : ℝ,
        ‖∫ u : ℝ, Complex.exp (((-(2 * Real.pi) * u * x : ℝ) : ℂ) * Complex.I) ∂μ‖ ≤
          C / (max 1 |x|)^t := by
  obtain ⟨a,start,step,compact,unit,law,dim,lo,hi,avoid,decay⟩ :=
    fixed_salem fourMask (by decide) four_safe
  rw [show exponent fourMask = 1/2 from four_ratio] at dim lo hi decay
  rw [show fourMask.K = 2 from rfl] at lo
  norm_num at lo
  exact ⟨limitSet a, pathLaw a, compact, unit, law.1, law.2.1, law.2.2, dim, lo, hi, avoid,
    fun b r _ => progressions (fun _ hx _ hy _ hz => four_margin a start step hx hy hz) b r,
    fun t ht ht' => decay t ht (by linarith)⟩

#print axioms half_salem
end Crease.Balance
