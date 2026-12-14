import Std

/-!
# Mixed strips: accounting for the outside-in scan

A run starts with surviving boundaries lo, hi and cursors a, b pointing at
the next mark to test from the left and right. Count left tests, right
tests, selected hinges and inspected pairs, in that order. Any finite prefix
can stop. A test always consumes its cursor, even when it rejects the mark.
Only a selected hinge retires part of the strip. Each retired mark other
than the hinge contributes one mirrored pair. A conflict can stop partway
through this loop, so the last selected hinge need not become a fold.

The relation permits *any* interleaving of the two live streams, including
the nearer-end order in mixed/linear.ts. Cursors may cross. A candidate
can be tested once in each direction. This is an operation count, without
assumptions about which hinges are plausible or which signs are consistent.
-/

namespace Crease.Scan

inductive Run : Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Prop where
  | stop : Run lo hi a b 0 0 0 0
  | skipLeft (inside : lo < a ∧ a < hi)
      (rest : Run lo hi (a+1) b l r f p) : Run lo hi a b (l+1) r f p
  | skipRight (inside : lo < b ∧ b < hi)
      (rest : Run lo hi a (b-1) l r f p) : Run lo hi a b l (r+1) f p
  | foldLeft (inside : lo < a ∧ a < hi)
      (rest : Run a hi (a+1) b l r f p) :
      Run lo hi a b (l+1) r (f+1) (p + (a-lo-1))
  | foldRight (inside : lo < b ∧ b < hi)
      (rest : Run lo b a (b-1) l r f p) :
      Run lo hi a b l (r+1) (f+1) (p + (hi-b-1))
  | conflictLeft (inside : lo < a ∧ a < hi) (pairs : p ≤ a-lo-1) :
      Run lo hi a b 1 0 1 p
  | conflictRight (inside : lo < b ∧ b < hi) (pairs : p ≤ hi-b-1) :
      Run lo hi a b 0 1 1 p

-- The two remaining test budgets are independent. Truncated subtraction
-- gives zero when an opposite fold has already retired the next cursor.
-- Hinges and pairs share a third budget, the surviving interior marks.
theorem remaining (run : Run lo hi a b l r f p) :
    l ≤ hi-a ∧ r ≤ b-lo ∧ f+p ≤ hi-lo-1 ∧ f ≤ l+r := by
  induction run <;> exact ⟨by omega, by omega, by omega, by omega⟩

theorem scan_bound (run : Run 0 (n+1) 1 n l r f p) :
    l ≤ n ∧ r ≤ n ∧ l+r ≤ 2*n ∧ f+p ≤ n ∧ f ≤ l+r := by
  obtain ⟨hl, hr, hf, ht⟩ := remaining run
  exact ⟨by omega, by omega, by omega, by omega, ht⟩

-- Accounting traces for gaps [2,1,1,2]. Both outer hinges fail the
-- endpoint test. At the midpoint, left wins the tie. With signs ???,
-- the next left test is at 3, beyond the stale right cursor at 2.
example : Run 0 4 1 3 3 1 2 1 := by
  apply Run.skipLeft (by decide)
  apply Run.skipRight (by decide)
  exact Run.foldLeft (by decide) (Run.foldLeft (by decide) Run.stop)

-- On MMM, the only mirrored pair at the midpoint conflicts.
example : Run 0 4 1 3 2 1 1 1 := by
  apply Run.skipLeft (by decide)
  apply Run.skipRight (by decide)
  exact Run.conflictLeft (by decide) (by decide)

#print axioms scan_bound
end Crease.Scan
