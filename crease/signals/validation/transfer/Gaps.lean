import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith

/-! Exact three-window algebra. The full dimension and coloring proofs are on paper. -/
namespace Triple

def Approx (x y z e : ℝ) : Prop :=
  ∃ a l : ℝ, 0 < l ∧ |x-a| < e*l ∧ |y-(a+l)| < e*l ∧ |z-(a+2*l)| < e*l

theorem gap_criterion {x y z e : ℝ} (hx : x < y) (hz : y < z)
    (he : 0 < e) (hu : 2*e < 1) :
    Approx x y z e ↔
    (1-2*e)*(y-x) < (1+2*e)*(z-y) ∧ (1-2*e)*(z-y) < (1+2*e)*(y-x) := by
  constructor
  · rintro ⟨a,l,_,h₁,h₂,h₃⟩
    obtain ⟨ax,bx⟩ := abs_lt.mp h₁
    obtain ⟨ay,by'⟩ := abs_lt.mp h₂
    obtain ⟨az,bz⟩ := abs_lt.mp h₃
    have pair : ∀ u v : ℝ, u < (1+2*e)*l → (1-2*e)*l < v →
        (1-2*e)*u < (1+2*e)*v := by
      intro u v h k
      linarith only [mul_lt_mul_of_pos_left h (by linarith : 0 < 1-2*e),
        mul_lt_mul_of_pos_left k (by linarith : 0 < 1+2*e)]
    exact ⟨pair _ _ (by linarith) (by linarith), pair _ _ (by linarith) (by linarith)⟩
  · rintro ⟨h₁,h₂⟩
    refine ⟨x+(2*y-x-z)/4, (z-x)/2, by linarith, ?_, ?_, ?_⟩
    all_goals
      apply abs_lt.mpr
      constructor <;> linarith

/-- If the smaller ratio is bounded away from the large-gap alternative,
the actual length L must be short. G is the central gap. -/
theorem short_child {L G r α : ℝ} (hr : 0 < r) (hL : L ≤ α)
    (hG : 1-2*α ≤ G) (hsep : r*α < 1-2*α)
    (h : ¬(r*G < L ∧ r*L < G)) : L ≤ r*G := by
  by_contra! h'
  exact h ⟨h', lt_of_le_of_lt (mul_le_mul_of_nonneg_left hL hr.le) (lt_of_lt_of_le hsep hG)⟩

#print axioms gap_criterion
#print axioms short_child
end Triple
