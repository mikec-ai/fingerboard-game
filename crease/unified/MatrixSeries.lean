import Recovery
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Variable-base expansions with real digits. A closed interval at each
depth contains the whole series, including both possible endpoints.
No growth rate is needed to prove the tail recurrence. -/
namespace Crease.Transfer
open Finset Filter
noncomputable section

noncomputable def radixLevel (M : ℕ → ℝ) (n : ℕ) : ℝ := ∏ i ∈ range n, M i

noncomputable def radixTerm (M D : ℕ → ℝ) (n : ℕ) : ℝ :=
  D n / radixLevel M (n+1)

noncomputable def radixPoint (M D : ℕ → ℝ) : ℝ := ∑' n, radixTerm M D n

noncomputable def radixTail (M D : ℕ → ℝ) (n : ℕ) : ℝ :=
  radixLevel M n * (radixPoint M D - ∑ i ∈ range n, radixTerm M D i)

variable {M D : ℕ → ℝ}

theorem radix_pos (pos : ∀ n, 0 < M n) (n : ℕ) : 0 < radixLevel M n :=
  prod_pos fun i _ => pos i

private theorem radix_decreasing (pos : ∀ n, 0 < M n) (upper : ∀ n, D n ≤ M n - 1) :
    Antitone (fun n => (∑ i ∈ range n, radixTerm M D i) + 1 / radixLevel M n) := by
  apply antitone_nat_of_succ_le
  intro n
  rw [sum_range_succ, add_assoc, radixTerm, ← add_div]
  refine add_le_add le_rfl ?_
  calc
    _ ≤ M n / radixLevel M (n+1) := div_le_div_of_nonneg_right
      (le_sub_iff_add_le.mp (upper n)) (radix_pos pos _).le
    _ = 1 / radixLevel M n := by
      have e : radixLevel M (n+1) = radixLevel M n * M n := prod_range_succ M n
      rw [e, div_mul_eq_div_div_swap, div_self (pos n).ne']

theorem radix_summable (pos : ∀ n, 0 < M n) (bounds : ∀ n, 0 ≤ D n ∧ D n ≤ M n - 1) :
    Summable (radixTerm M D) := by
  apply summable_of_sum_range_le (c := 1)
    (fun n => div_nonneg (bounds n).1 (radix_pos pos _).le)
  intro n
  have upper := radix_decreasing pos (fun i => (bounds i).2) (Nat.zero_le n)
  simpa [radixLevel] using
    (le_add_of_nonneg_right (one_div_pos.mpr (radix_pos pos n)).le).trans upper

theorem radix_cylinder (pos : ∀ n, 0 < M n) (bounds : ∀ n, 0 ≤ D n ∧ D n ≤ M n - 1)
    (n : ℕ) : radixPoint M D ∈ Set.Icc (∑ i ∈ range n, radixTerm M D i)
      ((∑ i ∈ range n, radixTerm M D i) + 1 / radixLevel M n) := by
  have summ := radix_summable pos bounds
  refine ⟨summ.sum_le_tsum _ (fun i _ => div_nonneg (bounds i).1 (radix_pos pos _).le), ?_⟩
  apply le_of_tendsto summ.hasSum.tendsto_sum_nat
  exact (eventually_ge_atTop n).mono fun k hk =>
    (le_add_of_nonneg_right (one_div_pos.mpr (radix_pos pos k)).le).trans
      (radix_decreasing pos (fun i => (bounds i).2) hk)

theorem radix_box (pos : ∀ n, 0 < M n) (bounds : ∀ n, 0 ≤ D n ∧ D n ≤ M n - 1)
    (n : ℕ) : |radixTail M D n| ≤ 1 := by
  have low := (radix_cylinder pos bounds n).1
  have high := (radix_cylinder pos bounds n).2
  unfold radixTail
  rw [abs_of_nonneg (mul_nonneg (radix_pos pos n).le (sub_nonneg.mpr low)), mul_comm]
  exact (le_div_iff₀ (radix_pos pos n)).mp (sub_le_iff_le_add'.mpr high)

theorem radix_step (pos : ∀ n, 0 < M n) (D : ℕ → ℝ) (n : ℕ) :
    M n * radixTail M D n = D n + radixTail M D (n+1) := by
  have e : radixLevel M (n+1) = radixLevel M n * M n := prod_range_succ M n
  rw [radixTail, radixTail, sum_range_succ, ← mul_assoc, mul_comm (M n), ← e, ← sub_sub,
    mul_sub (radixLevel M (n+1)) _ (radixTerm M D n), radixTerm,
    mul_div_cancel₀ _ (radix_pos pos _).ne', add_sub_cancel]

theorem radix_start (M D : ℕ → ℝ) : radixTail M D 0 = radixPoint M D := by
  simp [radixTail, radixLevel]

#print axioms radix_summable
#print axioms radix_cylinder
#print axioms radix_step
end
end Crease.Transfer
