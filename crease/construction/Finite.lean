import FiniteBridge

/-!
# Complete resets on a finite strip

World coordinates are integral. The strip occupies material vertices
0 through n+1 and only joints 1 through n may be marked. Turning a side
reflects every vertex on that side. At a straight crossing the sign is
the supplied world sense when the material is rising, and the opposite
when falling. The geometry returns to flat between phases. Only marks
survive the reset.

Idle turns are charged and allowed. Thus the lower bound also holds if
they are forbidden. No stack accessibility or collision hypothesis
appears in the theorem.
-/

namespace Crease.Finite
open Reset

def sheet (n : Nat) : Frame :=
  ⟨fun i => if i < 0 then 0 else if (n:Int)+1 < i then (n:Int)+1 else i, blank⟩

/-- Use a total array for positions, padded by the corresponding endpoint.
The only neighborhood reads are at i−1 and i+1 for 1 ≤ i ≤ n. -/
def step (n : Nat) (f : Frame) (t : Turn) : Frame :=
  ⟨fun i => bend t (f.pos i),
   fun i => if 1 ≤ i ∧ i ≤ (n:Int) then
       if f.pos i = t.h ∧ f.pos (i-1) ≠ f.pos (i+1) then
         some (decide (f.pos (i-1) < f.pos (i+1)) == t.sense)
       else f.ink i
     else none⟩

def runPhase (n : Nat) (ts : List Turn) := ts.foldl (step n) (sheet n)

def run (n : Nat) : Program → Memory → Memory
  | [], old => old
  | ts::ps, old => run n ps (overlay (runPhase n ts).ink old)

def Agrees (n : Nat) (f g : Frame) : Prop :=
  (∀ i, 0 ≤ i → i ≤ (n:Int)+1 → f.pos i = g.pos i) ∧
  (∀ i, 1 ≤ i → i ≤ (n:Int) → f.ink i = g.ink i)

variable {n m : Nat} {p : Program} {a b : Bool}

theorem same_step {f g : Frame} (eq : Agrees n f g) (t : Turn) :
    Agrees n (step n f t) (turn g t) := by
  constructor
  · intro i lo hi; exact congrArg (bend t) (eq.1 i lo hi)
  · intro i lo hi
    have l := eq.1 (i-1) (by omega) (by omega)
    have c := eq.1 i (by omega) (by omega)
    have r := eq.1 (i+1) (by omega) (by omega)
    simp only [step, if_pos (And.intro lo hi), l, c, r, eq.2 i lo hi, turn,
      crosses, decide_eq_true_eq]

theorem same_phase (n : Nat) (ts : List Turn) :
    Agrees n (runPhase n ts) (phase ts) := by
  suffices ∀ (f g : Frame), Agrees n f g →
      Agrees n (ts.foldl (step n) f) (ts.foldl turn g) by
    apply this
    constructor
    · intro i lo hi
      simp [sheet, flat, Int.not_lt.mpr lo, Int.not_lt.mpr hi]
    · intro _ _ _; rfl
  induction ts with
  | nil => exact fun _ _ h => h
  | cons t ts ih => exact fun _ _ h => ih _ _ (same_step h t)

theorem same_run (n : Nat) (p : Program) (old : Memory)
    (i : Int) (lo : 1 ≤ i) (hi : i ≤ (n:Int)) :
    run n p old i = play p old i := by
  suffices ∀ u v : Memory, u i = v i → run n p u i = play p v i from this _ _ rfl
  induction p with
  | nil => exact fun _ _ h => h
  | cons ts ps ih =>
    intro u v h
    rw [run, play]
    apply ih
    rw [overlay, overlay, (same_phase n ts).2 i lo hi, h]

theorem simulation (n : Nat) (p : Program) :
    Colors.valid (schedule p) ∧ Colors.price (schedule p) = cost p ∧
    ∀ u i, 1 ≤ i → i ≤ (n:Int) →
      Colors.execute (schedule p) u i = run n p u i := by
  refine ⟨valid_schedule p, schedule_cost p, ?_⟩
  intro u i lo hi
  rw [schedule_signs, same_run n p u i lo hi]

/-- The two choices a=b yield the two uniform patterns. The choices
a≠b yield the two pleats. There is no exterior or freshness hypothesis. -/
theorem finite_lower (size : 2^m-1 ≤ n)
    (done : Matches n (target (some a) (some b)) (run n p blank)) :
    m*(m+1)/2 ≤ cost p + 1 := by
  obtain ⟨ok, price, marks⟩ := simulation n p
  rw [← price]
  apply Colors.color_lower (a:=a) (b:=b) ok size
  intro i lo hi val req
  rw [marks blank i lo hi]
  exact done i lo hi val req

theorem finite_odd (size : 2^m-1 ≤ (n+1)/2)
    (done : ∀ x : Int, 1 ≤ x → x ≤ (n:Int) → x % 2 = 1 →
      run n p blank x = some a) :
    m*(m+1)/2 ≤ cost p + 1 := by
  obtain ⟨ok, price, marks⟩ := simulation n p
  rw [← price]
  apply Colors.color_odd (a:=a) ok size
  intro i lo hi odd
  rw [marks blank i lo hi]
  exact done i lo hi odd

#print axioms same_step
#print axioms same_phase
#print axioms simulation
#print axioms finite_lower
#print axioms finite_odd

end Crease.Finite
