import Mathlib.Data.Real.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Linarith

/-!
A finite replacement for the continuous projection step. Choose one
coefficient at a time. For each fixed residual with nonzero leading entry,
at most one integer can spoil the gap. The zero word blocks no candidate.
-/

namespace Weights

/-- A line of sufficiently large slope can meet the closed bad interval
at only one integer argument. -/
theorem unique_blocker {δ slope offset : ℝ} (hδ : 0 < δ) (h : δ ≤ |slope|)
    {j k : ℕ} (hj : |(j : ℝ) * slope + offset| ≤ δ / 4)
    (hk : |(k : ℝ) * slope + offset| ≤ δ / 4) : j = k := by
  by_contra hne
  have hdist : (1 : ℝ) ≤ |(j : ℝ) - (k : ℝ)| := by
    rcases lt_or_gt_of_ne hne with hjk | hkj
    · have hle : ((j + 1 : ℕ) : ℝ) ≤ (k : ℝ) := Nat.cast_le.mpr hjk
      rw [Nat.cast_add, Nat.cast_one] at hle
      linarith [neg_le_abs ((j : ℝ) - k)]
    · have hle : ((k + 1 : ℕ) : ℝ) ≤ (j : ℝ) := Nat.cast_le.mpr hkj
      rw [Nat.cast_add, Nat.cast_one] at hle
      linarith [le_abs_self ((j : ℝ) - k)]
  have hsub := abs_sub ((j : ℝ) * slope + offset) ((k : ℝ) * slope + offset)
  rw [add_sub_add_right_eq_sub, ← sub_mul, abs_mul] at hsub
  linarith [mul_le_mul_of_nonneg_right hdist (abs_nonneg slope)]

/-- One unused index suffices when each active line blocks at most one
candidate and the number of lines equals the number of candidates. -/
theorem free_coefficient {α : Type*} [Fintype α] {N : ℕ}
    (hcard : Fintype.card α = N) (slope offset : α → ℝ)
    (x₀ : α) (hzero : slope x₀ = 0)
    {δ : ℝ} (hδ : 0 < δ) (hgap : ∀ x, slope x ≠ 0 → δ ≤ |slope x|) :
    ∃ j : Fin N, ∀ x, slope x ≠ 0 → δ / 4 < |(j.val : ℝ) * slope x + offset x| := by
  classical
  by_contra h
  push_neg at h
  choose block hblock hsmall using h
  have hinj : Function.Injective block := by
    intro j k heq
    have hj := hsmall j
    rw [heq] at hj
    exact Fin.ext (unique_blocker hδ (hgap _ (hblock k)) hj (hsmall k))
  have hbij := (Fintype.bijective_iff_injective_and_card block).mpr
    ⟨hinj, (Fintype.card_fin N).trans hcard.symm⟩
  obtain ⟨j, hj⟩ := hbij.2 x₀
  exact hblock j (hj.symm ▸ hzero)

/-- The same bounded integer vector separates every nonzero word over B
from the zero hyperplane. The word length may be zero. -/
theorem exists_projection (B : Finset ℝ) (h0 : (0 : ℝ) ∈ B) (δ : ℝ)
    (hδ : 0 < δ) (hgap : ∀ x ∈ B, x ≠ 0 → δ ≤ |x|) (n : ℕ) :
    ∃ p : Fin n → ℕ, (∀ i, p i < B.card ^ n) ∧
      ∀ u : Fin n → ℝ, (∀ i, u i ∈ B) → (∃ i, u i ≠ 0) →
        δ / 4 < |∑ i, (p i : ℝ) * u i| := by
  classical
  induction n with
  | zero =>
    exact ⟨Fin.elim0, fun i => Fin.elim0 i, fun _ _ ⟨i, _⟩ => Fin.elim0 i⟩
  | succ n ih =>
    obtain ⟨p, hp, hsep⟩ := ih
    have hcard : Fintype.card (Fin (n+1) → ↥B) = B.card ^ (n+1) := by
      rw [Fintype.card_fun, Fintype.card_coe, Fintype.card_fin]
    obtain ⟨j, hj⟩ := free_coefficient hcard (fun u => (u 0).val)
      (fun u => ∑ i : Fin n, (p i : ℝ) * (u i.succ).val)
      (fun _ => ⟨0, h0⟩) rfl hδ (fun u => hgap _ (u 0).property)
    refine ⟨Fin.cons j.val p, ?_, ?_⟩
    · rw [Fin.forall_fin_succ]
      simp only [Fin.cons_zero, Fin.cons_succ]
      exact ⟨j.isLt, fun i => lt_of_lt_of_le (hp i)
        (Nat.pow_le_pow_right (Finset.card_pos.mpr ⟨0, h0⟩) (Nat.le_succ n))⟩
    · intro u hu hn
      rw [Fin.sum_univ_succ]
      simp only [Fin.cons_zero, Fin.cons_succ]
      by_cases hz : u 0 = 0
      · rw [hz, mul_zero, zero_add]
        exact hsep (fun i => u i.succ) (fun i => hu i.succ)
          ((Fin.exists_fin_succ.mp hn).resolve_left (not_not.mpr hz))
      · exact hj (fun i => ⟨u i, hu i⟩) hz

end Weights

#print axioms Weights.unique_blocker
#print axioms Weights.free_coefficient
#print axioms Weights.exists_projection
