import MomentCount
import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-! The moment estimate after averaging one row of translations.
The probability law enters only through bounds on its characteristic
function at integer multiples of the base frequency. -/
namespace Crease.Transfer
open Finset

variable {m r : ℕ} {L : Fin r → ℕ} {ε : ℝ}

/-- A uniform estimate for any expansion in which every unequal column
histogram gives a small term. -/
theorem normalized_moment_bound (hL : ∀ i, 0 < L i) (hε : 0 ≤ ε)
    (z : MomentTerm m L → ℂ) (unit : ∀ p, ‖z p‖ ≤ 1)
    (off : ∀ p, ¬SignedMatch L p → ‖z p‖ ≤ ε) :
    ‖∑ p, z p‖ / (∏ i, (L i : ℝ))^(2*m) ≤
      ε + (m.factorial:ℝ)^r / (∏ i, (L i : ℝ))^m := by
  classical
  let P : ℝ := ∏ i, (L i : ℝ)
  have hP : 0 < P := prod_pos fun i _ => Nat.cast_pos.mpr (hL i)
  have h : (↑(#{p | SignedMatch (m:=m) L p}) : ℝ) ≤ P^m * (m.factorial:ℝ)^r := by
    dsimp [P]
    exact_mod_cast signed_match_count m L
  apply (div_le_iff₀ (pow_pos hP (2*m))).mpr
  calc
    _ ≤ ∑ p, ‖z p‖ := norm_sum_le _ _
    _ ≤ ∑ p : MomentTerm m L, (ε + if SignedMatch L p then (1:ℝ) else 0) := by
      refine sum_le_sum fun p _ => ?_
      split
      · exact (unit p).trans (le_add_of_nonneg_left hε)
      · rw [add_zero]; exact off p ‹_›
    _ ≤ P^(2*m) * ε + P^m * (m.factorial:ℝ)^r := by
      rw [sum_add_distrib, sum_const, nsmul_eq_mul, card_univ, moment_term_card,
        Nat.cast_pow, Nat.cast_prod, sum_boole]
      exact add_le_add le_rfl h
    _ = (ε + (m.factorial:ℝ)^r / P^m) * P^(2*m) := by
      rw [two_mul, pow_add, add_mul, ← mul_assoc (_ / _), div_mul_cancel₀ _ (pow_pos hP m).ne']
      ring

/-- A product of contractions has norm no greater than any one factor. -/
private theorem prod_contraction {ι : Type} [Fintype ι] (f : ι → ℂ)
    (h : ∀ i, ‖f i‖ ≤ 1) (i : ι) : ‖∏ j, f j‖ ≤ ‖f i‖ := by
  classical
  rw [← mul_prod_erase _ _ (mem_univ i), norm_mul, norm_prod]
  exact mul_le_of_le_one_right (norm_nonneg _)
    (prod_le_one (fun _ _ => norm_nonneg _) (fun j _ => h j))

/-- Signed multiplicity of entry (i,a) in the selected table row. -/
noncomputable def charge (p : MomentTerm m L) (i : Fin r) (a : Fin (L i)) : ℤ :=
  (↑(#{k | p.1 k i = a}) : ℤ) - ↑(#{k | p.2 k i = a})

theorem charge_bound (p : MomentTerm m L) (i : Fin r) (a : Fin (L i)) :
    |charge p i a| ≤ (m:ℤ) := by
  have cap (f : Fin m → Prop) [DecidablePred f] : #{k | f k} ≤ m := by
    simpa using card_filter_le univ f
  have pos := cap (fun k => p.1 k i = a)
  have neg := cap (fun k => p.2 k i = a)
  rw [abs_le,charge]
  omega

/-- Estimate for the row-averaged expansion. The coefficient may depend
arbitrarily on the pair of path tuples, including through their tags. -/
theorem table_moment_bound (hL : ∀ i, 0 < L i) (hε : 0 ≤ ε)
    (b : MomentTerm m L → ℂ) (hb : ∀ p, ‖b p‖ ≤ 1)
    (φ : ℤ → ℂ) (hφ : ∀ n, ‖φ n‖ ≤ 1)
    (small : ∀ n, n ≠ 0 → |n| ≤ (m:ℤ) → ‖φ n‖ ≤ ε) :
    ‖∑ p, b p * ∏ i, ∏ a, φ (charge p i a)‖ / (∏ i, (L i : ℝ))^(2*m) ≤
      ε + (m.factorial:ℝ)^r / (∏ i, (L i : ℝ))^m := by
  have col (p : MomentTerm m L) (i : Fin r) : ‖∏ a, φ (charge p i a)‖ ≤ 1 := by
    rw [norm_prod]
    exact prod_le_one (fun _ _ => norm_nonneg _) (fun _ _ => hφ _)
  apply normalized_moment_bound hL hε
  · intro p
    rw [norm_mul, norm_prod]
    exact mul_le_one₀ (hb p) (prod_nonneg (fun _ _ => norm_nonneg _))
      (prod_le_one (fun _ _ => norm_nonneg _) (fun i _ => col p i))
  · intro p h
    rw [norm_mul]
    unfold SignedMatch at h
    obtain ⟨i,hi⟩ := not_forall.mp h
    obtain ⟨a,ha⟩ := not_forall.mp hi
    have nz : charge p i a ≠ 0 := by
      unfold charge
      exact sub_ne_zero.mpr (by exact_mod_cast ha)
    exact (mul_le_of_le_one_left (norm_nonneg _) (hb p)).trans
      ((prod_contraction _ (col p) i).trans
        ((prod_contraction (fun a => φ (charge p i a)) (fun _ => hφ _) a).trans (small _ nz (charge_bound p i a))))

#print axioms table_moment_bound
end Crease.Transfer
