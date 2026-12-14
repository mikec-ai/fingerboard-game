import Model
import Extreme

/-!
# Executable choice of an extreme hinge

This direct scan of integer positions is intended for small reference
cases. It uses the leftmost plausible hinge whenever that hinge is on
the left half. Otherwise all candidates lie strictly on the right half.
The choice depends on geometry alone, before inspecting any signs.
-/

namespace Crease.Mixed

variable {m : Nat → Bool} {l r h : Nat}

private def inside (l r : Nat) : List Nat := List.range' (l+1) (r-(l+1))

private theorem mem_inside : h ∈ inside l r ↔ l < h ∧ h < r := by
  rw [inside, List.mem_range'_1]
  constructor <;> rintro ⟨ha, hb⟩ <;> exact ⟨ha, by omega⟩

def hasMark (m : Nat → Bool) (l r : Nat) : Bool := (inside l r).any m

theorem hasMark_iff : hasMark m l r = true ↔ Has m l r := by
  simp only [hasMark, List.any_eq_true, mem_inside, Has, and_assoc]

-- Each left position x has just one reflected partner. A partner on
-- or beyond the right edge contributes no constraint.
private def candidates (m : Nat → Bool) (l r : Nat) : List Nat :=
  (inside l r).filter fun h =>
    m h && (inside l h).all fun x => decide (2*h-x < r → m x = m (2*h-x))

private theorem member : h ∈ candidates m l r ↔ Plausible m l r h := by
  simp only [candidates, List.mem_filter, mem_inside, Bool.and_eq_true,
    List.all_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨⟨lh, hr⟩, mh, test⟩
    refine ⟨lh, hr, mh, ?_⟩
    intro x y lx xh yr sum
    rw [show y = 2*h-x by omega]
    exact test x ⟨lx, xh⟩ (by omega)
  · rintro ⟨lh, hr, mh, test⟩
    refine ⟨⟨lh, hr⟩, mh, ?_⟩
    rintro x ⟨lx, xh⟩ yr
    exact test x _ lx xh yr (by omega)

def pick (m : Nat → Bool) (l r : Nat) : Option Nat :=
  let hinges := candidates m l r
  match hinges.min? with
  | none => none
  | some q => if 2*q ≤ l+r then some q else hinges.max?

theorem picked (e : pick m l r = some h) : Extreme m l r h := by
  unfold pick at e
  dsimp only at e
  split at e
  · contradiction
  · rename_i q first
    obtain ⟨mq, least⟩ := List.min?_eq_some_iff'.mp first
    split at e
    · rename_i left
      cases e
      exact ⟨member.mp mq, Or.inl ⟨left, fun i p => least i (member.mpr p)⟩⟩
    · obtain ⟨mh, greatest⟩ := List.max?_eq_some_iff'.mp e
      have qh := least h mh
      exact ⟨member.mp mh, Or.inr ⟨by omega, fun i p => greatest i (member.mpr p)⟩⟩

theorem absent (e : pick m l r = none) : ¬ ∃ h, Plausible m l r h := by
  rintro ⟨h, ph⟩
  have present := member.mpr ph
  unfold pick at e
  dsimp only at e
  split at e
  · rename_i empty
    rw [List.min?_eq_none_iff.mp empty] at present
    contradiction
  · split at e
    · contradiction
    · rw [List.max?_eq_none_iff.mp e] at present
      contradiction

#print axioms hasMark_iff
#print axioms picked
#print axioms absent

end Crease.Mixed
