import Gaps

/-! A dimensionless bound R on length divided by midpoint defect.
Use multiplication throughout, including at the equality boundary. -/
namespace Crease.Balance

def pairCost (M d R : ℝ) : Prop :=
  (R + 1) * (M - d + 1) ≤ (R - 1) * ((d - 1) * M)

def tripleCost (v w R : ℝ) : Prop :=
  w ≤ R * (|w - 2*v| - 2)

def rating (m : Mask) (R : ℝ) : Prop :=
  (∀ i j : Fin m.K, 0 < gap m i j → pairCost m.M (gap m i j) R) ∧
  (∀ i j k : Fin m.K, 0 < gap m i j → gap m i j < gap m i k →
    tripleCost (gap m i j) (gap m i k) R)

end Crease.Balance
