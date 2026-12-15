import ValuationGap
import MatrixTransfer
import MatrixLower

/-! Deterministic compact receivers at every rational finite-alphabet rate.
Spectrum.lean selects a table with all the subcritical Fourier bounds. -/
namespace Crease.Transfer
open Finset Filter Topology
noncomputable section

/-- Binary words also qualify. Consequently balancing the paired matrix
forces ordered recovery, even on the final real set. -/
theorem prime_subset_unique {p h r : ℕ} [Fact p.Prime] (hr : 0 < r)
    (hp : h ≤ p) : SubsetUnique (primeMatrix p h r) := by
  intro x y hx hy eq
  have pp := (Fact.out : p.Prime).two_le
  have binary (t : ℝ) (ht : t = 0 ∨ t = 1) : ∃ a : Fin p, (a.val : ℝ) = t := by
    rcases ht with rfl | rfl
    · exact ⟨⟨0, by omega⟩, Nat.cast_zero⟩
    · exact ⟨⟨1, pp⟩, Nat.cast_one⟩
  choose a ha using fun i => binary (x i) (hx i)
  choose b hb using fun i => binary (y i) (hy i)
  have valid (_ : Unit) : 0 % h ∈ range r := by simpa using hr
  have same : (fun i (_ : Unit) => a i) = (fun i (_ : Unit) => b i) := by
    apply valuation_reading hp (range r) (fun _ => 0) (fun _ _ _ => Subsingleton.elim _ _) valid
    intro k hk
    have row := congrFun eq ⟨k, by simpa using hk⟩
    simp only [rowValue, primeMatrix, ← ha, ← hb] at row
    simp
    exact_mod_cast row
  funext i
  rw [← ha, ← hb, show a i = b i from congrFun (congrFun same i) ()]

private theorem valuation_width {p h : ℕ} (pp : 1 < p) (hh : 0 < h) :
    Tendsto (fun j : ℕ => p^(h*(j+1))) atTop atTop := by
  refine tendsto_atTop_mono ?_ tendsto_id
  intro j
  have le := Nat.mul_le_mul_right (j+1) (show 1 ≤ h from hh)
  rw [one_mul] at le
  exact (Nat.lt_pow_self pp : j < p^j).le.trans
    (Nat.pow_le_pow_right (Nat.zero_lt_of_lt pp) (by omega))

/-- No thinning of the explicit bases is needed. Their logarithms grow
linearly, while the accumulated logarithmic width dominates the depth. -/
theorem valuation_lag {p h c : ℕ} (pp : 1 < p) (hh : 0 < h) (hc : 0 < c) :
    let w := fun n : ℕ => p^(h*(n+1))
    Tendsto (fun n => Real.log (c * w n : ℕ) /
      Real.log (∏ i ∈ range n, c * w i : ℕ)) atTop (𝓝 0) := by
  intro w
  let M := fun i => c * w i
  have pos (j) : 0 < w j := Nat.pow_pos (Nat.zero_lt_of_lt pp)
  have large : Tendsto M atTop atTop :=
    tendsto_atTop_mono (fun j => Nat.le_mul_of_pos_left (w j) hc) (valuation_width pp hh)
  have hm (j) : 0 < M j := Nat.mul_pos hc (pos j)
  have totals : Tendsto (fun n => Real.log (∏ i ∈ range n, M i : ℕ)) atTop atTop := by
    simp_rw [log_product M hm]
    exact accumulated_diverges (Real.tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop.comp large))
  have pay := ((stage_cost hm large).mul_const ((h:ℝ)*Real.log p)).add
    (totals.const_div_atTop (Real.log c + (h:ℝ)*Real.log p))
  rw [zero_mul, zero_add] at pay
  apply pay.congr
  intro n
  rw [div_mul_eq_mul_div, ← add_div, Nat.cast_mul,
    Real.log_mul (Nat.cast_ne_zero.mpr hc.ne') (Nat.cast_ne_zero.mpr (pos n).ne')]
  congr 1
  simp only [w, Nat.cast_pow, Real.log_pow, Nat.cast_mul, Nat.cast_add, Nat.cast_one]
  ring

