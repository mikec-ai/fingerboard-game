import MatrixSeries
import TagBit

/-! The concrete one-bit realization. The same causal code works for all
systems with a common margin and unit gaps, and all translation tables. -/
namespace Crease.Transfer
open Finset
noncomputable section

abbrev BitPath (K : ℕ → ℕ) := (i : ℕ) → Fin (K i / 2)
abbrev ShiftTable (K : ℕ → ℕ) := ℕ → (i : ℕ) → Fin (K i / 2) → ℝ

variable {K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {U : ShiftTable K} {C : ℝ} {N : ℕ → ℝ}

/-- A later symbol need only distinguish paths matching one specified
prefix from all other paths. It need not store that entire prefix. -/
structure TagCode (S : ∀ n, Fin (K n) ↪ ℝ) (b : ℕ → BitPath K → ℝ) : Prop where
  digit : ∀ n a, b n a ∈ Set.range (S n)
  fresh : ∀ n a a', b n a = b n a' → a n = a' n
  causal : ∀ n a a', (∀ i ≤ n, a i = a' i) → b n a = b n a'
  isolate : ∀ v, ∀ k : ℕ, ∃ n, ∀ a, b n a = b n v → ∀ i < k, a i = v i

theorem exists_code (S : ∀ n, Fin (K n) ↪ ℝ) : ∃ b, TagCode S b := by
  obtain ⟨symbol, now, past, tests⟩ := one_bit_tags K
  refine ⟨fun j a => S j (symbol j a), fun j a => ⟨symbol j a, rfl⟩,
    fun j a a' e => now j a a' ((S j).injective e),
    fun j a a' h => congrArg (S j) (past j a a' h), ?_⟩
  intro v k
  obtain ⟨j, _, read, test⟩ := tests k v
  refine ⟨j, fun a e => (test a).mp ?_⟩
  rw [(S j).injective e]
  exact (test v).mpr fun _ _ => rfl

noncomputable def bitDigit (C : ℝ) (b : ℕ → BitPath K → ℝ) (U : ShiftTable K)
    (a : BitPath K) (n : ℕ) : ℝ :=
  C * b n a + ∑ i ∈ range n, U n i (a i) / (n : ℝ)

noncomputable def bitPoint (C : ℝ) (N : ℕ → ℝ) (b : ℕ → BitPath K → ℝ) (U : ShiftTable K)
    (a : BitPath K) : ℝ :=
  radixPoint (fun i => C * N i) (bitDigit C b U a)

/-- Ranges of the alphabet entries, padding and shifts, independent
of all matrix assumptions. -/
structure BitBounds (C : ℝ) (N : ℕ → ℝ) (S : ∀ n, Fin (K n) ↪ ℝ)
    (U : ShiftTable K) : Prop where
  pad : 2 ≤ C
  width : ∀ n, 1 ≤ N n
  letter : ∀ n i, S n i ∈ Set.Icc (0 : ℝ) (N n - 1)
  table : ∀ n i, i < n → ∀ v, U n i v ∈ Set.Icc (0 : ℝ) 1

theorem BitBounds.base (h : BitBounds C N S U) (n : ℕ) : 0 < C * N n :=
  mul_pos (lt_of_lt_of_le (by norm_num) h.pad) (lt_of_lt_of_le zero_lt_one (h.width n))

