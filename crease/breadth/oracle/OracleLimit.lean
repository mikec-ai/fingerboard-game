import OracleCompile
import SourceRelayAggregate

/-!
Every objective below is a minimum over machine programs. The same
source prefixes are used in the three conclusions of joint_limits.
-/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth MeasureTheory Filter
open scoped Topology
noncomputable section
variable {d δ : ℕ} {c D : ℝ}

theorem native_limit (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (dims : d = 2^δ) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ X ∂Measure.pi μ, (∀ᶠ L in atTop, (costs c D X L).Nonempty) ∧
      Tendsto (normalized c D X) atTop
        (𝓝 (Pool.rateC (fun t => streams μ (t+1)) c D)) := by
  have hd : 1 ≤ d := by rw [dims]; exact Nat.one_le_iff_ne_zero.mpr (by positivity)
  let C := Pool.rateC (fun t => streams μ (t+1)) c D
  have paths := ae_all_iff.mpr fun k : ℕ =>
    upper μ hμ dims hc hD (a:=C+1/(k+1:ℝ)) (lt_add_of_pos_right C (by positivity))
  filter_upwards [paths,floor_price μ hμ hd hc hD] with X high low
  have live : ∀ᶠ L in atTop, (costs c D X L).Nonempty := (high 0).mono fun _ h => h.1
  refine ⟨live,tendsto_order.mpr ⟨?_,?_⟩⟩
  · intro a ha
    filter_upwards [live,low a ha] with L good bound
    exact bound good
  · intro a ha
    obtain ⟨k,sm⟩ := exists_nat_one_div_lt (sub_pos.mpr ha)
    have room : C + 1/(k+1:ℝ) < a := by unfold C; linarith
    filter_upwards [high k] with L ok
    exact ok.2.trans room

/-- A square has d·2^j rows, with 2^j rows per lane. -/
theorem joint_limits (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (dims : d = 2^δ) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ X ∂Measure.pi μ, ∀ once : Bool,
      let A := Pool.rateA (fun t => streams μ (t+1)) c D
      let C := Pool.rateC (fun t => streams μ (t+1)) c D
      (0 ≤ C ∧ C ≤ A ∧ A ≤ 2*C) ∧
      Tendsto (fun j : ℕ => assemblyPrice c D X (2^j*(d*2^j))) atTop (𝓝 A) ∧
      Tendsto (fun j : ℕ => Relay.lossyPrice once c D X (2^j)) atTop (𝓝 A) ∧
      Tendsto (fun j : ℕ => normalized c D X (2*(δ+j))) atTop (𝓝 C) := by
  have hd : 1 ≤ d := by rw [dims]; exact Nat.one_le_iff_ne_zero.mpr (by positivity)
  have lanes : Tendsto (fun j : ℕ => 2^j*(d*2^j)) atTop atTop :=
    tendsto_atTop_mono (f:=fun j => 2^j) (fun j => Nat.le_mul_of_pos_right _ (by positivity))
      Gate.power_top
  have bits : Tendsto (fun j : ℕ => 2*(δ+j)) atTop atTop :=
    tendsto_atTop_mono (f:=fun j => j) (fun j => show j ≤ 2*(δ+j) by omega) tendsto_id
  filter_upwards [native_limit μ hμ dims hc hD,common_lossy_price μ hμ hd hc hD]
    with X gate pair once
  exact ⟨Pool.rate_factor _ hc hD,(pair once).1.comp lanes,
    (pair once).2.1.comp Gate.power_top,gate.2.comp bits⟩

theorem factor (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (dims : d = 2^δ) (hc : 0 < c) (hD : 0 ≤ D)
    (pos : 0 < Pool.rateC (fun t => streams μ (t+1)) c D) :
    ∃ q : ℝ, 1 ≤ q ∧ q ≤ 2 ∧ ∀ᵐ X ∂Measure.pi μ, ∀ once : Bool,
      Tendsto (fun j : ℕ => assemblyPrice c D X (2^j*(d*2^j)) /
        normalized c D X (2*(δ+j))) atTop (𝓝 q) ∧
      Tendsto (fun j : ℕ => Relay.lossyPrice once c D X (2^j) /
        normalized c D X (2*(δ+j))) atTop (𝓝 q) := by
  obtain ⟨_,ca,ac⟩ := Pool.rate_factor (fun t => streams μ (t+1)) hc hD
  refine ⟨_,(one_le_div pos).mpr ca,(div_le_iff₀ pos).mpr ac,?_⟩
  filter_upwards [joint_limits μ hμ dims hc hD] with X h once
  obtain ⟨_,join,pin,gate⟩ := h once
  exact ⟨join.div gate pos.ne',pin.div gate pos.ne'⟩

#print axioms native_limit
#print axioms joint_limits
#print axioms factor
end
end Crease.Law.Oracle
