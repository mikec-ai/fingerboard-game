import Approach
import UniversalGap
import Gain
import FirstCut

/-! The exact test, optimal universal window and Fourier measure are
linked to the same fixed mask. The threshold quantifies over all histories,
whereas the decay assertion uses one selected history. -/
namespace Crease.Balance
open MeasureTheory Set
open scoped ENNReal

theorem delayed_threshold (m : Mask) (h : accepts m = true) (reject : ¬oneCut m)
    (ε : ℝ) : uniformGap m ε ↔ ε ≤ 1 / (4*(m.M:ℝ)-2) := by
  have safe := (universal_iff_delayed m).mp ((decide_universal m).mp h)
  exact sharp_uniform m safe ((delayed_only_iff m safe).mp reject) ε

theorem gain_threshold (ε : ℝ) : uniformGap gainMask ε ↔ ε ≤ 1/226 := by
  have pair : twoApart gainMask := by
    apply twoApart.of_pair
    exact ⟨⟨0,by decide⟩,⟨1,by decide⟩,by decide⟩
  rw [sharp_uniform gainMask gain_safe pair ε, window, show gainMask.M = 57 from rfl]
  norm_num

/-- At each requested dimension choose one base, one mask rejected by
the single-level criterion, one compact set and one full-support law.
The window varies with the base. Equality is allowed at its boundary. -/
theorem beyond_one_cut (s : ℝ) (hs : s < 1) :
    ∃ (m : Mask) (a : ℕ → Level),
      ¬oneCut m ∧ accepts m = true ∧
      (∀ ε : ℝ, uniformGap m ε ↔ ε ≤ 1 / (4*(m.M:ℝ)-2)) ∧
      a 0 = root ∧ (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) ∧
      IsCompact (limitSet a) ∧ limitSet a ⊆ Icc (0:ℝ) 1 ∧
      Carries (limitSet a) (pathLaw a) ∧
      ENNReal.ofReal s < dimH (limitSet a) ∧
      dimH (limitSet a) = ENNReal.ofReal (exponent m) ∧
      (3 * (m.K:ℝ≥0∞))⁻¹ ≤ Measure.hausdorffMeasure (exponent m) (limitSet a) ∧
      Measure.hausdorffMeasure (exponent m) (limitSet a) ≤ 1 ∧
      (∀ b r : ℝ, 0 < r → ∃ i : Fin 3, ∀ u ∈ limitSet a,
        r / (4*(m.M:ℝ)-2) ≤ |u - (b + i.val*r)|) ∧
      ∀ t : ℝ, 0 ≤ t → 2*t < exponent m → PowerDecay (pathLaw a) t := by
  obtain ⟨m,hk,large,pass,p⟩ := near_one_mask s hs
  have safe := (universal_iff_delayed m).mp ((decide_universal m).mp pass)
  have fail := (delayed_only_iff m safe).mpr (twoApart.of_pair p)
  obtain ⟨a,start,step,compact,unit,law,dim,lo,hi,_,decay⟩ := fixed_salem m hk safe
  refine ⟨m,a,fail,pass,delayed_threshold m pass fail,start,step,compact,unit,
    law,?_,dim,lo,hi,guaranteed_gap m safe a start step,decay⟩
  rw [dim]
  exact (ENNReal.ofReal_lt_ofReal_iff (exponent_range m hk).1).mpr large

#print axioms delayed_threshold
#print axioms gain_threshold
#print axioms beyond_one_cut
end Crease.Balance
