import Script

/-!
Concatenation and the direct-write fallback share the same program semantics.
Each direct write starts flat, so contact freedom holds even on repeated labels.
-/
namespace Crease.Credits
open Crease.Reset

theorem Certified.nil (n : Nat) : Certified n [] := by
  simp [Certified, Legal]

theorem Paints.nil (a : Int) (b : Bool) : Paints [] a [] b := by
  simp [Paints,play]

theorem Certified.append {n : Nat} {p q : Program}
    (hp : Certified n p) (hq : Certified n q) : Certified n (p ++ q) := by
  constructor
  · intro ts h
    exact (List.mem_append.mp h).elim (hp.1 ts) (hq.1 ts)
  intro ts h
  exact (List.mem_append.mp h).elim (hp.2 ts) (hq.2 ts)

theorem cost_append (p q : Program) : cost (p ++ q) = cost p + cost q := by
  induction p with
  | nil => simp [cost]
  | cons _ _ ih => simp [cost,ih,Nat.add_assoc]

theorem play_append (p q : Program) (u : Memory) : play (p ++ q) u = play q (play p u) := by
  induction p generalizing u with
  | nil => rfl
  | cons _ _ ih => simp [play,ih]

theorem Paints.append {p q : Program} {a : Int} {xs ys : List Nat} {b : Bool}
    (hp : Paints p a xs b) (hq : Paints q a ys b) : Paints (p ++ q) a (xs ++ ys) b := by
  intro u z hz
  rw [play_append]
  have left := hp u z hz
  have right := hq (play p u) z hz
  constructor
  · rintro ⟨i,hi,eq⟩
    by_cases hit : ∃ j ∈ ys, z = a+6*j
    · exact right.1 hit
    rw [right.2 hit]
    exact left.1 ⟨i,(List.mem_append.mp hi).resolve_right (fun hm => hit ⟨_,hm,eq⟩),eq⟩
  intro miss
  have rm : ¬ ∃ j ∈ ys, z = a+6*j := by
    rintro ⟨j,hj,eq⟩
    exact miss ⟨_,List.mem_append_right _ hj,eq⟩
  rw [right.2 rm]
  apply left.2
  rintro ⟨j,hj,eq⟩
  exact miss ⟨_,List.mem_append_left _ hj,eq⟩

def direct (xs : List Int) (f : Int → Bool) : Program :=
  xs.map fun x => [⟨x,true,f x⟩]

private theorem ink (x z : Int) (b : Bool) :
    (phase [⟨x,true,b⟩]).ink z = if z = x then some b else none := by
  have ne : z-1 ≠ z+1 := by omega
  have lt : z-1 < z+1 := by omega
  simp [phase,turn,flat,crosses,ne,lt]

private theorem strict (t : Turn) : ContactFree [t] := by
  intro pre s rest eq
  have h := congrArg List.length eq
  simp only [List.length_append,List.length_cons,List.length_nil] at h
  have empty := List.length_eq_zero_iff.mp (show pre.length = 0 by omega)
  rw [empty]
  change (∃ x : Int, x = s.h) ∧ ∀ x : Int, x = s.h → x-1 ≠ x+1
  exact ⟨⟨_,rfl⟩,by intros; omega⟩

theorem direct_certified (n : Nat) (xs : List Int) (f : Int → Bool)
    (inside : ∀ x ∈ xs, 1 ≤ x ∧ x ≤ (n:Int)) : Certified n (direct xs f) := by
  constructor
  · intro ts hts
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hts
    intro z hz
    rw [ink] at hz
    by_cases h : z = x
    · exact h.symm ▸ inside x hx
    simp [h] at hz
  intro ts hts
  obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hts
  exact strict _

theorem direct_cost (xs : List Int) (f : Int → Bool) :
    cost (direct xs f) = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    change [⟨x,true,f x⟩].length + cost (direct xs f) = _
    rw [ih,List.length_cons,List.length_cons,List.length_nil,Nat.add_comm]

theorem direct_play (xs : List Int) (f : Int → Bool) (u : Memory) (z : Int) :
    play (direct xs f) u z = if z ∈ xs then some (f z) else u z := by
  induction xs generalizing u with
  | nil => simp [direct,play]
  | cons x xs ih =>
    change play (direct xs f) (overlay (phase [⟨x,true,f x⟩]).ink u) z = _
    rw [ih,overlay,ink]
    by_cases mem : z ∈ xs
    · simp [mem]
    by_cases eq : z = x
    · simp [mem,←eq]
    simp [mem,eq]

theorem singletons (n : Nat) (a : Int) (ys : List Nat) (b : Bool)
    (inside : ∀ y ∈ ys, 1 ≤ a+6*y ∧ a+6*y ≤ n) :
    ∃ p, Certified n p ∧ cost p = ys.length ∧ Paints p a ys b := by
  let xs := ys.map fun y : Nat => a+6*y
  refine ⟨direct xs (fun _ => b),direct_certified _ _ _ ?_,?_,?_⟩
  · intro x hx
    obtain ⟨y,hy,rfl⟩ := List.mem_map.mp hx
    exact inside y hy
  · rw [direct_cost,List.length_map]
  intro u z _
  have iff : (∃ i ∈ ys, z = a+6*i) ↔ z ∈ xs := by
    simp only [xs,List.mem_map,eq_comm]
  rw [direct_play,iff]
  by_cases h : z ∈ xs <;> simp [h]

theorem terminal (n : Nat) (f : Int → Bool) :
    ∃ p, Certified n p ∧ cost p = n ∧ Complete n p f := by
  refine ⟨direct (sites n) f,direct_certified _ _ _ (fun _ h => mem_sites.mp h),?_,?_⟩
  · simp [direct_cost,sites]
  intro u z lo hi
  rw [direct_play,if_pos (mem_sites.mpr ⟨lo,hi⟩)]

#print axioms Certified.nil
#print axioms Paints.nil
#print axioms Certified.append
#print axioms cost_append
#print axioms play_append
#print axioms Paints.append
#print axioms direct_certified
#print axioms direct_cost
#print axioms direct_play
#print axioms singletons
#print axioms terminal

end Crease.Credits
