import Salem
import Gaps

/-! A mask whose exact avoidance gains dimension over the base-four
example, despite admitting a progression among closed first-stage cells. -/
namespace Crease.Balance
open MeasureTheory Set
open scoped ENNReal

def gainMask : Mask where
  M := 57
  K := 8
  base := by decide
  nonempty := by decide
  digit := ⟨![0, 2, 7, 9, 26, 28, 38, 40], by
    unfold Function.Injective
    decide⟩

theorem gain_dimension : 1/2 < exponent gainMask := by
  change 1/2 < Real.log (8:ℕ) / Real.log (57:ℕ)
  norm_num
  have h := Real.log_lt_log (by norm_num : (0:ℝ) < 57) (by norm_num : (57:ℝ) < 8 * 8)
  rw [Real.log_mul (by norm_num) (by norm_num)] at h
  exact (lt_div_iff₀ (Real.log_pos (by norm_num))).mpr (by linarith)

theorem gain_safe : delayedSafe gainMask := by
  apply (gapSafe_iff _).mp
  unfold gapSafe labelNear endpointPattern
  decide +kernel

/-- The first and second unshifted labels are 0 and 2. The first
closed cell supplies both 0 and 1/57 and the second supplies 2/57. -/
theorem gain_first_cut :
    ∃ i j : Fin gainMask.K,
      (gainMask.digit i).val = 0 ∧ (gainMask.digit j).val = 2 ∧
      labelNear (gainMask.digit i).val (gainMask.digit i).val (gainMask.digit j).val := by
  exact ⟨⟨0,by decide⟩,⟨1,by decide⟩,rfl,rfl,by unfold labelNear; decide⟩

theorem gain_salem :
    ∃ (s : Set ℝ) (μ : Measure ℝ),
      IsCompact s ∧ s ⊆ Icc (0:ℝ) 1 ∧ Carries s μ ∧
      dimH s = ENNReal.ofReal (Real.log 8 / Real.log 57) ∧
      ENNReal.ofReal (1/2) < dimH s ∧
      (∀ x ∈ s, ∀ y ∈ s, ∀ z ∈ s, x + z = 2*y → x = y ∧ y = z) ∧
      ∀ t : ℝ, 0 ≤ t → 2*t < Real.log 8 / Real.log 57 → PowerDecay μ t := by
  obtain ⟨a,_,_,compact,unit,law,dim,_,_,avoid,decay⟩ :=
    fixed_salem gainMask (by decide) gain_safe
  have pos := (exponent_range gainMask (by decide)).1
  have ratio : exponent gainMask = Real.log 8 / Real.log 57 := by
    change Real.log (8:ℕ) / Real.log (57:ℕ) = _
    norm_num
  refine ⟨limitSet a, pathLaw a, compact, unit, law, ?_, ?_, avoid, ?_⟩
  · exact dim.trans (congrArg ENNReal.ofReal ratio)
  · rw [dim]
    exact (ENNReal.ofReal_lt_ofReal_iff pos).mpr gain_dimension
  · rw [← ratio]
    exact decay

#print axioms gain_safe
#print axioms gain_dimension
#print axioms gain_salem
end Crease.Balance
