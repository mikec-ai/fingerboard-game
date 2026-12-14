import Script
import Price

namespace Crease.Credits
open Crease.Reset

/-- A lane occupies labels a+6i. There can be one more label after
    its N full slots if the strip leaves fewer than four units of room. -/
def Side (P J s L n N : Nat) (a : Int) (target : Int → Bool) : Prop :=
  ∃ (x : Price.Lane P J s L) (p : Program),
    x.N = N ∧ Certified n p ∧ cost p = x.cost ∧
    ∀ (u : Memory) (z : Int), 1 ≤ z → z ≤ (n:Int) → z%3=2 →
      (z%6=a → play p u z = some (target z)) ∧
      (z%6≠a → play p u z = u z)

end Crease.Credits
