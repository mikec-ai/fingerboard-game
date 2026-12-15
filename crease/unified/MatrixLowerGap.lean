import MatrixTransfer

/-! Two prefix estimates. The first distinct fresh indices produce a
gap in the geometric image. Ordinary mixed-radix digits give the reverse
bound in the source interval. -/
namespace Crease.Transfer
open Finset
noncomputable section

variable {K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {U : ShiftTable K} {C : ℝ} {N : ℕ → ℝ}

theorem bit_first_gap (code : TagCode S b) (h : BitBounds C N S U)
    (integral : ∀ n i, ∃ z : ℤ, (z:ℝ) = S n i)
    (a a' : BitPath K) {n : ℕ} (same : ∀ i < n, a i = a' i) (diff : a n ≠ a' n) :
    1 / radixLevel (fun i => C * N i) (n+1) ≤ |bitPoint C N b U a - bitPoint C N b U a'| := by
  let M := fun i => C * N i
  have shift (i) (hi : i ≤ n) : (∑ j ∈ range i, U i j (a j) / (i : ℝ)) =
      ∑ j ∈ range i, U i j (a' j) / (i : ℝ) := by
    refine sum_congr rfl fun j hj => ?_
    rw [same j (lt_of_lt_of_le (mem_range.mp hj) hi)]
  have eq : (∑ i ∈ range n, radixTerm M (bitDigit C b U a) i) =
      ∑ i ∈ range n, radixTerm M (bitDigit C b U a') i := by
    apply sum_congr rfl
    intro i hi
    have hi' := mem_range.mp hi
    rw [radixTerm, radixTerm, bitDigit, bitDigit, shift i hi'.le,
      code.causal i a a' (fun j hj => same j (lt_of_le_of_lt hj hi'))]
  have sep : 2 ≤ |bitDigit C b U a n - bitDigit C b U a' n| := by
    obtain ⟨i, hi⟩ := code.digit n a
    obtain ⟨i', hi'⟩ := code.digit n a'
    obtain ⟨z, hz⟩ := integral n i
    obtain ⟨z', hz'⟩ := integral n i'
    have ne : z ≠ z' := fun e => diff (code.fresh _ _ _
      ((hz.trans hi).symm.trans ((congrArg Int.cast e).trans (hz'.trans hi'))))
    have low : (1:ℝ) ≤ |(z:ℝ) - z'| := by exact_mod_cast Int.one_le_abs (sub_ne_zero.mpr ne)
    rw [hz, hi, hz', hi'] at low
    rw [bitDigit, bitDigit, shift n le_rfl, add_sub_add_right_eq_sub, ← mul_sub, abs_mul]
    exact h.pad.trans ((le_abs_self C).trans (le_mul_of_one_le_right (abs_nonneg _) low))
  have pos := radix_pos h.base (n+1)
  have gap : 2 / radixLevel M (n+1) ≤ |radixTerm M (bitDigit C b U a) n -
      radixTerm M (bitDigit C b U a') n| := by
    rw [radixTerm, radixTerm, ← sub_div, abs_div, abs_of_pos pos]
    exact div_le_div_of_nonneg_right sep pos.le
  have ca := radix_cylinder h.base (digit_bound code h a) (n+1)
  have cb := radix_cylinder h.base (digit_bound code h a') (n+1)
  rw [sum_range_succ, eq] at ca
  rw [sum_range_succ] at cb
  unfold bitPoint
  have two : 2 / radixLevel M (n+1) = 1 / radixLevel M (n+1) + 1 / radixLevel M (n+1) := by ring
  rw [two, le_abs] at gap
  rw [le_abs]
  rcases gap with le|le
  · left; linarith only [le, ca.1, cb.2]
  · right; linarith only [le, cb.1, ca.2]

abbrev SourcePoint := Set.Ico (0:ℝ) 1

noncomputable def population (K : ℕ → ℕ) (n : ℕ) : ℝ := ((∏ i ∈ range n, K i / 2 : ℕ) : ℝ)

theorem population_pos (hk : ∀ j, 2 ≤ K j) (n : ℕ) : 0 < population K n :=
  Nat.cast_pos.mpr (prod_pos fun i _ => Nat.div_pos (hk i) (by decide))

noncomputable def sourceDigits (hk : ∀ j, 2 ≤ K j) (x : SourcePoint) : BitPath K :=
  fun i => ⟨⌊(x:ℝ) * population K (i+1)⌋₊ % (K i / 2),
    Nat.mod_lt _ (Nat.div_pos (hk i) (by decide))⟩

theorem source_close (hk : ∀ j, 2 ≤ K j) (x y : SourcePoint) (n : ℕ)
    (same : ∀ i < n, sourceDigits hk x i = sourceDigits hk y i) :
    |(x:ℝ) - y| ≤ 1 / population K n := by
  have eq : ⌊(x:ℝ) * population K n⌋₊ = ⌊(y:ℝ) * population K n⌋₊ := by
    induction n with
    | zero => simp [population, Nat.floor_eq_zero.mpr x.2.2, Nat.floor_eq_zero.mpr y.2.2]
    | succ n ih =>
      have div (z : SourcePoint) : ⌊(z:ℝ) * population K (n+1)⌋₊ / (K n / 2) =
          ⌊(z:ℝ) * population K n⌋₊ := by
        rw [← Nat.floor_div_natCast, population, prod_range_succ, Nat.cast_mul, ← mul_assoc,
          mul_div_cancel_right₀ _ (Nat.cast_ne_zero.mpr (Nat.div_pos (hk n) (by decide)).ne')]
        rfl
      rw [← Nat.mod_add_div ⌊(x:ℝ) * population K (n+1)⌋₊ (K n / 2),
          ← Nat.mod_add_div ⌊(y:ℝ) * population K (n+1)⌋₊ (K n / 2), div x, div y,
          ih (fun i hi => same i (Nat.lt_succ_of_lt hi))]
      exact congrArg (fun k => k + _) (congrArg Fin.val (same n (Nat.lt_succ_self n)))
  have pos := population_pos hk n
  have lx := Nat.floor_le (mul_nonneg x.2.1 pos.le)
  have ly := Nat.floor_le (mul_nonneg y.2.1 pos.le)
  have ux := Nat.lt_floor_add_one ((x:ℝ) * population K n)
  have uy := Nat.lt_floor_add_one ((y:ℝ) * population K n)
  rw [eq] at lx ux
  rw [le_div_iff₀ pos, ← abs_of_pos pos, ← abs_mul, sub_mul, abs_le]
  constructor <;> linarith only [lx, ly, ux, uy]

end
end Crease.Transfer
