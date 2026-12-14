import FibPrefix

/-!
# Exact terminal preimages

Within the empty height band, the material line is locally monotone.
Trace a rising branch downwards by d unit steps. It ends at a site bent
by the last preparation turn. Conversely every such site has both
branches all the way up to height d. No other preimages are possible.
-/
namespace Crease.Strict.Fib
open Reset Transfer

variable {h d x z H : Int} {ts : List Turn} {n : Nat} {w : Bool}

def rising (ts : List Turn) (x z : Int) :=
  (phase ts).pos x=z ∧ (phase ts).pos (x-1)=z-1 ∧ (phase ts).pos (x+1)=z+1

def falling (ts : List Turn) (x z : Int) :=
  (phase ts).pos x=z ∧ (phase ts).pos (x-1)=z+1 ∧ (phase ts).pos (x+1)=z-1

private theorem adjacent (ts : List Turn) (x : Int) :
    ((phase ts).pos (x-1)=(phase ts).pos x-1 ∨ (phase ts).pos (x-1)=(phase ts).pos x+1) ∧
    ((phase ts).pos (x+1)=(phase ts).pos x-1 ∨ (phase ts).pos (x+1)=(phase ts).pos x+1) := by
  have a := unit_edges ts (x-1)
  rw [show x-1+1=x by omega] at a
  have b := unit_edges ts x
  omega

theorem Ready.slope (ok : Ready ts h d) (lo : h<z) (hi : z≤h+d)
    (atHeight : (phase ts).pos x=z) : rising ts x z ∨ falling ts x z := by
  have edge : (phase ts).pos (x-1) ≠ (phase ts).pos (x+1) := by
    intro eq
    have := ok.range x ((tip_iff ts x).mpr eq)
    omega
  have := adjacent ts x
  unfold rising falling
  omega

theorem Ready.right (ok : Ready ts h d) (k : Nat) (pos : 0<k) (cap : (k:Int)≤d) (x : Int) :
    rising ts x (h+k) ↔ (phase ts).pos (x-k)=h := by
  induction k generalizing x with
  | zero => omega
  | succ k ih =>
    have low := ok.low x
    have lo : h<h+(k.succ:Int) := by omega
    have hi : h+(k.succ:Int)≤h+d := by omega
    by_cases one : k=0
    · subst k
      constructor
      · intro a
        unfold rising at a
        simpa using a.2.1
      · intro a
        simp only [Int.natCast_succ,Int.natCast_zero,Int.zero_add] at a
        have := adjacent ts x
        have u := ok.slope lo hi (x:=x) (by omega)
        unfold rising falling at *
        omega
    have step := ih (by omega) (by omega) (x-1)
    rw [show x-(k.succ:Int)=x-1-k by omega,← step]
    constructor
    · intro a
      unfold rising at a
      have u := ok.slope (z:=h+k) (by omega) (by omega) (x:=x-1) (by omega)
      unfold rising falling at *
      rw [show x-1+1=x by omega] at u ⊢
      omega
    · intro a
      unfold rising at a
      rw [show x-1+1=x by omega] at a
      have u := ok.slope lo hi (x:=x) (by omega)
      unfold rising falling at *
      omega

theorem Ready.left (ok : Ready ts h d) (k : Nat) (pos : 0<k) (cap : (k:Int)≤d) (x : Int) :
    falling ts x (h+k) ↔ (phase ts).pos (x+k)=h := by
  induction k generalizing x with
  | zero => omega
  | succ k ih =>
    have low := ok.low x
    have lo : h<h+(k.succ:Int) := by omega
    have hi : h+(k.succ:Int)≤h+d := by omega
    by_cases one : k=0
    · subst k
      constructor
      · intro a
        unfold falling at a
        simpa using a.2.2
      · intro a
        simp only [Int.natCast_succ,Int.natCast_zero,Int.zero_add] at a
        have := adjacent ts x
        have u := ok.slope lo hi (x:=x) (by omega)
        unfold rising falling at *
        omega
    have step := ih (by omega) (by omega) (x+1)
    rw [show x+(k.succ:Int)=x+1+k by omega,← step]
    constructor
    · intro a
      unfold falling at a
      have u := ok.slope (z:=h+k) (by omega) (by omega) (x:=x+1) (by omega)
      unfold rising falling at *
      rw [show x+1-1=x by omega] at u ⊢
      omega
    · intro a
      unfold falling at a
      rw [show x+1-1=x by omega] at a
      have u := ok.slope lo hi (x:=x) (by omega)
      unfold rising falling at *
      omega

theorem Ready.wings (ok : Ready ts h d) (pos : 0<d) (x : Int) :
    (rising ts x (h+d) ↔ (phase ts).pos (x-d)=h) ∧
    (falling ts x (h+d) ↔ (phase ts).pos (x+d)=h) := by
  have a := ok.right d.toNat (by omega) (by omega) x
  have b := ok.left d.toNat (by omega) (by omega) x
  rw [Int.toNat_of_nonneg (by omega : 0≤d)] at a b
  exact ⟨a,b⟩

#print axioms Ready.slope
#print axioms Ready.wings
end Crease.Strict.Fib
