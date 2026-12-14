import Gaps
import Obstruction
import Persistent

/-! Decide universal avoidance without enumerating shift histories. -/
namespace Crease.Balance

theorem universal_iff_delayed (m : Mask) : universalAvoidance m ↔ delayedSafe m := by
  constructor
  · intro h
    by_contra fail
    exact realizes_obstruction (obstruction_of_not_safe m fail) h
  · intro safe a start step _ hx _ hy _ hz eq
    obtain ⟨e,f⟩ := delayed_avoids (masks := fun _ => m) (fun _ => safe)
      a start step hx hy hz eq
    exact e.trans f

theorem obstruction_iff (m : Mask) : obstructed m ↔ ¬ universalAvoidance m :=
  ⟨realizes_obstruction,fun fail =>
    obstruction_of_not_safe m (mt (universal_iff_delayed m).mpr fail)⟩

private instance checkable (m : Mask) : Decidable (gapSafe m) := by
  unfold gapSafe labelNear endpointPattern
  infer_instance

/-- Anchor each of K digits at zero. For each cut, the midpoint and
other endpoint range over the K digits independently. -/
def accepts (m : Mask) : Bool := decide (gapSafe m)

/-- Sound and complete for every fixed mask, with closed endpoints. -/
theorem decide_universal (m : Mask) : accepts m = true ↔ universalAvoidance m := by
  rw [universal_iff_delayed, ← gapSafe_iff, accepts, decide_eq_true_eq]

theorem decide_failure (m : Mask) : accepts m = false ↔ obstructed m := by
  rw [obstruction_iff, ← decide_universal]
  simp

#print axioms decide_universal
#print axioms decide_failure
end Crease.Balance
