import MomentBound

/-! Full signed expansion of one row. Coefficients are arbitrary bounded
functions of the fresh words, so they can include dependence on tags. -/
namespace Crease.Transfer
open Finset
open scoped ComplexConjugate
noncomputable section

variable {m r : ℕ} {L : Fin r → ℕ}

abbrev PhaseRow (L : Fin r → ℕ) := (i : Fin r) → Fin (L i) → ℂ

/-- The unnormalized polynomial in the independent phases. -/
noncomputable def rowPolynomial (b : IndexWord L → ℂ) (u : PhaseRow L) : ℂ :=
  ∑ w, b w * ∏ i, u i (w i)

noncomputable def signedCoefficient (b : IndexWord L → ℂ) (p : MomentTerm m L) : ℂ :=
  (∏ k, b (p.1 k)) * conj (∏ k, b (p.2 k))

private theorem group_entries {n : ℕ} (v : Fin n → ℂ) (x : Fin m → Fin n) :
    (∏ k, v (x k)) = ∏ a, v a ^ #{k | x k = a} := by
  rw [← prod_fiberwise univ x (fun k => v (x k))]
  exact prod_congr rfl fun _ _ => prod_eq_pow_card fun _ hk =>
    congrArg v (mem_filter.mp hk).2

private theorem powers_of_phase (z : ℂ) (unit : ‖z‖ = 1) (a b : ℕ) :
    z^a * conj (z^b) = z^((a:ℤ) - b) := by
  have nz : z ≠ 0 := norm_ne_zero_iff.mp (by rw [unit]; exact one_ne_zero)
  have inv : z⁻¹ = conj z := by
    rw [Complex.inv_def, Complex.normSq_eq_norm_sq, unit]
    simp
  rw [zpow_sub₀ nz, zpow_natCast, zpow_natCast, div_eq_mul_inv,
    ← inv_pow, inv, map_pow]

private theorem table_product (p : MomentTerm m L) (u : PhaseRow L)
    (unit : ∀ i a, ‖u i a‖ = 1) :
    (∏ k, ∏ i, u i (p.1 k i)) * conj (∏ k, ∏ i, u i (p.2 k i)) =
      ∏ i, ∏ a, u i a ^ charge p i a := by
  rw [prod_comm, prod_comm (f:=fun k i => u i (p.2 k i)), map_prod, ← prod_mul_distrib]
  refine prod_congr rfl fun i _ => ?_
  rw [group_entries (u i) (fun k => p.1 k i),
    group_entries (u i) (fun k => p.2 k i), map_prod, ← prod_mul_distrib]
  exact prod_congr rfl fun a _ => powers_of_phase (u i a) (unit i a) _ _

/-- Group all uses of an entry across the m positive and m conjugate
factors, retaining their signed integer multiplicity. -/
theorem row_moment_expansion (m : ℕ) (b : IndexWord L → ℂ) (u : PhaseRow L)
    (unit : ∀ i a, ‖u i a‖ = 1) :
    (↑(‖rowPolynomial b u‖^(2*m)) : ℂ) =
      ∑ p : MomentTerm m L, signedCoefficient b p * ∏ i, ∏ a, u i a ^ charge p i a := by
  rw [pow_mul, Complex.sq_norm, Complex.ofReal_pow, ← Complex.mul_conj, mul_pow, ← map_pow]
  unfold rowPolynomial
  rw [Fintype.sum_pow, map_sum, sum_mul, Fintype.sum_prod_type]
  refine sum_congr rfl fun x _ => ?_
  rw [mul_sum]
  refine sum_congr rfl fun y _ => ?_
  rw [prod_mul_distrib, prod_mul_distrib, map_mul, ← table_product (x,y) u unit]
  unfold signedCoefficient
  exact mul_mul_mul_comm _ _ _ _

theorem signed_coefficient_bound {b : IndexWord L → ℂ} (hb : ∀ w, ‖b w‖ ≤ 1)
    (p : MomentTerm m L) : ‖signedCoefficient b p‖ ≤ 1 := by
  have h (x : Fin m → IndexWord L) : ‖∏ k, b (x k)‖ ≤ 1 := by
    rw [norm_prod]
    exact prod_le_one (fun _ _ => norm_nonneg _) (fun _ _ => hb _)
  rw [signedCoefficient, norm_mul, Complex.norm_conj]
  exact mul_le_one₀ (h p.1) (norm_nonneg _) (h p.2)

#print axioms row_moment_expansion
end
end Crease.Transfer
