import PeaksMirror
import FanScale

/-!
Forward labels for either turning direction. The two coordinate changes
from physical units to lane units work with or without symmetric radii.
-/
namespace Crease.Credits.Peaks
open AllPacket

def hits (up : Bool) (f : AllPacket.Map) : List Int → Sites
  | [],_ => False
  | h::hs,z => forward f h z ∨ hits up (if up then left f h else turn f h) hs z

def shift (up : Bool) (z t : Int) := if up then z-t else z+t
def anchor (up : Bool) (f : Int) (b : Nat) : Int := f + 6*b + (if up then -1 else 2)

variable {f : AllPacket.Map} {A : Sites} {h : Int} {ts : List Int}

theorem hits_down (p : delivered f A h ts) (z : Int) :
    hits false f (ts.map fun t => h-t) z ↔ ∃ t ∈ ts, A (z+t) := by
  induction ts generalizing f with
  | nil => simp [hits]
  | cons t ts ih =>
    simp only [List.map_cons,hits,Bool.false_eq_true,if_false,
      forward_iff (p.2.1 z),ih p.2.2]
    simp

theorem hits_up (p : deliveredLeft f A h ts) (z : Int) :
    hits true f (ts.map fun t => h+t) z ↔ ∃ t ∈ ts, A (z-t) := by
  induction ts generalizing f with
  | nil => simp [hits]
  | cons t ts ih =>
    simp only [List.map_cons,hits,if_true,in_row p z,ih p.2.2]
    simp

theorem cube_sublist (hs : List Nat) (a z : Int) :
    cube a (hs.map fun g : Nat => (3:Int)*g) z ↔
      ∃ u : List Nat, u.Sublist hs ∧ z = a + 6*u.sum := by
  induction hs generalizing a with
  | nil => simp [cube]
  | cons h hs ih =>
    rw [List.map_cons,cube,ih,ih]
    constructor
    · rintro (⟨u,sub,eq⟩|⟨u,sub,eq⟩)
      · exact ⟨u,.cons h sub,eq⟩
      · exact ⟨h::u,.cons₂ h sub,by rw [List.sum_cons]; omega⟩
    · rintro ⟨u,sub,eq⟩
      cases sub with
      | cons h sub => exact .inl ⟨_,sub,eq⟩
      | cons₂ h sub =>
        rw [List.sum_cons] at eq
        exact .inr ⟨_,sub,by omega⟩

theorem label {up : Bool} {b y : Nat}
    (side : if up then b ≤ y else y ≤ b) (f r z : Int) (hs : List Nat) :
    cube (anchor up f b + r) (hs.map fun g : Nat => (3:Int)*g) (shift up z (Fan.offset up b y)) ↔
      ∃ u : List Nat, u.Sublist hs ∧ z = f + 6*((y+u.sum:Nat):Int) + r := by
  rw [cube_sublist]
  have eq (u : List Nat) :
      shift up z (Fan.offset up b y) = anchor up f b + r + 6*u.sum ↔
      z = f + 6*((y+u.sum:Nat):Int) + r := by
    cases up <;> simp [anchor,shift,Fan.offset,Fan.jump] at side ⊢ <;> omega
  simp only [eq]

theorem ticks_iff {up : Bool} {b : Nat} {ys : List Nat} (z : Int) :
    (∃ t ∈ Fan.ticks up b ys, A (shift up z t)) ↔
    ∃ y ∈ ys, A (shift up z (Fan.offset up b y)) := by
  simp [Fan.ticks]
  constructor
  · rintro ⟨t,⟨y,hy,rfl⟩,p⟩
    exact ⟨y,hy,p⟩
  · rintro ⟨y,hy,p⟩
    exact ⟨_,⟨y,hy,rfl⟩,p⟩

#print axioms hits_down
#print axioms hits_up
#print axioms label
end Crease.Credits.Peaks
