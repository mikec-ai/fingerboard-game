import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Max
import Mathlib.Tactic.Ring

/-! A sparse base-p alphabet for r simultaneous readings of h symbols.
Expand a difference of two readings into place contributions first.
The least changed exponent has at most r contributions, distinguished
by the first r powers of their coordinate indices modulo p. -/
namespace Crease.Transfer
open Finset
noncomputable section

variable {p : ℕ} [Fact p.Prime] {I : Type*}

private theorem residue_unit {a : ZMod p} (ha : a ≠ 0) : IsUnit a := by
  have hp : p.Prime := Fact.out
  have nd : ¬ p ∣ a.val := Nat.not_dvd_of_pos_of_lt
    (Nat.pos_of_ne_zero ((ZMod.val_ne_zero a).mpr ha)) (ZMod.val_lt a)
  have u := (ZMod.isUnit_iff_coprime a.val p).mpr ((hp.coprime_iff_not_dvd.mpr nd).symm)
  rwa [ZMod.natCast_zmod_val] at u

/-- Eliminate a column using successive moment differences. -/
theorem distinct_power_rows (s : Finset I) (a d : I → ZMod p)
    (inj : Set.InjOn a ↑s)
    (zero : ∀ k : ℕ, k < s.card → ∑ i ∈ s, d i * a i ^ k = 0) :
    ∀ i ∈ s, d i = 0 := by
  classical
  induction s using Finset.induction_on generalizing d with
  | empty => simp
  | @insert b s hb ih =>
    rw [card_insert_of_not_mem hb] at zero
    have sol : ∀ i ∈ s, d i * (a i - a b) = 0 := by
      apply ih (fun i => d i * (a i - a b)) (inj.mono (coe_subset.mpr (subset_insert b s)))
      intro k hk
      calc
        _ = ∑ i ∈ insert b s, d i * (a i - a b) * a i ^ k := by
          rw [sum_insert hb]
          simp
        _ = (∑ i ∈ insert b s, d i * a i ^ (k+1)) -
            (∑ i ∈ insert b s, d i * a i ^ k) * a b := by
          rw [sum_mul, ← sum_sub_distrib]
          apply sum_congr rfl
          intro i _
          ring
        _ = 0 := by rw [zero _ (Nat.succ_lt_succ hk), zero _ (by omega), zero_mul, sub_zero]
    have done : ∀ i ∈ s, d i = 0 := by
      intro i hi
      have ne : a i - a b ≠ 0 := sub_ne_zero.mpr fun he =>
        hb ((inj (mem_insert_of_mem hi) (mem_insert_self _ _) he) ▸ hi)
      apply (residue_unit ne).mul_right_cancel
      rw [sol i hi, zero_mul]
    intro i hi
    rcases mem_insert.mp hi with rfl | hi
    · have z := zero 0 (Nat.zero_lt_succ _)
      rw [sum_insert hb, sum_eq_zero (fun j hj => by rw [done j hj, zero_mul])] at z
      simpa using z
    · exact done i hi

/-- Removing the common power isolates just the least exponent modulo p. -/
theorem least_power_residue (s : Finset I) (a : I → ℤ) (e : I → ℕ) (n : ℕ)
    (least : ∀ i ∈ s, n ≤ e i)
    (eq : (∑ i ∈ s, a i * (p : ℤ) ^ e i) = 0) :
    (∑ i ∈ s with e i = n, (a i : ZMod p)) = 0 := by
  have reduced : (∑ i ∈ s, a i * (p : ℤ) ^ (e i - n)) = 0 := by
    apply mul_left_cancel₀ (pow_ne_zero n (Int.natCast_ne_zero.mpr
      (Fact.out : p.Prime).ne_zero))
    rw [mul_zero, ← eq, mul_sum]
    apply sum_congr rfl
    intro i hi
    rw [mul_left_comm, ← pow_add, Nat.add_sub_of_le (least i hi)]
  have red := congrArg (fun z : ℤ => (z : ZMod p)) reduced
  simp only [Int.cast_sum, Int.cast_mul, Int.cast_pow, Int.cast_natCast,
    ZMod.natCast_self, Int.cast_zero] at red
  rw [sum_filter]
  refine Eq.trans ?_ red
  apply sum_congr rfl
  intro i hi
  have le := least i hi
  by_cases eqi : e i = n
  · simp [eqi]
  · simp [eqi, zero_pow (show e i - n ≠ 0 by omega)]

omit [Fact p.Prime] in
private theorem digit_cast_inj {a b : Fin p} (eq : (a.val : ZMod p) = b.val) : a = b := by
  apply Fin.ext
  simpa only [ZMod.val_natCast_of_lt a.isLt, ZMod.val_natCast_of_lt b.isLt]
    using congrArg ZMod.val eq

