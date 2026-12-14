import FibEntry

/-!
# Two different tips inside a narrow band

Unit edges and the exact tangent test suffice. A g-step walk in fewer
than g units of height must turn at a height different from its start.
Applying this twice keeps the two tips less than g apart in material.
-/
namespace Crease.Strict.Fib
open Reset Transfer

variable {H h f g x y b l r : Int} {ts : List Turn}

theorem distinct_tip (ts : List Turn) (h : Int) (pos : 0<g)
    (span : l≤height ts h x) (top : height ts h x≤r) (width : r-l<g)
    (lo : l≤height ts h (x+g)) (hi : height ts h (x+g)≤r) :
    ∃ y, x<y ∧ y<x+g ∧ (phase ts).ink y ≠ none ∧ height ts h y ≠ height ts h x := by
  apply Classical.byContradiction; intro miss
  have straight (k : Nat) (cap : (k:Int)≤g) :
      (phase ts).pos (x+k)=(phase ts).pos x+k ∨
      (phase ts).pos (x+k)=(phase ts).pos x-k := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [Int.natCast_succ,← Int.add_assoc x]
      have step := unit_edges ts (x+k)
      by_cases empty : k=0
      · subst k; simp at *; omega
      have atK := ih (by omega)
      have new : height ts h (x+k) ≠ height ts h x := by unfold height; omega
      have reverse : (phase ts).pos (x+k-1) ≠ (phase ts).pos (x+k+1) := by
        intro e
        exact miss ⟨x+k,by omega,by omega,(tip_iff ts _).mpr e,new⟩
      have back := unit_edges ts (x+k-1)
      rw [show x+k-1+1=x+k by omega] at back
      have prev := lipschitz ts x (x+k-1) (by omega)
      omega
  have endp := straight g.toNat (by omega)
  rw [Int.toNat_of_nonneg (by omega : 0≤g)] at endp
  unfold height at *
  omega

theorem side (no : ∀ i, x≤i → i≤y → height ts h i ≠ b) (le : x≤y) :
    (height ts h x < b ↔ height ts h y < b) := by
  suffices ∀ k : Nat, x+k≤y → (height ts h x < b ↔ height ts h (x+k) < b) by
    have u := this (y-x).toNat (by omega)
    rw [Int.toNat_of_nonneg (by omega : 0≤y-x),show x+(y-x)=y by omega] at u
    exact u
  intro k cap
  induction k with
  | zero => simp
  | succ k ih =>
    rw [ih (by omega),Int.natCast_succ,← Int.add_assoc x]
    have m := no (x+k) (by omega) (by omega)
    have n := no (x+k+1) (by omega) (by omega)
    have := unit_edges ts (x+k)
    unfold height at *
    omega

theorem Entry.band (s : Entry H h f g ts) (pos : 0<g)
    (width : r-l<g) (atMost : ∀ i, x-g≤i → i≤x+g → l≤height ts h i ∧ height ts h i≤r)
    (unique : ∀ u v, heights f g u → heights f g v → l≤u → u≤r → l≤v → v≤r →
      u=v ∨ ((u=f ∨ u=g) ∧ (v=f ∨ v=g))) : False := by
  have next (i : Int) (a : x-g≤i) (c : i≤x) :=
    distinct_tip ts h pos (atMost i a (by omega)).1 (atMost i a (by omega)).2 width
      (atMost (i+g) (by omega) (by omega)).1 (atMost (i+g) (by omega) (by omega)).2
  obtain ⟨u,p,q,old,_⟩ := next (x-g) (by omega) (by omega)
  obtain ⟨v,a,b,t,diff⟩ := next u (by omega) (by omega)
  obtain ⟨ul,ur⟩ := atMost u (by omega) (by omega)
  obtain ⟨vl,vr⟩ := atMost v (by omega) (by omega)
  have both := unique _ _ (s.tips u old) (s.tips v t) ul ur vl vr
  exact diff (both.elim Eq.symm (fun e => (s.apart _ _ a (by omega) old t e.1 e.2).symm))

#print axioms distinct_tip
#print axioms Entry.band
end Crease.Strict.Fib
