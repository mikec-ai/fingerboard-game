import MomentSelection
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-! Recover the finite polynomial of one row from a path integral. Uniform
prefix masses suffice. No assumptions on conditional laws of suffixes. -/
namespace Crease.Transfer
open Finset MeasureTheory
noncomputable section

variable {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω} [IsFiniteMeasure ν]
variable {L H j : ℕ → ℕ} {n : ℕ} {θ : ℝ}

/-- Integrating a bounded coefficient times a function of a uniform word
is the same as averaging that function with bounded coefficients.
The coefficients are chosen before the function of the word. -/
theorem uniform_word_average {W : Type*} [Fintype W] {P : ℝ}
    (hP : 0 < P) (word : Ω → W) (cells : ∀ w, MeasurableSet {x | word x = w})
    (uniform : ∀ w, ν.real {x | word x = w} = P⁻¹)
    (B : Ω → ℂ) (meas : Measurable B) (unit : ∀ x, ‖B x‖ ≤ 1) :
    ∃ b : W → ℂ, (∀ w, ‖b w‖ ≤ 1) ∧ ∀ f : W → ℂ,
      (∫ x, B x * f (word x) ∂ν) = (∑ w, b w * f w) / (P:ℂ) := by
  classical
  let C := fun w => {x | word x = w}
  have int : Integrable B ν :=
    (integrable_const (1:ℝ)).mono' meas.aestronglyMeasurable (Filter.Eventually.of_forall unit)
  refine ⟨fun w => (P:ℂ) * ∫ x in C w, B x ∂ν, ?_, ?_⟩
  · intro w
    have bound := norm_setIntegral_le_of_norm_le_const (μ:=ν) (s:=C w)
      (measure_lt_top _ _) (fun x _ => unit x)
    rw [norm_mul,Complex.norm_of_nonneg hP.le]
    refine (mul_le_mul_of_nonneg_left bound hP.le).trans ?_
    rw [one_mul,show ν.real (C w) = P⁻¹ from uniform w,mul_inv_cancel₀ hP.ne']
  · intro f
    have eq (x : Ω) : B x * f (word x) = ∑ w, (C w).indicator B x * f w := by
      rw [sum_eq_single (word x)]
      · rw [Set.indicator_of_mem (show x ∈ C (word x) from rfl)]
      · intro w _ h
        rw [Set.indicator_of_not_mem (show x ∉ C w from Ne.symm h),zero_mul]
      · simp
    have pieces (w : W) (_ : w ∈ univ) :
        Integrable (fun x => (C w).indicator B x * f w) ν :=
      (int.indicator (cells w)).mul_const _
    simp_rw [eq]
    rw [integral_finset_sum univ pieces,sum_div]
    refine sum_congr rfl fun w _ => ?_
    rw [integral_mul_const, integral_indicator (show MeasurableSet (C w) from cells w),
      mul_assoc, mul_div_cancel_left₀ _ (Complex.ofReal_ne_zero.mpr hP.ne')]

/-- Condition on a finite prefix. All dependence on the replacement row
is in its phase product. -/
theorem hasRowForm_of_integral (hL : ∀ i, 0 < L i)
    (word : Ω → IndexWord (fun i : Fin n => L i.val))
    (cells : ∀ w, MeasurableSet {x | word x = w})
    (uniform : ∀ w, ν.real {x | word x = w} = (wordMass L n)⁻¹)
    {F : GridTable L H j → ℂ}
    (row : ∀ t : GridTable L H j, ∃ B : Ω → ℂ, Measurable B ∧
      (∀ x, ‖B x‖ ≤ 1) ∧ ∀ a : GridRow L H j n,
      F (Function.update t n a) = ∫ x, B x * ∏ i, gridPhase θ (a i (word x i)) ∂ν) :
    HasRowForm F n θ := by
  have hP : 0 < wordMass L n := prod_pos fun i _ => Nat.cast_pos.mpr (hL i.val)
  intro t
  obtain ⟨B,meas,unit,eq⟩ := row t
  obtain ⟨b,hb,split⟩ := uniform_word_average hP word cells uniform B meas unit
  exact ⟨b,hb,fun a => (eq a).trans (split fun w => ∏ i, gridPhase θ (a i (w i)))⟩

/-- Negative-frequency convention for the path measure. -/
noncomputable def charPhase (ξ z : ℝ) : ℂ :=
  Complex.exp (((-2 * Real.pi * ξ * z : ℝ):ℂ) * Complex.I)

noncomputable def fourierAt (μ : Measure ℝ) (ξ : ℝ) : ℂ :=
  ∫ z, charPhase ξ z ∂μ

theorem charPhase_continuous (ξ : ℝ) : Continuous (charPhase ξ) := by
  unfold charPhase
  exact Complex.continuous_exp.comp
    ((Complex.continuous_ofReal.comp (continuous_const.mul continuous_id)).mul continuous_const)

private theorem grid_phase_product (ξ y D : ℝ)
    (a : GridRow L H j n) (w : IndexWord (fun i : Fin n => L i.val)) :
    charPhase ξ (y + (∑ i, ∑ k, ((a i (w i) k).val:ℝ)) / D) =
      charPhase ξ y * ∏ i, gridPhase (-2 * Real.pi * ξ / D) (a i (w i)) := by
  unfold charPhase gridPhase
  rw [mul_add,Complex.ofReal_add,add_mul,Complex.exp_add]
  congr 1
  rw [← mul_div_assoc, ← div_mul_eq_mul_div, mul_sum, Complex.ofReal_sum, sum_mul,
    Complex.exp_sum]
  refine prod_congr rfl fun i _ => ?_
  rw [mul_sum,Complex.ofReal_sum,sum_mul,Complex.exp_sum]
  refine prod_congr rfl fun k _ => ?_
  rw [← Complex.exp_nat_mul, Complex.ofReal_mul, Complex.ofReal_natCast]
  ring_nf

/-- The same scalar D rescales all draws in the selected row. The
remaining term Y may depend on all path coordinates and the fixed table.
This proves the row representation for the actual pushforward measure. -/
theorem hasRowForm_of_affine (hL : ∀ i, 0 < L i)
    (word : Ω → IndexWord (fun i : Fin n => L i.val))
    (cells : ∀ w, MeasurableSet {x | word x = w})
    (uniform : ∀ w, ν.real {x | word x = w} = (wordMass L n)⁻¹)
    (X : GridTable L H j → Ω → ℝ) (meas : ∀ t, Measurable (X t)) (D ξ : ℝ)
    (affine : ∀ t : GridTable L H j, ∃ Y : Ω → ℝ, Measurable Y ∧
      ∀ (a : GridRow L H j n) (x : Ω),
        X (Function.update t n a) x =
          Y x + (∑ i, ∑ k, ((a i (word x i) k).val:ℝ)) / D) :
    HasRowForm (fun t => fourierAt (ν.map (X t)) ξ) n (-2 * Real.pi * ξ / D) := by
  apply hasRowForm_of_integral hL word cells uniform
  intro t
  obtain ⟨Y,hY,eq⟩ := affine t
  refine ⟨fun x => charPhase ξ (Y x), (charPhase_continuous ξ).measurable.comp hY,
    fun x => (Complex.norm_exp_ofReal_mul_I _).le, ?_⟩
  intro a
  rw [fourierAt, integral_map (meas _).aemeasurable
    (charPhase_continuous ξ).measurable.aestronglyMeasurable]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun x => by dsimp only; rw [eq]; exact grid_phase_product ξ (Y x) D a (word x)

#print axioms hasRowForm_of_integral
#print axioms hasRowForm_of_affine
end
end Crease.Transfer
