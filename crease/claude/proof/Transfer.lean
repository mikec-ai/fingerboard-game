import Reduction
import Peak

/-!
# Pin transfer with turn counts (unknown signs)

Upstream `Reduction.reduce` proves the transfer step for the *decision*
problem and only at an extreme hinge. Study 011's exact search uses it for
*every* geometry-compatible opening and for the *number of turns*:
"the optimum is one plus the minimum over the surviving children".
This file proves that step for an arbitrary plausible hinge, with lengths.

`f : Allowed` gives the set of signs still allowed at each mark (`permits p`
for pins `p`). `push f l r h` intersects each survivor's set with the
complements of its discarded mirror partner's set.
-/

namespace Crease.Transfer
open Crease.Mixed

variable {m s t : Nat → Bool} {l r h : Nat} {f : Allowed} {moves : Moves} {z : Bool}

/-- A history only reads signs strictly inside its interval. -/
theorem history_congr (run : History m s l r moves)
    (eq : ∀ i, l < i → i < r → t i = s i) : History m t l r moves := by
  induction run with
  | done empty => exact .done empty
  | @turn l r h left tail valid legal _ ih =>
    have lh := valid.1.1
    have hr := valid.1.2.1
    refine .turn ⟨valid.1, ?_⟩ legal (ih ?_)
    · intro x y lx xh yr sum mx
      rw [eq x lx (by omega), eq y (by omega) yr]
      exact valid.2 x y lx xh yr sum mx
    · intro i lo hi
      cases left
      · exact eq i (by simpa using lo) (by simp at hi; omega)
      · exact eq i (by simp at lo; omega) (by simpa using hi)

private theorem opposite : ∀ a b : Bool, a ≠ b → b = !a := by decide

/-- Necessity: a completion that opens at `h` satisfies the transferred pins. -/
theorem transfer (valid : Valid m s l r h) (fits : Fits m f s l r) :
    Fits m (push f l r h) s (lower l r h) (upper l r h) := by
  intro i lo hi mark
  unfold lower at lo
  unfold upper at hi
  have li : l < i := by split at lo <;> have := valid.1.1 <;> omega
  have ir : i < r := by split at hi <;> have := valid.1.2.1 <;> omega
  simp only [push, Bool.and_eq_true]
  refine ⟨fits i li ir mark, ?_⟩
  split
  · rename_i inside
    have pair : m (2*h-i) = true ∧ s i ≠ s (2*h-i) := by
      by_cases ih : i < h
      · exact ⟨(valid.1.2.2.2 i _ li ih (by omega) (by omega)).symm.trans mark,
               valid.2 i _ li ih (by omega) (by omega) mark⟩
      · have big : h < i := by split at lo <;> split at hi <;> omega
        have mj := (valid.1.2.2.2 (2*h-i) i inside.1 (by omega) ir (by omega)).trans mark
        exact ⟨mj, (valid.2 (2*h-i) i inside.1 (by omega) ir (by omega) mj).symm⟩
    rw [← opposite _ _ pair.2]
    exact fits _ inside.1 inside.2 pair.1
  · rfl

/-- Sufficiency, part 1: the reflected completion respects the parent's pins. -/
theorem restore (geo : Plausible m l r h)
    (fits : Fits m (push f l r h) s (lower l r h) (upper l r h)) (hz : f h z = true) :
    Fits m f (extend s z l r h) l r := by
  intro i li ir mi
  unfold extend
  split
  · subst i
    exact hz
  · split
    · rename_i inside
      exact (Bool.and_eq_true _ _ |>.mp (fits i inside.1 inside.2 mi)).1
    · rename_i outside
      have help : lower l r h < 2*h-i ∧ 2*h-i < upper l r h ∧ i ≤ 2*h := by
        by_cases dir : 2*h ≤ l+r <;> simp [lower,upper,dir] at outside ⊢ <;> omega
      have mj : m (2*h-i) = true := by
        by_cases ih : i < h
        · exact (geo.2.2.2 i _ li ih
            (by unfold upper at help; split at help <;> have := geo.2.1 <;> omega)
            (by omega)).symm.trans mi
        · exact (geo.2.2.2 _ i
            (by unfold lower at help; split at help <;> have := geo.1 <;> omega)
            (by omega) ir (by omega)).trans mi
      have value := (Bool.and_eq_true _ _ |>.mp (fits _ help.1 help.2.1 mj)).2
      simpa [show 2*h-(2*h-i) = i by omega,li,ir] using value

