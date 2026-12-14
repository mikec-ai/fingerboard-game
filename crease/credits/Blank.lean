import Script

/-!
Once a program has written every prescribed sign from blank, its output
on that interval is independent of incoming memory. This identifies the
upper and lower statements with the blank-strip convention.
-/
namespace Crease.Credits
open Crease.Reset

theorem playback (p : Program) (u : Memory) (z : Int) :
    play p u z = (play p blank z).or (u z) := by
  induction p generalizing u with
  | nil => rfl
  | cons t ts ih =>
    rw [play, play, ih, ih (overlay (phase t).ink blank)]
    unfold overlay blank
    cases play ts (fun _ => none) z <;> cases (phase t).ink z <;> rfl

theorem complete_iff_blank {n : Nat} {p : Program} {target : Int → Bool} :
    Complete n p target ↔ ∀ z : Int, 1 ≤ z → z ≤ (n:Int) → play p blank z = some (target z) := by
  refine ⟨fun h => h blank,?_⟩
  intro h u z hz hn
  rw [playback, h z hz hn]
  rfl

#print axioms complete_iff_blank
end Crease.Credits