/-- No gap, margin or rate assumptions. For every r/h use the digit
construction with block lengths j+1. A single code works for all tables. -/
theorem valuation_transfer {p h r : ℕ} [Fact p.Prime] (hr : 0 < r)
    (rh : r ≤ h) (hp : h ≤ p) :
    let K := fun n : ℕ => p^(r*(n+1))
    let w := fun n : ℕ => p^(h*(n+1))
    ∃ (c : ℕ) (S : ∀ n, Fin (K n) ↪ ℝ) (b : ℕ → BitPath K → ℝ),
      2 ≤ c ∧ TagCode S b ∧ ∀ U : ShiftTable K,
      (∀ n i, i < n → ∀ v, U n i v ∈ Set.Icc (0:ℝ) 1) →
      let X := bitPoint c (fun j => w j) b U
      Continuous X ∧ Function.Injective X ∧ (Set.range X).Nonempty ∧
      Set.range X ⊆ Set.Icc (0:ℝ) 1 ∧ IsCompact (Set.range X) ∧
      dimH (Set.range X) = ENNReal.ofReal ((r:ℝ)/h) ∧
      OnlyBalanced (paired (primeMatrix p h r)) (Set.range X) ∧
      ∀ x y : Fin h → ℝ, (∀ i, x i ∈ Set.range X) → (∀ i, y i ∈ Set.range X) →
        rowValue (primeMatrix p h r) x = rowValue (primeMatrix p h r) y → x = y := by
  intro K w
  choose S letters integral gap using fun n : ℕ => valuation_gap hr rh hp (n+1)
  let A := paired (primeMatrix p h r)
  let size := fun k => ∑ i, |A k i|
  obtain ⟨c, high⟩ := exists_nat_gt (2 + ∑ k, size k)
  have small (k : Fin r) (_ : k ∈ univ) : 0 ≤ size k :=
    sum_nonneg fun _ _ => abs_nonneg _
  have hc : 2 ≤ c := by
    have lower : (2:ℝ) < c := (le_add_of_nonneg_right (sum_nonneg small)).trans_lt high
    exact_mod_cast lower.le
  have margin (k) : (∑ i, |A k i|) < c :=
    (single_le_sum small (mem_univ k)).trans_lt (lt_trans (lt_add_of_pos_left _ (by norm_num)) high)
  have hh := hr.trans_le rh
  have pp : 1 < p := (Fact.out : p.Prime).two_le
  have hk (j) : 2 ≤ K j := Nat.one_lt_pow (Nat.mul_pos hr (Nat.succ_pos j)).ne' pp
  have hw (j) : 1 ≤ w j := (Nat.one_lt_pow (Nat.mul_pos hh (Nat.succ_pos j)).ne' pp).le
  have large : Tendsto w atTop atTop := by
    exact valuation_width pp hh
  have rate : Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 ((r:ℝ)/h)) := by
    refine tendsto_const_nhds.congr (fun j => ?_)
    have a := (Real.log_pos (Nat.one_lt_cast.mpr
      (Nat.one_lt_pow (Nat.mul_pos hh (Nat.succ_pos j)).ne' pp) : (1:ℝ) < w j)).ne'
    apply (div_eq_div_iff (Nat.cast_ne_zero.mpr hh.ne') a).mpr
    simp only [K, w, Nat.cast_pow, Real.log_pow, Nat.cast_mul]
    ring
  obtain ⟨b, code, all⟩ := deterministic_transfer S hk hc hw letters large rate
  refine ⟨c, S, b, hc, code, ?_⟩
  intro U good
  obtain ⟨_, cont, inj, nonempty, unit, compact, _, clean⟩ := all U good
  have bounds : BitBounds c (fun n => w n) S U :=
    ⟨by exact_mod_cast hc, fun n => by exact_mod_cast hw n, letters, good⟩
  have dim := bit_exact_dimension code bounds hk large rate integral
    (valuation_lag pp hh (show 0 < c by omega))
  have balanced := clean A margin gap
  exact ⟨cont, inj integral, nonempty, unit, compact, dim, balanced,
    (ordered_iff (prime_subset_unique hr hp)).mp balanced⟩

#print axioms valuation_transfer
end
end Crease.Transfer
