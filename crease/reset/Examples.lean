import Result

/-!
Non-vacuity and failure controls. A five-site target separates the
two geometries. The first three turns target world hinges 2,4,5.
A complete reset precedes the last turn at 3.
-/
namespace Crease.Examples

open Reset

private def up (h : Int) : Turn := ⟨h, true, true⟩

theorem exterior : ¬Allowed 5 [up 2, up 4, up 5] := by
  intro legal
  have h := legal 0 (by decide)
  omega

theorem tangent : (phase [up 3, up 4, up 5]).ink 3 = some true ∧
    (phase [up 3, up 4, ⟨5,true,false⟩]).ink 3 = some true := by decide

-- Three single bends in separate phases attain the three-site bound.
private def three : Program := [[up 1], [up 2], [up 3]]
private def allM := target (some true) (some true)

theorem three_exact : Legal 3 three ∧ Matches 3 allM (play three blank) ∧
    cost three = 3 ∧ ∀ p, Legal 3 p → Matches 3 allM (play p blank) → 3 ≤ cost p := by
  refine ⟨?_, ?_, rfl, ?_⟩
  · intro ts mem
    simp [three] at mem
    rcases mem with h|h|h <;> subst ts <;> intro x hx <;>
      simp [phase, turn, flat, up, crosses] at hx <;> omega
  · intro x lo hi b h
    have e : b = true := by simpa [allM, target, eq_comm] using h
    subst b
    have : x=1 ∨ x=2 ∨ x=3 := by omega
    rcases this with h|h|h <;> subst x <;> decide
  · exact fun p ok done => full_lower (m := 2) ok (by decide) done

open Colors

private def cut (h : Int) : Move := ⟨h, fun x => decide (x < h), false⟩
private def third : Move :=
  ⟨5, fun x => decide (x < 1 ∨ (3 ≤ x ∧ x < 5)), false⟩
private def five : Schedule := [[cut 2, cut 4, third], [cut 3]]

-- A valid trace of the relaxation, without assuming accessibility.
theorem four_turns : valid five ∧ Matches 5 allM (execute five blank) ∧ price five = 4 := by
  refine ⟨?_, ?_, rfl⟩
  · intro ts h
    simp [five] at h
    rcases h with h|h <;> subst ts
    · refine ⟨?_, ?_, ?_, trivial⟩
      · intro x hx
        simp [toggle, cut] at hx
        have : x = 2 := by omega
        subst x; decide
      · intro x hx
        simp [toggle, cut] at hx
        have : x = 4 := by omega
        subst x; decide
      · intro x hx
        simp only [toggle, third, bne_iff_ne, ne_eq, decide_eq_decide] at hx
        have : x=1 ∨ x=3 ∨ x=5 := by omega
        rcases this with h|h|h <;> subst x <;> decide
    · refine ⟨?_, trivial⟩
      intro x hx
      simp [toggle, cut] at hx
      have : x = 3 := by omega
      subst x; decide
  · intro x lo hi b h
    have e : b = true := by simpa [allM, target, eq_comm] using h
    subst b
    have : x=1 ∨ x=2 ∨ x=3 ∨ x=4 ∨ x=5 := by omega
    rcases this with h|h|h|h|h <;> subst x <;> decide

#print axioms exterior
#print axioms tangent
#print axioms three_exact
#print axioms four_turns

end Crease.Examples
