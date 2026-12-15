import Mathlib.Topology.Compactness.Compact
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Tactic.Linarith

/-! Select one table for all frequency tests. Each test may choose
one row to average over, uniformly in every other row. Only finite
uniform averages and compactness are needed. -/
namespace Crease.Transfer
open Finset
noncomputable section
variable {T J : Type*} {G : ℕ → Type} [∀ n, Fintype (G n)] [∀ n, Nonempty (G n)]

noncomputable def averageRow (put : ∀ n, G n → T → T)
    (n : ℕ) (f : T → ℝ) (t : T) : ℝ :=
  (∑ a : G n, f (put n a t)) / Fintype.card (G n)

private theorem each_average (put : ∀ n, G n → T → T) (n : ℕ)
    (f : T → ℝ) (c : ℝ) (bound : ∀ t, f t ≤ c) (t : T) :
    averageRow put n f t ≤ c := by
  have hp : (0:ℝ) < Fintype.card (G n) := Nat.cast_pos.mpr Fintype.card_pos
  apply (div_le_iff₀ hp).mpr
  simpa [mul_comm] using sum_le_sum (s := univ) (fun a _ => bound (put n a t))

omit [∀ n, Nonempty (G n)] in
theorem commute_average (put : ∀ n, G n → T → T)
    (swap : ∀ i j, i ≠ j → ∀ a b t, put i a (put j b t) = put j b (put i a t))
    (i j : ℕ) (ne : i ≠ j) (f : T → ℝ) :
    averageRow put i (averageRow put j f) = averageRow put j (averageRow put i f) := by
  funext t
  unfold averageRow
  simp_rw [← sum_div, swap i j ne]
  rw [sum_comm, div_right_comm]

/-- If a finite sum is everywhere above a threshold, its mean in every
row is also above that threshold. Once a row has been averaged away,
every remaining conditional estimate still holds. -/
private theorem rows_bound [Nonempty T] (put : ∀ n, G n → T → T)
    (swap : ∀ i j, i ≠ j → ∀ a b t, put i a (put j b t) = put j b (put i a t))
    (s : Finset J) (slot : J → ℕ) (b : J → ℝ) (low : ∑ j ∈ s, b j < 1)
    (rs : Finset ℕ) (f : J → T → ℝ)
    (good : ∀ j ∈ s, ∀ t, averageRow put (slot j) (f j) t ≤ b j)
    (done : ∀ j ∈ s, slot j ∉ rs → ∀ t, f j t ≤ b j)
    (large : ∀ t, 1 ≤ ∑ j ∈ s, f j t) : False := by
  induction rs using Finset.induction_on generalizing f with
  | empty =>
    obtain ⟨t⟩ := ‹Nonempty T›
    exact (not_le_of_gt low) ((large t).trans (sum_le_sum fun j hj => done j hj (by simp) t))
  | @insert i rs hi ih =>
    refine ih (fun j => averageRow put i (f j)) ?_ ?_ ?_
    · intro j hj t
      by_cases e : slot j = i
      · apply each_average
        rw [← e]
        exact good j hj
      · rw [commute_average put swap _ _ e]
        exact each_average put _ _ _ (good j hj) t
    · intro j hj out t
      by_cases e : slot j = i
      · rw [← e]
        exact good j hj t
      · exact each_average put _ _ _ (done j hj (by simp [out,e])) t
    · intro t
      simp only [averageRow, ← sum_div]
      rw [sum_comm]
      have hp : (0:ℝ) < Fintype.card (G i) := Nat.cast_pos.mpr Fintype.card_pos
      apply (le_div_iff₀ hp).mpr
      simpa using sum_le_sum (s := univ) (fun a _ => large (put i a t))

/-- Simultaneous selection, including an infinite family of tests.
The test value can be a normalized even power of a Fourier coefficient. -/
theorem select_all_rows [Nonempty T] [TopologicalSpace T] [CompactSpace T]
    (put : ∀ n, G n → T → T)
    (swap : ∀ i j, i ≠ j → ∀ a b t, put i a (put j b t) = put j b (put i a t))
    (slot : J → ℕ) (b : J → ℝ) (f : J → T → ℝ)
    (budget : ∀ s : Finset J, ∑ j ∈ s, b j < 1)
    (pos : ∀ j t, 0 ≤ f j t)
    (opens : ∀ j, IsOpen {t | 1 < f j t})
    (good : ∀ j t, averageRow put (slot j) (f j) t ≤ b j) :
    ∃ t, ∀ j, f j t ≤ 1 := by
  classical
  by_contra! bad
  have cover : Set.univ ⊆ ⋃ j, {t | 1 < f j t} :=
    fun t _ => Set.mem_iUnion.mpr (bad t)
  obtain ⟨s,hs⟩ := isCompact_univ.elim_finite_subcover _ opens cover
  refine rows_bound put swap s slot b (budget s) (s.image slot) f
    (fun j _ => good j) (fun j hj h => (h (mem_image_of_mem slot hj)).elim) ?_
  intro t
  obtain ⟨j,hj,high⟩ := Set.mem_iUnion₂.mp (hs (Set.mem_univ t))
  exact le_trans (le_of_lt high) (single_le_sum (fun k _ => pos k t) hj)

#print axioms select_all_rows
end
end Crease.Transfer
