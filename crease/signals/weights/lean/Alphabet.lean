import Sphere
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Interval

/-!
For a finite set of arbitrary real generators, use the *distinct evaluated*
monomials as indices. Multiplication by a nonzero generator is injective
on these values. No estimate for a Diophantine approximation is needed.
-/

namespace Weights
open Finset
noncomputable section

def monomials (T : Finset ℝ) (k : ℕ) : Finset ℝ :=
  univ.image fun e : ↥T → Fin (k+1) => ∏ t : ↥T, t.val ^ (e t).val

theorem monomials_card (T : Finset ℝ) (k : ℕ) :
    (monomials T k).card ≤ (k+1)^T.card := by
  unfold monomials
  refine card_image_le.trans ?_
  simp [Fintype.card_fun]

theorem one_monomial (T : Finset ℝ) (k : ℕ) : (1:ℝ) ∈ monomials T k := by
  exact mem_image.mpr ⟨fun _ => 0, mem_univ _, by simp⟩

theorem next_monomial {T : Finset ℝ} {k : ℕ} {x t : ℝ}
    (hx : x ∈ monomials T k) (ht : t = 1 ∨ t ∈ T) :
    t * x ∈ monomials T (k+1) := by
  obtain ⟨e, _, rfl⟩ := mem_image.mp hx
  rcases ht with rfl | ht
  · refine mem_image.mpr ⟨fun i => (e i).castSucc, mem_univ _, ?_⟩
    simp
  · let a : ↥T := ⟨t, ht⟩
    let g : ↥T → Fin (k+1+1) := fun i =>
      if i = a then (e i).succ else (e i).castSucc
    refine mem_image.mpr ⟨g, mem_univ _, ?_⟩
    calc
      _ = ∏ i : ↥T, (if i = a then i.val else 1) * i.val ^ (e i).val := by
        apply prod_congr rfl
        intro i _
        by_cases h : i = a <;> simp [g, h, pow_succ', a]
      _ = _ := by rw [prod_mul_distrib, prod_ite_eq']; simp [a]

def coeffBox (S : Finset ℝ) (r : ℕ) : Finset ℝ :=
  univ.image fun c : ↥S → ↥(Icc (-(r:ℤ)) (r:ℤ)) =>
    ∑ x : ↥S, ((c x).val : ℝ) * x.val

theorem coeffBox_mem {S : Finset ℝ} {r : ℕ} {x : ℝ} :
    x ∈ coeffBox S r ↔ ∃ d : ℝ → ℤ, (∀ y, |d y| ≤ (r:ℤ)) ∧
      x = ∑ y ∈ S, (d y : ℝ) * y := by
  constructor
  · intro hx
    obtain ⟨c, _, rfl⟩ := mem_image.mp hx
    let d (y : ℝ) : ℤ := if h : y ∈ S then (c ⟨y,h⟩).val else 0
    refine ⟨d, ?_, ?_⟩
    · intro y
      by_cases h : y ∈ S
      · simpa [d, h] using (abs_le.mpr (mem_Icc.mp (c ⟨y,h⟩).property))
      · simp [d, h]
    · rw [sum_subtype (p := fun y => y ∈ S) (F := inferInstanceAs (Fintype ↥S)) S (fun _ => Iff.rfl)]
      simp [d]
  · rintro ⟨d, hd, rfl⟩
    refine mem_image.mpr ⟨fun y => ⟨d y.val, mem_Icc.mpr (abs_le.mp (hd _))⟩,
      mem_univ _, ?_⟩
    rw [sum_subtype (p := fun y => y ∈ S) (F := inferInstanceAs (Fintype ↥S)) S (fun _ => Iff.rfl)]

theorem coeffBox_card (S : Finset ℝ) (r : ℕ) :
    (coeffBox S r).card ≤ (2*r+1)^S.card := by
  unfold coeffBox
  refine card_image_le.trans ?_
  rw [card_univ, Fintype.card_fun, Fintype.card_coe, Fintype.card_coe, Int.card_Icc]
  have h : ((r:ℤ) + 1 - -(r:ℤ)).toNat = 2*r+1 := by omega
  rw [h]

def alphabet (T : Finset ℝ) (k0 k : ℕ) := coeffBox (monomials T k) ((k0+2)^k)

theorem alphabet_card (T : Finset ℝ) (k0 k : ℕ) :
    (alphabet T k0 k).card ≤ (2*(k0+2)^k+1)^((k+1)^T.card) :=
  (coeffBox_card _ _).trans (Nat.pow_le_pow_right (Nat.succ_pos _) (monomials_card _ _))

theorem alphabet_zero (T : Finset ℝ) (k0 k : ℕ) : (0:ℝ) ∈ alphabet T k0 k :=
  coeffBox_mem.mpr ⟨fun _ => 0, fun _ => by rw [abs_zero]; exact Int.natCast_nonneg _, by simp⟩

theorem alphabet_one (T : Finset ℝ) (k0 k : ℕ) : (1:ℝ) ∈ alphabet T k0 k := by
  refine coeffBox_mem.mpr ⟨fun y => if y = 1 then 1 else 0, ?_, ?_⟩
  · intro y
    have h : 1 ≤ (k0+2)^k := one_le_pow₀ (by omega : 1 ≤ k0+2)
    by_cases hy : y = 1 <;> simp only [hy, if_true, if_false, abs_one, abs_zero] <;> omega
  · simp [ite_mul, one_monomial]

theorem alphabet_large (T : Finset ℝ) (k0 k : ℕ) : 2 ≤ (alphabet T k0 k).card := by
  have h : ({0,1} : Finset ℝ) ⊆ alphabet T k0 k := by
    intro y hy
    simp only [mem_insert, mem_singleton] at hy
    rcases hy with rfl | rfl
    · exact alphabet_zero _ _ _
    · exact alphabet_one _ _ _
  simpa using card_le_card h

/-- Rewrite a scaled old word using the next set of monomials without
increasing the maximum absolute coefficient. -/
theorem scale_level {T : Finset ℝ} {k r : ℕ} {x t : ℝ}
    (hx : x ∈ coeffBox (monomials T k) r) (ht : t = 1 ∨ t ∈ T) (hn : t ≠ 0) :
    t * x ∈ coeffBox (monomials T (k+1)) r := by
  obtain ⟨c, hc, rfl⟩ := coeffBox_mem.mp hx
  let S := monomials T k
  let U := S.image fun y => t * y
  let d := fun y => if y ∈ U then c (y/t) else 0
  have hu : U ⊆ monomials T (k+1) := by
    intro y hy
    obtain ⟨z, hz, rfl⟩ := mem_image.mp hy
    exact next_monomial hz ht
  refine coeffBox_mem.mpr ⟨d, ?_, ?_⟩
  · intro y
    by_cases h : y ∈ U
    · simpa only [d, if_pos h] using hc (y/t)
    · simp [d, h]
  · rw [← sum_subset hu (f := fun y => (d y : ℝ)*y)
      (by intro y _ h; simp [d, h]), mul_sum]
    unfold U
    rw [sum_image (fun _ _ _ _ h => mul_right_injective₀ hn h)]
    apply sum_congr rfl
    intro y hy
    have h : t*y ∈ U := mem_image.mpr ⟨y, hy, rfl⟩
    simp only [d, if_pos h, mul_div_cancel_left₀ _ hn]
    ring

theorem alphabet_err_aux {T : Finset ℝ} {k0 k : ℕ} {ι : Type} [Fintype ι]
    (t : ι → ℝ) (ht : ∀ i, t i = 1 ∨ t i ∈ T) (hn : ∀ i, t i ≠ 0)
    (hc : Fintype.card ι ≤ k0+1)
    {z : ℝ} {x : ι → ℝ} (hz : z ∈ alphabet T k0 k) (hx : ∀ i, x i ∈ alphabet T k0 k) :
    err t z x ∈ alphabet T k0 (k+1) := by
  let r := (k0+2)^k
  let S := monomials T (k+1)
  have hz' : z ∈ coeffBox S r := by
    simpa using scale_level hz (Or.inl rfl) one_ne_zero
  obtain ⟨d, hd, he⟩ := coeffBox_mem.mp hz'
  have aux (i : ι) := coeffBox_mem.mp (scale_level (hx i) (ht i) (hn i))
  choose c hbd hco using aux
  refine coeffBox_mem.mpr ⟨fun y => d y - ∑ i, c i y, ?_, ?_⟩
  · intro y
    have hcard : (Fintype.card ι : ℤ) ≤ ((k0+1 : ℕ) : ℤ) := by exact_mod_cast hc
    calc
      _ ≤ |d y| + |∑ i, c i y| := abs_sub _ _
      _ ≤ (r:ℤ) + ∑ i, |c i y| := add_le_add (hd y) (abs_sum_le_sum_abs _ _)
      _ ≤ (r:ℤ) + ∑ _ : ι, (r:ℤ) := add_le_add le_rfl (sum_le_sum fun i _ => hbd i y)
      _ = (r:ℤ) + Fintype.card ι * (r:ℤ) := by rw [sum_const, nsmul_eq_mul, card_univ]
      _ ≤ (r:ℤ) + ((k0+1 : ℕ):ℤ) * (r:ℤ) :=
        add_le_add le_rfl (mul_le_mul_of_nonneg_right hcard (Int.natCast_nonneg _))
      _ = _ := by rw [pow_succ, Int.natCast_mul]; unfold r; push_cast; ring
  · unfold err
    rw [he]
    simp_rw [hco, Int.cast_sub, Int.cast_sum, sub_mul, sum_mul, sum_sub_distrib]
    rw [sum_comm]

theorem alphabet_err {T : Finset ℝ} {k0 k : ℕ} {ι : Type} [Fintype ι]
    (t : ι → ℝ) (ht : ∀ i, t i ∈ T) (hn : ∀ i, t i ≠ 0)
    (hc : Fintype.card ι ≤ k0)
    {z : ℝ} {x : ι → ℝ} (hz : z ∈ alphabet T k0 k) (hx : ∀ i, x i ∈ alphabet T k0 k) :
    err t z x ∈ alphabet T k0 (k+1) :=
  alphabet_err_aux t (fun i => Or.inr (ht i)) hn (Nat.le_succ_of_le hc) hz hx

theorem alphabet_sub {T : Finset ℝ} {k0 k : ℕ} {x y : ℝ}
    (hx : x ∈ alphabet T k0 k) (hy : y ∈ alphabet T k0 k) :
    x - y ∈ alphabet T k0 (k+1) := by
  simpa [err] using alphabet_err_aux (fun _ : Unit => (1:ℝ))
    (fun _ => Or.inl rfl) (fun _ => one_ne_zero) (by simp) hx (x := fun _ => y) (fun _ => hy)

end
end Weights

#print axioms Weights.monomials_card
#print axioms Weights.one_monomial
#print axioms Weights.next_monomial
#print axioms Weights.coeffBox_mem
#print axioms Weights.coeffBox_card
#print axioms Weights.alphabet_card
#print axioms Weights.alphabet_zero
#print axioms Weights.alphabet_one
#print axioms Weights.alphabet_large
#print axioms Weights.scale_level
#print axioms Weights.alphabet_err_aux
#print axioms Weights.alphabet_err
#print axioms Weights.alphabet_sub
