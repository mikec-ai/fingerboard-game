import Projection
namespace Boundary

/-- The smallest nontrivial alphabet already needs two candidates. -/
theorem smaller_range_fails :
    ¬ ∃ p : Fin 1 → ℕ, (∀ i, p i < ({0,1} : Finset ℝ).card ^ 1 - 1) ∧
      ∀ u : Fin 1 → ℝ, (∀ i, u i ∈ ({0,1} : Finset ℝ)) → (∃ i, u i ≠ 0) →
        (1 : ℝ) / 4 < |∑ i, (p i : ℝ) * u i| := by
  rintro ⟨p, hp, hs⟩
  have hc : ({0,1} : Finset ℝ).card = 2 := by simp
  have hz : p 0 = 0 := by
    have h := hp 0
    rw [hc] at h
    exact Nat.eq_zero_of_le_zero (Nat.le_of_lt_succ h)
  have h := hs (fun _ => 1) (fun _ => by simp) ⟨0, one_ne_zero⟩
  simp [hz] at h
  linarith

/-- Closing the interval at half the slope admits two blockers. -/
theorem half_fails :
    ∃ j k : ℕ, j ≠ k ∧ |(j : ℝ) * 1 - 1 / 2| ≤ 1 / 2 ∧
                       |(k : ℝ) * 1 - 1 / 2| ≤ 1 / 2 := by
  refine ⟨0, 1, Nat.zero_ne_one, ?_, ?_⟩
  · rw [abs_le]; simp only [Nat.cast_zero]; constructor <;> linarith
  · rw [abs_le]; simp only [Nat.cast_one]; constructor <;> linarith

example (n : ℕ) :
    ∃ p : Fin n → ℕ, (∀ i, p i < 1) ∧
      ∀ u : Fin n → ℝ, (∀ i, u i ∈ ({0} : Finset ℝ)) → (∃ i, u i ≠ 0) →
        (1 : ℝ) / 4 < |∑ i, (p i : ℝ) * u i| := by
  simpa using Weights.exists_projection {0} (by simp) 1 zero_lt_one
    (fun x hx h => False.elim (h (by simpa using hx))) n

end Boundary
#print axioms Boundary.smaller_range_fails
#print axioms Boundary.half_fails
