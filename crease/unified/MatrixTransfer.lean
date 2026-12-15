import MatrixDimension

/-! An arithmetic family is fixed before the tables and matrices. A
first-disagreement argument gives injectivity for integral symbols. -/
namespace Crease.Transfer
open Finset Filter Topology
noncomputable section

variable {K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {U : ShiftTable K} {C : ℝ} {N : ℕ → ℝ}

private theorem scaled_tail_unit (code : TagCode S b) (h : BitBounds C N S U)
    (a : BitPath K) (n : ℕ) :
    radixTail (fun i => C * N i) (bitDigit C b U a) n ∈ Set.Icc (0:ℝ) 1 :=
  ⟨mul_nonneg (radix_pos h.base n).le
    (sub_nonneg.mpr (radix_cylinder h.base (digit_bound code h a) n).1),
    (le_abs_self _).trans (radix_box h.base (digit_bound code h a) n)⟩

/-- Equality of points forces equality of every fresh choice. At the
first disagreement the shifts coincide, the scaled digit gap is at least
two, and the remaining tails can compensate by at most one. -/
theorem bit_injective (code : TagCode S b) (h : BitBounds C N S U)
    (integral : ∀ n i, ∃ z : ℤ, (z:ℝ) = S n i) :
    Function.Injective (bitPoint C N b U) := by
  intro a a' eq
  let M := fun i => C * N i
  let X := fun a n => radixTail M (bitDigit C b U a) n
  have inv (n : ℕ) : (∀ i < n, a i = a' i) ∧ X a n = X a' n := by
    induction n with
    | zero =>
      refine ⟨by simp, ?_⟩
      unfold X
      rw [radix_start, radix_start]
      exact eq
    | succ n ih =>
      have shift : (∑ i ∈ range n, U n i (a i) / (n:ℝ)) =
          ∑ i ∈ range n, U n i (a' i) / (n:ℝ) := by
        refine sum_congr rfl fun i hi => ?_
        rw [ih.1 i (mem_range.mp hi)]
      have differ : C * b n a + X a (n+1) = C * b n a' + X a' (n+1) := by
        have e := congrArg (fun x => M n * x) ih.2
        change M n * radixTail M (bitDigit C b U a) n =
          M n * radixTail M (bitDigit C b U a') n at e
        rw [radix_step h.base, radix_step h.base, bitDigit, bitDigit, shift] at e
        exact add_right_cancel (by rwa [add_right_comm, add_right_comm (C * b n a')] at e)
      have same : b n a = b n a' := by
        obtain ⟨i,hi⟩ := code.digit n a
        obtain ⟨i',hi'⟩ := code.digit n a'
        obtain ⟨z,hz⟩ := integral n i
        obtain ⟨z',hz'⟩ := integral n i'
        have za := hz.trans hi
        have zb := hz'.trans hi'
        rw [← za, ← zb]
        apply congrArg
        by_contra ne
        have low : (1:ℝ) ≤ |(z:ℝ) - z'| := by exact_mod_cast Int.one_le_abs (sub_ne_zero.mpr ne)
        have cp := lt_of_lt_of_le (by norm_num : (0:ℝ) < 2) h.pad
        have large := h.pad.trans (le_mul_of_one_le_right cp.le low)
        rw [za, zb, ← abs_of_pos cp, ← abs_mul, mul_sub,
          show C * b n a - C * b n a' = X a' (n+1) - X a (n+1) by linarith only [differ]] at large
        have ha : X a (n+1) ∈ Set.Icc (0:ℝ) 1 := scaled_tail_unit code h a (n+1)
        have hb : X a' (n+1) ∈ Set.Icc (0:ℝ) 1 := scaled_tail_unit code h a' (n+1)
        have small : |X a' (n+1) - X a (n+1)| ≤ 1 :=
          abs_sub_le_iff.mpr ⟨sub_le_self _ ha.1 |>.trans hb.2,
            sub_le_self _ hb.1 |>.trans ha.2⟩
        exact (not_le_of_gt (by norm_num : (1:ℝ) < 2)) (large.trans small)
      rw [same] at differ
      refine ⟨?_, add_left_cancel differ⟩
      intro i hi
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt | rfl
      · exact ih.1 _ lt
      · exact code.fresh _ _ _ same
  exact funext fun i => (inv (i+1)).1 i i.lt_succ_self

/-- The same tagged alphabet works for every bounded table. For each
table the compact carrier works for all matrices passing all finite tests.
This is the deterministic part only. No Fourier assertion is assumed. -/
theorem deterministic_transfer {w : ℕ → ℕ} {c : ℕ} {D : ℝ}
    (S : ∀ n, Fin (K n) ↪ ℝ) (hk : ∀ j, 2 ≤ K j)
    (hc : 2 ≤ c) (hw : ∀ j, 1 ≤ w j)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) ((w n:ℝ) - 1))
    (large : Tendsto w atTop atTop)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 D)) :
    ∃ b, TagCode S b ∧ ∀ U : ShiftTable K,
      (∀ n i, i < n → ∀ v, U n i v ∈ Set.Icc (0:ℝ) 1) →
      let X := bitPoint c (fun j => w j) b U
      (∀ a, Summable (radixTerm (fun i => (c:ℝ) * w i) (bitDigit c b U a))) ∧
      Continuous X ∧ ((∀ n i, ∃ z : ℤ, (z:ℝ) = S n i) → Function.Injective X) ∧
      (Set.range X).Nonempty ∧ Set.range X ⊆ Set.Icc (0:ℝ) 1 ∧ IsCompact (Set.range X) ∧
      dimH (Set.range X) ≤ ENNReal.ofReal D ∧
      ∀ {R I : Type} [Fintype I] (A : R → I → ℝ), (∀ r, (∑ p, |A r p|) < c) →
        (∀ n, UnitGap A (Set.range (S n))) → OnlyBalanced A (Set.range X) := by
  obtain ⟨b, code⟩ := exists_code S
  refine ⟨b, code, ?_⟩
  intro U table
  have h : BitBounds c (fun j => w j) S U :=
    ⟨by exact_mod_cast hc, fun j => by exact_mod_cast hw j, letters, table⟩
  let a : BitPath K := fun j => ⟨0, Nat.div_pos (hk j) (by decide)⟩
  exact ⟨bit_summable code h, bit_continuous code h, bit_injective code h,
    ⟨_, Set.mem_range_self a⟩, bit_unit code h, bit_compact code h,
    bit_dimension code h hk large rate, fun _ => one_bit_transfer code h⟩

#print axioms bit_injective
#print axioms deterministic_transfer
end
end Crease.Transfer
