import SourceRelayCount
import SourceRelayUpper
import SourceLanePrice

/-! Exact relay price for independent stationary ergodic lanes.
The side length can be any multiple of the number of lanes. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {d : ℕ} {c : ℝ}

variable (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 0 < d) (hc : 0 < c)

include hμ hd hc in
theorem lanes_lower :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < lanePrice μ c → ∀ᶠ r : ℕ in atTop,
      ∀ p : Plan (d*r), legal (quota c (d*r)) p → output p = target r x →
      a < normalizedPrice p := by
  have l := log_pos (by norm_num : (1:ℝ)<2)
  have base := lane_information μ hμ hd (prints d c) (by norm_num : (0:ℝ)<1/2)
    (by norm_num : (0:ℝ)<5) (div_pos l hc) (lane_count hd hc)
  filter_upwards [base] with x hx a ha
  have cmp : a*d*log 2 < ∑ i, max (rate (μ i)) (log 2/c*density (μ i)) := by
    rw [lanePrice,lt_div_iff₀ (Nat.cast_pos.mpr hd)] at ha
    apply (mul_lt_mul_of_pos_right ha l).trans_le
    rw [sum_mul]
    apply le_of_eq
    apply sum_congr rfl
    intro i _
    rw [threshold,max_mul_of_nonneg _ _ l.le,div_mul_cancel₀ _ l.ne']
    congr 1
    ring
  filter_upwards [(lane_top hd).eventually (hx _ cmp),eventually_gt_atTop 0]
    with r high hr p ok out
  specialize high (price p) ⟨r,rfl,p,ok,le_rfl,out⟩
  rw [log_side] at high
  rw [normalizedPrice,width,logb,lt_div_iff₀ (by positivity),
    ← mul_div_assoc,lt_div_iff₀ l]
  push_cast at high ⊢
  convert high using 1 <;> ring

include hμ hd hc in
/-- d independent streams, each contributing r·m bits at m=d·r.
The statement holds simultaneously for exact-once and overlapping relays.
Only the entropy term needs conversion from nats to bits. -/
theorem lanes_rate :
    ∀ᵐ x ∂Measure.pi μ, ∀ once : Bool,
      Tendsto (fun r : ℕ =>
        (optimum once (quota c (d*r)) (target r x):ℝ) * width (d*r) / (↑(d*r):ℝ)^2)
        atTop (𝓝 ((∑ i, max (rate (μ i) / log 2) (density (μ i) / c)) / d)) := by
  have steps := ae_all_iff.mpr fun k : ℕ => lanes_upper μ hμ hd hc
    (a:=lanePrice μ c + 1/(k+1:ℝ)) (lt_add_of_pos_right _ (by positivity))
  filter_upwards [lanes_lower μ hμ hd hc,steps] with x low high once
  apply tendsto_order.mpr
  constructor
  · intro a lt
    filter_upwards [low a lt,high 0] with r lower' upper'
    obtain ⟨p,leg,out,dis,_⟩ := upper'
    have witness : (prices once (quota c (d*r)) (target r x)).Nonempty :=
      ⟨price p,p,leg,out,fun _ => by rwa [← out],rfl⟩
    obtain ⟨q,hq,eq,_,ismin⟩ := Nat.sInf_mem witness
    rw [optimum,← ismin]
    exact lower' q hq eq
  · intro b gt
    change lanePrice μ c < b at gt
    obtain ⟨k,small⟩ := exists_nat_one_div_lt (sub_pos.mpr gt)
    filter_upwards [high k,(side_top hd).eventually (width_top.eventually_ge_atTop 0)]
      with r upper' hw
    obtain ⟨p,leg,out,dis,hp⟩ := upper'
    have witness : price p ∈ prices once (quota c (d*r)) (target r x) :=
      ⟨p,leg,out,fun _ => by rwa [← out],rfl⟩
    apply lt_of_le_of_lt _ (hp.trans (by linarith : lanePrice μ c + 1/(k+1:ℝ) < b))
    exact div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (Nat.sInf_le witness)) hw) (by positivity)

#print axioms lanes_lower
#print axioms lanes_upper
#print axioms lanes_rate

end
end Crease.Law.Relay
