import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Prod
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Tactic.Linarith

/-!
An incidence estimate for the off-difference quadruples in Erdős 241,
step R3.H4.R1.H2.  This file proves a finite bound, independent of the
asymptotic conclusion in that step.
-/

namespace SidonDrift
open Finset

variable {α : Type*} {R : Finset α} {B : Finset ℕ} {N K : ℕ} {t : ℤ}

/-- A slot of each row carries a letter of B, each letter at most K times. -/
def Slot (R : Finset α) (B : Finset ℕ) (K : ℕ) (s : α → ℕ) : Prop :=
  (∀ q ∈ R, s q ∈ B) ∧ ∀ x ∈ B, (R.filter fun q => s q = x).card ≤ K

theorem Slot.weighted {s : α → ℕ} (hs : Slot R B K s)
    (w : ℕ → ℤ) (hw : ∀ x ∈ B, 0 ≤ w x) :
    (∑ q ∈ R, w (s q)) ≤ K * ∑ x ∈ B, w x := by
  rw [← sum_fiberwise_of_maps_to' hs.1 w, mul_sum]
  refine sum_le_sum fun x hx => ?_
  rw [sum_const, nsmul_eq_mul]
  exact mul_le_mul_of_nonneg_right (Int.ofNat_le.mpr (hs.2 x hx)) (hw x hx)

/-- Bound the total in a slot from both ends of the interval. -/
theorem Slot.bounds {s : α → ℕ} (hs : Slot R B K s)
    (hB : B ⊆ Icc 0 N) :
    (∑ q ∈ R, (s q : ℤ)) ≤ K * (∑ x ∈ B, (x : ℤ)) ∧
    (R.card : ℤ) * N - (∑ q ∈ R, (s q : ℤ)) ≤
      K * ((B.card : ℤ) * N - (∑ x ∈ B, (x : ℤ))) := by
  refine ⟨hs.weighted (fun x => x) (fun x _ => Int.ofNat_nonneg x), ?_⟩
  have h := hs.weighted (fun x => (N : ℤ) - x)
    (fun x hx => sub_nonneg.mpr (Int.ofNat_le.mpr (mem_Icc.mp (hB hx)).2))
  simpa only [sum_sub_distrib, sum_const, nsmul_eq_mul] using h

/-- The displacement of all rows is paid for by the unused slots.
The labels in the four positions need not be distinct. -/
theorem missing_mass (hB : B ⊆ Icc 0 N) {a b c d : α → ℕ}
    (ha : Slot R B K a) (hb : Slot R B K b)
    (hc : Slot R B K c) (hd : Slot R B K d)
    (he : ∀ q ∈ R, (a q : ℤ) + b q - c q - d q = t) :
    (R.card : ℤ) * |t| ≤ 2 * N * ((K : ℤ) * B.card - R.card) := by
  have eq := sum_congr (s₁ := R) rfl he
  simp only [sum_sub_distrib, sum_add_distrib, sum_const, nsmul_eq_mul] at eq
  obtain ⟨a₁, a₂⟩ := ha.bounds hB
  obtain ⟨b₁, b₂⟩ := hb.bounds hB
  obtain ⟨c₁, c₂⟩ := hc.bounds hB
  obtain ⟨d₁, d₂⟩ := hd.bounds hB
  rcases le_total 0 t with ht | ht
  · rw [abs_of_nonneg ht]
    linarith only [eq, a₁, b₁, c₂, d₂]
  · rw [abs_of_nonpos ht]
    linarith only [eq, a₂, b₂, c₁, d₁]

theorem ordered_slots (hB : B ⊆ Icc 0 N) {a b c d : α → ℕ}
    (ha : Slot R B 2 a) (hb : Slot R B 2 b)
    (hc : Slot R B 2 c) (hd : Slot R B 2 d)
    (he : ∀ q ∈ R, (a q : ℤ) + b q - c q - d q = t) :
    R.card * (2 * N + t.natAbs) ≤ 4 * N * B.card := by
  have h := missing_mass hB ha hb hc hd he
  apply Int.ofNat_le.mp
  push_cast at h ⊢
  linarith only [h]

/-- The final finite hypothesis on triples in step R3.H4.R1.H2. -/
def TripleCap (B : Finset ℕ) : Prop :=
  ∀ u : ℤ, (∀ x ∈ B, u ≠ (x : ℤ)) →
    ((B ×ˢ B ×ˢ B).filter
      fun p => (p.1 : ℤ) + p.2.1 - p.2.2 = u).card ≤ 2

def rows (B : Finset ℕ) (t : ℤ) : Finset (ℕ × ℕ × ℕ × ℕ) :=
  (B ×ˢ B ×ˢ B ×ˢ B).filter
    fun q => (q.1 : ℤ) + q.2.1 - q.2.2.1 - q.2.2.2 = t

/-- Delete one slot. The remaining triple, with its prescribed value,
recovers the row once the deleted letter is fixed. -/
theorem slot_of_deletion (cap : TripleCap B) (s : α → ℕ)
    (f : α → ℕ × ℕ × ℕ) (u : ℕ → ℤ)
    (hu : ∀ x ∈ B, ∀ y ∈ B, u x ≠ (y : ℤ))
    (pack : ∀ q ∈ R, s q ∈ B ∧ f q ∈ B ×ˢ B ×ˢ B ∧
      ((f q).1 : ℤ) + (f q).2.1 - (f q).2.2 = u (s q))
    (recover : ∀ q r, s q = s r → f q = f r → q = r) :
    Slot R B 2 s := by
  refine ⟨fun q hq => (pack q hq).1, ?_⟩
  intro x hx
  apply le_trans _ (cap (u x) (hu x hx))
  apply card_le_card_of_injOn f
  · intro q hq
    obtain ⟨hq, hqx⟩ := mem_filter.mp hq
    obtain ⟨_, hm, he⟩ := pack q hq
    exact mem_filter.mpr ⟨hm, he.trans (congrArg u hqx)⟩
  · intro q hq r hr
    exact recover q r ((mem_filter.mp hq).2.trans (mem_filter.mp hr).2.symm)

theorem ordered_fibers (cap : TripleCap B)
    (ht : ∀ x ∈ B, ∀ y ∈ B, t ≠ (x : ℤ) - y) :
    Slot (rows B t) B 2 (fun q => q.1) ∧
    Slot (rows B t) B 2 (fun q => q.2.1) ∧
    Slot (rows B t) B 2 (fun q => q.2.2.1) ∧
    Slot (rows B t) B 2 (fun q => q.2.2.2) := by
  have neg (x) (hx : x ∈ B) (y) (hy : y ∈ B) : (x : ℤ) - t ≠ y := by
    have := ht x hx y hy
    omega
  have pos (x) (hx : x ∈ B) (y) (hy : y ∈ B) : (x : ℤ) + t ≠ y := by
    have := ht y hy x hx
    omega
  refine ⟨?_, ?_, ?_, ?_⟩
  · apply slot_of_deletion cap _ (fun q => (q.2.2.1, q.2.2.2, q.2.1)) _ neg
    · intro q hq
      simp only [rows, mem_filter, mem_product] at hq ⊢
      obtain ⟨⟨a, b, c, d⟩, e⟩ := hq
      exact ⟨a, ⟨c, d, b⟩, by omega⟩
    · intro q r h k
      simp only [Prod.ext_iff] at k ⊢
      exact ⟨h, k.2.2, k.1, k.2.1⟩
  · apply slot_of_deletion cap _ (fun q => (q.2.2.1, q.2.2.2, q.1)) _ neg
    · intro q hq
      simp only [rows, mem_filter, mem_product] at hq ⊢
      obtain ⟨⟨a, b, c, d⟩, e⟩ := hq
      exact ⟨b, ⟨c, d, a⟩, by omega⟩
    · intro q r h k
      simp only [Prod.ext_iff] at k ⊢
      exact ⟨k.2.2, h, k.1, k.2.1⟩
  · apply slot_of_deletion cap _ (fun q => (q.1, q.2.1, q.2.2.2)) _ pos
    · intro q hq
      simp only [rows, mem_filter, mem_product] at hq ⊢
      obtain ⟨⟨a, b, c, d⟩, e⟩ := hq
      exact ⟨c, ⟨a, b, d⟩, by omega⟩
    · intro q r h k
      simp only [Prod.ext_iff] at k ⊢
      exact ⟨k.1, k.2.1, h, k.2.2⟩
  · apply slot_of_deletion cap _ (fun q => (q.1, q.2.1, q.2.2.1)) _ pos
    · intro q hq
      simp only [rows, mem_filter, mem_product] at hq ⊢
      obtain ⟨⟨a, b, c, d⟩, e⟩ := hq
      exact ⟨d, ⟨a, b, c⟩, by omega⟩
    · intro q r h k
      simp only [Prod.ext_iff] at k ⊢
      exact ⟨k.1, k.2.1, k.2.2, h⟩

/-- The off-difference bound with the exact filtered product of step H2. -/
theorem off_difference (hB : B ⊆ Icc 0 N) (cap : TripleCap B)
    (ht : t ∉ ((B.image Nat.cast ×ˢ B.image Nat.cast).image (fun p => p.1 - p.2))) :
    ((B ×ˢ B ×ˢ B ×ˢ B).filter
      fun q => (q.1 : ℤ) + q.2.1 - q.2.2.1 - q.2.2.2 = t).card *
      (2 * N + t.natAbs) ≤ 4 * N * B.card := by
  have hdiff (x) (hx : x ∈ B) (y) (hy : y ∈ B) : t ≠ (x : ℤ) - y := by
    intro he
    apply ht
    exact mem_image.mpr ⟨((x : ℤ), (y : ℤ)), mem_product.mpr
      ⟨mem_image_of_mem _ hx, mem_image_of_mem _ hy⟩, he.symm⟩
  obtain ⟨ha, hb, hc, hd⟩ := ordered_fibers cap hdiff
  exact ordered_slots hB ha hb hc hd (fun _ hq => (mem_filter.mp hq).2)

end SidonDrift

#print axioms SidonDrift.missing_mass
#print axioms SidonDrift.ordered_slots
#print axioms SidonDrift.ordered_fibers
#print axioms SidonDrift.off_difference
