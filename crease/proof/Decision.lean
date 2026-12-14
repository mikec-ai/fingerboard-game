import Pick
import Reduction

/-!
A reference decision procedure over integer coordinates. It deliberately
enumerates the geometry directly. The indexed gap implementation is checked
against this specification on a finite corpus, not extracted from this code.
-/
namespace Crease.Mixed

variable {m : Nat → Bool} {f : Allowed} {l r : Nat}

def solve (m : Nat → Bool) (f : Allowed) (l r : Nat) : Bool :=
  match e : pick m l r with
  | none => !hasMark m l r
  | some h =>
    have := (picked e).1
    free f h && solve m (push f l r h) (lower l r h) (upper l r h)
termination_by r-l
decreasing_by
  obtain ⟨_,_,_,_⟩ := (picked e).1
  unfold lower upper
  split <;> omega

theorem solve_correct (m : Nat → Bool) (f : Allowed) (l r : Nat) :
    solve m f l r = true ↔ Wins m f l r := by
  rw [solve.eq_1]
  split
  · rename_i e
    rw [Bool.not_eq_true', Bool.eq_false_iff, Ne, hasMark_iff]
    constructor
    · intro empty
      exact ⟨fun _ => false, fun i a b c => False.elim (empty ⟨i,a,b,c⟩), .done empty⟩
    · rintro ⟨s,_,route⟩ marked
      obtain ⟨h,v⟩ := hereditary route l r (by omega) (by omega) marked
      exact absent e ⟨h,v.1⟩
  · rename_i h e
    have ex := picked e
    rw [reduce ex, Bool.and_eq_true, solve_correct m (push f l r h) (lower l r h) (upper l r h)]
termination_by r-l
decreasing_by
  obtain ⟨_,_,_,_⟩ := ex.1
  unfold lower upper
  split <;> omega

def decision (m : Nat → Bool) (p : Marks) (l r : Nat) := solve m (permits p) l r

theorem decision_iff (m : Nat → Bool) (p : Marks) (l r : Nat) :
    decision m p l r = true ↔ Feasible m p l r :=
  (solve_correct m (permits p) l r).trans (encode p)

#print axioms decision_iff
end Crease.Mixed
