import SourceFairMeasure
import SourcePoolFair
import FairMachines

/-!
Unconditional statements for the actual one-sided fair product law.
The native minimum ranges over real join programs satisfying the global
Hamming limit. The comparator is the larger of the two separate infima
over all positive block lengths and feasible joint distributions.
-/
namespace Crease.Entropy.Breadth
open Crease.Law Filter MeasureTheory Real
open scoped Topology
noncomputable section
namespace FairTape

theorem ergodic : Ergodic shift stream := fair_ergodic stream uniform

theorem price {e : ℝ} (he : 0 < e) (hu : e ≤ 1/2) :
    ∀ᵐ x ∂stream, Tendsto (fairJoinPrice e x) atTop (𝓝 (Fair.joint e)) :=
  fair_join_limit stream ergodic uniform he hu

theorem penalty (A : ℝ) :
    ∀ᶠ e : ℝ in 𝓝[>] 0, ∀ᵐ x ∂stream, ∀ᶠ n : ℕ in atTop,
      A < fairJoinPrice e x n / Fair.separate e :=
  fair_join_penalty stream ergodic uniform A

theorem path (ε : ℕ → ℝ) (small : Tendsto ε atTop (𝓝[>] 0)) :
    ∀ᵐ x ∂stream, ∀ A : ℝ, ∀ᶠ i : ℕ in atTop, ∀ᶠ n : ℕ in atTop,
      A * Fair.separate (ε i) < fairJoinPrice (ε i) x n :=
  fair_join_penalty_path stream ergodic uniform ε small

/-- The same realization has the sharp first-order penalty along
any prescribed sequence of positive parameters tending to zero. -/
theorem sharp (ε : ℕ → ℝ) (small : Tendsto ε atTop (𝓝[>] 0)) :
    ∀ᵐ x ∂stream, Tendsto (fun i => √(ε i) *
      (limUnder atTop (fairJoinPrice (ε i) x) / Fair.separate (ε i))) atTop
        (𝓝 (Fair.K / (4*Fair.K^2))) := by
  have all := ae_all_iff.mpr fun i : ℕ => ae_all_iff.mpr fun hi : 0 < ε i =>
    ae_all_iff.mpr fun hu : ε i ≤ 1/2 => price hi hu
  filter_upwards [all] with x lim
  apply (Fair.gap_limit.comp small).congr'
  filter_upwards [small.eventually self_mem_nhdsWithin, small.eventually
    (mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (by norm_num : (0:ℝ) < 1/2)))] with i he hu
  have hi : ε i ≤ 1/2 := le_of_lt hu
  rw [(lim i he hi).limUnder_eq,(Fair.rates he hi).2.2]
  rfl

/-- Actual minima on one and the same random square. -/
theorem both (A : ℝ) :
    ∀ᶠ e : ℝ in 𝓝[>] 0, ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream),
      ∀ once : Bool, ∀ᶠ r : ℕ in atTop,
        A * Fair.separate e <
          min (assemblyPrice (1/e) (1/2-e) x (r*r)) (fairPinPrice once e x r) :=
  native_penalty stream ergodic uniform A

def fixed : Measure Ω := Measure.dirac (fun _ => true)
instance : IsProbabilityMeasure fixed := by unfold fixed; infer_instance

theorem fixed_ergodic : Ergodic shift fixed := by
  refine ⟨⟨measurable_shift,Measure.map_dirac measurable_shift _⟩,⟨?_⟩⟩
  intro s _ _
  rw [eventuallyConst_set,fixed,ae_dirac_eq]
  simp [or_not]

theorem ones (k : ℕ) : prefixLaw fixed k = Pool.ones k := by
  have ext (P Q : Pool.Source k) (h : P.p = Q.p) : P = Q := by
    cases P; cases Q; congr
  apply ext
  funext w
  change (Measure.dirac (fun _ : ℕ => true)).real {x | pref k x = w} = _
  rw [measureReal_def,Measure.dirac_apply]
  have pre : pref k (fun _ => true) = (fun _ => true) := rfl
  by_cases a : w = (fun _ => true)
  · subst w; simp [Pool.ones,pre,Set.indicator]
  · simp [Pool.ones,pre,Set.indicator,a,Ne.symm a]

def lanes (m : ℕ) (j : Fin (m+1)) := if j = 0 then stream else fixed

instance (m : ℕ) (j : Fin (m+1)) : IsProbabilityMeasure (lanes m j) := by
  unfold lanes; split <;> infer_instance

/-- Ratio of actual join and relay prices to the pooled information
benchmark. This conclusion does not assert a circuit upper bound. -/
theorem mixed (m : ℕ) :
    let c := Pool.cMix m
    let base := Pool.rateC (Pool.mix m) c 0
    ∀ᵐ x ∂Measure.pi (lanes m), ∀ once : Bool,
      Tendsto (fun n => assemblyPrice c 0 x n / base) atTop (𝓝 (2-1/(2*m+1:ℝ))) ∧
      Tendsto (fun r => Relay.lossyPrice once c 0 x r / base) atTop (𝓝 (2-1/(2*m+1:ℝ))) := by
  intro c base
  have erg (j : Fin (m+1)) : Ergodic shift (lanes m j) := by
    unfold lanes; split
    · exact ergodic
    · exact fixed_ergodic
  have same : (fun t => streams (lanes m) (t+1)) = Pool.mix m := by
    funext t j
    by_cases hj : j = 0
    · simpa [streams,lanes,Pool.mix,hj] using uniform (t+1)
    · simpa [streams,lanes,Pool.mix,hj] using ones (t+1)
  have law := common_lossy_price (lanes m) erg (Nat.succ_pos m) (Pool.cMix_pos m) le_rfl
  rw [same] at law
  filter_upwards [law] with x h once
  rw [← Pool.mix_ratio m]
  exact ⟨(h once).1.div_const base,(h once).2.1.div_const base⟩

#print axioms both
#print axioms sharp
#print axioms mixed
end FairTape
end
end Crease.Entropy.Breadth
