import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! The real-vector inequality for a single shared face. -/
namespace Face
variable {I : Type}
def dot (s : Finset I) (u v : I → ℝ) : ℝ := ∑ i ∈ s, u i * v i

theorem bridge (s : Finset I) (u v w : I → ℝ) (m : ℝ)
    (hu : dot s u u ≤ m) (hv : dot s v v ≤ m) (hw : dot s w w ≤ m) :
    m - dot s u w ≤ 2*((m - dot s u v) + (m - dot s v w)) := by
  have h : 0 ≤ ∑ i ∈ s, (u i - 2*v i + w i)^2 :=
    Finset.sum_nonneg (fun i _ => sq_nonneg _)
  have h' : (∑ i ∈ s, (u i - 2*v i + w i)^2) =
      dot s u u + 4*dot s v v + dot s w w + 2*dot s u w -
      4*dot s u v - 4*dot s v w := by
    unfold dot
    simp only [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl (fun i _ => by ring)
  linarith

#print axioms bridge
end Face
