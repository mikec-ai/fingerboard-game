import MatrixLaw

/-! A prefix neighborhood has positive probability. The resulting
probability on the line has the entire compact image as support. -/
namespace Crease.Transfer
open Finset MeasureTheory Filter Topology
noncomputable section

variable {K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {U : ShiftTable K} {C : ℝ} {N : ℕ → ℝ}

theorem bit_full_support (code : TagCode S b) (h : BitBounds C N S U)
    (hk : ∀ j, 2 ≤ K j) :
    let X := bitPoint C N b U
    let μ := (indexLaw hk).map X
    IsProbabilityMeasure μ ∧ μ (Set.range X)ᶜ = 0 ∧
      ∀ x ∈ Set.range X, ∀ r : ℝ, 0 < r → 0 < μ (Metric.ball x r) := by
  intro X μ
  have meas : Measurable X := (bit_continuous code h).measurable
  refine ⟨isProbabilityMeasure_map (μ := indexLaw hk) meas.aemeasurable, ?_, ?_⟩
  · have empty : X ⁻¹' (Set.range X)ᶜ = ∅ :=
      Set.ext fun a => ⟨fun bad => (bad (Set.mem_range_self a)).elim, fun h => h.elim⟩
    rw [show μ = (indexLaw hk).map X from rfl, Measure.map_apply meas
      (bit_compact code h).measurableSet.compl, empty, measure_empty]
  · rintro _ ⟨a, rfl⟩ r hr
    obtain ⟨n,hn⟩ := ((h.growth.const_div_atTop 1).eventually (gt_mem_nhds hr)).exists
    let v : IndexWord (fun i : Fin n => K i.val / 2) := fun i => a i
    let cell := {y : BitPath K | ∀ i : Fin n, y i = v i}
    have lower : 0 < (indexLaw hk).real cell := by
      rw [show (indexLaw hk).real cell = _ from index_uniform hk n v]
      exact inv_pos.mpr (prod_pos fun i _ =>
        Nat.cast_pos.mpr (Nat.div_pos (hk i.val) (by decide)))
    have positive : 0 < indexLaw hk cell := ENNReal.toReal_pos_iff.mp lower |>.1
    rw [show μ = (indexLaw hk).map X from rfl, Measure.map_apply meas measurableSet_ball]
    refine positive.trans_le (measure_mono ?_)
    intro y hy
    apply Metric.mem_ball.mpr
    rw [Real.dist_eq]
    exact lt_of_le_of_lt (bit_diameter code h y a (fun i hi => hy ⟨i,hi⟩)) hn

#print axioms bit_full_support
end
end Crease.Transfer
