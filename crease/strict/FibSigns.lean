import FibRays

/-!
# Exactly the writes of the terminal turn

The bit w is the desired physical sign on the increasing branch. Both
directions below concern sites freshly bent by the last turn of the
specified list. Earlier ink never masquerades as terminal output.
-/
namespace Crease.Strict.Fib
open Reset Transfer

variable {h d H x : Int} {ts : List Turn} {a m : Nat} {ds : List Int}

def fresh (ts : List Turn) (i : Int) :=
  ∃ pre t, ts=pre++[t] ∧ crosses (phase pre) t i

def wrote (ts : List Turn) (i : Int) (v : Bool) :=
  fresh ts i ∧ (phase ts).ink i=some v

theorem fresh_last (pre : List Turn) (t : Turn) (i : Int) :
    fresh (pre++[t]) i ↔ crosses (phase pre) t i := by
  constructor
  · rintro ⟨p,u,e,hit⟩
    have := List.append_inj_left' e rfl
    have same := List.cons.inj (List.append_inj_right' e rfl)
    rw [this,same.1]
    exact hit
  · exact fun h => ⟨pre,t,rfl,h⟩

theorem Ready.fresh_iff (ok : Ready ts h d) (i : Int) :
    fresh ts i ↔ (phase ts).pos i=h := by
  obtain ⟨pre,v,e⟩ := ok.last
  have clear := ok.clear
  rw [e,fresh_last,phase_last]
  rw [e,clear_last] at clear
  constructor
  · intro hit
    have center := (of_decide_eq_true hit).1
    change (phase pre).pos i=h at center
    simp [turn,Fib.left,bend,center]
  · intro low
    have center : (phase pre).pos i=h := by
      simp [turn,Fib.left,bend] at low; split at low <;> omega
    apply decide_eq_true
    refine ⟨center,?_⟩
    intro tip
    exact clear.2 i ((tip_iff pre i).mpr tip) center

theorem Ready.disjoint (ok : Ready ts h d) (pos : 0<d) (x : Int) :
    fresh ts (x-d) → ¬fresh ts (x+d) := by
  rw [ok.fresh_iff,ok.fresh_iff,← (ok.wings pos x).1,← (ok.wings pos x).2]
  unfold rising falling
  omega

theorem Ready.signs (ok : Ready ts h d) (pos : 0<d) (w : Bool) (i : Int) (c : Bool) :
    wrote (ts++[Fib.left (h+d) w]) i c ↔
      (fresh ts (i-d) ∧ c=w) ∨ (fresh ts (i+d) ∧ c=(!w)) := by
  rw [wrote,fresh_last,phase_last,ok.fresh_iff,ok.fresh_iff,
      ← (ok.wings pos i).1,← (ok.wings pos i).2]
  by_cases atTop : (phase ts).pos i=h+d
  · rcases ok.slope (by omega : h<h+d) (by omega) atTop with u|u
    · have ne : ¬falling ts i (h+d) := by unfold falling; unfold rising at u; omega
      simp [turn,crosses,Fib.left,atTop,u,u.2.1,u.2.2,ne]
      cases w <;> cases c <;> simp [show h+d-1≠h+d+1 by omega,show h+d-1<h+d+1 by omega]
    · have ne : ¬rising ts i (h+d) := by unfold rising; unfold falling at u; omega
      simp [turn,crosses,Fib.left,atTop,u,u.2.1,u.2.2,ne]
      cases w <;> cases c <;> simp [show h+d+1≠h+d-1 by omega,show ¬ h+d+1<h+d-1 by omega]
  · simp [crosses,Fib.left,rising,falling,atTop]

theorem terminal_signs (base : 2≤a) (pos : 0<d) (small : d<F a)
    (pre : ds <+: gaps a m) (v : Int → Bool) (H : Int) (w : Bool) (i : Int) (c : Bool) :
    wrote (stage v H ds d w) i c ↔
      (fresh (prep v H ds) (i-d) ∧ c=w) ∨ (fresh (prep v H ds) (i+d) ∧ c=(!w)) :=
  (prefix_ready base small pre v H).signs pos w i c

#print axioms Ready.fresh_iff
#print axioms Ready.disjoint
#print axioms terminal_signs
end Crease.Strict.Fib
