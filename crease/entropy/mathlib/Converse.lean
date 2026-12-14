import ConverseKraft
import FrequencyCode
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-!
A source converse without an asymptotic equipartition theorem.

Suppose arbitrarily long initial words from a small dictionary occur
almost surely. Charge unavailable starts rather than counting the locations
where a particular variable-length parsing actually transmits a raw bit.
Stationarity controls that simpler count in expectation, even for sources
with memory. This suffices to bound the source entropy by the exponential
growth rate of the dictionaries. The ergodic zero-one step ensuring the
full-measure premise is separate.
-/

noncomputable section
namespace Crease.Entropy
open Filter Finset MeasureTheory Real
open scoped BigOperators Topology

theorem rate_le_blockH (μ : Measure Ω) [IsProbabilityMeasure μ] (n : ℕ) :
    rate μ ≤ blockH μ (n+1) / ((n:ℝ)+1) := by
  unfold rate
  refine ciInf_le ?_ n
  refine ⟨0, ?_⟩
  rintro _ ⟨m, rfl⟩
  apply div_nonneg _ (by positivity)
  refine sum_nonneg fun w _ => mul_nonneg_of_nonpos_of_nonpos (neg_nonpos.mpr ?_) ?_
  · exact measureReal_nonneg
  · exact log_nonpos measureReal_nonneg measureReal_le_one

namespace Tile

def uncovered (A : Book) (m M : ℕ) : Set Ω :=
  {x | ¬ ∃ k, m ≤ k ∧ k ≤ M ∧ pref k x ∈ A k}

theorem measurable_uncovered (A : Book) (m M : ℕ) :
    MeasurableSet (uncovered A m M) := by
  apply MeasurableSet.compl
    (s:={x | ∃ k, m ≤ k ∧ k ≤ M ∧ pref k x ∈ A k})
  rw [Set.setOf_exists]
  apply MeasurableSet.iUnion
  intro k
  have h : MeasurableSet {x | pref k x ∈ A k} :=
    (measurable_pref k) (A k).finite_toSet.countable.measurableSet
  by_cases u : m ≤ k
  · by_cases v : k ≤ M
    · simpa only [u,v,true_and] using h
    · simp [v]
  · simp [u]

/-- Fix the minimum dictionary length. Allowing a larger maximum makes
    the probability of an unavailable start tend to zero. -/
theorem uncovered_vanish (μ : Measure Ω) [IsProbabilityMeasure μ]
    (A : Book) (m : ℕ) (h : ∀ᵐ x ∂μ, ∃ n : ℕ, m ≤ n ∧ pref n x ∈ A n) :
    Tendsto (fun M => μ.real (uncovered A m M)) atTop (𝓝 0) := by
  have desc : Antitone (uncovered A m) := by
    intro i j le x no
    rintro ⟨k,lo,hi,hit⟩
    exact no ⟨k,lo,hi.trans le,hit⟩
  have hzero : μ (⋂ M, uncovered A m M) = 0 := by
    apply measure_zero_iff_ae_nmem.mpr
    filter_upwards [h] with x hx
    obtain ⟨n,lo,hit⟩ := hx
    intro none
    exact (Set.mem_iInter.mp none n) ⟨n,lo,le_rfl,hit⟩
  have lim := tendsto_measure_iInter_atTop (μ:=μ)
    (fun M => (measurable_uncovered A m M).nullMeasurableSet)
    desc ⟨0,measure_ne_top _ _⟩
  rw [hzero] at lim
  simpa only [ENNReal.toReal_zero] using
    (ENNReal.tendsto_toReal ENNReal.zero_ne_top).comp lim

def visits (S : Set Ω) (n : ℕ) (x : Ω) : ℝ :=
  hits (fun i => shift^[i] x ∈ S) n

/-- No mixing or independence hypothesis. -/
theorem visits_mean (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : MeasurePreserving shift μ μ) (S : Set Ω) (hs : MeasurableSet S) (n : ℕ) :
    Integrable (visits S n) μ ∧ (∫ x, visits S n x ∂μ) = n * μ.real S := by
  induction n with
  | zero =>
    have eq : visits S 0 = fun _ => 0 := by funext x; simp [visits,hits]
    rw [eq]
    exact ⟨integrable_const _,by simp⟩
  | succ n ih =>
    let V := shift^[n] ⁻¹' S
    have hv : MeasurableSet V := (hμ.iterate n).measurable hs
    have eq : visits S (n+1) = fun x =>
        visits S n x + V.indicator (fun _ => (1:ℝ)) x := by
      funext x
      by_cases hx : x ∈ V
      · rw [Set.indicator_of_mem hx]
        change shift^[n] x ∈ S at hx
        simp [visits,hits,hx]
      · rw [Set.indicator_of_not_mem hx]
        change shift^[n] x ∉ S at hx
        simp [visits,hits,hx]
    rw [eq]
    have hi := (integrable_const (μ:=μ) (1:ℝ)).indicator hv
    refine ⟨ih.1.add hi, ?_⟩
    rw [integral_add ih.1 hi, ih.2, integral_indicator_const _ hv,
      (hμ.iterate n).measureReal_preimage hs.nullMeasurableSet,
      smul_eq_mul,Nat.cast_succ]
    ring

