import FibGuard

/-!
# The information retained at each complete pair

An old bend with height f or g must predate the preceding pair. These
two distinct heights therefore have preimages at least g units apart.
-/
namespace Crease.Strict.Fib
open Reset Transfer

variable {H h f g i j : Int} {ts : List Turn} {a m : Nat}
def height (ts : List Turn) (h i : Int) := (phase ts).pos i-h
def radius (H x : Int) := max x (2*H-x)

structure Entry (H h f g : Int) (ts : List Turn) : Prop extends State ts h (heights f g) where
  far : ∀ x, h ≤ radius H x → (phase ts).pos x = radius H x
  cap : ∀ x, height ts h x ≤ f+2*g ∨ (phase ts).pos x = radius H x
  apart : ∀ x y, x<y → y-x<g →
    (phase ts).ink x ≠ none → (phase ts).ink y ≠ none →
    (height ts h x=f ∨ height ts h x=g) → (height ts h y=f ∨ height ts h y=g) →
    height ts h x=height ts h y

theorem lipschitz (ts : List Turn) (i j : Int) (le : i≤j) :
    (phase ts).pos j - (phase ts).pos i ≤ j-i ∧
    (phase ts).pos i - (phase ts).pos j ≤ j-i := by
  suffices ∀ d : Nat, (phase ts).pos (i+d) - (phase ts).pos i ≤ d ∧
      (phase ts).pos i - (phase ts).pos (i+d) ≤ d by
    have u := this (j-i).toNat
    rw [Int.toNat_of_nonneg (by omega : 0≤j-i),show i+(j-i)=j by omega] at u
    exact u
  intro d
  induction d with
  | zero => simp
  | succ d ih =>
    rw [Int.natCast_succ,← Int.add_assoc]
    have := unit_edges ts (i+d)
    omega

theorem initial (H f g : Int) (v : Bool) :
    Entry H H f g [left H v] := by
  have ray (i : Int) : (phase [left H v]).pos i = radius H i := by
    simp [phase,left,turn,flat,bend,radius]; split <;> omega
  have zero (x : Int) (tip : (phase [left H v]).ink x ≠ none) :
      height [left H v] H x = 0 := by
    have := (start H 0 0 v).tips _ tip
    unfold heights at this
    unfold height
    omega
  exact ⟨start H f g v,fun x _ => ray x,fun x => .inr (ray x),
    fun x y _ _ u v _ _ => (zero x u).trans (zero y v).symm⟩

def pair (ts : List Turn) (h f g : Int) (u v : Bool) :=
  (ts ++ [left (h+2*f) u]) ++ [left (h+2*f+g) v]

private theorem older (u v : Bool) (x : Int)
    (tip : (phase (pair ts h f g u v)).ink x ≠ none)
    (nz : height (pair ts h f g u v) (h+2*f+g) x ≠ 0)
    (ng : height (pair ts h f g u v) (h+2*f+g) x ≠ g) (pos : 0<g) :
    (phase ts).ink x ≠ none := by
  unfold height pair at *
  rw [phase_last,phase_last] at tip nz ng
  by_cases e : (phase ts).pos x=h+2*f
  · simp [turn,bend,left,e] at ng
    split at ng <;> omega
  by_cases y : (turn (phase ts) (left (h+2*f) u)).pos x=h+2*f+g
  · change bend _ _ - _ ≠ _ at nz
    rw [y] at nz
    simp [bend,left] at nz
  have miss (f : Frame) (t : Turn) (e : f.pos x≠t.h) : (turn f t).ink x=f.ink x := by
    simp [turn,crosses,e]
  rw [miss _ _ y,miss _ _ e] at tip; exact tip

theorem Entry.advance (s : Entry H h f g ts) (lo : f<g) (hi : g<2*f) (u v : Bool) :
    Entry H (h+2*f+g) (2*f-g) (g-f) (pair ts h f g u v) := by
  refine ⟨second (first s.toState lo hi u) lo hi v,?_,?_,?_⟩
  · intro x a
    unfold pair
    rw [phase_last,phase_last]
    simp [turn,bend,left,s.far x (by omega)]
    split <;> split <;> omega
  · intro x
    have low := s.low x
    have ub := s.cap x
    unfold height at *
    unfold pair
    rw [phase_last,phase_last]
    simp [turn,left,bend]
    split <;> split <;> omega
  · intro x y ord small vx vy px py
    have old (i : Int) (t : (phase (pair ts h f g u v)).ink i ≠ none)
        (a : height (pair ts h f g u v) (h+2*f+g) i=2*f-g ∨
             height (pair ts h f g u v) (h+2*f+g) i=g-f) :
        heights f g ((phase ts).pos i-h) :=
      s.tips i (older u v i t (by omega) (by omega) (by omega))
    have ax := old x vx px
    have ay := old y vy py
    have close := lipschitz ts x y (by omega)
    have eq : (phase ts).pos x=(phase ts).pos y := by
      unfold heights at ax ay; omega
    unfold height pair
    rw [phase_last,phase_last]
    simp [turn,eq]

theorem run (base : 2≤a) (v : Int → Bool)
    (s : Entry H h (F (a+2*m)) (F (a+2*m+1)) ts) :
    Entry H (h+(gaps a m).sum) (F a) (F (a+1)) (ts++climb v h (gaps a m)) := by
  induction m generalizing ts h with
  | zero => simpa [gaps,climb] using s
  | succ m ih =>
    let j := a+2*m
    let f := F (j+2)
    let g := F (j+2+1)
    have init := strict j (by unfold j; omega)
    have ef : f = F j + F (j+1) := by unfold f; rw [F]
    have eg : g = F (j+1) + f := F.eq_3 (j+1)
    have index : a+2*m.succ=j+2 := by unfold j; omega
    rw [index] at s
    have next := s.advance (show f<g by omega) (show g<2*f by omega)
      (v (h+2*f)) (v (h+2*f+g))
    rw [show 2*f-g=F j by omega,show g-f=F (j+1) by omega] at next
    have step := ih next
    rw [gaps,index]
    simp only [pair,List.sum_cons,climb,Int.add_assoc,List.append_assoc,
      List.singleton_append] at step ⊢
    exact step

theorem entry (base : 2≤a) (v : Int → Bool) (H : Int) (m : Nat) :
    Entry H (H+(gaps a m).sum) (F a) (F (a+1)) (prep v H (gaps a m)) :=
  run base v (initial H (F (a+2*m)) (F (a+2*m+1)) (v H))

#print axioms lipschitz
#print axioms Entry.advance
#print axioms entry
end Crease.Strict.Fib
