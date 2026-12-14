import Mathlib.Dynamics.Ergodic.Ergodic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity.Basic

/-!
One-step time averages on a probability space. The argument uses the finite
maximal inequality, then applies ergodicity to the event that partial sums
are bounded above. It needs no inverse, mixing or ergodicity of any power.
-/
open Filter MeasureTheory Set
open scoped Topology

namespace Crease.Entropy
variable {Ω : Type*} {T : Ω → Ω} {f : Ω → ℝ}

namespace Maximal

/-- Maximum of zero and the sums over prefixes of length at most n. -/
noncomputable def peak (T : Ω → Ω) (f : Ω → ℝ) : ℕ → Ω → ℝ
  | 0, _ => 0
  | n+1, x => max 0 (f x + peak T f n (T x))

theorem nonneg (n : ℕ) (x : Ω) : 0 ≤ peak T f n x := by
  cases n with
  | zero => exact le_rfl
  | succ n => exact le_max_left _ _

theorem mono (x : Ω) : Monotone fun n => peak T f n x := by
  apply monotone_nat_of_le_succ
  intro n
  induction n generalizing x with
  | zero => exact nonneg 1 x
  | succ n ih =>
    simp only [peak]
    exact max_le_max le_rfl (add_le_add le_rfl (ih (T x)))

