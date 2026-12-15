import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Topology.Algebra.Order.LiminfLimsup

/-! Extract optimal finite alphabets along a sequence realizing the limsup.
The predicate need not be hereditary or effectively decidable. -/
namespace Crease.Transfer
open Filter Topology
noncomputable section

noncomputable def alphabetCount (good : Set ℝ → Prop) (N : ℕ) : ℕ := by
  classical
  exact Nat.findGreatest (fun K => ∃ a : Fin K ↪ Fin N,
    good (Set.range (fun j => ((a j).val : ℝ)))) N

noncomputable def alphabetRate (good : Set ℝ → Prop) (N : ℕ) : ℝ :=
  Real.log (alphabetCount good N) / Real.log N

noncomputable def alphabetExponent (good : Set ℝ → Prop) : ℝ :=
  limsup (alphabetRate good) atTop

variable {good : Set ℝ → Prop}

theorem alphabet_count_le (good : Set ℝ → Prop) (N : ℕ) :
    alphabetCount good N ≤ N := by
  classical
  exact Nat.findGreatest_le _

theorem alphabet_count_max {N K : ℕ} (a : Fin K ↪ Fin N)
    (ok : good (Set.range (fun j => ((a j).val : ℝ)))) : K ≤ alphabetCount good N := by
  classical
  have le : K ≤ N := by simpa using Fintype.card_le_of_injective a a.injective
  exact Nat.le_findGreatest le ⟨a,ok⟩

theorem alphabet_count_attained (single : good {0}) {N : ℕ} (pos : 0 < N) :
    1 ≤ alphabetCount good N ∧ ∃ a : Fin (alphabetCount good N) ↪ Fin N,
      good (Set.range (fun j => ((a j).val : ℝ))) := by
  classical
  let a : Fin 1 ↪ Fin N := ⟨fun _ => ⟨0,pos⟩, fun _ _ _ => Subsingleton.elim _ _⟩
  have ok : good (Set.range (fun j => ((a j).val : ℝ))) := by
    simpa only [a, Function.Embedding.coeFn_mk, Nat.cast_zero, Set.range_const] using single
  let P := fun K => ∃ b : Fin K ↪ Fin N, good (Set.range (fun j => ((b j).val : ℝ)))
  exact ⟨alphabet_count_max a ok, Nat.findGreatest_spec (P := P) pos ⟨a,ok⟩⟩

private theorem rate_bounds (single : good {0}) :
    ∀ᶠ n in atTop, 0 ≤ alphabetRate good n ∧ alphabetRate good n ≤ 1 := by
  filter_upwards [eventually_gt_atTop 1] with n hn
  have one := (alphabet_count_attained single (Nat.zero_lt_of_lt hn)).1
  have low : (1:ℝ) ≤ alphabetCount good n := Nat.one_le_cast.mpr one
  have pos := Real.log_pos (Nat.one_lt_cast.mpr hn : (1:ℝ) < n)
  exact ⟨div_nonneg (Real.log_nonneg low) pos.le,
    (div_le_one pos).mpr (Real.log_le_log (zero_lt_one.trans_le low)
      (Nat.cast_le.mpr (alphabet_count_le good n)))⟩

theorem alphabet_exponent_range (single : good {0}) :
    0 ≤ alphabetExponent good ∧ alphabetExponent good ≤ 1 := by
  have low := (rate_bounds single).mono (fun _ h => h.1)
  have high := (rate_bounds single).mono (fun _ h => h.2)
  exact ⟨le_limsup_of_frequently_le low.frequently (isBoundedUnder_of_eventually_le high),
    limsup_le_of_le (isBoundedUnder_of_eventually_ge low).isCoboundedUnder_le high⟩

/-- Widths may be arbitrarily sparse. Forcing positive rates along the
entire selected sequence leaves room for at least one bit at every step. -/
theorem alphabet_sequence (single : good {0}) (pos : 0 < alphabetExponent good) :
    ∃ K w : ℕ → ℕ, ∃ S : ∀ n, Fin (K n) ↪ ℝ,
      (∀ n, 2 ≤ K n) ∧ (∀ n, 1 ≤ w n) ∧
      (∀ n i, S n i ∈ Set.Icc (0:ℝ) ((w n:ℝ)-1)) ∧
      (∀ n i, ∃ z : ℤ, (z:ℝ) = S n i) ∧ Tendsto w atTop atTop ∧
      Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 (alphabetExponent good)) ∧
      (∀ n, good (Set.range (S n))) := by
  let D := alphabetExponent good
  have low := isBoundedUnder_of_eventually_ge ((rate_bounds single).mono (fun _ h => h.1))
  have high := isBoundedUnder_of_eventually_le ((rate_bounds single).mono (fun _ h => h.2))
  have pick (j : ℕ) : ∃ n, max 0 (D - 1 / ((j:ℝ)+1)) < alphabetRate good n ∧
      j ≤ n ∧ 1 < n := by
    have small : max 0 (D - 1 / ((j:ℝ)+1)) < D :=
      max_lt pos (sub_lt_self _ (by positivity))
    exact ((frequently_lt_of_lt_limsup low.isCoboundedUnder_le small).and_eventually
      ((eventually_ge_atTop j).and (eventually_gt_atTop 1))).exists
  choose w picked using pick
  have large : Tendsto w atTop atTop := tendsto_atTop_mono (fun j => (picked j).2.1) tendsto_id
  have hw (n) : 1 ≤ w n := (picked n).2.2.le
  let K := fun n => alphabetCount good (w n)
  choose a valid using fun n => (alphabet_count_attained single (hw n)).2
  let S (n) : Fin (K n) ↪ ℝ := ⟨fun i => (a n i).val, fun _ _ eq =>
    (a n).injective (Fin.ext (Nat.cast_injective eq))⟩
  have hk (n) : 2 ≤ K n := by
    have win : 0 < alphabetRate good (w n) := lt_of_le_of_lt (le_max_left _ _) (picked n).1
    have one : 1 ≤ K n := (alphabet_count_attained single (hw n)).1
    by_contra! small
    have eq : alphabetCount good (w n) = 1 := Nat.le_antisymm (Nat.le_of_lt_succ small) one
    simp [alphabetRate, eq] at win
  have rate : Tendsto (alphabetRate good ∘ w) atTop (𝓝 D) := by
    have lower := tendsto_one_div_add_atTop_nhds_zero_nat.const_sub D
    rw [sub_zero] at lower
    apply tendsto_order.mpr
    constructor
    · intro b hb
      filter_upwards [lower.eventually (lt_mem_nhds hb)] with j hj
      exact hj.trans (lt_of_le_of_lt (le_max_right _ _) (picked j).1)
    · intro b hb
      exact large.eventually (eventually_lt_of_limsup_lt hb high)
  exact ⟨K, w, S, hk, hw, fun n i => ⟨Nat.cast_nonneg _,
    le_sub_iff_add_le.mpr (by change ((a n i).val:ℝ) + 1 ≤ (w n:ℝ)
                              exact_mod_cast (a n i).isLt)⟩,
    fun n i => ⟨(a n i).val, Int.cast_natCast _⟩, large, rate, valid⟩

#print axioms alphabet_exponent_range
#print axioms alphabet_sequence
end
end Crease.Transfer
