import Sidon
import Transfer
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Nat.Prime.Infinite

/-! The prime parabola alphabet yields one compact Sidon set of Hausdorff
dimension one half. One probability on it has all strictly subcritical powers. -/
namespace Crease.Transfer
open Filter Topology

/-- The primes need only be unbounded. No control on successive gaps is needed. -/
theorem sidon_sequence :
    ∃ P : ℕ → ℕ, (∀ n, 3 ≤ P n) ∧ (∀ n, (P n).Prime) ∧
      Tendsto (fun n => 2 * P n ^ 2) atTop atTop ∧
      Tendsto (fun n => Real.log (P n) / Real.log (2 * P n ^ 2 : ℕ)) atTop (𝓝 (1/2)) := by
  choose P hP prime using fun n : ℕ => Nat.exists_infinite_primes (n+3)
  have lower (n) : 3 ≤ P n := by have := hP n; omega
  have large : Tendsto P atTop atTop :=
    tendsto_atTop_mono (fun n => Nat.le_trans (Nat.le_add_right n 3) (hP n)) tendsto_id
  refine ⟨P,lower,prime,?_,?_⟩
  · apply tendsto_atTop_mono _ large
    intro n
    exact (Nat.le_self_pow (by decide : (2:ℕ) ≠ 0) (P n)).trans
      (Nat.le_mul_of_pos_left _ (by decide))
  have grow : Tendsto (fun n => Real.log (P n)) atTop atTop :=
    Real.tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop.comp large)
  have tail := (grow.const_div_atTop (Real.log 2)).add_const 2
  rw [zero_add] at tail
  rw [one_div]
  refine (tail.inv₀ (by norm_num)).congr fun n => ?_
  have hn : 1 < (P n:ℝ) := Nat.one_lt_cast.mpr ((by decide : 1 < 3).trans_le (lower n))
  have nz := (Real.log_pos hn).ne'
  have ratio : Real.log 2 / Real.log (P n) + 2 =
      (Real.log 2 + 2 * Real.log (P n)) / Real.log (P n) := by
    rw [add_div, mul_div_cancel_right₀ _ nz]
  rw [ratio,inv_div,Nat.cast_mul,Nat.cast_pow,
      Real.log_mul (by norm_num) (by positivity), Real.log_pow]
  norm_num

private theorem sidon_margin (r : Unit) :
    (∑ i, |paired (fun (_ : Unit) (_ : Fin 2) => (1:ℝ)) r i|) < (5:ℕ) := by
  norm_num [paired, Fintype.sum_sum_type, Fin.sum_univ_two]

/-- Repetitions are allowed and the decoding convention is unordered.
The measure and set are chosen before the decay power. -/
theorem sidon_transfer : ∃ E, SalemCarrier E (1/2) ∧ Bh 2 E := by
  obtain ⟨P,lower,prime,large,rate⟩ := sidon_sequence
  haveI primes (n) : Fact (P n).Prime := ⟨prime n⟩
  choose S width lattice gap using fun n => sidon_gap (P n) (lower n)
  have hk (n) : 2 ≤ P n := (prime n).two_le
  have hw (n) : 0 < 2 * P n ^ 2 := Nat.mul_pos (by decide) (Nat.pow_pos (prime n).pos)
  obtain ⟨E,carrier,transfer⟩ := alphabet_transfer (D:=1/2) S hk (by decide : 2 ≤ 5)
    hw width lattice (by norm_num) (by norm_num) large rate
  exact ⟨E,carrier,(unordered_iff 2).mp (transfer _ sidon_margin gap)⟩

#print axioms sidon_sequence
#print axioms sidon_transfer
end Crease.Transfer
