import Mathlib.Combinatorics.Additive.Energy
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
The extraction from the pair-count matrix at a fixed coarse center z.
Rows are integer offsets, columns are fine sums. The statements work for
nonnegative rational matrices, so all scaling factors are exact.
-/

open Finset
namespace Midpoint
variable {ι σ : Type*}

def badRows (T : Finset ι) (f : ι → σ → ℚ) (F : σ → ℚ) (s : σ) : Finset ι :=
  T.filter fun t => 2 * f t s < F s

private theorem column_bound {T : Finset ι} {f : ι → σ → ℚ}
    {F : σ → ℚ} {s : σ} (hf : ∀ t ∈ T, 0 ≤ f t s)
    (hmean : ∑ t ∈ T, f t s = (#T : ℚ) * F s) :
    (#(badRows T f F s) : ℚ) * (F s)^2 ≤
      4 * ((∑ t ∈ T, (f t s)^2) - (#T : ℚ) * (F s)^2) := by
  have hv : ∑ t ∈ T, (f t s - F s)^2 =
       (∑ t ∈ T, (f t s)^2) - (#T : ℚ) * (F s)^2 := by
    simp_rw [show ∀ t, (f t s - F s)^2 = (f t s)^2 - f t s * (2 * F s) +
      (F s)^2 from fun t => by ring]
    rw [sum_add_distrib, sum_sub_distrib, ← sum_mul, hmean, sum_const, nsmul_eq_mul]
    ring
  rw [← hv, mul_sum]
  calc
    _ = ∑ _t ∈ badRows T f F s, (F s)^2 := by rw [sum_const, nsmul_eq_mul]
    _ ≤ ∑ t ∈ badRows T f F s, 4 * (f t s - F s)^2 := by
      refine sum_le_sum fun t ht => ?_
      obtain ⟨htT, hbad⟩ := mem_filter.mp ht
      have hpos := hf t htT
      nlinarith [mul_nonneg (sub_nonneg.mpr hbad.le)
        (show 0 ≤ 3 * F s - 2 * f t s by linarith)]
    _ ≤ _ := sum_le_sum_of_subset_of_nonneg (filter_subset _ _) (by
      intro t _ _
      positivity)

/-- The total mass lost on bad rows, weighted by the square of the
column mean, is bounded by four times the mean energy deficit per row
times the row count. -/
theorem weighted_bad_rows {T : Finset ι} {S : Finset σ} {f : ι → σ → ℚ}
    {F : σ → ℚ} {E : ℚ} (hf : ∀ t ∈ T, ∀ s ∈ S, 0 ≤ f t s)
    (hmean : ∀ s ∈ S, ∑ t ∈ T, f t s = (#T : ℚ) * F s)
    (hrow : ∀ t ∈ T, ∑ s ∈ S, (f t s)^2 ≤ E) :
    ∑ s ∈ S, (#(badRows T f F s) : ℚ) * (F s)^2 ≤
      4 * (#T : ℚ) * (E - ∑ s ∈ S, (F s)^2) := by
  calc
    _ ≤ ∑ s ∈ S, 4 * ((∑ t ∈ T, (f t s)^2) - (#T : ℚ) * (F s)^2) :=
        sum_le_sum fun s hs => column_bound (fun t ht => hf t ht s hs) (hmean s hs)
    _ ≤ _ := by
      rw [← mul_sum, sum_sub_distrib, sum_comm, ← mul_sum]
      have h := sum_le_sum hrow
      rw [sum_const, nsmul_eq_mul] at h
      linarith

/-- Retain a column if the fraction of bad rows is at most 1/(16K)
and its squared mean is at least E/(8 times the number of columns). -/
def keptSums (T : Finset ι) (S : Finset σ) (f : ι → σ → ℚ)
    (F : σ → ℚ) (K E : ℚ) : Finset σ :=
  S.filter fun s => 16 * K * (#(badRows T f F s) : ℚ) ≤ (#T : ℚ) ∧
    E ≤ 8 * (#S : ℚ) * (F s)^2

private theorem split_bound {T : Finset ι} {S : Finset σ}
    {f : ι → σ → ℚ} {F : σ → ℚ} {E K : ℚ} (hE : 0 ≤ E) (hK : 0 ≤ K) :
    8 * (#S : ℚ) * #T * (∑ s ∈ S, (F s)^2) ≤
    8 * (#S : ℚ) * #T * (∑ s ∈ keptSums T S f F K E, (F s)^2) +
    128 * K * #S * (∑ s ∈ S, (#(badRows T f F s) : ℚ) * (F s)^2) +
    (#S : ℚ) * #T * E := by
  unfold keptSums
  rw [sum_filter, mul_sum, mul_sum, mul_sum, ← sum_add_distrib,
    mul_assoc (#S : ℚ) (#T : ℚ) E, ← nsmul_eq_mul, ← sum_const, ← sum_add_distrib]
  refine sum_le_sum fun s _ => ?_
  split
  · exact le_trans (le_add_of_nonneg_right (by positivity))
       (le_add_of_nonneg_right (by positivity))
  · next h =>
    by_cases hbad : 16 * K * (#(badRows T f F s) : ℚ) ≤ (#T : ℚ)
    · have hsmall := le_of_not_ge (fun hp => h ⟨hbad, hp⟩)
      apply le_trans _ (le_add_of_nonneg_left (by positivity))
      linarith only [mul_le_mul_of_nonneg_left hsmall (show 0 ≤ (#T : ℚ) by positivity)]
    · have hg := mul_le_mul_of_nonneg_right (le_of_not_ge hbad)
        (show 0 ≤ 8 * (#S : ℚ) * (F s)^2 by positivity)
      apply le_trans _ (le_add_of_nonneg_right (by positivity))
      linarith only [hg]

/-- At a fixed center, the two cuts keep more than half the reference
energy whenever the normalized squared deficit is at most 1/(512K). -/
theorem retained_mass {T : Finset ι} {S : Finset σ} {f : ι → σ → ℚ}
    {F : σ → ℚ} {E K : ℚ} (hT : T.Nonempty) (hS : S.Nonempty)
    (hE : 0 < E) (hK : 1 ≤ K)
    (hf : ∀ t ∈ T, ∀ s ∈ S, 0 ≤ f t s)
    (hmean : ∀ s ∈ S, ∑ t ∈ T, f t s = (#T : ℚ) * F s)
    (hrow : ∀ t ∈ T, ∑ s ∈ S, (f t s)^2 ≤ E)
    (hloss : 512 * K * (E - ∑ s ∈ S, (F s)^2) ≤ E) :
    E < 2 * ∑ s ∈ keptSums T S f F K E, (F s)^2 := by
  have hpos : 0 < K := by linarith
  have ht : 0 < (#T : ℚ) := by exact_mod_cast card_pos.mpr hT
  have hs : 0 < (#S : ℚ) := by exact_mod_cast card_pos.mpr hS
  have bound := split_bound (T := T) (S := S) (f := f) (F := F) hE.le hpos.le
  have low : 7 * E ≤ 8 * ∑ s ∈ S, (F s)^2 := by
    by_cases h : E ≤ ∑ s ∈ S, (F s)^2
    · linarith
    · nlinarith [mul_nonneg (sub_nonneg.mpr hK) (sub_nonneg.mpr (le_of_not_ge h))]
  have bad := mul_le_mul_of_nonneg_left (weighted_bad_rows hf hmean hrow)
    (show 0 ≤ 128 * K * (#S : ℚ) by positivity)
  have mul := mul_pos hs ht
  have small := mul_le_mul_of_nonneg_left hloss mul.le
  have big := mul_le_mul_of_nonneg_left low mul.le
  apply lt_of_mul_lt_mul_left _ mul.le
  linarith only [bad, small, big, bound, mul_pos mul hE]

private theorem max_mean {T : Finset ι} {g : ι → ℚ} {b : ℚ}
    (ht : T.Nonempty) (hg : ∀ t ∈ T, 0 ≤ g t) (hm : ∑ t ∈ T, g t = (#T : ℚ) * b) :
    0 ≤ b ∧ ∃ t ∈ T, b ≤ g t := by
  have hcard : 0 < (#T : ℚ) := by exact_mod_cast card_pos.mpr ht
  obtain ⟨t, hmem, htop⟩ := exists_max_image T g ht
  constructor
  · apply le_of_mul_le_mul_left _ hcard
    rw [← hm, mul_zero]
    exact sum_nonneg hg
  · refine ⟨t, hmem, ?_⟩
    apply le_of_mul_le_mul_left _ hcard
    rw [← hm, ← nsmul_eq_mul, ← sum_const]
    exact sum_le_sum htop

/-- Quantitative extraction under the numerical bounds for the pair
matrix. Here d stands for the square of the density and m for the
fine width. These inputs express the reference energy lower bound,
the row norm upper bound, and the entry fourth-power bound. -/
theorem retained_count {T : Finset ι} {S : Finset σ} {f : ι → σ → ℚ}
    {F : σ → ℚ} {E K d m : ℚ} (hT : T.Nonempty) (hm : 0 < m)
    (hS : (#S : ℚ) = 2 * m) (hE : 0 < E) (hK : 1 ≤ K)
    (hmin : d^2 * m^3 ≤ 48 * E)
    (hf : ∀ t ∈ T, ∀ s ∈ S, 0 ≤ f t s)
    (hmax : ∀ t ∈ T, ∀ s ∈ S, (f t s)^4 ≤ 3 * m * E)
    (hmean : ∀ s ∈ S, ∑ t ∈ T, f t s = (#T : ℚ) * F s)
    (hrow : ∀ t ∈ T, ∑ s ∈ S, (f t s)^2 ≤ E)
    (hloss : 512 * K * (E - ∑ s ∈ S, (F s)^2) ≤ E) :
    d * m < 24 * (#(keptSums T S f F K E) : ℚ) ∧
    ∀ s ∈ keptSums T S f F K E,
      16 * K * (#(badRows T f F s) : ℚ) ≤ (#T : ℚ) ∧
      ∀ t ∈ T, t ∉ badRows T f F s → d * m ≤ 64 * f t s := by
  have hs : S.Nonempty := card_pos.mp (by
    have hh : 0 < (#S : ℚ) := by linarith
    exact_mod_cast hh)
  have hmass := retained_mass hT hs hE hK hf hmean hrow hloss
  let U := keptSums T S f F K E
  have hu : U.Nonempty := by
    by_contra hempty
    have hem : keptSums T S f F K E = ∅ := not_nonempty_iff_eq_empty.mp hempty
    rw [hem, sum_empty] at hmass
    linarith
  constructor
  · obtain ⟨s, hmem, htop⟩ := exists_max_image U (fun s => (F s)^2) hu
    have hmem' := (mem_filter.mp hmem).1
    obtain ⟨hpos, t, ht, hle⟩ := max_mean (g := fun t => f t s) hT
      (fun t ht => hf t ht s hmem') (hmean s hmem')
    have h4 := (pow_le_pow_left₀ hpos hle 4).trans (hmax t ht s hmem')
    have bound : E < 2 * ((#U : ℚ) * (F s)^2) := by
      apply lt_of_lt_of_le hmass
      rw [← nsmul_eq_mul, ← sum_const]
      exact mul_le_mul_of_nonneg_left (sum_le_sum htop) (by norm_num)
    have bs := pow_lt_pow_left₀ bound hE.le (by decide : (2:ℕ) ≠ 0)
    have scale := mul_le_mul_of_nonneg_left h4 (show 0 ≤ 4 * (#U : ℚ)^2 by positivity)
    have eupper : E < 12 * (#U : ℚ)^2 * m := by
      apply lt_of_mul_lt_mul_right _ hE.le
      linarith only [scale, bs]
    have small : (d*m)^2 < (24 * (#U : ℚ))^2 := by
      apply lt_of_mul_lt_mul_right _ hm.le
      linarith only [hmin, eupper]
    change d * m < 24 * (#U : ℚ)
    nlinarith [show 0 ≤ (#U : ℚ) by positivity]
  · intro s hmem
    obtain ⟨hmem', hgood, hbig⟩ := mem_filter.mp hmem
    refine ⟨hgood, ?_⟩
    intro t ht hok
    have hlarge := le_of_not_gt fun h => hok (mem_filter.mpr ⟨ht, h⟩)
    obtain ⟨hpos, _⟩ := max_mean (g := fun t => f t s) hT
      (fun t ht => hf t ht s hmem') (hmean s hmem')
    have h2 := pow_le_pow_left₀ hpos hlarge 2
    rw [hS] at hbig
    have small : (d*m)^2 ≤ (64 * f t s)^2 := by
      apply le_of_mul_le_mul_right _ hm
      linarith only [hmin, hbig, mul_le_mul_of_nonneg_left h2 hm.le, hE]
    nlinarith [hf t ht s hmem']
end Midpoint
