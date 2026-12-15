import SourceStrip
import ScriptOps

/-! A reset phase for three equally spaced sites. The two outside bits must
differ. The central bit can be chosen independently. -/
namespace Crease.Law.Strip
open Crease.Reset Crease.Credits

def triple (j d : Int) (w : Int → Bool) : List Turn :=
  [⟨j+d,true,w (j+d)⟩,⟨j+2*d,true,w (j+2*d)⟩]

private def arm (j d z : Int) := if z < j+d then 2*(j+d)-z else z

private theorem hinge {j d z : Int} (hd : 0 < d) :
    arm j d z = j+2*d ↔ z = j ∨ z = j+2*d := by
  unfold arm; split <;> omega

private theorem side {j d z : Int} (hd : 0 < d) (h : arm j d z = j+2*d) :
    (z = j ∧ arm j d (z+1) < arm j d (z-1)) ∨
    (z = j+2*d ∧ arm j d (z-1) < arm j d (z+1)) := by
  rcases (hinge hd).mp h with a|a <;> unfold arm <;> split <;> split <;> omega

theorem triple_strict (j d : Int) (hd : 0 < d) (w : Int → Bool) :
    ContactFree (triple j d w) := by
  intro pre t rest e
  cases pre with
  | nil =>
    change (∃ x : Int, x = t.h) ∧ ∀ x : Int, x = t.h → x-1 ≠ x+1
    exact ⟨⟨_,rfl⟩,by intros; omega⟩
  | cons a pre =>
    cases pre with
    | nil =>
      simp [triple] at e
      obtain ⟨rfl,rfl,rfl⟩ := e
      change (∃ x, arm j d x = j+2*d) ∧
        ∀ x, arm j d x = j+2*d → arm j d (x-1) ≠ arm j d (x+1)
      exact ⟨⟨j, (hinge hd).mpr (Or.inl rfl)⟩,fun x hx => by have := side hd hx; omega⟩
    | cons b pre =>
      have := congrArg List.length e
      simp [triple] at this

theorem triple_ink (j d : Int) (hd : 0 < d) (w : Int → Bool)
    (opp : w j = !w (j+2*d)) (z : Int) :
    (phase (triple j d w)).ink z =
    if z=j ∨ z=j+d ∨ z=j+2*d then some (w z) else none := by
  change (if decide (arm j d z = j+2*d ∧ arm j d (z-1) ≠ arm j d (z+1)) then
    some (decide (arm j d (z-1) < arm j d (z+1)) == w (j+2*d)) else
    if decide (z=j+d ∧ z-1 ≠ z+1) then some (decide (z-1 < z+1) == w (j+d)) else none) = _
  by_cases h : arm j d z = j+2*d
  · have ne : arm j d (z-1) ≠ arm j d (z+1) := by have := side hd h; omega
    rcases side hd h with ⟨rfl,lt⟩|⟨rfl,lt⟩
    · have nl : ¬arm z d (z-1) < arm z d (z+1) := by omega
      simp [h,ne,nl,opp]
    · simp [h,ne,lt]
  have a := mt (hinge hd).mpr h
  by_cases e : z=j+d
  · subst z
    simp [h,show j+d-1 < j+d+1 by omega,show j+d-1 ≠ j+d+1 by omega]
  · simp [h,e,show z ≠ j by omega, show z ≠ j+2*d by omega]

theorem play_hit (p : Program) (z : Int) (b : Bool)
    (correct : ∀ ts ∈ p, (phase ts).ink z = none ∨ (phase ts).ink z = some b)
    (u : Memory) (hit : u z = some b ∨ ∃ ts ∈ p, (phase ts).ink z = some b) :
    play p u z = some b := by
  induction p generalizing u with
  | nil => simpa [play] using hit
  | cons ts p ih =>
    apply ih (fun t ht => correct _ (List.mem_cons_of_mem _ ht))
    rcases correct ts (by simp) with no|yes
    · simpa [overlay,no,Option.or] using hit
    · left; simp [overlay,yes,Option.or]

def triples (l : Nat) (w : Int → Bool) := (sites l).map (fun j => triple j l w)

theorem triples_spec (l : Nat) (hl : 0 < l) (w : Int → Bool)
    (opp : ∀ j ∈ sites l, w j = !w (j+2*l)) :
    Certified (3*l) (triples l w) ∧ (∀ ts ∈ triples l w, ts.length ≤ 2) ∧
    Complete (3*l) (triples l w) w ∧ cost (triples l w) = 2*l := by
  have h : 0 < (l:Int) := by omega
  refine ⟨⟨?_,?_⟩,?_,?_,?_⟩
  · intro ts m z hz
    obtain ⟨j,hj,rfl⟩ := List.mem_map.mp m
    rw [triple_ink j l h w (opp j hj)] at hz
    have := mem_sites.mp hj
    split at hz <;> first | omega | contradiction
  · intro ts m
    obtain ⟨j,_,rfl⟩ := List.mem_map.mp m
    exact triple_strict _ _ h _
  · intro ts m
    obtain ⟨j,_,rfl⟩ := List.mem_map.mp m
    exact Nat.le_refl _
  · intro u z az bz
    apply play_hit
    · intro ts m
      obtain ⟨j,hj,rfl⟩ := List.mem_map.mp m
      rw [triple_ink j l h w (opp j hj)]
      split <;> simp
    right
    have exists_j : ∃ j ∈ sites l, z=j ∨ z=j+l ∨ z=j+2*l := by
      by_cases b : z ≤ l
      · exact ⟨z,mem_sites.mpr (by omega),Or.inl rfl⟩
      by_cases c : z ≤ 2*(l:Int)
      · exact ⟨z-l,mem_sites.mpr (by omega),by omega⟩
      exact ⟨z-2*l,mem_sites.mpr (by omega),by omega⟩
    obtain ⟨j,hj,e⟩ := exists_j
    exact ⟨_,List.mem_map.mpr ⟨j,hj,rfl⟩, by rw [triple_ink j l h w (opp j hj),if_pos e]⟩
  · suffices ∀ xs : List Int, cost (xs.map (fun j => triple j l w)) = 2*xs.length by
      simpa [sites,triples] using this (sites l)
    intro xs
    induction xs with
    | nil => rfl
    | cons x xs ih =>
      rw [List.map_cons,cost,ih,List.length_cons]
      have len : (triple x l w).length = 2 := rfl
      omega

end Crease.Law.Strip
