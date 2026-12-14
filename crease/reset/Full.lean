import Scores

/-!
From raw, ordered phases to an end-to-end cost inequality. The public
theorems take the exterior condition and the requested final marks.
No counting, pairing or bound on the number of layers is assumed.
-/

namespace Crease.Reset

abbrev Program := List (List Turn)

def cost : Program → Nat
  | [] => 0
  | ts :: ps => ts.length + cost ps

def play : Program → Memory → Memory
  | [], u => u
  | ts :: ps, u => play ps (overlay (phase ts).ink u)

def Legal (n : Nat) (p : Program) := ∀ ts ∈ p, Allowed n ts

def Matches (n : Nat) (g u : Memory) : Prop :=
  ∀ x : Int, 1 ≤ x → x ≤ (n : Int) → ∀ b, g x = some b → u x = some b

variable {n m r : Nat} {p : Program} {g : Memory}

theorem exact_score {u : Memory} (done : Matches n g u) : errors n g u = 0 := by
  apply List.countP_eq_zero.mpr
  intro x hx
  have ⟨lo, hi⟩ := mem_sites.mp hx
  unfold missing
  cases h : g x with
  | none => simp
  | some b => simp [done x lo hi b h]

theorem full_size (n : Nat) (a b : Bool) :
    errors n (target (some a) (some b)) blank = n := by
  have eq : (sites n).countP (missing (target (some a) (some b)) blank) =
      (sites n).length := by
    apply List.countP_eq_length.mpr
    intro x _
    unfold missing target
    split <;> rfl
  simpa [errors, sites] using eq

theorem odd_size (n : Nat) (a : Bool) :
    errors n (target (some a) none) blank = (n+1)/2 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    unfold errors sites at *
    rw [List.range_succ, List.map_append, List.countP_append, ih]
    simp only [List.map_singleton, List.countP_cons, List.countP_nil]
    have parity : ((n : Int)+1) % 2 = 1 ∨ ((n : Int)+1) % 2 ≠ 1 := by omega
    rcases parity with eq|ne
    · simp [missing, target, blank, eq]; omega
    · simp [missing, target, blank, ne]; omega

theorem from_moves (ok : Legal n p) (ag : Aligned g) (u : Memory) :
    Potential.Run (errors n g u) (errors n g (play p u)) (cost p) := by
  induction p generalizing u with
  | nil => exact .empty
  | cons ts ps ih =>
    have tail : Legal n ps := fun as h => ok as (List.mem_cons_of_mem _ h)
    cases ts with
    | nil =>
      have em : overlay (phase []).ink u = u := by funext x; rfl
      rw [play, em, cost, List.length_nil, Nat.zero_add]
      exact ih tail u
    | cons a ts =>
      rw [play, cost]
      exact .next (derive_phase ag (ok _ (by simp)) u) (ih tail _)

-- The potential also bounds incomplete jobs and runs with pre-existing marks.
theorem with_errors {K : Nat} (ok : Legal n p) (ag : Aligned g) (u : Memory)
    (scale : cost p ≤ K) :
    Potential.total K (errors n g u + 1) ≤
    Potential.total K (errors n g (play p u) + 1) + cost p * 2^K :=
  Potential.run_drop (from_moves ok ag u) scale

theorem finished (ok : Legal n p) (ag : Aligned g)
    (done : Matches n g (play p blank)) :
    Potential.Run (errors n g blank) 0 (cost p) := by
  have run := from_moves ok ag blank
  rw [exact_score done] at run
  exact run

-- a=b is the uniform case, a≠b the pleat.
theorem full_lower {a b : Bool} (ok : Legal n p) (size : 2^m-1 ≤ n)
    (done : Matches n (target (some a) (some b)) (play p blank)) :
    m*(m+1)/2 ≤ cost p := by
  have run := finished ok (aligned_target _ _) done
  rw [full_size] at run
  exact Potential.at_least size run

theorem fractional {a b : Bool} (ok : Legal n p)
    (inside : r ≤ 2^m) (size : 2^m+r ≤ n+1)
    (done : Matches n (target (some a) (some b)) (play p blank)) :
    Potential.triangle m * 2^m + r*(m+1) ≤ cost p * 2^m := by
  have run := finished ok (aligned_target _ _) done
  rw [full_size] at run
  exact Potential.partial_band inside size run

-- Nothing is required of the even sites at the end. They may have
-- either sign independently, or may still be blank.
theorem odd_only {a : Bool} (ok : Legal n p) (size : 2^m-1 ≤ (n+1)/2)
    (done : ∀ x : Int, 1 ≤ x → x ≤ (n : Int) → x % 2 = 1 →
      play p blank x = some a) :
    m*(m+1)/2 ≤ cost p := by
  have goal : Matches n (target (some a) none) (play p blank) := by
    intro x lo hi b h
    unfold target at h
    split at h
    · rename_i eq; cases h; exact done x lo hi eq
    · contradiction
  have run := finished ok (aligned_target _ _) goal
  rw [odd_size] at run
  exact Potential.at_least size run

#print axioms from_moves
#print axioms with_errors
#print axioms full_lower
#print axioms fractional
#print axioms odd_only

end Crease.Reset
