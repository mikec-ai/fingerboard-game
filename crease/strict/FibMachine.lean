import TipContact

/-!
# A five-height machine for descending Fibonacci pairs

The tip invariant is an inclusion. No requirement that the heights occur
or that their numbers of layers be bounded is introduced. All turns move
the left side, with freely chosen world sense.
-/
namespace Crease.Strict.Fib
open Reset Transfer

def left (h : Int) (v : Bool) : Turn := ⟨h,true,v⟩

def heights (f g z : Int) := z=0 ∨ z=f ∨ z=g ∨ z=2*g ∨ z=f+2*g

def middle (f g z : Int) := z=0 ∨ z=2*f ∨ z=f ∨ z=2*f-g ∨ z=2*g-2*f ∨ z=2*g-f

structure State (ts : List Turn) (h : Int) (P : Int → Prop) : Prop where
  clear : Clear flat ts
  low : ∀ i, h ≤ (phase ts).pos i
  tips : ∀ i, (phase ts).ink i ≠ none → P ((phase ts).pos i-h)
  last : ∃ pre v, ts = pre ++ [left h v]

structure Ready (ts : List Turn) (h d : Int) : Prop where
  clear : Clear flat ts
  low : ∀ i, h ≤ (phase ts).pos i
  range : ∀ i, (phase ts).ink i ≠ none → (phase ts).pos i=h ∨ h+d < (phase ts).pos i
  last : ∃ pre v, ts = pre ++ [left h v]

variable {H h d f g : Int} {ts : List Turn} {P Q : Int → Prop}

theorem clear_last {u : Frame} {t : Turn} :
    Clear u (ts++[t]) ↔ Clear u ts ∧
      ∀ i, (ts.foldl turn u).ink i ≠ none → (ts.foldl turn u).pos i ≠ t.h := by
  induction ts generalizing u with
  | nil => simp [Clear]
  | cons v ts ih => simp only [List.cons_append,List.foldl_cons,Clear,ih,and_assoc]

theorem phase_last (ts : List Turn) (t : Turn) :
    phase (ts++[t]) = turn (phase ts) t := by simp [phase,List.foldl_append]

theorem left_low (u : Frame) (h : Int) (v : Bool) (i : Int) :
    h ≤ (turn u (left h v)).pos i := by
  simp [turn,left,bend]; split <;> omega

theorem start (h f g : Int) (v : Bool) : State [left h v] h (heights f g) := by
  refine ⟨by simp [Clear,flat],left_low flat h v,?_,[],v,rfl⟩
  intro i m
  change (turn flat (left h v)).ink i ≠ none at m
  by_cases e : i=h
  · left; simp [phase,flat,turn,left,bend,e]
  · simp [turn,left,crosses,flat,e] at m

theorem State.step (s : State ts h P) (v : Bool) (atZero : Q 0)
    (safe : ∀ z, P z → z ≠ d)
    (moves : ∀ z, P z → Q (if z<d then d-z else z-d)) :
    State (ts++[left (h+d) v]) (h+d) Q := by
  refine ⟨clear_last.mpr ⟨s.clear,?_⟩,?_,?_,ts,v,rfl⟩
  · intro i ink
    change (phase ts).pos i ≠ h+d
    have := safe _ (s.tips i ink)
    omega
  · rw [phase_last]
    exact left_low _ _ _
  · rw [phase_last]
    intro i ink
    by_cases e : (phase ts).pos i = h+d
    · simpa [turn,left,bend,e] using atZero
    have old : (phase ts).ink i ≠ none := by
      simpa [turn,crosses,left,e] using ink
    have m := moves _ (s.tips i old)
    suffices (turn (phase ts) (left (h+d) v)).pos i - (h+d) =
        (if (phase ts).pos i-h<d then d-((phase ts).pos i-h) else (phase ts).pos i-h-d) by
      rw [this]; exact m
    simp [turn,bend,left]
    split <;> split <;> omega

theorem State.ready (s : State ts h P) (gap : ∀ z, P z → z=0 ∨ d<z) :
    Ready ts h d := by
  refine ⟨s.clear,s.low,?_,s.last⟩
  intro i old
  have := gap _ (s.tips i old)
  omega

theorem Ready.terminal (s : Ready ts h d) (pos : 0<d) (w : Bool) :
    Clear flat (ts++[left (h+d) w]) := by
  refine clear_last.mpr ⟨s.clear,?_⟩
  intro i old
  change (phase ts).pos i ≠ h+d
  have := s.range i old
  omega

theorem first (s : State ts h (heights f g)) (lo : f<g) (hi : g<2*f) (v : Bool) :
    State (ts++[left (h+2*f) v]) (h+2*f) (middle f g) :=
  s.step v (.inl rfl) (by unfold heights; intros; omega)
    (by unfold heights middle; intros; split <;> omega)

theorem second (s : State ts h (middle f g)) (lo : f<g) (hi : g<2*f) (v : Bool) :
    State (ts++[left (h+g) v]) (h+g) (heights (2*f-g) (g-f)) :=
  s.step v (.inl rfl) (by unfold middle; intros; omega)
    (by unfold middle heights; intros; split <;> omega)

#print axioms start
#print axioms first
#print axioms second
#print axioms Ready.terminal
end Crease.Strict.Fib
