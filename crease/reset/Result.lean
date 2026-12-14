import Partial
import Sharp

/-!
The strongest cost statement under each set of rules. These results
are inequalities on all successful programs, not exact optimum formulas.
No sign condition is imposed on the unused parity in the odd-only results.
-/
namespace Crease.Colors
open Reset

variable {n m : Nat} {p : Schedule}

/-- One more unit of slack than in the end-free, all-layer bound.
Only a single rigid motion at a time, fresh switches and a full
reset between phases. There is no stack or exterior restriction. -/
theorem color_lower {a b : Bool} (ok : valid p) (size : 2^m-1 ≤ n)
    (done : Matches n (target (some a) (some b)) (execute p blank)) :
    m*(m+1)/2 ≤ price p + 1 :=
  Blocks.sharp_lower (completed ok done) size

theorem color_odd {a : Bool} (ok : valid p) (size : 2^m-1 ≤ (n+1)/2)
    (done : ∀ x : Int, 1 ≤ x → x ≤ (n : Int) → x % 2 = 1 →
      execute p blank x = some a) :
    m*(m+1)/2 ≤ price p + 1 := by
  have goal : Matches n (target (some a) none) (execute p blank) := by
    intro x lo hi b h
    unfold target at h
    split at h
    · rename_i eq; cases h; exact done x lo hi eq
    · contradiction
  have run := color_run (n := n) (aligned_target (some a) none) ok blank
  rw [exact_score goal, odd_size] at run
  exact Blocks.sharp_lower run size

#print axioms color_lower
#print axioms color_odd

end Crease.Colors
