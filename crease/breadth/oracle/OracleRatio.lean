import FairConcrete
import GateSource

/-! Compare prices on the same square, down to the number of symbols
contributed by each lane. Fix d = m + 1 = 2^δ before the size limit.
The denominator is the actual supplied bill, and its positive limit
is proved for this family. -/
namespace Crease.Entropy.Breadth.FairTape
open Crease.Law Filter MeasureTheory Topology
noncomputable section

theorem lanes_ergodic (m : ℕ) (i : Fin (m+1)) : Ergodic shift (lanes m i) := by
  unfold lanes
  split
  · exact ergodic
  · exact fixed_ergodic

theorem lanes_law (m : ℕ) : (fun t => streams (lanes m) (t+1)) = Pool.mix m := by
  funext t i
  by_cases hi : i = 0
  · simpa [streams,lanes,Pool.mix,hi] using uniform (t+1)
  · simpa [streams,lanes,Pool.mix,hi] using ones (t+1)

theorem oracle_dims {m δ : ℕ} (dims : m+1 = 2^δ) (j : ℕ) :
    2^(2*(δ+j)) = ((m+1)*2^j)^2 ∧
    2^(2*(δ+j)-δ) = 2^j*((m+1)*2^j) := by
  rw [dims,← pow_add,← pow_mul,show (δ+j)*2 = 2*(δ+j) by omega,
    ← pow_add,show 2*(δ+j)-δ = j+(δ+j) by omega]
  exact ⟨rfl,rfl⟩

theorem oracle_ratio (m δ : ℕ) (dims : m+1 = 2^δ)
    (a : (Fin (m+1) → Ω) → ℕ → ℝ)
    (lim : ∀ᵐ x ∂Measure.pi (lanes m), Tendsto (a x) atTop
      (𝓝 (Pool.rateC (fun t => streams (lanes m) (t+1)) (Pool.cMix m) 0))) :
    ∀ᵐ x ∂Measure.pi (lanes m), ∀ once : Bool,
      Tendsto (fun j : ℕ => assemblyPrice (Pool.cMix m) 0 x (2^j*((m+1)*2^j)) /
        a x (2*(δ+j))) atTop (𝓝 (2-1/(2*m+1:ℝ))) ∧
      Tendsto (fun j : ℕ => Relay.lossyPrice once (Pool.cMix m) 0 x (2^j) /
        a x (2*(δ+j))) atTop (𝓝 (2-1/(2*m+1:ℝ))) := by
  have law := common_lossy_price (lanes m) (lanes_ergodic m)
    (Nat.succ_pos m) (Pool.cMix_pos m) le_rfl
  rw [lanes_law m] at law lim
  have den : 0 < Pool.rateC (Pool.mix m) (Pool.cMix m) 0 := by
    rw [(Pool.mix_rates m).2]
    positivity
  have addresses : Tendsto (fun j : ℕ => 2*(δ+j)) atTop atTop :=
    tendsto_atTop_mono (f := fun j => j) (fun j => show j ≤ 2*(δ+j) by omega) tendsto_id
  have bits : Tendsto (fun j : ℕ => 2*(δ+j)-δ) atTop atTop :=
    tendsto_atTop_mono (f := fun j => j) (fun j => show j ≤ 2*(δ+j)-δ by omega) tendsto_id
  have grow : Tendsto (fun j : ℕ => 2^j*((m+1)*2^j)) atTop atTop :=
    (Gate.power_top.comp bits).congr' (Eventually.of_forall fun j => (oracle_dims dims j).2)
  filter_upwards [law,lim] with x pair paid once
  rw [← Pool.mix_ratio m]
  exact ⟨((pair once).1.comp grow).div (paid.comp addresses) den.ne',
    ((pair once).2.1.comp Gate.power_top).div (paid.comp addresses) den.ne'⟩

#print axioms oracle_dims
#print axioms oracle_ratio
end
end Crease.Entropy.Breadth.FairTape
