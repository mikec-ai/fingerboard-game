import Finite

/-!
# A cost-preserving conversion of uniform and alternating targets

Changing the sense of a whole turn changes all of its writes together.
All crossings of that turn are at sites with the parity of the world
hinge. This gives an involution on programs in both endpoint models.
-/

namespace Crease.Finite
open Reset

def tint (odd even : Bool) (i : Int) := if i % 2 = 1 then odd else even

def recolor (a b : Bool) (u : Memory) : Memory :=
  fun i => (u i).map (fun s => s == tint a b i)

def repaint (a b : Bool) (f : Frame) : Frame := ⟨f.pos, recolor a b f.ink⟩

def changeSense (a b : Bool) (t : Turn) : Turn :=
  { t with sense := t.sense == tint a b t.h }

def convert (a b : Bool) (p : Program) : Program :=
  p.map (List.map (changeSense a b))

variable (a b : Bool)

theorem convert_twice (p : Program) : convert a b (convert a b p) = p := by
  have twice (t : Turn) : changeSense a b (changeSense a b t) = t := by
    unfold changeSense
    simp only
    cases h : tint a b t.h <;> simp
  have twiceList (ts : List Turn) : (ts.map (changeSense a b)).map (changeSense a b) = ts := by
    induction ts with
    | nil => rfl
    | cons t ts ih => simp only [List.map_cons, twice, ih]
  induction p with
  | nil => rfl
  | cons ts ps ih => simp only [convert, List.map_cons, twiceList] at *; rw [ih]

theorem convert_cost (p : Program) : cost (convert a b p) = cost p := by
  induction p with
  | nil => rfl
  | cons ts ps ih => simp only [convert, List.map_cons, cost, List.length_map] at *; rw [ih]

private theorem keep_parity {f : Frame} (par : Colors.Parity f) (t : Turn) :
    Colors.Parity (turn f t) := by
  intro x
  have := par x
  change bend t (f.pos x) % 2 = x % 2
  unfold bend
  split <;> split <;> omega

private theorem sense_step {f : Frame} (par : Colors.Parity f) (t : Turn) :
    turn (repaint a b f) (changeSense a b t) = repaint a b (turn f t) := by
  have e : (turn (repaint a b f) (changeSense a b t)).ink = recolor a b (turn f t).ink := by
    funext i
    have eq : crosses (repaint a b f) (changeSense a b t) i = crosses f t i := rfl
    by_cases hit : crosses f t i
    · have h := (of_decide_eq_true hit).1
      have same : tint a b t.h = tint a b i := by
        unfold tint; rw [← h, par i]
      simp only [recolor, turn, eq, hit, ↓reduceIte]
      simp only [changeSense, repaint, same, Option.map_some]
      cases t.sense <;> cases tint a b i <;>
        cases decide (f.pos (i-1) < f.pos (i+1)) <;> rfl
    · simp only [turn, eq, if_neg hit, recolor]
      rfl
  exact congrArg (Frame.mk (turn f t).pos) e

theorem sense_phase (ts : List Turn) :
    phase (ts.map (changeSense a b)) = repaint a b (phase ts) := by
  suffices ∀ f : Frame, Colors.Parity f →
      (ts.map (changeSense a b)).foldl turn (repaint a b f) =
      repaint a b (ts.foldl turn f) from this flat (fun _ => rfl)
  induction ts with
  | nil => exact fun _ _ => rfl
  | cons t ts ih =>
    intro f par
    rw [List.map_cons, List.foldl_cons, List.foldl_cons, sense_step a b par]
    exact ih _ (keep_parity par t)

theorem legal_convert {n : Nat} {p : Program} (ok : Legal n p) :
    Legal n (convert a b p) := by
  intro us mem
  obtain ⟨ts, belongs, rfl⟩ := List.mem_map.mp mem
  intro i has
  apply ok ts belongs i
  intro no
  rw [sense_phase] at has
  exact has (by simp [repaint, recolor, no])

theorem sense_play (p : Program) (u : Memory) :
    play (convert a b p) (recolor a b u) = recolor a b (play p u) := by
  induction p generalizing u with
  | nil => rfl
  | cons ts ps ih =>
    have e : overlay (repaint a b (phase ts)).ink (recolor a b u) =
        recolor a b (overlay (phase ts).ink u) := by
      funext i
      simp only [overlay, repaint, recolor]
      cases (phase ts).ink i <;> rfl
    change play (ts.map (changeSense a b) :: convert a b ps) _ = _
    rw [play, sense_phase, e, ih, play]

theorem sense_run (n : Nat) (p : Program) (i : Int) (lo : 1 ≤ i) (hi : i ≤ (n:Int)) :
    run n (convert a b p) blank i = recolor a b (run n p blank) i := by
  rw [same_run n _ _ i lo hi]
  change play (convert a b p) (recolor a b blank) i = _
  rw [sense_play]
  simp only [recolor, same_run n p blank i lo hi]

private theorem goal (n : Nat) (u : Memory) :
    Matches n (target (some a) (some b)) u ↔
      ∀ i : Int, 1 ≤ i → i ≤ (n:Int) → u i = some (tint a b i) := by
  have e (i : Int) : target (some a) (some b) i = some (tint a b i) := by
    unfold target tint; split <;> rfl
  constructor
  · exact fun h i lo hi => h i lo hi _ (e i)
  · intro h i lo hi v req
    rw [h i lo hi, ← e i, req]

private theorem uniform_iff (n : Nat) (u : Memory) :
    Matches n (target (some a) (some b)) (recolor a b u) ↔
      Matches n (target (some true) (some true)) u := by
  rw [goal, goal]
  have e (i : Int) : recolor a b u i = some (tint a b i) ↔ u i = some true := by
    unfold recolor
    cases u i with
    | none => simp
    | some v => cases v <;> cases tint a b i <;> decide
  simp only [e, show tint true true = fun _ => true by funext i; simp [tint]]

theorem infinite_targets (n : Nat) (p : Program) :
    Matches n (target (some a) (some b)) (play (convert a b p) blank) ↔
      Matches n (target (some true) (some true)) (play p blank) := by
  change Matches _ _ (play _ (recolor a b blank)) ↔ _
  rw [sense_play, uniform_iff]

theorem finite_targets (n : Nat) (p : Program) :
    Matches n (target (some a) (some b)) (run n (convert a b p) blank) ↔
      Matches n (target (some true) (some true)) (run n p blank) := by
  rw [← uniform_iff a b n (run n p blank), goal, goal]
  constructor <;> intro h i lo hi <;> specialize h i lo hi
  · rwa [sense_run a b n p i lo hi] at h
  · rwa [sense_run a b n p i lo hi]

#print axioms convert_twice
#print axioms convert_cost
#print axioms legal_convert
#print axioms infinite_targets
#print axioms finite_targets

end Crease.Finite
