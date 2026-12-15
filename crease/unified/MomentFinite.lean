import MomentExpansion

/-! Average a row over a product of independent finite uniform choices.
One table entry can itself be a vector of independent choices. -/
namespace Crease.Transfer
open Finset
noncomputable section

variable {m r : ℕ} {L : Fin r → ℕ} {Γ : Type} [Fintype Γ]

abbrev SampleRow (L : Fin r → ℕ) (Γ : Type) := (i : Fin r) → Fin (L i) → Γ

/-- Characteristic function at an integer multiple of the base frequency. -/
noncomputable def phaseAverage (v : Γ → ℂ) (n : ℤ) : ℂ :=
  (∑ x, v x ^ n) / (Fintype.card Γ : ℂ)

theorem phase_average_le_one [Nonempty Γ] (v : Γ → ℂ) (hv : ∀ x, ‖v x‖ = 1)
    (n : ℤ) : ‖phaseAverage v n‖ ≤ 1 := by
  have pos : 0 < (Fintype.card Γ : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  rw [phaseAverage, norm_div, Complex.norm_natCast, div_le_iff₀ pos, one_mul]
  exact (norm_sum_le _ _).trans (by simp [norm_zpow,hv])

/-- The average of a monomial of the full table factors into the individual
averages with their respective signed multiplicities. -/
theorem row_factorization (v : Γ → ℂ) (n : (i : Fin r) → Fin (L i) → ℤ) :
    (∑ t : SampleRow L Γ, ∏ i, ∏ a, v (t i a) ^ n i a) /
        (Fintype.card (SampleRow L Γ) : ℂ) =
      ∏ i, ∏ a, phaseAverage v (n i a) := by
  simp only [phaseAverage,prod_div_distrib]
  apply congrArg₂ HDiv.hDiv
  · have entry (i : Fin r) :
        (∏ a, ∑ x, v x ^ n i a) =
        ∑ t : Fin (L i) → Γ, ∏ a, v (t a) ^ n i a :=
      Fintype.prod_sum (fun a x => v x ^ n i a)
    simp_rw [entry]
    exact (Fintype.prod_sum (fun (i : Fin r) (t : Fin (L i) → Γ) =>
      ∏ a, v (t a) ^ n i a)).symm
  · simp [SampleRow, Fintype.card_pi, Fintype.card_fun]

/-- An exact formula for the 2m-th moment before dividing by the number
of words to the power 2m. -/
theorem row_average_expansion (m : ℕ) (b : IndexWord L → ℂ) (v : Γ → ℂ)
    (hv : ∀ x, ‖v x‖ = 1) :
    (↑((∑ t : SampleRow L Γ, ‖rowPolynomial b (fun i a => v (t i a))‖^(2*m)) /
        (Fintype.card (SampleRow L Γ) : ℝ)) : ℂ) =
      ∑ p : MomentTerm m L, signedCoefficient b p *
        ∏ i, ∏ a, phaseAverage v (charge p i a) := by
  rw [Complex.ofReal_div, Complex.ofReal_sum, Complex.ofReal_natCast]
  simp_rw [row_moment_expansion m b _ (fun _ _ => hv _)]
  rw [sum_comm,div_eq_mul_inv,sum_mul]
  refine sum_congr rfl fun p _ => ?_
  rw [← mul_sum, mul_assoc, ← div_eq_mul_inv, row_factorization]

/-- A finite uniform table estimate, with no independence or moment
hypothesis left on the row. Only the individual entry law is tested. -/
theorem finite_row_moment [Nonempty Γ] (hL : ∀ i, 0 < L i) {ε : ℝ} (hε : 0 ≤ ε)
    (b : IndexWord L → ℂ) (hb : ∀ w, ‖b w‖ ≤ 1)
    (v : Γ → ℂ) (hv : ∀ x, ‖v x‖ = 1)
    (small : ∀ n : ℤ, n ≠ 0 → |n| ≤ (m:ℤ) → ‖phaseAverage v n‖ ≤ ε) :
    (∑ t : SampleRow L Γ, ‖rowPolynomial b (fun i a => v (t i a))‖^(2*m)) /
        (Fintype.card (SampleRow L Γ) : ℝ) / (∏ i, (L i : ℝ))^(2*m) ≤
      ε + (m.factorial:ℝ)^r / (∏ i, (L i : ℝ))^m := by
  have h := table_moment_bound hL hε (signedCoefficient (m:=m) b)
    (signed_coefficient_bound hb) (phaseAverage v) (phase_average_le_one v hv) small
  rw [← row_average_expansion m b v hv, Complex.norm_of_nonneg] at h
  · exact h
  · exact div_nonneg (sum_nonneg fun _ _ => pow_nonneg (norm_nonneg _) _) (Nat.cast_nonneg _)

#print axioms finite_row_moment
end
end Crease.Transfer
