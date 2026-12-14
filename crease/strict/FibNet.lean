import FibRange

/-!
# The two final turns form a g-net

Before the pair the three heights capable of bending are
2f−g, 2f and 2f+g. Staying in a component of their complement for
2g steps contradicts the two-tip lemma. The endpoints of the protected
material interval themselves bend, so no exterior cap is needed.
-/
namespace Crease.Strict.Fib
open Reset Transfer

variable {H h f g x : Int} {ts : List Turn} {a m : Nat}
def level (f g z : Int) := z=2*f-g ∨ z=2*f ∨ z=2*f+g

theorem Entry.near (s : Entry H h f g ts) (lo : f<g) (hi : g<2*f)
    (within : radius H x ≤ h+2*f+g) :
    ∃ i, x-g≤i ∧ i≤x+g ∧ level f g (height ts h i) := by
  apply Classical.byContradiction; intro miss
  have no (i : Int) (u : x-g≤i) (v : i≤x+g) : ¬level f g (height ts h i) :=
    fun e => miss ⟨i,u,v,e⟩
  let z := h+2*f+g
  have edge (i : Int) (e : radius H i=z) (p : x-g≤i) (q : i≤x+g) : False := by
    apply no i p q
    right; right
    unfold height
    rw [s.far _ (by unfold z at e; omega),e]
    unfold z; omega
  have left : 2*H-z≤x-g := by
    by_cases l : x-g≤2*H-z
    · exact (edge _ (by unfold z radius at *; omega) l (by unfold z radius at *; omega)).elim
    omega
  have right : x+g≤z := by
    by_cases r : z≤x+g
    · exact (edge _ (by unfold z radius at *; omega) (by unfold z radius at *; omega) r).elim
    omega
  have space (i : Int) (u : x-g≤i) (v : i≤x+g) : 0≤height ts h i ∧ height ts h i≤f+2*g := by
    have c := s.cap i
    have l := s.low i
    unfold z at left right
    unfold height radius at *
    omega
  have separate (b : Int) (e : level f g b) (i : Int) (u : x-g≤i) (v : i≤x+g) :
      (height ts h (x-g)<b ↔ height ts h i<b) :=
    side (fun j a l q => no j a (by omega) (q ▸ e)) u
  have one := separate (2*f-g) (.inl rfl)
  have two := separate (2*f) (.inr (.inl rfl))
  have three := separate (2*f+g) (.inr (.inr rfl))
  by_cases a : height ts h (x-g)<2*f-g
  · refine s.band (x:=x) (l:=0) (r:=2*f-g-1) (by omega) (by omega) ?_ ?_
    · intro i u v; have := one i u v; have := space i u v; omega
    · unfold heights; intros; omega
  by_cases b : height ts h (x-g)<2*f
  · refine s.band (x:=x) (l:=2*f-g+1) (r:=2*f-1) (by omega) (by omega) ?_ ?_
    · intro i u v
      have := one i u v; have := two i u v
      have nz := no i u v; unfold level at nz
      omega
    · unfold heights; intros; omega
  by_cases c : height ts h (x-g)<2*f+g
  · refine s.band (x:=x) (l:=2*f+1) (r:=2*f+g-1) (by omega) (by omega) ?_ ?_
    · intro i u v
      have := two i u v; have := three i u v
      have nz := no i u v; unfold level at nz
      omega
    · unfold heights; intros; omega
  · refine s.band (x:=x) (l:=2*f+g+1) (r:=f+2*g) (by omega) (by omega) ?_ ?_
    · intro i u v
      have := three i u v; have := space i u v
      have nz := no i u v; unfold level at nz
      omega
    · unfold heights; intros; omega

theorem fresh_of_clear (h : Int) (w : Bool)
    (clear : Clear flat (ts++[left h w])) (e : (phase ts).pos x=h) :
    fresh (ts++[left h w]) x := by
  rw [fresh_last]
  apply decide_eq_true
  refine ⟨e,?_⟩
  intro tip
  exact (clear_last.mp clear).2 x ((tip_iff ts x).mpr tip) e

theorem Entry.net (s : Entry H h f g ts) (lo : f<g) (hi : g<2*f)
    (within : radius H x ≤ h+2*f+g) (u v : Bool) :
    ∃ i, x-g≤i ∧ i≤x+g ∧
      (fresh (ts++[left (h+2*f) u]) i ∨ fresh (pair ts h f g u v) i) := by
  obtain ⟨i,p,q,e⟩ := s.near lo hi within
  have first := Fib.first s.toState lo hi u
  have next := second first lo hi v
  refine ⟨i,p,q,?_⟩
  unfold height level at e
  by_cases mid : (phase ts).pos i=h+2*f
  · exact Or.inl (fresh_of_clear _ _ first.clear mid)
  · right
    apply fresh_of_clear _ _ next.clear
    rw [phase_last]
    simp [turn,bend,left]
    split <;> omega

#print axioms Entry.near
#print axioms Entry.net
end Crease.Strict.Fib
