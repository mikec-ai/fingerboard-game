import SourceAggregate
import SourceRelayLossy

/-!
Both relay conventions are compared against the same global Hamming ball.
At each admissible side length we count real pins, then normalize by the
address length of a side divided by the number of entries in the matrix.
-/

namespace Crease.Law.Relay
open Crease.Entropy Crease.Entropy.Breadth
open Filter MeasureTheory Finset Real
open scoped Topology
noncomputable section
variable {d : ℕ} {c D : ℝ}

def lossyCosts (once : Bool) (c D : ℝ) (x : Fin d → Ω) (r : ℕ) : Set ℕ :=
  {g | ∃ (p : Plan (d*r)) (y : Fin d → Word (r*(d*r))),
    legal (quota c (d*r)) p ∧ output p = display y ∧
    (once → area p = (output p).card) ∧
    (∑ i, Pool.hamming (pref (r*(d*r)) (x i)) (y i)) ≤ D*d*↑(r*(d*r)) ∧ price p = g}

def lossyPrice (once : Bool) (c D : ℝ) (x : Fin d → Ω) (r : ℕ) :=
  ((sInf (lossyCosts once c D x r) : ℕ):ℝ) * width (d*r) / (↑(d*r):ℝ)^2

private theorem side_identity (d r g : ℕ) :
    g * ((1/2) * logb 2 ((d:ℝ)*↑(r*(d*r)))) / ((d:ℝ)*↑(r*(d*r))) =
    (g:ℝ) * width (d*r) / (↑(d*r):ℝ)^2 := by
  unfold width logb
  rw [log_side]
  push_cast
  have eq : (d:ℝ)*(r*(d*r:ℝ)) = (d*r:ℝ)^2 := by ring
  rw [eq]
  ring

theorem lossy_cuts (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < Pool.rateA (fun t => streams μ (t+1)) c D →
    ∀ᶠ r in atTop, ∀ once : Bool, ∀ g ∈ lossyCosts once c D x r,
      a < (g:ℝ)*width (d*r)/(↑(d*r):ℝ)^2 := by
  filter_upwards [relay_lossy_lower μ hμ hd hc hD] with x all a low
  filter_upwards [(lane_top hd).eventually (all a low)] with r step once g out
  obtain ⟨p,y,ok,eq,_,err,rfl⟩ := out
  rw [← side_identity]
  exact step y _ ⟨r,rfl,p,ok,le_rfl,eq⟩ err

def UpperPlans (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)] (c D : ℝ) :=
  0 < D → ∀ a : ℝ, Pool.rateA (fun t => streams μ (t+1)) c D < a →
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ r : ℕ in atTop, ∃ (p : Plan (d*r)) (y : Fin d → Word (r*(d*r))),
      legal (quota c (d*r)) p ∧ output p = display y ∧ area p = (output p).card ∧
      (∑ i, Pool.hamming (pref (r*(d*r)) (x i)) (y i)) ≤ D*d*↑(r*(d*r)) ∧ normalizedPrice p < a

private theorem feasible_cut (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D)
    (channel : UpperPlans μ c D) {a : ℝ} (above : Pool.rateA (fun t => streams μ (t+1)) c D < a) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ r : ℕ in atTop, ∀ once : Bool,
      ∃ g ∈ lossyCosts once c D x r, (g:ℝ)*width (d*r)/(↑(d*r):ℝ)^2 < a := by
  rcases hD.eq_or_lt with zero|pos
  · subst D
    have eq : Pool.rateA (fun t => streams μ (t+1)) c 0 = lanePrice μ c := by
      rw [(exact_rates μ hμ hd c).1]
      simp only [lanePrice,threshold,Pool.localCost,Pool.avg,informationRate,loadRate,load_density]
    rw [eq] at above
    filter_upwards [lanes_upper μ hμ hd hc above] with x plans
    filter_upwards [plans] with r proof once
    obtain ⟨p,ok,out,dis,fee⟩ := proof
    exact ⟨_,⟨p,fun i => pref _ (x i),ok,out,fun _ => dis,by simp,rfl⟩,fee⟩
  · filter_upwards [channel pos a above] with x plans
    filter_upwards [plans] with r proof once
    obtain ⟨p,y,ok,out,dis,err,fee⟩ := proof
    exact ⟨_,⟨p,y,ok,out,fun _ => dis,err,rfl⟩,fee⟩

