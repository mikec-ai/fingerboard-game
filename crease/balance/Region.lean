import Mathlib.Topology.MetricSpace.HausdorffDimension

/-! A two- or four-interval cover. A pair of zero-width intervals pads
the two-way case, giving the cover recursion a fixed arity. -/
namespace Crease.Balance
open Set

def spaced (S : Set ℝ) : Prop :=
  ∀ x ∈ S, ∀ y ∈ S, ∀ z ∈ S, x ≤ y → y ≤ z →
    4*(y-x) ≤ 3*(z-y) ∨ 4*(z-y) ≤ 3*(y-x)

def partitionRule (S : Set ℝ) (d : ℝ) : Prop :=
  ∃ a b c e u v w t : ℝ,
    S ⊆ Icc a (a+u) ∪ Icc b (b+v) ∪ Icc c (c+w) ∪ Icc e (e+t) ∧
    0 ≤ u ∧ 0 ≤ v ∧ 0 ≤ w ∧ 0 ≤ t ∧
    u ≤ d/2 ∧ v ≤ d/2 ∧ w ≤ d/2 ∧ t ≤ d/2 ∧
    ((u+v ≤ 6/10*d ∧ w = 0 ∧ t = 0) ∨ u+v+w+t ≤ 36/100*d)

end Crease.Balance
