import Budget

/-! A distinct-label constraint sets the exact threshold in base 18. -/
namespace Crease.Balance

def eighteenMask : Mask where
  M := 18
  K := 3
  base := by decide
  nonempty := by decide
  digit := ⟨![0,3,9], by unfold Function.Injective; decide⟩

theorem eighteen_ok : budget eighteenMask 15 1 = true := by decide +kernel

theorem eighteen_rating : rating eighteenMask 15 := by
  simpa using (budget_iff eighteenMask 15 1 (by decide) (by decide)).mp eighteen_ok

/-- Cutting at 3 gives the ordered positions 0,6,15. -/
theorem eighteen_min (R : ℝ) (h : rating eighteenMask R) : 15 ≤ R := by
  have bound := h.2 ⟨1,by decide⟩ ⟨2,by decide⟩ ⟨0,by decide⟩ (by decide) (by decide)
  change tripleCost (↑(6:ℕ)) (↑(15:ℕ)) R at bound
  norm_num [tripleCost] at bound
  exact bound

#print axioms eighteen_ok
#print axioms eighteen_rating
#print axioms eighteen_min
end Crease.Balance
