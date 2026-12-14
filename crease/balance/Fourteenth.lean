import Capacity
import Gluing

/-! The exact maximum for three equally spaced targets at tolerance
1/14. The compact maximizer and the sequence of probability measures
approaching the maximum are different constructions. -/
namespace Crease.Balance
open Set MeasureTheory
open scoped ENNReal

theorem attain : ∃ T : Set ℝ, IsCompact T ∧ T ⊆ Icc (0:ℝ) 1 ∧
    avoidsAt T (1/14) ∧ dimH T = ENNReal.ofReal critical := by
  have approx (n : ℕ) : ∃ S : Set ℝ, S ⊆ Icc (0:ℝ) 1 ∧ avoidsAt S (1/14) ∧
      ENNReal.ofReal (critical - 1/((n:ℝ)+1)) ≤ dimH S := by
    obtain ⟨m,_,_,_,hi,_,S,_,_,unit,_,safe,dim,_⟩ :=
      near_critical (critical - 1/((n:ℝ)+1)) (sub_lt_self _ (by positivity))
    exact ⟨S,unit,safe,dim.symm ▸ ENNReal.ofReal_le_ofReal hi.le⟩
  choose S unit safe lower using approx
  obtain ⟨T,c,b,h,l⟩ := glue S unit safe
  refine ⟨T,c,b,h,le_antisymm (universal_upper _ h) (le_of_forall_lt ?_)⟩
  intro d hd
  obtain ⟨r,_,hr,lt⟩ := ENNReal.lt_iff_exists_real_btwn.mp hd
  have diff := sub_pos.mpr ((ENNReal.ofReal_lt_ofReal_iff critical_pos).mp lt)
  obtain ⟨n,hn⟩ := exists_nat_one_div_lt diff
  exact hr.trans_le ((ENNReal.ofReal_le_ofReal (by linarith : r ≤ critical - 1/((n:ℝ)+1))).trans
    ((lower n).trans (l n)))

/-- This statement uses only sets of real numbers, the distances to
three explicit targets, and Hausdorff dimension. No mask hypothesis. -/
theorem sharp_fourteenth :
    let avoids := fun S : Set ℝ =>
      ∀ b r : ℝ, 0 < r → ∃ i : Fin 3, ∀ x ∈ S, r/14 ≤ |x - (b + i.val*r)|
    let d := ENNReal.ofReal (Real.log 2 / Real.log (10/3))
    (∀ S : Set ℝ, avoids S → dimH S ≤ d) ∧
      ∃ T : Set ℝ, IsCompact T ∧ T ⊆ Icc (0:ℝ) 1 ∧ avoids T ∧ dimH T = d := by
  dsimp only
  have e (r : ℝ) : 1/14*r = r/14 := by ring
  simpa only [avoidsAt, e] using And.intro universal_upper attain

#print axioms attain
#print axioms sharp_fourteenth
end Crease.Balance
