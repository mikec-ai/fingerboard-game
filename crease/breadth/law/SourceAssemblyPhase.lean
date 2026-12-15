import SourceAssemblyResidue
import SourceRelaySpacer
import CoverNearby
import SourceStationary

/-! Phase-balanced empirical frequencies. One literal spacer after each
of k runs moves to the next residue. The averages on the individual
residues may have different random limits. Their sum recovers the
one-step ergodic average, without ergodicity of the kth power. -/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Finset Filter MeasureTheory
open scoped Topology
noncomputable section
variable {k r : ℕ} {v : ℝ} {f : Ω → ℝ} {x : Ω}

private def run (f : Ω → ℝ) (x : Ω) (k r n : ℕ) :=
  ∑ j ∈ range n, f (shift^[j*k+r] x)

private def stagger (f : Ω → ℝ) (x : Ω) (k r t : ℕ) :=
  ∑ j ∈ range t, f (shift^[j*k+r*(t*k+1)] x)

private theorem along_residue (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) (hm : Measurable f) (hf : Integrable f μ)
    (bd : ∀ x, 0 ≤ f x ∧ f x ≤ 1) (k r : ℕ) :
    ∀ᵐ x ∂μ, ∃ v : ℝ, Tendsto (fun n => run f x k r n / n) atTop (𝓝 v) := by
  have hs := hμ.toMeasurePreserving
  have lim := bounded_averages (hs.iterate k) hm hf bd
  filter_upwards [(hs.iterate r).quasiMeasurePreserving.ae lim] with x h
  simpa only [run,Function.iterate_add_apply, mul_comm _ k,Function.iterate_mul] using h

private theorem along_multiple (h : Tendsto (fun n => run f x k r n / n) atTop (𝓝 v))
    (a : ℕ) : Tendsto (fun t : ℕ => run f x k r (a*t) / t) atTop (𝓝 (v*a)) := by
  rcases Nat.eq_zero_or_pos a with rfl|ha
  · simp [run]
  have top : Tendsto (fun t : ℕ => a*t) atTop atTop :=
    tendsto_atTop_mono (fun t => Nat.le_mul_of_pos_left t ha) tendsto_id
  refine ((h.comp top).mul_const (a:ℝ)).congr fun t => ?_
  simp only [Function.comp_apply,Nat.cast_mul]
  rw [div_mul_eq_div_div,div_right_comm,div_mul_cancel₀ _ (by positivity : (a:ℝ)≠0)]

private theorem stagger_limit (h : Tendsto (fun n => run f x k r n / n) atTop (𝓝 v)) :
    Tendsto (fun t : ℕ => stagger f x k r t / t) atTop (𝓝 v) := by
  have s := (along_multiple h (r+1)).sub (along_multiple h r)
  rw [Nat.cast_add,Nat.cast_one,show v*((r:ℝ)+1)-v*r = v by ring] at s
  refine s.congr fun t => ?_
  rw [← sub_div, Nat.succ_mul]
  unfold run stagger
  rw [sum_range_add,add_sub_cancel_left]
  congr 1
  exact sum_congr rfl fun j _ => by rw [show (r*t+j)*k+r = j*k+r*(t*k+1) by ring]

private theorem combined (f : Ω → ℝ) (x : Ω) (k t : ℕ) :
    (∑ i : Fin k, run f x k i.val t) = ∑ j ∈ range (t*k), f (shift^[j] x) := by
  rw [Fin.sum_univ_eq_sum_range (fun i => run f x k i t)]
  induction t with
  | zero => simp [run]
  | succ t ih =>
    unfold run at *
    simp only [sum_range_succ,sum_add_distrib,ih,Nat.succ_mul,sum_range_add]

private theorem stagger_mean (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) (hm : Measurable f) (hf : Integrable f μ)
    (bd : ∀ x, 0 ≤ f x ∧ f x ≤ 1) (hk : 0 < k) :
    ∀ᵐ x ∂μ, Tendsto (fun t : ℕ => (∑ r : Fin k, stagger f x k r t) / (↑(k*t) : ℝ))
      atTop (𝓝 (∫ x, f x ∂μ)) := by
  have all := ae_all_iff.mpr fun r : Fin k => along_residue μ hμ hm hf bd k r
  filter_upwards [all,time_average hμ hm hf] with x vals one
  choose v h using vals
  have top : Tendsto (fun t : ℕ => t*k) atTop atTop :=
    tendsto_atTop_mono (fun t => Nat.le_mul_of_pos_right t hk) tendsto_id
  have joined : Tendsto (fun t : ℕ => (∑ j ∈ range (t*k), f (shift^[j] x)) / (↑(t*k):ℝ))
      atTop (𝓝 ((∑ i, v i)/k)) := by
    have s := (tendsto_finset_sum univ (fun i _ => h i)).div_const (k:ℝ)
    apply s.congr
    intro t
    rw [← sum_div,combined,Nat.cast_mul,div_mul_eq_div_div]
  rw [← tendsto_nhds_unique joined (one.comp top)]
  have s := (tendsto_finset_sum univ (fun i _ => stagger_limit (h i))).div_const (k:ℝ)
  apply s.congr
  intro t
  rw [← sum_div,mul_comm k t,Nat.cast_mul,div_mul_eq_div_div]

private theorem phaseTally (x : Ω) (a : Word k) (t : ℕ) :
    Pool.Count.count (spaced (pref ((t*k+1)*k) x)) a =
      ∑ r : Fin k, stagger (fun y => if pref k y = a then 1 else 0) x k r t := by
  unfold Pool.Count.count
  rw [card_filter,Nat.cast_sum,← Equiv.sum_comp finProdFinEquiv,Fintype.sum_prod_type]
  refine sum_congr rfl fun r _ => ?_
  rw [stagger,← Fin.sum_univ_eq_sum_range]
  refine sum_congr rfl fun j _ => ?_
  simp [spaced_pick]

theorem spaced_near (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {k : ℕ} (hk : 0 < k) {δ : ℝ} (hd : 0 < δ) :
    ∀ᵐ x ∂μ, ∀ᶠ t : ℕ in atTop, Near (prefixLaw μ k) δ (spaced (pref ((t*k+1)*k) x)) := by
  classical
  have each (a : Word k) : ∀ᵐ x ∂μ, Tendsto
      (fun t : ℕ => Pool.Count.count (spaced (pref ((t*k+1)*k) x)) a / (↑(k*t):ℝ))
      atTop (𝓝 ((prefixLaw μ k).p a)) := by
    obtain ⟨hm,hi,val⟩ := block_observable μ (fun w : Word k => if w = a then (1:ℝ) else 0)
    have ev := stagger_mean μ hμ hm hi (fun z => by split <;> simp) hk
    rw [val] at ev
    simpa only [mul_ite,mul_one,mul_zero,sum_ite_eq',mem_univ,if_true,phaseTally,prefixLaw] using ev
  filter_upwards [ae_all_iff.mpr each] with x lim
  exact eventually_all.mpr fun a => by
    simpa only [Real.dist_eq] using (Metric.tendsto_nhds.mp (lim a) δ hd)

#print axioms spaced_near

end
end Crease.Entropy.Breadth.Cover
