import MeasureBridge

/-! Domination of all square-window sums passes summability to the
smaller sequence. Pointwise domination of coefficients is unnecessary. -/

namespace Crease.Balance
open Finset

theorem fejer_domination {f g : ℤ → ℝ} (hf : ∀ k, 0 ≤ f k) (hg : ∀ k, 0 ≤ g k)
    (summ : Summable g) (dom : ∀ N : ℕ,
      (∑ i ∈ range N, ∑ j ∈ range N, f ((i:ℤ)-j)) ≤
        ∑ i ∈ range N, ∑ j ∈ range N, g ((i:ℤ)-j)) :
    Summable f := by
  refine summable_of_sum_le (c := 3 * ∑' k, g k) hf ?_
  intro S
  let N := S.sup Int.natAbs + 1
  have pos : 0 < (N:ℝ) := Nat.cast_pos.mpr (Nat.succ_pos _)
  let row (j i : ℕ) := (i:ℤ) - j
  have inj (j : ℕ) : Function.Injective (row j) := fun i l he => by unfold row at he; omega
  -- Every middle row contains all the requested indices.
  have middle (j : ℕ) (hj : j ∈ Ico N (2*N)) :
      (∑ k ∈ S, f k) ≤ ∑ i ∈ range (3*N), f (row j i) := by
    rw [← sum_image (inj j).injOn]
    apply sum_le_sum_of_subset_of_nonneg _ (fun _ _ _ => hf _)
    intro k hk
    have bound : k.natAbs < N := Nat.lt_succ_of_le (le_sup hk)
    obtain ⟨a,b⟩ := mem_Ico.mp hj
    exact mem_image.mpr ⟨(k+j).toNat, mem_range.mpr (by omega), by unfold row; omega⟩
  have whole (j : ℕ) : (∑ i ∈ range (3*N), g (row j i)) ≤ ∑' k, g k := by
    rw [← sum_image (inj j).injOn]
    exact summ.sum_le_tsum _ (fun k _ => hg k)
  have sub : Ico N (2*N) ⊆ range (3*N) := by
    intro j hj
    have := (mem_Ico.mp hj).2
    exact mem_range.mpr (by omega)
  have box := dom (3*N)
  rw [sum_comm, sum_comm (f := fun (i j : ℕ) => g ((i:ℤ)-j))] at box
  have le := (sum_le_sum middle).trans
    ((sum_le_sum_of_subset_of_nonneg sub
      (fun j _ _ => sum_nonneg (fun i _ => hf (row j i)))).trans
        (box.trans (sum_le_sum (fun j _ => whole j))))
  rw [sum_const, sum_const, Nat.card_Ico, show 2*N-N = N by omega,
    card_range, nsmul_eq_mul, nsmul_eq_mul, Nat.cast_mul, Nat.cast_ofNat,
    mul_comm (3:ℝ) (N:ℝ), mul_assoc] at le
  exact le_of_mul_le_mul_left le pos

#print axioms fejer_domination
end Crease.Balance
