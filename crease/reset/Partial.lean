import Colors

/-!
A program in the relaxed two-color model is a list of independent
phases, each a list of moves. Full resets preserve only the ink. Empty
phases and idle turns are harmless. The score counts the interval 1..n.
Exterior writes may occur and do not count toward the target.
-/
namespace Crease.Colors

open Reset

abbrev Schedule := List (List Move)

def freshPhase : Frame → List Move → Prop
  | _, [] => True
  | f, t::ts => Fresh f t ∧ freshPhase (applyMove f t) ts

def valid (p : Schedule) := ∀ ts ∈ p, freshPhase flat ts

def price : Schedule → Nat
  | [] => 0
  | ts::ps => ts.length + price ps

def execute : Schedule → Memory → Memory
  | [], u => u
  | ts::ps, u => execute ps (overlay (ts.foldl applyMove flat).ink u)

variable {n k m q : Nat} {p : Schedule} {g : Memory}

theorem phase_writes (ag : Aligned g) {ts : List Move} (ok : freshPhase flat ts) :
    Invariant n g (ts.foldl applyMove flat) ts.length := by
  suffices ∀ (f : Frame) (i : Nat), freshPhase f ts → Invariant n g f i →
      Invariant n g (ts.foldl applyMove f) (i+ts.length) by
    simpa using this flat 0 ok (start n g)
  clear ok
  induction ts with
  | nil => exact fun _ _ _ h => h
  | cons t ts ih =>
    intro f i h inv
    rw [List.foldl_cons, List.length_cons, show i+(ts.length+1) = i+1+ts.length by omega]
    exact ih _ _ h.2 (next ag inv h.1)

theorem color_run (ag : Aligned g) (ok : valid p) (old : Memory) :
    Blocks.Run (errors n g old) (errors n g (execute p old)) (price p) := by
  induction p generalizing old with
  | nil => exact .empty
  | cons ts ps ih =>
    have tail : valid ps := fun as h => ok as (List.mem_cons_of_mem _ h)
    cases ts with
    | nil =>
      have em : overlay flat.ink old = old := by funext x; rfl
      rw [execute, List.foldl_nil, em, price, List.length_nil, Nat.zero_add]
      exact ih tail old
    | cons t ts =>
      have inv := phase_writes (n := n) ag (ts := t::ts) (ok _ (by simp))
      obtain ⟨gain, loss⟩ := changes n g ((t::ts).foldl applyMove flat).ink old
      rw [execute, price]
      exact .next (Blocks.of_writes inv.2.2 (by simp) gain loss) (ih tail _)

theorem completed {a b : Bool} (ok : valid p)
    (done : Matches n (target (some a) (some b)) (execute p blank)) :
    Blocks.Run n 0 (price p) := by
  have run := color_run (n := n) (aligned_target (some a) (some b)) ok blank
  rw [exact_score done, full_size] at run
  exact run

/-- Choose q = ceil(log₂(m(m+1)/2)) for positive m. The lost term
is then only O((log m)²) on the scale of the triangular number. -/
theorem partial_lower {a b : Bool} (ok : valid p)
    (size : 2^m-1 ≤ n) (pad : m*(m+1)/2 ≤ 2^q)
    (done : Matches n (target (some a) (some b)) (execute p blank)) :
    m*(m+1)/2 ≤ price p + q*(q+1)/2 :=
  Blocks.from_size (completed ok done) size pad

theorem partial_odd {a : Bool} (ok : valid p)
    (size : 2^m-1 ≤ (n+1)/2) (pad : m*(m+1)/2 ≤ 2^q)
    (done : Matches n (target (some a) none) (execute p blank)) :
    m*(m+1)/2 ≤ price p + q*(q+1)/2 := by
  have run := color_run (n := n) (aligned_target (some a) none) ok blank
  rw [exact_score done, odd_size] at run
  exact Blocks.from_size run size pad

#print axioms phase_writes
#print axioms color_run
#print axioms completed
#print axioms partial_lower
#print axioms partial_odd

end Crease.Colors