theorem pay_visits (A : Book) (m M : ℕ) (hm : 0 < m) (n : ℕ) (x : Ω) :
    (charge (lookup (cut A m M)) (pref n x) : ℝ) ≤
      M + visits (uncovered A m M) n x := by
  have bound := truncate (n:=n) (lookup (cut A m M)) M x
    (fun i => shift^[i] x ∈ uncovered A m M) (by
      intro i no
      simp only [uncovered, Set.mem_setOf_eq, not_not] at no
      obtain ⟨k,lo,hi,hit⟩ := no
      refine ⟨k,hm.trans_le lo, hi,?_⟩
      unfold lookup cut
      rw [if_pos ⟨lo,hi⟩]
      have eq : pref k (shift^[i] x) = fun j => x (i+j.val) :=
        funext fun j => orbit_index x i j.val
      exact eq ▸ hit)
  unfold visits pref
  exact_mod_cast bound

/-- Uniform finite bound. If the dictionary has a Kraft budget of 1/2,
    the logarithmic tax per uncovered start is log 4 in nats. -/
theorem block_bound (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : MeasurePreserving shift μ μ) (A : Book) (m M : ℕ) (hm : 0 < m)
    {r : ℝ} (hr : 0 ≤ r)
    (cap : ∀ n, ∑ k ∈ Icc 1 n, ((cut A m M k).card : ℝ) * exp (-(r*k)) ≤ 1/2)
    (n : ℕ) :
    blockH μ n ≤ r*n + overhead*(M + n * μ.real (uncovered A m M)) := by
  let D := cut A m M
  let S := uncovered A m M
  let g := price D r n
  have entropy := gibbs (prob μ n) g (fun _ => measureReal_nonneg)
    (prob_sum_one μ n) (kraft D r hr cap n)
  obtain ⟨_,ig,eg⟩ := block_observable μ g
  rw [← eg] at entropy
  obtain ⟨iv,ev⟩ := visits_mean μ hμ S (measurable_uncovered A m M) n
  have iM := integrable_const (μ:=μ) (M:ℝ)
  have ir := integrable_const (μ:=μ) (r*n)
  have it := (iM.add'' iv).const_mul overhead
  have ineq : (∫ x, g (pref n x) ∂μ) ≤
      ∫ x, r*n + overhead*((M:ℝ) + visits S n x) ∂μ := by
    refine integral_mono ig (ir.add'' it) (fun x => ?_)
    exact add_le_add le_rfl (mul_le_mul_of_nonneg_left
      (pay_visits A m M hm n x) overhead_pos.le)
  rw [integral_add ir it, integral_const_mul overhead, integral_add iM iv, ev] at ineq
  simp only [integral_const, measureReal_univ_eq_one, one_smul] at ineq
  exact entropy.trans ineq

end Tile

open Tile

/-- A dictionary that hits arbitrarily long prefixes almost surely
    cannot have exponential growth below the source entropy rate. -/
theorem converse (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (A : (n : ℕ) → Finset (Word n)) (b : ℝ) (hb : 0 ≤ b)
    (hc : ∀ᶠ n in atTop, ((A n).card : ℝ) ≤ Real.exp (b*n))
    (hbad : ∀ᵐ x ∂μ, ∀ m : ℕ, ∃ n : ℕ, m ≤ n ∧ pref n x ∈ A n) :
    rate μ ≤ b := by
  apply le_of_forall_gt_imp_ge_of_dense
  intro r br
  obtain ⟨m, hm, cap⟩ := budget A br hc
  have van := uncovered_vanish μ A m (hbad.mono fun _ h => h m)
  have lim : Tendsto (fun M => r + overhead * μ.real (uncovered A m M)) atTop (𝓝 r) := by
    simpa only [mul_zero,add_zero] using (van.const_mul overhead).const_add r
  apply ge_of_tendsto' lim
  intro M
  let a := r + overhead * μ.real (uncovered A m M)
  have small : Tendsto (fun n : ℕ => a + overhead*M/((n:ℝ)+1)) atTop (𝓝 a) := by
    simpa only [mul_one_div, mul_zero, add_zero] using
      (tendsto_one_div_add_atTop_nhds_zero_nat.const_mul (overhead*M)).const_add a
  apply ge_of_tendsto' small
  intro n
  refine le_trans (rate_le_blockH μ n) ?_
  have top := block_bound μ hμ.toMeasurePreserving A m M hm (hb.trans br.le) (cap M) (n+1)
  rw [Nat.cast_succ] at top
  have pos : (0:ℝ) < n+1 := by positivity
  rw [div_le_iff₀ pos, add_mul, div_mul_cancel₀ _ pos.ne']
  unfold a
  linarith

#print axioms rate_le_blockH
#print axioms converse

end Crease.Entropy
