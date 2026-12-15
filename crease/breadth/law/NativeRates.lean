import SourceAssemblyMulti
import SourceRelayMulti
import SourceStationary

/-! Native optima on the same independent lane streams. A join cap scales
with log₂ of total length and the relay quota with log₂ of matrix side.
The pooled comparison on the right is an optimization benchmark. -/
namespace Crease.Entropy.Breadth
open Crease.Law Filter MeasureTheory Real Finset Topology
noncomputable section
variable {d : ℕ} {c : ℝ}

theorem load_density (μ : Measure Ω) [IsProbabilityMeasure μ] :
    Pool.load (prefixLaw μ 1) = density μ := by
  have a := (block_observable μ (fun w : Word 1 => Pool.weight w)).2.2
  rw [show (fun x => Pool.weight (pref 1 x)) =
      (fun x : Ω => if x 0 then (1:ℝ) else 0) by
        funext x; simp only [Pool.weight,Fin.sum_univ_one]; rfl] at a
  exact a.symm

def joinBill (c : ℝ) (x : Fin d → Ω) (n : ℕ) : ℝ :=
  (assemblyMin (assemblyCap c (d*n)) (assembled (fun i => pref n (x i))):ℝ) *
    logb 2 (↑(d*n)) / (↑(d*n):ℝ)

def pinBill (c : ℝ) (x : Fin d → Ω) (once : Bool) (r : ℕ) : ℝ :=
  (Relay.optimum once (Relay.quota c (d*r)) (Relay.target r x):ℝ) *
    Relay.width (d*r) / (↑(d*r):ℝ)^2

theorem shared_limit (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 0 < d) (hc : 0 < c) :
    let X := fun t => streams μ (t+1)
    ∀ᵐ x ∂Measure.pi μ,
      Tendsto (joinBill c x) atTop (𝓝 (Pool.rateA X c 0)) ∧
      (∀ once, Tendsto (pinBill c x once) atTop (𝓝 (Pool.rateA X c 0))) ∧
      Pool.rateC X c 0 ≤ Pool.rateA X c 0 ∧
      Pool.rateA X c 0 ≤ 2 * Pool.rateC X c 0 := by
  intro X
  have same : Pool.rateA X c 0 =
      (∑ i, max (rate (μ i) / log 2) (density (μ i) / c)) / d := by
    rw [(exact_rates μ hμ hd c).1]
    simp only [Pool.localCost,Pool.avg,informationRate,loadRate,load_density]
  filter_upwards [assembly_lanes_limit μ hμ hd hc,Relay.lanes_rate μ hμ hd hc] with x a b
  refine ⟨?_,?_,(Pool.rate_factor X hc le_rfl).2⟩
  · rw [same]; exact a
  · rw [same]; exact b

/-- The two minima on matching samples have a vanishing normalized
difference even if the rates are zero. The quotas differ by scale. -/
theorem paired_bills (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 0 < d) (hc : 0 < c) :
    ∀ᵐ x ∂Measure.pi μ, ∀ once,
      Tendsto (fun r => pinBill c x once r - joinBill c x (r*(d*r))) atTop (𝓝 0) := by
  have grow : Tendsto (fun r : ℕ => r*(d*r)) atTop atTop := by
    apply tendsto_atTop_mono (f:=fun i => i) _ tendsto_id
    intro r
    cases r with
    | zero => simp
    | succ r => exact Nat.le_mul_of_pos_right _ (Nat.mul_pos hd (by omega))
  filter_upwards [shared_limit μ hμ hd hc] with x h once
  simpa only [sub_self, Function.comp_def] using (h.2.1 once).sub (h.1.comp grow)

#print axioms shared_limit
#print axioms paired_bills
end
end Crease.Entropy.Breadth
