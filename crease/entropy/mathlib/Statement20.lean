import Rate20
import Productive20

/-!
The observable conclusion. State the rate as the limit of block entropies
in bits, with the minimum characterized by equality of all signs from
blank. Useless turns are permitted here. No coding assumptions appear.
-/
namespace Crease.Entropy
open Filter MeasureTheory Crease.Reset
open scoped Topology

/-- Equality of two actual limits. The first limit is the Shannon entropy
rate of the binary process. For every prefix the second uses the smallest
budget admitting a legal program that writes every requested bit. -/
theorem source_law (μ : Measure (ℕ → Bool)) [IsProbabilityMeasure μ]
    (hμ : Ergodic (fun (x : ℕ → Bool) (i : ℕ) => x (i+1)) μ) :
    ∃ h : ℝ,
      Tendsto (fun k : ℕ => blockH μ k / (k:ℝ) / Real.log 2) atTop (𝓝 h) ∧
      ∀ᵐ x ∂μ, ∃ T : ℕ → ℕ,
        (∀ n budget : ℕ, T n ≤ budget ↔
          ∃ p : Program, Legal n p ∧ cost p ≤ budget ∧
            (sites n).map (play p blank) =
              (List.ofFn (fun i : Fin n => x i.val)).map some) ∧
        Tendsto (fun n : ℕ => (T n : ℝ) * Real.logb 2 n / n) atTop (𝓝 h) := by
  refine ⟨rate μ / Real.log 2, (block_entropy_limit μ hμ).div_const _, ?_⟩
  filter_upwards [entropy_rate_bits μ hμ] with x hx
  exact ⟨fun n => turns n (pref n x), fun _ _ => turns_le_iff_legal _, hx⟩

/-- Requiring no contact with a prior tip can only increase the cost.
This lower bound concerns every strict program. It supplies no strict
construction for sources with entropy below one. -/
theorem strict_lower (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ) :
    ∀ᵐ x ∂μ, ∀ a : ℝ, a < rate μ / Real.log 2 →
      ∀ᶠ n : ℕ in atTop, ∀ p : Program, Crease.Credits.Certified n p →
        (sites n).map (play p blank) = (List.ofFn (pref n x)).map some →
        a < (cost p : ℝ) * Real.logb 2 n / n := by
  filter_upwards [entropy_rate_bits μ hμ] with x hx
  intro a ha
  filter_upwards [hx.eventually_const_lt ha, eventually_ge_atTop 1] with n hn pos
  intro p hp written
  have best : turns n (pref n x) ≤ cost p :=
    (turns_le_iff_legal _).mpr ⟨p,hp.1,le_rfl,written⟩
  have lg : 0 ≤ Real.logb 2 n :=
    div_nonneg (Real.log_nonneg (by exact_mod_cast pos)) (by positivity)
  exact hn.trans_le (div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr best) lg) (Nat.cast_nonneg _))

#print axioms strict_lower
#print axioms source_law
end Crease.Entropy
