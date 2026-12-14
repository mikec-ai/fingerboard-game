import PriceReset

/-! The lane at physical stride 6A starts at a+1. The descending sweep
protects both row parities, allowing collateral marks only in earlier
columns of period 3A. Account for the roll's k additional turns. -/
namespace Crease.Entropy.Block
open Crease.Reset Crease.Credits.Lower

def Writes (a A : Int) (k N : Nat) (ys : List Nat) (fee : Nat) : Prop :=
  ∀ bit : Nat → Bool, ∃ ts : List Turn, Productive ts ∧ ts.length = fee+k ∧
    (∀ i ∈ ys, ∀ j : Nat, 1 ≤ j → j ≤ k → (phase ts).ink (a+6*A*i+j) = some (bit j)) ∧
    ∀ z, (phase ts).ink z ≠ none → a-5*k ≤ z ∧ z ≤ a+6*A*((N:Int)-1)+k ∧
      ((∃ r : Int, a+3*A*r-5*k ≤ z ∧ z ≤ a+3*A*r) ∨
        ∃ i ∈ ys, ∃ j : Nat, 1 ≤ j ∧ j ≤ k ∧ z=a+6*A*i+j)
end Crease.Entropy.Block