theorem digit_bound (code : TagCode S b) (h : BitBounds C N S U) (a : BitPath K) (n : ℕ) :
    0 ≤ bitDigit C b U a n ∧ bitDigit C b U a n ≤ C * N n - 1 := by
  obtain ⟨v,hv⟩ := code.digit n a
  have hb : b n a ∈ Set.Icc (0 : ℝ) (N n - 1) := hv ▸ h.letter n v
  have cp : 0 ≤ C := le_trans (by norm_num) h.pad
  have avg : (∑ i ∈ range n, U n i (a i) / (n : ℝ)) ≤ 1 := by
    by_cases z : n = 0
    · simp [z]
    calc
      _ ≤ ∑ _i ∈ range n, 1 / (n : ℝ) :=
        sum_le_sum fun i hi => div_le_div_of_nonneg_right
          (h.table n i (mem_range.mp hi) (a i)).2 (Nat.cast_nonneg n)
      _ = 1 := by
        rw [sum_const, card_range, nsmul_eq_mul, mul_div_cancel₀ 1 (Nat.cast_ne_zero.mpr z)]
  refine ⟨add_nonneg (mul_nonneg cp hb.1)
    (sum_nonneg fun i hi => div_nonneg (h.table n i (mem_range.mp hi) (a i)).1
      (Nat.cast_nonneg n)), ?_⟩
  have bound := add_le_add (mul_le_mul_of_nonneg_left hb.2 cp) avg
  unfold bitDigit
  linarith only [bound, h.pad]

theorem bit_summable (code : TagCode S b) (h : BitBounds C N S U) (a : BitPath K) :
    Summable (radixTerm (fun i => C * N i) (bitDigit C b U a)) :=
  radix_summable h.base (digit_bound code h a)

theorem bit_unit (code : TagCode S b) (h : BitBounds C N S U) :
    Set.range (bitPoint C N b U) ⊆ Set.Icc (0 : ℝ) 1 := by
  rintro _ ⟨a, rfl⟩
  simpa [bitPoint, radixLevel] using radix_cylinder h.base (digit_bound code h a) 0

theorem bit_diameter (code : TagCode S b) (h : BitBounds C N S U)
    (a a' : BitPath K) {n : ℕ} (same : ∀ i < n, a i = a' i) :
    |bitPoint C N b U a - bitPoint C N b U a'| ≤ 1 / radixLevel (fun i => C * N i) n := by
  let M := fun i => C * N i
  have eq : (∑ i ∈ range n, radixTerm M (bitDigit C b U a) i) =
      ∑ i ∈ range n, radixTerm M (bitDigit C b U a') i := by
    apply sum_congr rfl
    intro i hi
    have hi' := mem_range.mp hi
    have tag := code.causal i a a' fun j hj => same j (lt_of_le_of_lt hj hi')
    rw [radixTerm, radixTerm, bitDigit, bitDigit, tag]
    have shift : (∑ j ∈ range i, U i j (a j) / (i : ℝ)) =
        ∑ j ∈ range i, U i j (a' j) / (i : ℝ) := by
      refine sum_congr rfl fun j hj => ?_
      rw [same j (lt_trans (mem_range.mp hj) hi')]
    rw [shift]
  have ca := radix_cylinder h.base (digit_bound code h a) n
  have cb := radix_cylinder h.base (digit_bound code h a') n
  unfold bitPoint
  rw [abs_sub_le_iff]
  constructor <;> linarith only [ca.1, ca.2, cb.1, cb.2, eq]

/-- Every real matrix passing the finite alphabet tests has only
balanced solutions in the actual image of the infinite series. -/
theorem one_bit_transfer {R I : Type*} [Fintype I] {A : R → I → ℝ}
    (code : TagCode S b) (h : BitBounds C N S U) (margin : ∀ r, (∑ p, |A r p|) < C)
    (gap : ∀ n, UnitGap A (Set.range (S n))) :
    OnlyBalanced A (Set.range (bitPoint C N b U)) := by
  let M := fun i => C * N i
  let X := fun n a => radixTail M (bitDigit C b U a) n
  have start : X 0 = bitPoint C N b U := funext fun _ => radix_start _ _
  rw [← start]
  exact tagged_recovery b code.fresh code.isolate code.digit gap margin M
    (fun n i v => U n i v / (n : ℝ)) X
    (fun n a => radix_box h.base (digit_bound code h a) n)
    (fun n a => radix_step h.base (bitDigit C b U a) n)

#print axioms exists_code
#print axioms bit_diameter
#print axioms one_bit_transfer
end
end Crease.Transfer
