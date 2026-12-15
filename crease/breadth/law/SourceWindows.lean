import SourceStrip

/-! Sliding a word inside an alternating background. The bijection below
preserves every literal window of the stated length, including overlaps.
Nothing wraps around the ends of the strip. -/
namespace Crease.Law.Strip
open Crease.Reset
open Classical
noncomputable section

/-- Replace the cut after a background letters by the same odd-length
payload in both layouts. Positions inside the payload start at 1. -/
def insertAt (s : Nat) (a : Int) (w : Int → Bool) (x : Int) :=
  if x ≤ a then alternating x else if x ≤ a+2*s+1 then w (x-a)
  else alternating (x-(2*s+1))

def middle (l s : Nat) := insertAt s l
def late (l s : Nat) := insertAt s (3*(l:Int)-4*s)

def window (w : Int → Bool) (k : Nat) (i : Int) : Fin k → Bool :=
  fun j => w (i+j.val)

def occurrences (n k : Nat) (w : Int → Bool) (pat : Fin k → Bool) :=
  (sites (n+1-k)).countP fun i => decide (window w k i = pat)

-- Swap adjacent runs of starting positions of lengths 4s+1 and 2l-4s.
private def shift (l s i : Int) :=
  if i ≤ l-2*s ∨ 3*l-2*s+1 < i then i
  else if i ≤ l+2*s+1 then i+2*l-4*s else i-(4*s+1)

private def back (l s i : Int) :=
  if i ≤ l-2*s ∨ 3*l-2*s+1 < i then i
  else if i ≤ 3*l-6*s then i+(4*s+1) else i-(2*l-4*s)

private theorem inverses (l s i : Int) (h : 4*s ≤ l) (hs : 0 ≤ s) :
    back l s (shift l s i) = i ∧ shift l s (back l s i) = i := by
  constructor
  · unfold shift; split <;> try split
    all_goals unfold back; split <;> try omega
    all_goals split <;> omega
  · unfold back; split <;> try split
    all_goals unfold shift; split <;> try omega
    all_goals split <;> omega

private theorem inside (l s : Nat) (i : Int) (h : 4*s ≤ l) {k : Nat} (hk : k ≤ 2*s)
    (hi : i ∈ sites (3*l+1-k)) :
    shift l s i ∈ sites (3*l+1-k) ∧ back l s i ∈ sites (3*l+1-k) := by
  simp only [mem_sites] at *
  constructor <;> first | unfold shift | unfold back
  all_goals split <;> try omega
  all_goals split <;> omega

private theorem shifted {l s k : Nat} (h : 4*s ≤ l) (hk : k ≤ 2*s)
    (w : Int → Bool) (i : Int) :
    window (middle l s w) k i = window (late l s w) k (shift l s i) := by
  funext j
  have := j.isLt
  unfold window middle late shift
  split
  · rename_i hi
    rcases hi with a|a
    · unfold insertAt; rw [if_pos (by omega), if_pos (by omega)]
    · unfold insertAt
      rw [if_neg (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  split
  · unfold insertAt
    by_cases a : i+j.val ≤ (l:Int)
    · rw [if_pos a, if_pos (by omega)]
      unfold alternating; simp; omega
    by_cases b : i+j.val ≤ (l:Int)+2*s+1
    · rw [if_neg a,if_pos b,if_neg (by omega),if_pos (by omega)]
      congr 1; omega
    · rw [if_neg a,if_neg b,if_neg (by omega),if_neg (by omega)]
      unfold alternating; simp; omega
  · unfold insertAt
    rw [if_neg (by omega), if_neg (by omega), if_pos (by omega)]
    unfold alternating; simp; omega

theorem same_windows {l s k : Nat} (h : 4*s ≤ l) (hk : k ≤ 2*s)
    (w : Int → Bool) (pat : Fin k → Bool) :
    occurrences (3*l) k (middle l s w) pat = occurrences (3*l) k (late l s w) pat := by
  have inv := fun i => inverses l s i (by omega) (by omega)
  have f := fun i => shifted h hk w i
  apply Nat.le_antisymm
  · apply inject_count (shift l s) _ (sites_unique _)
    · intro i hi a
      exact ⟨(inside l s i h hk hi).1,decide_eq_true ((f i).symm.trans (of_decide_eq_true a))⟩
    · intro i j ne e
      apply ne
      exact (inv i).1.symm.trans ((congrArg (back l s) e).trans (inv j).1)
  · apply inject_count (back l s) _ (sites_unique _)
    · intro i hi a
      have e := f (back l s i)
      rw [(inv i).2] at e
      exact ⟨(inside l s i h hk hi).2,decide_eq_true (e.trans (of_decide_eq_true a))⟩
    · intro i j ne e
      apply ne
      exact (inv i).2.symm.trans ((congrArg (shift l s) e).trans (inv j).2)

end
end Crease.Law.Strip
