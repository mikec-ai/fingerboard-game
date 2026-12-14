import PathLaw
import KernelLimit
import Oscillation

/-! Actual Fourier integrals of the path measure. Coupling gives an
explicit error for the left-endpoint approximation at each frequency. -/
namespace Crease.Balance
open MeasureTheory Real Filter Topology
noncomputable section

/-- Convention: the character at spatial point u is exp(-2πiux). -/
def transform (μ : Measure ℝ) (x : ℝ) : ℂ := ∫ u, tone x u ∂μ

def endpointIntegral (a : Level) (x : ℝ) : ℂ :=
  ∫ y, tone x (left a y) ∂sourceLaw

theorem coeff_eq (a : Level) (x : ℝ) :
    coeff a x = endpointIntegral a x * kernel a.P x := by
  have avg : endpointIntegral a x = (∑ i, phase a.P (a.labels i).val x) / a.N :=
    slot_integral a.nonempty (fun i => phase a.P (a.labels i).val x)
  rw [avg, div_mul_eq_mul_div, Finset.sum_mul]
  rfl

theorem tone_integrable {g : ℝ → ℝ} (hg : Measurable g) (x : ℝ) :
    Integrable (fun y => tone x (g y)) sourceLaw := by
  refine (integrable_const (1:ℝ)).mono'
    (((tone_continuous x).measurable.comp hg).aestronglyMeasurable) ?_
  exact Eventually.of_forall fun y => (tone_norm x (g y)).le

variable {a : ℕ → Level} {masks : ℕ → Mask}
  (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
include step

theorem endpoint_error (n : ℕ) (x : ℝ) :
    ‖endpointIntegral (a n) x - transform (pathLaw a) x‖ ≤
      2 * π * |x| / ((a n).P:ℝ) := by
  unfold endpointIntegral transform pathLaw
  rw [integral_map (address_measurable a).aemeasurable (tone_continuous x).aestronglyMeasurable,
    ← integral_sub (tone_integrable (left_measurable (a n)) x)
      (tone_integrable (address_measurable a) x)]
  have bound : ∀ᵐ y ∂sourceLaw, ‖tone x (left (a n) y) - tone x (address a y)‖ ≤
      2 * π * |x| / ((a n).P:ℝ) := by
    filter_upwards [ae_restrict_mem (μ:=volume) (measurableSet_Ico (a:=(0:ℝ)) (b:=1))]
      with y hy
    have h : left (a n) y ≤ address a y ∧ address a y ≤ left (a n) y + 1 / ((a n).P:ℝ) :=
      address_inside step n y hy
    refine (tone_lip _ _ _).trans ?_
    rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr h.1), div_eq_mul_one_div]
    exact mul_le_mul_of_nonneg_left (by linarith [h.2]) (by positivity)
  simpa using norm_integral_le_of_norm_le_const bound

/-- No growth assumption on occupied counts is needed for this identification. -/
theorem coeff_limit (x : ℝ) :
    Tendsto (fun n => coeff (a n) x) atTop (𝓝 (transform (pathLaw a) x)) := by
  have hP := grid_tendsto step
  have limit : Tendsto (fun n => endpointIntegral (a n) x) atTop
      (𝓝 (transform (pathLaw a) x)) := by
    apply tendsto_iff_norm_sub_tendsto_zero.mpr
    exact squeeze_zero (fun _ => norm_nonneg _) (fun n => endpoint_error step n x)
      (tendsto_const_nhds.div_atTop (tendsto_natCast_atTop_atTop.comp hP))
  simpa only [coeff_eq, mul_one] using
    limit.mul (kernel_tendsto (fun n => (a n).P) hP x)

#print axioms coeff_limit
end
end Crease.Balance
