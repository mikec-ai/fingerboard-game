import SourceRelayNative
import SourceFairNative

/-! One lower-bound failure on both native machines on the same sample.
First choose a small positive e, then let sample size grow. Read the
same r² bits as an assembly word and as a square request matrix. -/
namespace Crease.Entropy.Breadth
open Crease.Law Filter MeasureTheory Real Topology
noncomputable section

def fairPinPrice (once : Bool) (e : ℝ) (x : Fin 1 → Ω) (r : ℕ) :=
  ((sInf (Relay.properCosts once (Relay.quota (1/e) (1*r))
    (1/2-e) (Relay.target r x)) : ℕ) : ℝ) * Relay.width (1*r) / (↑(1*r) : ℝ)^2

/-- The denominator optimizes each constraint over arbitrary blocks.
Both prices exceed any given multiple eventually, for either choice
of whether delivering a record twice is permitted. -/
theorem native_penalty (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (uniform : ∀ k, prefixLaw μ k = Pool.fair k) (A : ℝ) :
    ∀ᶠ e : ℝ in 𝓝[>] 0,
      ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => μ), ∀ once : Bool, ∀ᶠ r : ℕ in atTop,
        A * Fair.separate e <
          min (assemblyPrice (1/e) (1/2-e) x (r*r)) (fairPinPrice once e x r) := by
  filter_upwards [Fair.block_penalty.eventually_gt_atTop A,self_mem_nhdsWithin,
    mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (show (0:ℝ) < 1/2 by norm_num))] with e gap he hu
  have hp : 0 < e := he
  have hi : e ≤ 1/2 := le_of_lt hu
  have pos : 0 < Fair.separate e := by
    rw [(Fair.rates hp hi).2.2]
    have := Fair.K_pos
    exact lt_of_lt_of_le (by positivity) (Fair.apart_ge hp hi)
  have price := (lt_div_iff₀ pos).mp gap
  let ρ := fun _ : Fin 1 => μ
  have table : (fun t => streams ρ (t+1)) = Fair.coin := by
    funext t i
    exact uniform _
  have joins := assembly_lossy_limit ρ (fun _ => hμ) le_rfl
    (one_div_pos.mpr hp) (sub_nonneg.mpr hi)
  have pins := Relay.native_limit ρ (fun _ => hμ) le_rfl
    (one_div_pos.mpr hp) (sub_nonneg.mpr hi)
  rw [table] at joins pins
  have grows : Tendsto (fun r : ℕ => r*r) atTop atTop := by
    apply tendsto_atTop_mono (f:=fun i => i) _ tendsto_id
    intro r
    cases r with
    | zero => simp
    | succ r => exact Nat.le_mul_of_pos_right _ (by omega)
  filter_upwards [joins,pins] with x j p once
  filter_upwards [(j.comp grows).eventually_const_lt price,(p once).2.eventually_const_lt price]
    with r ja pa
  exact lt_min ja pa

#print axioms native_penalty
end
end Crease.Entropy.Breadth
