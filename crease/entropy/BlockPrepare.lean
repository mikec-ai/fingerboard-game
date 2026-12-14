import BlockSpec
import BlockBand

/-! A prepared fan has all setup marks in the pending columns. Its
topmost peaks are the selected predecessors and a reflected set four
block lengths behind one of the two lanes. -/
namespace Crease.Entropy.Block
open AllPacket Crease.Credits.Peaks

def pending (a A : Int) (k N : Nat) (x : Int) :=
  a-4*k ≤ x ∧ x ≤ a+6*A*((N:Int)-1) ∧
    ∃ r : Int, a+3*A*r-4*k ≤ x ∧ x ≤ a+3*A*r

structure Ready (a A : Int) (k N : Nat) (ys : List Nat) (fee : Nat)
    (axes : List Int) (centers : Sites) (top : Int) : Prop where
  fee_eq : axes.length = fee
  valid : legal (check (pending a A k N)) id axes
  band : profile (applyAxes id axes) centers top k
  cap : ∀ x, applyAxes id axes x ≤ top
  live : ∃ c, centers c
  guard : ∀ z, centers z → pending a A k N z
  selected : ∀ i ∈ ys, centers (a+6*A*i)
  cover : ∀ z, centers z → (∃ i ∈ ys, z = a+6*A*i) ∨ ∃ r : Int, z = a+3*A*r-4*k

end Crease.Entropy.Block