/-- The admissible positions can span arbitrarily many blocks. Each
coefficient of Xᵢ has form p^i i^k, k = 0,…,|keep|−1. -/
theorem valuation_reading {h : ℕ} (hp : h ≤ p) (keep : Finset ℕ)
    [Fintype I] (pos : I → ℕ) (distinct : Function.Injective pos)
    (valid : ∀ j, pos j % h ∈ keep) (x y : Fin h → I → Fin p)
    (readings : ∀ k : ℕ, k < keep.card →
      (∑ i : Fin h, (p : ℤ)^i.val * (i.val : ℤ)^k *
        (∑ j, (x i j).val * (p : ℤ)^pos j)) =
      (∑ i : Fin h, (p : ℤ)^i.val * (i.val : ℤ)^k *
        (∑ j, (y i j).val * (p : ℤ)^pos j))) :
    x = y := by
  classical
  let e (z : Fin h × I) := z.1.val + pos z.2
  let d (z : Fin h × I) : ℤ := (x z.1 z.2).val - (y z.1 z.2).val
  let s := (univ : Finset (Fin h × I)).filter (fun z => d z ≠ 0)
  have vanished (k : ℕ) (hk : k < keep.card) :
      ∑ z ∈ s, (d z * (z.1.val : ℤ)^k) * (p : ℤ)^(e z) = 0 := by
    refine Eq.trans (sum_subset (subset_univ s) ?_) ?_
    · intro z hz hn
      have zd : d z = 0 := by simpa [s] using hn
      rw [zd, zero_mul, zero_mul]
    · rw [Fintype.sum_prod_type, ← sub_eq_zero.mpr (readings k hk), ← sum_sub_distrib]
      apply sum_congr rfl
      intro i _
      rw [mul_sum, mul_sum, ← sum_sub_distrib]
      apply sum_congr rfl
      intro j _
      simp only [e, d, pow_add]
      ring
  funext i j
  by_contra ne
  have nz : d (i,j) ≠ 0 := by
    simp only [d, ne_eq, sub_eq_zero, Int.natCast_inj]
    exact fun eq => ne (Fin.ext eq)
  obtain ⟨w, hw, first⟩ := exists_min_image s e ⟨(i,j), mem_filter.mpr ⟨mem_univ _,nz⟩⟩
  let t := s.filter (fun z => e z = e w)
  have level : ∀ z ∈ t, z.1.val + pos z.2 = e w :=
    fun _ hz => (mem_filter.mp hz).2
  have separate : ∀ z ∈ t, ∀ u ∈ t, z.1.val = u.1.val → z = u := by
    intro z hz u hu eq
    have a := level z hz
    have b := level u hu
    exact Prod.ext (Fin.ext eq) (distinct (by omega))
  have cap : t.card ≤ keep.card := by
    apply card_le_card_of_injOn (fun z : Fin h × I => pos z.2 % h) (fun z _ => valid z.2)
    intro z hz u hu eq
    apply separate z hz u hu
    have a : z.1.val + pos z.2 = u.1.val + pos u.2 := (level z hz).trans (level u hu).symm
    have m : pos z.2 ≡ pos u.2 [MOD h] := eq
    have b : z.1.val + pos z.2 ≡ u.1.val + pos z.2 [MOD h] := by
      rw [a]
      exact (m.symm.add_left _)
    exact (Nat.ModEq.add_right_cancel' _ b).eq_of_lt_of_lt z.1.isLt u.1.isLt
  have inj : Set.InjOn (fun z : Fin h × I => (z.1.val : ZMod p)) ↑t := by
    intro z hz u hu eq
    apply separate z hz u hu
    simpa only [ZMod.val_natCast_of_lt (z.1.isLt.trans_le hp),
      ZMod.val_natCast_of_lt (u.1.isLt.trans_le hp)] using congrArg ZMod.val eq
  have rows (k : ℕ) (hk : k < t.card) :
      ∑ z ∈ t, (d z : ZMod p) * (z.1.val : ZMod p)^k = 0 := by
    have zero := least_power_residue (p := p) s _ e (e w) first (vanished k (hk.trans_le cap))
    simpa only [Int.cast_mul, Int.cast_pow, Int.cast_natCast, t] using zero
  have z := distinct_power_rows t _ (fun u => (d u : ZMod p)) inj rows w
    (mem_filter.mpr ⟨hw,rfl⟩)
  simp only [d, Int.cast_sub, Int.cast_natCast, sub_eq_zero] at z
  have eq := digit_cast_inj z
  exact (mem_filter.mp hw).2 (by simp [d, eq])

#print axioms valuation_reading
end
end Crease.Transfer