/-- Sufficiency, part 2: a `k`-turn history of the child becomes a `k+1`-turn
history of the parent that starts at `h`; discarded marks get the opposite
sign of their mirror partner and the hinge any sign `z`. -/
theorem lift (geo : Plausible m l r h) (z : Bool)
    (run : History m s (lower l r h) (upper l r h) moves) :
    History m (extend s z l r h) l r ((h, decide (2*h ≤ l+r)) :: moves) := by
  have valid : Valid m (extend s z l r h) l r h := by
    refine ⟨geo,?_⟩
    intro x y lx xh yr pair _
    have yh : h < y := by omega
    by_cases dir : 2*h ≤ l+r
    · simp [extend, lower, upper, dir, show x ≠ h by omega, show y ≠ h by omega,
        show ¬ h < x by omega, yh, yr, show 2*h-x = y by omega]
    · simp [extend, lower, upper, dir, show x ≠ h by omega, show y ≠ h by omega,
        lx, xh, show ¬ y < h by omega, show 2*h-y = x by omega]
  have tail : History m (extend s z l r h) (lower l r h) (upper l r h) moves := by
    apply history_congr run
    intro i lo hi
    have ne : i ≠ h := by
      by_cases dir : 2*h ≤ l+r <;> simp [lower,upper,dir] at lo hi <;> omega
    simp [extend, ne, lo, hi]
  by_cases dir : 2*h ≤ l+r
  · exact .turn valid (by simp [dir]) (by simpa [lower,upper,dir] using tail)
  · exact .turn valid (by simp [dir]; omega) (by simpa [lower,upper,dir] using tail)

/-- **Pin transfer, with turn counts.** For any plausible hinge `h` of `(l,r)`
(shorter side moves, left on a tie): some completion allowed by `f` has a
program of `k+1` turns that starts at `h`  iff  `h` has an allowed sign and
some completion allowed by the transferred sets `push f l r h` has a program
of `k` turns on the survivor. -/
theorem pin_transfer (geo : Plausible m l r h) (k : Nat) :
    (∃ s moves, Fits m f s l r ∧
        History m s l r ((h, decide (2*h ≤ l+r)) :: moves) ∧ moves.length = k) ↔
    (free f h = true ∧ ∃ s moves, Fits m (push f l r h) s (lower l r h) (upper l r h) ∧
        History m s (lower l r h) (upper l r h) moves ∧ moves.length = k) := by
  constructor
  · rintro ⟨s, moves, fits, run, len⟩
    cases run with
    | turn valid legal rest =>
      have hinge := fits h geo.1 geo.2.1 geo.2.2.1
      refine ⟨?_, s, moves, transfer valid fits, ?_, len⟩
      · cases e : s h <;> rw [e] at hinge <;> simp [free, hinge]
      · by_cases dir : 2*h ≤ l+r <;> simpa [lower, upper, dir] using rest
  · rintro ⟨allowed, s, moves, fits, run, len⟩
    obtain ⟨z, hz⟩ : ∃ z, f h z = true := by
      rcases Bool.or_eq_true _ _ |>.mp allowed with a | b
      · exact ⟨true, a⟩
      · exact ⟨false, b⟩
    exact ⟨_, moves, restore geo fits hz, lift geo z run, len⟩

#print axioms history_congr
#print axioms transfer
#print axioms restore
#print axioms lift
#print axioms pin_transfer
end Crease.Transfer
