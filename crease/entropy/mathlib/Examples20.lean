import Statement20
import Mathlib.MeasureTheory.Measure.Dirac
import Mathlib.Tactic.Ring
/-!
A sharp test for using overlapping blocks. A single fair bit chooses
which of two alternating paths is observed. The shift is ergodic, but
moving two places at a time reveals none of the other phase.
-/
open MeasureTheory Filter
open scoped ENNReal Topology
namespace Crease.Entropy.Alternating
noncomputable section

def first : Ω := fun n => decide (n % 2 = 0)
def second : Ω := shift first
def law : Measure Ω := (1/2 : ℝ≥0∞) • (Measure.dirac first + Measure.dirac second)

theorem cycle : shift second = first := by
  ext n
  simp only [second, shift, first]
  congr 1
  exact propext (by omega)

instance : IsProbabilityMeasure law where
  measure_univ := by
    rw [law, Measure.smul_apply, Measure.add_apply, measure_univ, measure_univ,
      smul_eq_mul, mul_add, mul_one, ENNReal.add_halves]

theorem both {p : Ω → Prop} : (∀ᵐ x ∂law, p x) ↔ p first ∧ p second := by
  rw [law, Measure.ae_smul_measure_iff (by simp), ae_add_measure_iff, ae_dirac_eq, ae_dirac_eq]
  rfl

theorem ergodic : Ergodic shift law where
  measurable := measurable_shift
  map_eq := by
    rw [law, Measure.map_smul, Measure.map_add _ _ measurable_shift,
      Measure.map_dirac measurable_shift, Measure.map_dirac measurable_shift,
      cycle, add_comm]
    rfl
  aeconst_set s _ hs := by
    rw [eventuallyConst_set, both, both]
    have h : second ∈ s ↔ first ∈ s := Set.ext_iff.mp hs first
    exact (Classical.em (first ∈ s)).imp (fun a => ⟨a,h.mpr a⟩)
      (fun a => ⟨a,mt h.mp a⟩)

theorem stride_two : ¬ Ergodic (shift^[2]) law := by
  intro h
  have ms : MeasurableSet {x : Ω | x 0 = true} :=
    (show Measurable (fun x : Ω => x 0) from measurable_pi_apply 0) (measurableSet_singleton true)
  have stable : (shift^[2]) ⁻¹' {x : Ω | x 0 = true} =ᵐ[law] {x : Ω | x 0 = true} :=
    both.mpr ⟨rfl,rfl⟩
  have e := h.quasiErgodic.ae_mem_or_ae_nmem₀ ms.nullMeasurableSet stable
  rw [both, both] at e
  exact e.elim (fun a => Bool.false_ne_true a.2) (fun a => a.1 rfl)

theorem entropy (n : ℕ) (hn : 0 < n) : blockH law n = Real.log 2 := by
  classical
  have diff : pref n first ≠ pref n second :=
    fun h => Ne.symm Bool.false_ne_true (congrFun h ⟨0,hn⟩)
  have atWord (w : Word n) : prob law n w =
      if w = pref n first ∨ w = pref n second then 1/2 else 0 := by
    change law.real {x | pref n x = w} = _
    rw [Measure.real_def, law, Measure.smul_apply, Measure.add_apply,
      Measure.dirac_apply, Measure.dirac_apply, smul_eq_mul]
    by_cases a : w = pref n first
    · subst w
      simp [Set.indicator, diff.symm, ENNReal.toReal_div]
    by_cases b : w = pref n second
    · subst w
      simp [Set.indicator, diff, ENNReal.toReal_div]
    simp [Set.indicator, a, b, Ne.symm a, Ne.symm b]
  unfold blockH
  rw [← Finset.sum_subset (Finset.subset_univ {pref n first,pref n second})]
  · simp [diff, atWord, Real.log_div]
    ring
  · intro w _ hw
    simp only [Finset.mem_insert, Finset.mem_singleton] at hw
    simp [atWord, hw]


/-- Both alternating prefixes need o(n/log n) turns. The nonergodicity of
the stride-two shift does not prevent this conclusion. -/
theorem zero_limit :
    let cheap := fun x : Ω => Tendsto
      (fun n : ℕ => (turns n (pref n x):ℝ) * Real.logb 2 n / n) atTop (𝓝 0)
    cheap first ∧ cheap second := by
  have h : rate law = 0 := by
    apply tendsto_nhds_unique (block_entropy_limit law ergodic)
    refine (tendsto_const_div_atTop_nhds_zero_nat (Real.log 2)).congr' ?_
    filter_upwards [eventually_gt_atTop (0:ℕ)] with n hn
    rw [entropy n hn]
  have result := entropy_rate_bits law ergodic
  rw [h, zero_div] at result
  exact both.mp result

#print axioms stride_two
#print axioms zero_limit
end
end Crease.Entropy.Alternating

namespace Crease.Entropy

/-- Any stationary ergodic law giving all n-bit cylinders mass 2⁻ⁿ
has leading coefficient one. The assumptions specify the law, so this
corollary does not require a construction of an infinite product. -/
theorem fair_limit (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) (fair : ∀ n w, prob μ n w = (2:ℝ)⁻¹ ^ n) :
    ∀ᵐ x ∂μ, Tendsto (fun n : ℕ =>
      (turns n (pref n x):ℝ) * Real.logb 2 n / n) atTop (𝓝 1) := by
  have h : rate μ = Real.log 2 := by
    apply tendsto_nhds_unique (block_entropy_limit μ hμ)
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [eventually_gt_atTop (0:ℕ)] with n hn
    have info (w : Word n) :
        -prob μ n w * Real.log (prob μ n w) = prob μ n w * ((n:ℝ)*Real.log 2) := by
      rw [fair, Real.log_pow, Real.log_inv]
      ring
    simp only [blockH, info, ← Finset.sum_mul, prob_sum_one, one_mul]
    exact (mul_div_cancel_left₀ _ (by exact_mod_cast hn.ne' : (n:ℝ) ≠ 0)).symm
  have result := entropy_rate_bits μ hμ
  rwa [h, div_self (Real.log_pos (by norm_num : (1:ℝ) < 2)).ne'] at result

#print axioms fair_limit
end Crease.Entropy
