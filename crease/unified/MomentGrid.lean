import MomentFinite
import Mathlib.Algebra.GeomSum
import Mathlib.Data.Complex.Trigonometric
import Mathlib.Tactic.Linarith

/-! A finite entry law with an arbitrarily high power of cancellation.
Take a sum of j independent discrete uniform choices on a grid of H sites.
The angle θ already includes division by jH for a scaled average. -/
namespace Crease.Transfer
open Finset
noncomputable section

variable {H j m r : ℕ} {θ : ℝ}

/-- Phase of one table entry. -/
noncomputable def gridPhase (θ : ℝ) (x : Fin j → Fin H) : ℂ :=
  ∏ k, Complex.exp ((θ:ℂ) * Complex.I) ^ (x k).val

theorem grid_phase_unit (θ : ℝ) (x : Fin j → Fin H) : ‖gridPhase θ x‖ = 1 := by
  simp [gridPhase, norm_prod, norm_pow, Complex.norm_exp_ofReal_mul_I]

private theorem small_angle_chord {z : ℂ} (small : ‖z‖ ≤ 1/2) :
    ‖z‖ / 2 ≤ ‖Complex.exp z - 1‖ := by
  have rev := norm_sub_norm_le z (Complex.exp z - 1)
  rw [norm_sub_rev z] at rev
  have rem := Complex.norm_exp_sub_one_sub_id_le (show ‖z‖ ≤ 1 by linarith)
  nlinarith [mul_le_mul_of_nonneg_left small (norm_nonneg z)]

private theorem grid_geometric (hH : 0 < H) (hθ : 0 < |θ|)
    (n : ℤ) (nz : n ≠ 0) (small : |(n:ℝ)| * |θ| ≤ 1/2) :
    ‖(∑ a : Fin H, (Complex.exp ((θ:ℂ) * Complex.I) ^ a.val) ^ n) / (H:ℂ)‖ ≤
      4 / ((H:ℝ) * |θ|) := by
  let u := Complex.exp ((θ:ℂ) * Complex.I)
  have angle : ‖(n:ℂ) * ((θ:ℂ) * Complex.I)‖ = |(n:ℝ)| * |θ| := by
    rw [norm_mul, norm_mul, Complex.norm_intCast, Complex.norm_I, mul_one,
      Complex.norm_real, Real.norm_eq_abs]
  have chord : |θ| / 2 ≤ ‖u ^ n - 1‖ := by
    have lower : 1 ≤ |(n:ℝ)| := by exact_mod_cast Int.one_le_abs nz
    have h := small_angle_chord (angle.trans_le small)
    rw [angle, Complex.exp_int_mul] at h
    exact (div_le_div_of_nonneg_right (le_mul_of_one_le_left hθ.le lower)
      (by norm_num : (0:ℝ) ≤ 2)).trans h
  have unit : ‖u ^ n‖ = 1 := by
    rw [norm_zpow, Complex.norm_exp_ofReal_mul_I, one_zpow]
  have bound : ‖∑ a : Fin H, (u ^ a.val) ^ n‖ * (|θ|/2) ≤ 2 := by
    have commute (a : Fin H) : (u ^ a.val) ^ n = (u ^ n)^a.val := by
      rw [← zpow_natCast, ← zpow_mul, zpow_mul', zpow_natCast]
    refine (mul_le_mul_of_nonneg_left chord (norm_nonneg _)).trans ?_
    simp_rw [commute]
    rw [Fin.sum_univ_eq_sum_range (fun k => (u^n)^k), ← norm_mul, geom_sum_mul]
    exact (norm_sub_le _ _).trans (by rw [norm_pow, unit, one_pow, norm_one]; norm_num)
  have pos : 0 < (H:ℝ) := by exact_mod_cast hH
  have b := (le_div_iff₀ hθ).mpr (show ‖∑ a : Fin H, (u ^ a.val) ^ n‖ * |θ| ≤ 4 by
    linarith only [bound])
  rw [norm_div, Complex.norm_natCast, mul_comm (H:ℝ) |θ|, ← div_div]
  exact div_le_div_of_nonneg_right b pos.le

theorem grid_phase_bound (hH : 0 < H) (hθ : 0 < |θ|) (small : (m:ℝ)*|θ| ≤ 1/2)
    (n : ℤ) (nz : n ≠ 0) (range : |n| ≤ (m:ℤ)) :
    ‖phaseAverage (gridPhase (j:=j) (H:=H) θ) n‖ ≤ (4 / ((H:ℝ) * |θ|))^j := by
  let f (a : Fin H) := (Complex.exp ((θ:ℂ) * Complex.I) ^ a.val) ^ n
  have split : phaseAverage (gridPhase (j:=j) (H:=H) θ) n =
      ((∑ a, f a) / (H:ℂ))^j := by
    have factor := Fintype.prod_sum (fun (_ : Fin j) (a : Fin H) => f a)
    rw [prod_const,card_univ,Fintype.card_fin] at factor
    simp only [phaseAverage, gridPhase, ← prod_zpow, Fintype.card_fun,
      Fintype.card_fin, Nat.cast_pow, div_pow]
    rw [factor]
  have angle : |(n:ℝ)| * |θ| ≤ 1/2 :=
    (mul_le_mul_of_nonneg_right (by exact_mod_cast range : |(n:ℝ)| ≤ (m:ℝ)) hθ.le).trans small
  rw [split,norm_pow]
  exact pow_le_pow_left₀ (norm_nonneg _) (grid_geometric hH hθ n nz angle) j

/-- The full row estimate for j-fold grid phases with arbitrary bounded
coefficients. This conclusion is a uniform finite average. -/
theorem finite_row_grid_bound {L : Fin r → ℕ} (j : ℕ) (hL : ∀ i, 0 < L i)
    (hH : 0 < H) (hθ : 0 < |θ|) (small : (m:ℝ)*|θ| ≤ 1/2)
    (b : IndexWord L → ℂ) (hb : ∀ w, ‖b w‖ ≤ 1) :
    (∑ t : SampleRow L (Fin j → Fin H),
        ‖rowPolynomial b (fun i a => gridPhase θ (t i a))‖^(2*m)) /
        (Fintype.card (SampleRow L (Fin j → Fin H)) : ℝ) / (∏ i, (L i : ℝ))^(2*m) ≤
      (4 / ((H:ℝ) * |θ|))^j + (m.factorial:ℝ)^r / (∏ i, (L i : ℝ))^m := by
  haveI : Nonempty (Fin j → Fin H) := ⟨fun _ => ⟨0,hH⟩⟩
  exact finite_row_moment hL
    (pow_nonneg (div_nonneg (by norm_num) (mul_nonneg (Nat.cast_nonneg _) hθ.le)) _)
    b hb _ (grid_phase_unit θ) (grid_phase_bound hH hθ small)

#print axioms grid_phase_bound
#print axioms finite_row_grid_bound
end
end Crease.Transfer
