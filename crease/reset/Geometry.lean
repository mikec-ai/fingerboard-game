import Std

/-!
An integer coordinate semantics for an infinite unit strip. Each turn
has a fixed world hinge, moving side and world sense. Each phase starts
flat with no *new* marks yet. The memory from previous phases is merged
only after the phase, since it has no effect on motion or new writes.
-/

namespace Crease.Reset

structure Turn where
  h : Int
  moveLeft : Bool
  sense : Bool
  deriving Repr, DecidableEq

abbrev Memory := Int → Option Bool

structure Frame where
  pos : Int → Int
  ink : Memory

def flat : Frame := ⟨id, fun _ => none⟩

def bend (t : Turn) (v : Int) : Int :=
  if (if t.moveLeft then v < t.h else t.h < v) then 2*t.h-v else v

def crosses (f : Frame) (t : Turn) (x : Int) : Bool :=
  decide (f.pos x = t.h ∧ f.pos (x-1) ≠ f.pos (x+1))

def turn (f : Frame) (t : Turn) : Frame :=
  ⟨fun x => bend t (f.pos x),
   fun x => if crosses f t x then
      some (decide (f.pos (x-1) < f.pos (x+1)) == t.sense)
    else f.ink x⟩

def phase (ts : List Turn) := ts.foldl turn flat

-- No earlier write can disappear. A single out-of-bounds write is fatal,
-- even if a different phase would overwrite that site.
def Allowed (n : Nat) (ts : List Turn) : Prop :=
  ∀ x : Int, (phase ts).ink x ≠ none → 1 ≤ x ∧ x ≤ (n : Int)

def twin (c x : Int) := 2*c-x

theorem involution (c x : Int) : twin c (twin c x) = x := by
  unfold twin; omega

private theorem fold_symm (t : Turn) (v : Int) : bend t (twin t.h v) = bend t v := by
  unfold bend twin
  cases h : t.moveLeft <;> simp [h] <;> split <;> split <;> omega

-- Adjacent integer positions remain one unit apart after every move.
def UnitEdges (f : Frame) : Prop :=
  ∀ x, f.pos (x+1) = f.pos x + 1 ∨ f.pos (x+1) = f.pos x - 1

private theorem edge_step {f : Frame} (u : UnitEdges f) (t : Turn) :
    UnitEdges (turn f t) := by
  intro x
  have := u x
  change bend t (f.pos (x+1)) = bend t (f.pos x) + 1 ∨
    bend t (f.pos (x+1)) = bend t (f.pos x) - 1
  unfold bend
  cases h : t.moveLeft <;> simp [h] <;> split <;> split <;> omega

theorem unit_edges (ts : List Turn) : UnitEdges (phase ts) := by
  suffices ∀ f, UnitEdges f → UnitEdges (ts.foldl turn f) by
    exact this flat (by intro x; exact Or.inl rfl)
  induction ts with
  | nil => exact fun _ h => h
  | cons a ts ih => exact fun f h => ih _ (edge_step h a)

theorem transverse {ts : List Turn} {t : Turn} {x : Int}
    (cross : crosses (phase ts) t x) :
    ((phase ts).pos (x-1) = t.h-1 ∧ (phase ts).pos (x+1) = t.h+1) ∨
    ((phase ts).pos (x-1) = t.h+1 ∧ (phase ts).pos (x+1) = t.h-1) := by
  have l := unit_edges ts (x-1)
  rw [show x-1+1=x by omega] at l
  have r := unit_edges ts x
  simp [crosses] at cross
  omega

theorem tangent_stays {f : Frame} {x : Int}
    (eq : f.pos (x-1) = f.pos (x+1)) (rest : List Turn) :
    (rest.foldl turn f).ink x = f.ink x := by
  induction rest generalizing f with
  | nil => rfl
  | cons t rest ih =>
    have e : (turn f t).pos (x-1) = (turn f t).pos (x+1) := congrArg (bend t) eq
    rw [List.foldl_cons, ih e]
    simp [turn, crosses, eq]

theorem stable_write {ts : List Turn} {t : Turn} {x : Int}
    (cross : crosses (phase ts) t x) (rest : List Turn) :
    (phase (ts ++ t :: rest)).ink x =
    some (decide ((phase ts).pos (x-1) < (phase ts).pos (x+1)) == t.sense) := by
  have e : (turn (phase ts) t).pos (x-1) = (turn (phase ts) t).pos (x+1) := by
    change bend t _ = bend t _
    have : (phase ts).pos (x-1) = twin t.h ((phase ts).pos (x+1)) := by
      have := transverse cross
      unfold twin; omega
    rw [this, fold_symm]
  change ((ts ++ t :: rest).foldl turn flat).ink x = _
  rw [List.foldl_append, List.foldl_cons]
  exact (tangent_stays e rest).trans (by simp [turn, cross])

theorem crossing_inside {n : Nat} {ts rest : List Turn} {t : Turn} {x : Int}
    (ok : Allowed n (ts ++ t :: rest)) (cross : crosses (phase ts) t x) :
    1 ≤ x ∧ x ≤ (n : Int) := by
  apply ok x
  rw [stable_write cross]; simp

-- Mirror position and negated ink are invariants of all later turns.
def Paired (c : Int) (f : Frame) : Prop :=
  (∀ x, f.pos (twin c x) = f.pos x) ∧
  (∀ x, x ≠ c → f.ink (twin c x) = (f.ink x).map (!·))

private theorem first_paired (t : Turn) : Paired t.h (turn flat t) := by
  constructor
  · exact fold_symm t
  · intro x ne
    have h : twin t.h x ≠ t.h := by unfold twin; omega
    simp [turn, flat, crosses, h, ne]

private theorem paired_step {c : Int} {f : Frame} (p : Paired c f) (t : Turn) :
    Paired c (turn f t) := by
  constructor
  · intro x; exact congrArg (bend t) (p.1 x)
  · intro x ne
    have l : twin c x - 1 = twin c (x+1) := by unfold twin; omega
    have r : twin c x + 1 = twin c (x-1) := by unfold twin; omega
    simp only [turn, crosses, l, r, p.1, p.2 x ne, decide_eq_true_eq]
    by_cases eq : f.pos (x-1) = f.pos (x+1)
    · simp [eq]
    · by_cases hinge : f.pos x = t.h
      · have flip : decide (f.pos (x+1) < f.pos (x-1)) =
            !decide (f.pos (x-1) < f.pos (x+1)) := by
          by_cases d : f.pos (x+1) < f.pos (x-1)
          · simp [d, show ¬ f.pos (x-1) < f.pos (x+1) by omega]
          · simp [d, show f.pos (x-1) < f.pos (x+1) by omega]
        simp [hinge, eq, Ne.symm eq, flip]
        cases t.sense <;> cases decide (f.pos (x-1) < f.pos (x+1)) <;> rfl
      · simp [hinge]

theorem paired (t : Turn) (ts : List Turn) : Paired t.h (phase (t::ts)) := by
  suffices ∀ f, Paired t.h f → Paired t.h (ts.foldl turn f) by
    exact this _ (first_paired t)
  induction ts with
  | nil => exact fun _ h => h
  | cons a ts ih => exact fun _ h => ih _ (paired_step h a)

#print axioms unit_edges
#print axioms transverse
#print axioms stable_write
#print axioms crossing_inside
#print axioms paired

end Crease.Reset
