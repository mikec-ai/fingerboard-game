import Result

/-!
# From world-coordinate turns to a two-color trace

Execute the all-layer geometry of Reset without imposing its exterior
restriction. Each panel moves iff its midpoint lies on the moving side.
Every turn then gives a valid Colors move, with exactly the same
coordinate and sign functions. A finite strip will only read the
restriction of this simulation to its material interval.
-/

namespace Crease.Finite
open Reset

/-- Color true is the moving half. On a rising crossing the outgoing
panel is on the right. Thus moving the left side negates the bit in
Colors' outgoing-panel convention. -/
def asMove (f : Frame) (t : Turn) : Colors.Move :=
  ⟨t.h, fun i => if t.moveLeft then decide (f.pos i + f.pos (i+1) < 2*t.h)
                 else decide (2*t.h < f.pos i + f.pos (i+1)),
   if t.moveLeft then !t.sense else t.sense⟩

theorem toggle_iff {f : Frame} (edges : UnitEdges f) (t : Turn) (x : Int) :
    Colors.toggle (asMove f t) x = crosses f t x := by
  have l := edges (x-1)
  have r := edges x
  rw [show x-1+1=x by omega] at l
  apply Bool.eq_iff_iff.mpr
  cases h : t.moveLeft <;>
    simp only [Colors.toggle, asMove, h, Bool.false_eq_true, ↓reduceIte, bne_iff_ne,
      ne_eq, decide_eq_decide, crosses, decide_eq_true_eq, Int.sub_add_cancel] <;> omega

theorem position {f : Frame} (edges : UnitEdges f) (t : Turn) (x : Int) :
    (Colors.applyMove f (asMove f t)).pos x = (turn f t).pos x := by
  have := edges x
  cases h : t.moveLeft <;>
    simp only [Colors.applyMove, asMove, h, Bool.false_eq_true, ↓reduceIte,
      decide_eq_true_eq, turn, bend] <;> split <;> split <;> omega

private theorem phase_snoc (ts : List Turn) (t : Turn) :
    phase (ts ++ [t]) = turn (phase ts) t := by simp [phase, List.foldl_append]

theorem step_eq (ts : List Turn) (t : Turn) :
    Colors.applyMove (phase ts) (asMove (phase ts) t) = turn (phase ts) t := by
  have pos := funext (position (unit_edges ts) t)
  have ink : (Colors.applyMove (phase ts) (asMove (phase ts) t)).ink =
      (turn (phase ts) t).ink := by
    funext x
    by_cases hit : crosses (phase ts) t x
    · simp only [Colors.applyMove, Colors.paint, overlay, toggle_iff (unit_edges ts),
        turn, hit, ↓reduceIte, Option.or]
      have hx := (of_decide_eq_true hit).1
      rcases transverse hit with ⟨l, r⟩ | ⟨l, r⟩ <;>
        cases m : t.moveLeft <;> cases s : t.sense <;>
        simp [asMove, l, r, m, s, hx] <;> first | omega | apply Bool.eq_iff_iff.mpr; simp; omega
    · simp [Colors.applyMove, Colors.paint, overlay, toggle_iff (unit_edges ts),
        turn, hit, Option.or]
  have ext (a b : Frame) (p : a.pos = b.pos) (i : a.ink = b.ink) : a = b := by
    cases a; cases b; simp_all
  exact ext _ _ pos ink

/-- All ink in the current phase is on tangencies. Adjacent panels
that already coincide are transported by the same pointwise map. -/
def Bent (f : Frame) :=
  ∀ x, f.ink x ≠ none → f.pos (x-1) = f.pos (x+1)

theorem keep_bent {ts : List Turn} (b : Bent (phase ts)) (t : Turn) :
    Bent (turn (phase ts) t) := by
  intro x marked
  by_cases hit : crosses (phase ts) t x
  · change bend t _ = bend t _
    rcases transverse hit with ⟨l, r⟩ | ⟨l, r⟩ <;>
      cases h : t.moveLeft <;> simp [bend, l, r, h] <;> omega
  · simp only [turn, if_neg hit] at marked
    exact congrArg (bend t) (b x marked)

theorem fresh {ts : List Turn} (b : Bent (phase ts)) (t : Turn) :
    Colors.Fresh (phase ts) (asMove (phase ts) t) := by
  intro x hit
  rw [toggle_iff (unit_edges ts)] at hit
  simp only [crosses, decide_eq_true_eq] at hit
  exact ⟨hit.1, Classical.byContradiction (fun ne => hit.2 (b x ne))⟩

def moves : Frame → List Turn → List Colors.Move
  | _, [] => []
  | f, t :: ts => asMove f t :: moves (turn f t) ts

theorem moves_spec (ts : List Turn) (before : List Turn) (b : Bent (phase before)) :
    Colors.freshPhase (phase before) (moves (phase before) ts) ∧
    (moves (phase before) ts).foldl Colors.applyMove (phase before) =
      ts.foldl turn (phase before) := by
  induction ts generalizing before with
  | nil => exact ⟨trivial, rfl⟩
  | cons t ts ih =>
    have next : Bent (phase (before ++ [t])) := by
      rw [phase_snoc]; exact keep_bent b t
    have rest := ih _ next
    rw [phase_snoc] at rest
    rw [moves, Colors.freshPhase, List.foldl_cons, List.foldl_cons, step_eq]
    exact ⟨⟨fresh b t, rest.1⟩, rest.2⟩

theorem phase_spec (ts : List Turn) :
    Colors.freshPhase flat (moves flat ts) ∧
    (moves flat ts).foldl Colors.applyMove flat = phase ts :=
  moves_spec ts [] (by intro _ h; exact (h rfl).elim)

def schedule (p : Program) : Colors.Schedule := p.map (moves flat)

theorem valid_schedule (p : Program) : Colors.valid (schedule p) := by
  intro ts mem
  obtain ⟨ps, _, rfl⟩ := List.mem_map.mp mem
  exact (phase_spec ps).1

theorem schedule_cost (p : Program) : Colors.price (schedule p) = cost p := by
  have len (f : Frame) (ts : List Turn) : (moves f ts).length = ts.length := by
    induction ts generalizing f with
    | nil => rfl
    | cons t ts ih => simp [moves, ih]
  induction p with
  | nil => rfl
  | cons ts ps ih =>
    change Colors.price (moves flat ts :: schedule ps) = _
    rw [Colors.price, cost, ih, len]

theorem schedule_signs (p : Program) (old : Memory) :
    Colors.execute (schedule p) old = play p old := by
  induction p generalizing old with
  | nil => rfl
  | cons ts ps ih =>
    change Colors.execute (moves flat ts :: schedule ps) old = _
    rw [Colors.execute, play, (phase_spec ts).2, ih]

#print axioms toggle_iff
#print axioms step_eq
#print axioms fresh
#print axioms valid_schedule
#print axioms schedule_cost
#print axioms schedule_signs

end Crease.Finite