theorem limit_of_plans (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D)
    (channel : UpperPlans μ c D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ once : Bool,
      (∀ᶠ r in atTop, (lossyCosts once c D x r).Nonempty) ∧
      Tendsto (lossyPrice once c D x) atTop
        (𝓝 (Pool.rateA (fun t => streams μ (t+1)) c D)) := by
  let C := Pool.rateA (fun t => streams μ (t+1)) c D
  have paths := ae_all_iff.mpr fun k : ℕ =>
    feasible_cut μ hμ hd hc hD channel
      (a:=C+1/(k+1:ℝ)) (lt_add_of_pos_right C (by positivity))
  filter_upwards [paths,lossy_cuts μ hμ hd hc hD] with x high low once
  have live : ∀ᶠ r in atTop, (lossyCosts once c D x r).Nonempty := by
    filter_upwards [high 0] with r ok
    obtain ⟨g,hg,_⟩ := ok once
    exact ⟨g,hg⟩
  refine ⟨live,tendsto_order.mpr ⟨?_,?_⟩⟩
  · intro a ha
    filter_upwards [live,low a ha] with r good bound
    exact bound once _ (Nat.sInf_mem good)
  · intro a ha
    obtain ⟨k,sm⟩ := exists_nat_one_div_lt (sub_pos.mpr ha)
    have room : C + 1/(k+1:ℝ) < a := by unfold C; linarith
    filter_upwards [high k,(side_top hd).eventually (width_top.eventually_ge_atTop 0)]
      with r ok hw
    obtain ⟨g,hg,cheap⟩ := ok once
    apply lt_of_le_of_lt _ (cheap.trans room)
    exact div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (Nat.sInf_le hg)) hw) (by positivity)

/-- Both cover and partition minima on an actual matrix, under one
allowance for all errors. No assumption about the list of reconstructions
is required. Every sufficiently large side has a feasible plan. -/
theorem relay_lossy_limit (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ once : Bool,
      (∀ᶠ r in atTop, (lossyCosts once c D x r).Nonempty) ∧
      Tendsto (lossyPrice once c D x) atTop
        (𝓝 (Pool.rateA (fun t => streams μ (t+1)) c D)) :=
  limit_of_plans μ hμ hd hc hD (fun pos _ above => lossy_upper μ hμ hd hc pos above)

#print axioms relay_lossy_limit
end
end Crease.Law.Relay

namespace Crease.Entropy.Breadth
open Law Filter MeasureTheory
open scoped Topology
noncomputable section

/-- On the same independent samples all three minima have the same limit,
including when that limit is zero. The difference uses matched sizes. -/
theorem common_lossy_price {d : ℕ} (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) {c D : ℝ} (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ once : Bool,
      let R := Pool.rateA (fun t => streams μ (t+1)) c D
      Tendsto (assemblyPrice c D x) atTop (𝓝 R) ∧
      Tendsto (Relay.lossyPrice once c D x) atTop (𝓝 R) ∧
      Tendsto (fun r => Relay.lossyPrice once c D x r - assemblyPrice c D x (r*(d*r)))
        atTop (𝓝 0) := by
  filter_upwards [assembly_lossy_limit μ hμ hd hc hD,
    Relay.relay_lossy_limit μ hμ hd hc hD] with x join pins once
  refine ⟨join,(pins once).2,?_⟩
  simpa only [sub_self,Function.comp_def] using
    (pins once).2.sub (join.comp (Relay.lane_top hd))

#print axioms common_lossy_price
end
end Crease.Entropy.Breadth
