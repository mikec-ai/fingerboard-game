import Offer20
import Scale20

/-!
Price contracts separate the block geometry, the selection of addresses
and the sweep over the strip. Every offer includes the physical program.
-/
namespace Crease.Entropy
open Crease.Credits Crease.Credits.Colors

structure BatchScale (e W k L N C : Nat) : Prop where
  gates : ∃ s J B D t T P, WeightGate e L P J B D W ∧ Schedule P J s L N t C T ∧
    e*(1+8*J^2+s+k) ≤ s^2
  width : 2 ≤ L
  nonempty : 0 < N
  margin_fit : (margin N C+1)*L^2 ≤ N

def AtClass (a A : Int) (k N : Nat) (f : Nat → Option Bool) :=
  At a A k (fun i => i < N ∧ f i = some true)

def AtLane (a A : Int) (k N C : Nat) :=
  At a A k (fun i => margin N C ≤ i ∧ i + margin N C < N)

def Slice (n e W k L N C : Nat) (a A : Int) (target : Int → Bool) : Prop :=
  ∀ (f : Nat → Option Bool) (bit : Nat → Bool) (ℓ : Nat),
    ℓ ≤ W → Interior f N C → count f N false = 0 →
    count f N true ≤ N - count f N true →
    (∀ i, i < N → (f i).isSome → ∀ j : Nat, 1 ≤ j → j ≤ k →
      target (a+6*A*i+j) = bit j) →
    Offer n (e*L^2*2^W)
      (L*(e+5)*(count f N true*(ℓ+1)*2^W+N*2^(W-ℓ)) + e*2^W*k*N)
      target (AtClass a A k N f) (Junk a A k)

def laneFee (e W k L N size value : Nat) :=
  L*(e+5)*((value+3*N)*2^W) + 2*size*(e*2^W*k*N)

structure Code (k W : Nat) (labels : List (Word k)) (ℓ : Word k → Nat) : Prop where
  distinct : labels.Nodup
  covers : ∀ b, b ∈ labels
  width : ∀ b, ℓ b ≤ W
  kraft : total labels (fun b => 2^(W-ℓ b)) ≤ 2^W

def Reads (a A : Int) (k N : Nat) (target : Int → Bool) (w : Nat → Word k) :=
  ∀ i, i < N → ∀ j : Nat, ∀ _lo : 1 ≤ j, ∀ hj : j ≤ k,
    target (a+6*A*i+j) = w i ⟨j-1,by omega⟩

end Crease.Entropy
