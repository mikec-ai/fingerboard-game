import Frequency

/-!
Pointwise convergence along nonergodic powers. Two bounded-peak events
cannot both fail on a set of positive measure. Otherwise the finite
maximal inequality on that invariant set would simultaneously force
the restricted mean above and below two distinct thresholds.
-/
namespace Crease.Entropy.Breadth.Cover
open MeasureTheory Filter Set Maximal
open scoped Topology
noncomputable section
variable {X : Type} [MeasurableSpace X] {T : X → X} {f : X → ℝ} {μ : Measure X}

private def bounded (T : X → X) (f : X → ℝ) :=
  {x | ∃ k : ℕ, ∀ n, peak T f n x ≤ (k : ℝ)}

private theorem measurable_bounded (hT : Measurable T) (hf : Measurable f) :
    MeasurableSet (bounded T f) := by
  unfold bounded
  rw [setOf_exists]
  apply MeasurableSet.iUnion
  intro k
  rw [setOf_forall]
  exact MeasurableSet.iInter fun n =>
    measurableSet_le (Maximal.measurable hT hf n) measurable_const

omit [MeasurableSpace X] in
private theorem invariant : T ⁻¹' bounded T f = bounded T f := by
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

omit [MeasurableSpace X] in
private theorem residueHit {x : X} (h : x ∉ bounded T f) : ∃ n, 0 < peak T f n x := by
  by_contra! no
  exact h ⟨0,fun n => by simpa using no n⟩

variable [IsProbabilityMeasure μ]

private theorem threshold (hT : MeasurePreserving T μ μ) (hm : Measurable f)
    (hf : Integrable f μ) {a b : ℝ} (lt : a < b) :
    ∀ᵐ x ∂μ, x ∈ bounded T (fun y => f y-b) ∨ x ∈ bounded T (fun y => a-f y) := by
  let s := (bounded T (fun y => f y-b))ᶜ ∩ (bounded T (fun y => a-f y))ᶜ
  have hs : MeasurableSet s := (measurable_bounded hT.measurable
    (hm.sub measurable_const)).compl.inter
      (measurable_bounded hT.measurable (measurable_const.sub hm)).compl
  have inv : T ⁻¹' s = s := by simp only [s,preimage_inter,preimage_compl,invariant]
  have preserve := hT.restrict_preimage hs
  rw [inv] at preserve
  have hi := mean_nonneg preserve (hm.sub measurable_const)
    (hf.restrict.sub' (integrable_const b)) ((ae_restrict_mem hs).mono fun _ h => residueHit h.1)
  have lo := mean_nonneg preserve (measurable_const.sub hm)
    ((integrable_const a).sub' hf.restrict) ((ae_restrict_mem hs).mono fun _ h => residueHit h.2)
  rw [integral_sub hf.restrict (integrable_const b),integral_const,smul_eq_mul] at hi
  rw [integral_sub (integrable_const a) hf.restrict,integral_const,smul_eq_mul] at lo
  have null : μ s = 0 := by
    by_contra h
    have pos : 0 < (μ.restrict s).real univ := by
      rw [measureReal_def,Measure.restrict_apply_univ]
      exact ENNReal.toReal_pos h (measure_ne_top _ _)
    linarith [mul_lt_mul_of_pos_left lt pos]
  exact ae_iff.mpr (measure_mono_null (fun x hx => not_or.mp hx) null)

theorem bounded_averages (hT : MeasurePreserving T μ μ) (hm : Measurable f)
    (hf : Integrable f μ) (bd : ∀ x, 0 ≤ f x ∧ f x ≤ 1) :
    ∀ᵐ x ∂μ, ∃ v : ℝ, Tendsto
      (fun n : ℕ => (∑ i ∈ Finset.range n, f (T^[i] x)) / (n : ℝ)) atTop (𝓝 v) := by
  have all := ae_all_iff.mpr fun a : ℚ => ae_all_iff.mpr fun b : ℚ =>
    ae_all_iff.mpr fun lt : (a:ℝ)<b => threshold hT hm hf lt
  filter_upwards [all] with x phase
  let u (n : ℕ) := (∑ i ∈ Finset.range n, f (T^[i] x)) / (n : ℝ)
  have high : IsBoundedUnder (· ≤ ·) atTop u := by
    refine isBoundedUnder_of_eventually_le (a:=1) ?_
    filter_upwards [eventually_ge_atTop 1] with n hn
    unfold u; rw [div_le_iff₀ (by positivity : (0:ℝ)<n)]
    simpa using Finset.sum_le_sum (s:=Finset.range n) (fun i _ => (bd (T^[i] x)).2)
  have low : IsBoundedUnder (· ≥ ·) atTop u :=
    isBoundedUnder_of_eventually_ge (a:=0) (Eventually.of_forall fun n =>
      div_nonneg (Finset.sum_nonneg fun _ _ => (bd _).1) (by positivity))
  refine ⟨liminf u atTop,tendsto_of_le_liminf_of_limsup_le le_rfl ?_ high low⟩
  apply le_of_not_gt; intro gap
  obtain ⟨a,lo,between⟩ := exists_rat_btwn gap
  obtain ⟨b,ab,hi⟩ := exists_rat_btwn between
  rcases phase a b ab with ⟨k,hk⟩|⟨k,hk⟩
  · obtain ⟨d,bd',dl⟩ := exists_between hi
    apply dl.not_le
    refine limsup_le_of_le low.isCoboundedUnder_le ?_
    filter_upwards [eventually_ge_atTop 1,
      (tendsto_const_div_atTop_nhds_zero_nat (k:ℝ)).eventually_lt_const (sub_pos.mpr bd')] with n hn small
    have bound := (dominates n x).trans (hk n)
    rw [Finset.sum_sub_distrib,Finset.sum_const,Finset.card_range,nsmul_eq_mul] at bound
    have np : 0 < (n:ℝ) := by positivity
    rw [div_le_iff₀ np]
    linarith [(div_lt_iff₀ np).mp small]
  · obtain ⟨d,dl,bd'⟩ := exists_between lo
    apply dl.not_le
    refine le_liminf_of_le high.isCoboundedUnder_ge ?_
    filter_upwards [eventually_ge_atTop 1,
      (tendsto_const_div_atTop_nhds_zero_nat (k:ℝ)).eventually_lt_const (sub_pos.mpr bd')] with n hn small
    have bound := (dominates n x).trans (hk n)
    rw [Finset.sum_sub_distrib,Finset.sum_const,Finset.card_range,nsmul_eq_mul] at bound
    have np : 0 < (n:ℝ) := by positivity
    unfold u; rw [le_div_iff₀ np]
    linarith [(div_lt_iff₀ np).mp small]

#print axioms bounded_averages

end
end Crease.Entropy.Breadth.Cover
