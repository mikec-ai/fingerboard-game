import AllPacket
import Pairing

/-!
A binary move shifts a peak by twice the motion of its hinge.
A lane step is six physical units, hence three hinge units.
-/
namespace Crease.Credits.Pairs

theorem scaled_sum (hs : List Nat) :
    (hs.map fun g : Nat => (3:Int)*g).sum = 3*(hs.sum:Int) := by
  induction hs with
  | nil => simp
  | cons h hs ih =>
    rw [List.map_cons,List.sum_cons,ih,List.sum_cons]
    omega

theorem scaled_sep {ys hs : List Nat} {y z : Nat} {T : Int}
    (sep : Separated ys hs) (hy : y ∈ ys) (hz : z ∈ ys)
    (size : T ≤ 6*((y:Int)-z).natAbs+2) :
    AllPacket.separated T (hs.map fun g : Nat => (3:Int)*g) := by
  induction sep with
  | nil => trivial
  | step pos gap span _ ih =>
    rw [List.map_cons,AllPacket.separated,scaled_sum]
    have yz := span y hy z hz
    have zy := span z hz y hy
    exact ⟨by omega, ih⟩

#print axioms scaled_sum
#print axioms scaled_sep

end Crease.Credits.Pairs