theorem dominates (n : ℕ) (x : Ω) :
    ∑ i ∈ Finset.range n, f (T^[i] x) ≤ peak T f n x := by
  induction n generalizing x with
  | zero => simp [peak]
  | succ n ih =>
    rw [Finset.sum_range_succ', add_comm, peak]
    exact le_trans (add_le_add (le_refl (f x)) (ih (T x))) (le_max_right _ _)

end Maximal

variable [MeasurableSpace Ω] {μ : Measure Ω}

namespace Maximal

theorem measurable (hT : Measurable T) (hf : Measurable f) (n : ℕ) :
    Measurable (peak T f n) := by
  induction n with
  | zero => exact measurable_const
  | succ n ih => exact measurable_const.max (hf.add (ih.comp hT))

theorem integrable (hT : MeasurePreserving T μ μ) (hf : Integrable f μ) (n : ℕ) :
    Integrable (peak T f n) μ := by
  induction n with
  | zero => exact integrable_zero _ _ _
  | succ n ih =>
    have hcomp := (hT.integrable_comp ih.aestronglyMeasurable).mpr ih
    exact (integrable_zero Ω ℝ μ).sup (hf.add hcomp)

/-- The gain from a positive prefix maximum is paid by the first summand
on points with such a maximum. -/
theorem inequality (hT : MeasurePreserving T μ μ) (hm : Measurable f)
    (hf : Integrable f μ) (n : ℕ) :
    0 ≤ ∫ x, {y | 0 < peak T f n y}.indicator f x ∂μ := by
  let s := {y | 0 < peak T f n y}
  have hs : MeasurableSet s :=
    measurableSet_lt measurable_const (measurable hT.measurable hm n)
  have hi := integrable hT hf n
  have hiT : Integrable (fun x => peak T f n (T x)) μ :=
    (hT.integrable_comp hi.aestronglyMeasurable).mpr hi
  have he : (∫ x, peak T f n (T x) ∂μ) = ∫ x, peak T f n x ∂μ := by
    rw [← integral_map hT.measurable.aemeasurable
      (measurable hT.measurable hm n).aestronglyMeasurable, hT.map_eq]
  have bound : (fun x => peak T f n x - peak T f n (T x)) ≤ s.indicator f := by
    intro x
    by_cases hx : x ∈ s
    · rw [indicator_of_mem hx]
      change 0 < peak T f n x at hx
      have hm' := mono (T := T) (f := f) x (Nat.le_succ n)
      change peak T f n x ≤ peak T f (n + 1) x at hm'
      rw [peak] at hm'
      exact sub_le_iff_le_add.mpr ((le_max_iff.mp hm').resolve_left hx.not_le)
    · rw [indicator_of_not_mem hx]
      exact sub_nonpos.mpr (le_trans (not_lt.mp hx) (nonneg _ _))
  have h := integral_mono (hi.sub' hiT) (hf.indicator hs) bound
  rw [integral_sub hi hiT, he, sub_self] at h
  exact h

/-- If a positive prefix occurs almost surely, the mean cannot be negative. -/
theorem mean_nonneg (hT : MeasurePreserving T μ μ) (hm : Measurable f)
    (hf : Integrable f μ) (hit : ∀ᵐ x ∂μ, ∃ n, 0 < peak T f n x) :
    0 ≤ ∫ x, f x ∂μ := by
  let s := fun n : ℕ => {y | 0 < peak T f n y}
  have hsm : ∀ n, MeasurableSet (s n) := fun n =>
    measurableSet_lt measurable_const (measurable hT.measurable hm n)
  have inc : Monotone s := fun _ _ h x hx => lt_of_lt_of_le hx (mono x h)
  have lim := tendsto_setIntegral_of_monotone hsm inc hf.integrableOn
  have full : (∫ x in ⋃ n, s n, f x ∂μ) = ∫ x, f x ∂μ := by
    apply setIntegral_eq_integral_of_ae_compl_eq_zero
    filter_upwards [hit] with x hx
    exact fun no => (no (mem_iUnion.mpr hx)).elim
  rw [full] at lim
  refine ge_of_tendsto' lim (fun n => ?_)
  rw [← integral_indicator (hsm n)]
  exact inequality hT hm hf n

end Maximal

open Maximal

/-- For negative mean, the sequence of partial sums is bounded above almost surely. -/
theorem bounded_above_of_mean_neg (hT : Ergodic T μ) (hm : Measurable f)
    (hf : Integrable f μ) (neg : (∫ x, f x ∂μ) < 0) :
    ∀ᵐ x ∂μ, ∃ k : ℕ, ∀ n : ℕ, ∑ i ∈ Finset.range n, f (T^[i] x) ≤ (k : ℝ) := by
  let s := {x | ∃ k : ℕ, ∀ n, peak T f n x ≤ (k : ℝ)}
  have hs : MeasurableSet s := by
    unfold s
    rw [setOf_exists]
    apply MeasurableSet.iUnion
    intro k
    rw [setOf_forall]
    exact MeasurableSet.iInter fun n =>
      measurableSet_le (Maximal.measurable hT.measurable hm n) measurable_const
  have inv : T ⁻¹' s = s := by
    ext x
    change (∃ k : ℕ, ∀ n, peak T f n (T x) ≤ (k : ℝ)) ↔
      (∃ k : ℕ, ∀ n, peak T f n x ≤ (k : ℝ))
    constructor
    · rintro ⟨k,hk⟩
      obtain ⟨l,hl⟩ := exists_nat_ge (f x + (k:ℝ))
      refine ⟨l, ?_⟩
      rintro (_|n)
      · exact Nat.cast_nonneg _
      · rw [peak]
        exact max_le (Nat.cast_nonneg _) (le_trans (add_le_add le_rfl (hk n)) hl)
    · rintro ⟨k,hk⟩
      obtain ⟨l,hl⟩ := exists_nat_ge ((k:ℝ) - f x)
      refine ⟨l, fun n => le_trans ?_ hl⟩
      rw [le_sub_iff_add_le, add_comm]
      exact le_trans (le_max_right _ _) (hk (n+1))
  rcases hT.toPreErgodic.ae_mem_or_ae_nmem hs inv with h|h
  · filter_upwards [h] with x hx
    obtain ⟨k,hk⟩ := hx
    exact ⟨k, fun n => le_trans (dominates n x) (hk n)⟩
  · exfalso
    refine neg.not_le (mean_nonneg hT.toMeasurePreserving hm hf ?_)
    filter_upwards [h] with x hx
    by_contra! no
    exact hx ⟨0, fun n => by simpa using no n⟩

variable [IsProbabilityMeasure μ]

private theorem eventually_below (hT : Ergodic T μ) (hm : Measurable f)
    (hf : Integrable f μ) :
    ∀ᵐ x ∂μ, ∀ b : ℝ, (∫ y, f y ∂μ) < b →
      ∀ᶠ n : ℕ in atTop, (∑ i ∈ Finset.range n, f (T^[i] x)) / (n : ℝ) < b := by
  let a := ∫ y, f y ∂μ
  let c : ℕ → ℝ := fun j => a + 1 / ((j:ℝ) + 1)
  have all : ∀ᵐ x ∂μ, ∀ j, ∃ k : ℕ, ∀ n : ℕ,
      ∑ i ∈ Finset.range n, (f (T^[i] x) - c j) ≤ (k : ℝ) := by
    rw [ae_all_iff]
    intro j
    refine bounded_above_of_mean_neg hT (hm.sub measurable_const)
      (hf.sub' (integrable_const (c j))) ?_
    rw [integral_sub hf (integrable_const _), integral_const]
    simp only [measureReal_univ_eq_one, one_smul]
    exact sub_neg.mpr (lt_add_of_pos_right a (by positivity))
  filter_upwards [all] with x hx
  intro b hb
  obtain ⟨j,hj⟩ := exists_nat_one_div_lt (sub_pos.mpr hb)
  have gap : 0 < b - c j := sub_pos.mpr (by
    rw [show c j = a + 1 / ((j:ℝ) + 1) from rfl, add_comm]
    exact lt_sub_iff_add_lt.mp hj)
  obtain ⟨k,hk⟩ := hx j
  obtain ⟨N,hN⟩ := exists_nat_gt ((k:ℝ) / (b - c j))
  filter_upwards [eventually_ge_atTop N, eventually_gt_atTop 0] with n hn pos
  have h := hk n
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul] at h
  have large : (k : ℝ) < n * (b - c j) :=
    (div_lt_iff₀ gap).mp (lt_of_lt_of_le hN (Nat.cast_le.mpr hn))
  rw [div_lt_iff₀ (Nat.cast_pos.mpr pos)]
  rw [mul_sub] at large
  linarith

/-- The one-step ergodic theorem for real-valued measurable integrable functions. -/
theorem time_average (hT : Ergodic T μ) (hm : Measurable f) (hf : Integrable f μ) :
    ∀ᵐ x ∂μ, Tendsto (fun n : ℕ => (∑ i ∈ Finset.range n, f (T^[i] x)) / (n : ℝ))
      atTop (𝓝 (∫ y, f y ∂μ)) := by
  filter_upwards [eventually_below hT hm hf,
    eventually_below hT hm.neg hf.neg'] with x h₁ h₂
  apply tendsto_order.2
  constructor
  · intro b hb
    have h := h₂ (-b) (by rw [integral_neg]; exact neg_lt_neg hb)
    filter_upwards [h] with n hn
    simpa only [Finset.sum_neg_distrib, neg_div, neg_lt_neg_iff] using hn
  · exact h₁

/-- Sliding frequency of a measurable event under the original transformation.
The denominator counts starts at 0,…,n−1. -/
theorem frequency {s : Set Ω} (hT : Ergodic T μ) (hs : MeasurableSet s) :
    ∀ᵐ x ∂μ, Tendsto (fun n : ℕ =>
      (∑ i ∈ Finset.range n, s.indicator (fun _ => (1:ℝ)) (T^[i] x)) / (n : ℝ))
      atTop (𝓝 (μ.real s)) := by
  have h := time_average hT (measurable_const.indicator hs)
    ((integrable_const (1:ℝ)).indicator hs)
  rw [integral_indicator_const _ hs, smul_eq_mul, mul_one] at h
  exact h

#print axioms Crease.Entropy.time_average
#print axioms Crease.Entropy.frequency

end Crease.Entropy
