import Sphere

namespace Weights
variable {ι : Type} [Fintype ι]

/-- Every solution inside a collection of closed child cells has one shared label. -/
def Safe (t : ι → ℝ) (D : Set ℤ) : Prop :=
  ∀ (d : ℤ) (b : ι → ℤ), d ∈ D → (∀ i, b i ∈ D) →
    ∀ (w : ℝ) (y : ι → ℝ), ((d : ℝ) ≤ w ∧ w ≤ (d : ℝ)+1) →
    (∀ i, (b i : ℝ) ≤ y i ∧ y i ≤ (b i : ℝ)+1) →
    err t w y = 0 → ∀ i, b i = d

def rotate (D : Finset ℤ) (M j : ℤ) : Set ℤ :=
  {d | ∃ a ∈ D, (a+j)%M = d}

end Weights
