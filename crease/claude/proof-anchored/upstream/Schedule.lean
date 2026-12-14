import Pick
import Reduction

/-!
The schedule depends only on the original locations. One list of positions
works for every feasible full labeling. The sign used at each turn may vary.
-/
namespace Crease.Mixed


def script (m : Nat → Bool) (l r : Nat) : Option (List Nat) :=
  match e : pick m l r with
  | none => if hasMark m l r then none else some []
  | some h =>
    have := (picked e).1
    (script m (lower l r h) (upper l r h)).map (h :: ·)
termination_by r-l
decreasing_by
  obtain ⟨_,_,_,_⟩ := (picked e).1
  unfold lower upper
  split <;> omega

-- The shorter side moves. A tie moves the left one.
inductive Follows (m s : Nat → Bool) : Nat → Nat → List Nat → Prop where
  | done (empty : ¬ Has m l r) : Follows m s l r []
  | turn (valid : Valid m s l r h)
      (tail : Follows m s (lower l r h) (upper l r h) steps) :
      Follows m s l r (h :: steps)

variable {m s : Nat → Bool} {l r : Nat} {steps : List Nat}

theorem follows_route (run : Follows m s l r steps) : Route m s l r := by
  induction run with
  | done empty => exact .done empty
  | @turn l r h _ valid _ ih =>
    by_cases left : 2*h ≤ l+r
    · exact .left valid left (by simpa [lower,upper,left] using ih)
    · exact .right valid (by omega) (by simpa [lower,upper,left] using ih)

private theorem complete {l r : Nat} (route : Route m s l r) :
    ∃ steps, script m l r = some steps ∧ Follows m s l r steps := by
  have good := hereditary route
  rw [script.eq_1]
  split
  · rename_i e
    have empty : ¬ Has m l r := by
      intro nonempty
      obtain ⟨h,v⟩ := good l r (by omega) (by omega) nonempty
      exact absent e ⟨h,v.1⟩
    exact ⟨[], by simp [hasMark_iff,empty], .done empty⟩
  · rename_i h e
    have v := forced good (picked e)
    have := v.1.1
    have := v.1.2.1
    obtain ⟨steps,done,run⟩ := complete (remainder good v.1)
    exact ⟨h :: steps, by rw [done]; rfl, .turn v run⟩
termination_by r-l
decreasing_by
  unfold lower upper
  split <;> omega

theorem universal (feasible : ∃ s, Route m s l r) :
    ∃ steps, script m l r = some steps ∧
      ∀ s, Route m s l r ↔ Follows m s l r steps := by
  obtain ⟨s,route⟩ := feasible
  obtain ⟨steps,built,_⟩ := complete route
  refine ⟨steps,built,fun t => ⟨?_,follows_route⟩⟩
  intro valid
  obtain ⟨other,same,run⟩ := complete valid
  rw [built] at same
  cases same
  exact run

#print axioms universal
end Crease.Mixed
