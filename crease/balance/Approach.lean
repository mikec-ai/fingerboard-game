import Seed
import Asymptotic
import Decision
import Salem
import Mathlib.Combinatorics.Additive.AP.Three.Behrend

/-! Arbitrarily large dimension with a fixed base for each example.
A distance-two pair defeats the one-cut test on every mask produced here. -/
namespace Crease.Balance
open MeasureTheory Set
open scoped ENNReal

theorem near_one_mask (s : ℝ) (hs : s < 1) :
    ∃ m : Mask, 1 < m.K ∧ s < exponent m ∧ accepts m = true ∧
      ∃ i j : Fin m.K, (m.digit i).val + 2 = (m.digit j).val := by
  obtain ⟨N,hN,threshold⟩ := large_seed s hs
  obtain ⟨m,base,size,free⟩ := roth_seed N hN
  have ratio := threshold (rothNumberNat N) (Behrend.roth_lower_bound (N:=N))
  refine ⟨cluster m, ?_, ?_, (decide_universal _).mpr
    ((universal_iff_delayed _).mpr (cluster_safe m free)),clustered_pair m⟩
  · change 1 < m.K * 2
    have := m.nonempty
    omega
  · change s < Real.log ((m.K * 2:ℕ):ℝ) / Real.log ((7 * m.M:ℕ):ℝ)
    rw [base,size,← mul_assoc, Nat.mul_comm _ 2]
    exact ratio

#print axioms near_one_mask
end Crease.Balance
