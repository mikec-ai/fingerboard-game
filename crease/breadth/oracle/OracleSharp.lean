import OracleLimit
import OracleRatio
import OraclePenalty

/-!
Sharpness with no rate or construction premises. First hold d fixed
and let size grow. In the fair-stream example vary the error parameter
only after taking the size limit.
-/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth FairTape MeasureTheory Filter
open scoped Topology
noncomputable section

theorem mixed_ratio (m δ : ℕ) (dims : m+1 = 2^δ) :
    ∀ᵐ x ∂Measure.pi (lanes m), ∀ once : Bool,
      Tendsto (fun j : ℕ => assemblyPrice (Pool.cMix m) 0 x (2^j*((m+1)*2^j)) /
        normalized (Pool.cMix m) 0 x (2*(δ+j))) atTop (𝓝 (2-1/(2*m+1:ℝ))) ∧
      Tendsto (fun j : ℕ => Relay.lossyPrice once (Pool.cMix m) 0 x (2^j) /
        normalized (Pool.cMix m) 0 x (2*(δ+j))) atTop (𝓝 (2-1/(2*m+1:ℝ))) :=
  oracle_ratio m δ dims (normalized (Pool.cMix m) 0)
    ((native_limit (lanes m) (lanes_ergodic m) dims (Pool.cMix_pos m) le_rfl).mono
      fun _ hx => hx.2)

/-- No smaller uniform factor works. Both ratios exceed u on the same
realizations, at all sufficiently large matching square sizes. -/
theorem sharp_factor (u : ℝ) (hu : u < 2) :
    ∀ᶠ δ : ℕ in atTop, let m := 2^δ-1
      ∀ᵐ x ∂Measure.pi (lanes m), ∀ once : Bool, ∀ᶠ j : ℕ in atTop,
        u < assemblyPrice (Pool.cMix m) 0 x (2^j*((m+1)*2^j)) /
          normalized (Pool.cMix m) 0 x (2*(δ+j)) ∧
        u < Relay.lossyPrice once (Pool.cMix m) 0 x (2^j) /
          normalized (Pool.cMix m) 0 x (2*(δ+j)) := by
  filter_upwards [Pool.sharp.eventually_const_lt hu] with δ h
  let m := 2^δ-1
  have dims : m+1 = 2^δ := Nat.sub_add_cancel (Nat.one_le_iff_ne_zero.mpr (by positivity))
  have high : u < 2-1/(2*m+1:ℝ) := by rw [← Pool.mix_ratio]; exact h
  filter_upwards [mixed_ratio m δ dims] with x hx once
  exact ((hx once).1.eventually_const_lt high).and ((hx once).2.eventually_const_lt high)

/-- One lane, without any hypothesis on a comparator machine. -/
def fairPrice (e : ℝ) := @normalized 1 (1/e) (1/2-e)

private theorem coin_limit (e : ℝ) (he : 0 < e) (hu : e < 1/2) :
    ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), Tendsto (fairPrice e x) atTop
      (𝓝 (Pool.rateC (fun t => streams (fun _ : Fin 1 => stream) (t+1)) (1/e) (1/2-e))) :=
  (native_limit (fun _ : Fin 1 => stream) (fun _ => FairTape.ergodic) (δ:=0)
    rfl (one_div_pos.mpr he) (sub_nonneg.mpr hu.le)).mono fun _ hx => hx.2

theorem joint_penalty (A : ℝ) :
    ∀ᶠ e : ℝ in 𝓝[>] 0, ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream),
      ∀ once : Bool, ∀ᶠ L : ℕ in atTop, A * Fair.separate e <
        min (min (assemblyPrice (1/e) (1/2-e) x (2^L*2^L)) (fairPinPrice once e x (2^L)))
          (fairPrice e x (2*L)) :=
  triple fairPrice coin_limit A

theorem joint_path (ε : ℕ → ℝ) (small : Tendsto ε atTop (𝓝[>] 0)) :
    ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), ∀ A : ℝ,
      ∀ᶠ i : ℕ in atTop, ∀ once : Bool, ∀ᶠ L : ℕ in atTop,
        A * Fair.separate (ε i) <
        min (min (assemblyPrice (1/ε i) (1/2-ε i) x (2^L*2^L))
          (fairPinPrice once (ε i) x (2^L))) (fairPrice (ε i) x (2*L)) :=
  triple_path fairPrice coin_limit ε small

theorem joint_sharp (ε : ℕ → ℝ) (small : Tendsto ε atTop (𝓝[>] 0)) :
    ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), ∀ once : Bool,
      ∀ U ∈ 𝓝 (penaltyK,penaltyK,penaltyK), ∀ᶠ i : ℕ in atTop, ∀ᶠ L : ℕ in atTop,
        scaled fairPrice once (ε i) x L ∈ U :=
  triple_sharp fairPrice coin_limit ε small

#print axioms mixed_ratio
#print axioms sharp_factor
#print axioms joint_penalty
#print axioms joint_path
#print axioms joint_sharp
end
end Crease.Law.Oracle
