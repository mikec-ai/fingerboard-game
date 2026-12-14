import Mask

/-!
Finite selection for the two-sided witness lemma.
Use half-open cells, including a separate cell for a right endpoint that is
a grid point. The direct coarse bound needs no parent grid or avoidance.
-/
namespace Mask

open Finset

private theorem cell {x t : ℝ} (hx : 0 ≤ x) (ht : 0 < t) :
    (⌊x / t⌋₊ : ℝ) * t ≤ x ∧ x < ((⌊x / t⌋₊ : ℝ) + 1) * t :=
  ⟨(le_div_iff₀ ht).mp (Nat.floor_le (div_nonneg hx ht.le)),
   (div_lt_iff₀ ht).mp (Nat.lt_floor_add_one _)⟩

private theorem sameCell {x y t : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (ht : 0 < t)
    (h : ⌊x / t⌋₊ = ⌊y / t⌋₊) : x - y < t := by
  have h' := (cell hx ht).2
  rw [h] at h'
  linarith only [h', (cell hy ht).1]

private theorem gap {x y t : ℝ} {m : ℕ} (hx : 0 ≤ x) (hy : 0 ≤ y) (ht : 0 < t)
    (h : ⌊x / t⌋₊ + m ≤ ⌊y / t⌋₊) : ((m : ℝ) - 1) * t ≤ |x - y| := by
  have h' : (⌊x / t⌋₊ : ℝ) + m ≤ ⌊y / t⌋₊ := by exact_mod_cast h
  rw [abs_sub_comm]
  exact le_trans (by linarith only [(cell hx ht).2, (cell hy ht).1,
    mul_le_mul_of_nonneg_right h' ht.le] : ((m : ℝ) - 1) * t ≤ y - x) (le_abs_self _)

/-- Color occupied cells by their index modulo m. Take one point from
each cell of a largest color class. At m = 2 this gives the parity bound. -/
theorem cellSelection (E : Finset ℝ) {t : ℝ} {m : ℕ} (ht : 0 < t)
    (hm : 0 < m) (hu : ∀ x ∈ E, 0 ≤ x) :
    ∃ S : Finset ℝ, S ⊆ E ∧ (E.image (fun x => ⌊x / t⌋₊)).card ≤ m * S.card ∧
      ∀ z ∈ S, ∀ w ∈ S, z ≠ w → ((m : ℝ) - 1) * t ≤ |z-w| := by
  classical
  let f := fun x : ℝ => ⌊x / t⌋₊
  let J := E.image f
  let C := fun a => J.filter (fun i => i % m = a)
  obtain ⟨a, _, ha⟩ := exists_max_image (range m) (fun i => (C i).card)
    ⟨0, mem_range.mpr hm⟩
  have hcount : J.card ≤ m * (C a).card := by
    have hmap : Set.MapsTo (fun i => i % m) (↑J) (↑(range m)) :=
      fun i _ => mem_range.mpr (Nat.mod_lt i hm)
    rw [card_eq_sum_card_fiberwise hmap]
    simpa only [card_range, nsmul_eq_mul, Nat.cast_id] using
      sum_le_card_nsmul (range m) (fun i => (C i).card) _ ha
  let p := Function.invFunOn f (↑E)
  have hp : ∀ i ∈ C a, p i ∈ E ∧ f (p i) = i := by
    intro i hi
    exact Function.invFunOn_pos (mem_image.mp (mem_filter.mp hi).1)
  refine ⟨(C a).image p, ?_, ?_, ?_⟩
  · intro x hx
    obtain ⟨i, hi, rfl⟩ := mem_image.mp hx
    exact (hp i hi).1
  · have inj : Set.InjOn p (↑(C a)) := by
      intro i hi j hj he
      exact (hp i hi).2.symm.trans ((congrArg f he).trans (hp j hj).2)
    rw [card_image_of_injOn inj]
    exact hcount
  · intro z hz w hw hne
    obtain ⟨i, hi, rfl⟩ := mem_image.mp hz
    obtain ⟨j, hj, rfl⟩ := mem_image.mp hw
    have eq : i ≡ j [MOD m] := (mem_filter.mp hi).2.trans (mem_filter.mp hj).2.symm
    have hpi := hu _ (hp i hi).1
    have hpj := hu _ (hp j hj).1
    rcases lt_or_gt_of_ne (show i ≠ j from fun h => hne (congrArg p h)) with h | h
    · apply gap hpi hpj ht
      change f (p i) + m ≤ f (p j)
      rw [(hp i hi).2, (hp j hj).2]
      exact eq.add_le_of_lt h
    · rw [abs_sub_comm]
      apply gap hpj hpi ht
      change f (p j) + m ≤ f (p i)
      rw [(hp i hi).2, (hp j hj).2]
      exact eq.symm.add_le_of_lt h

/-- Points lacking a left witness are b-separated. The same holds on the
right. Thus at most 2Q points have to be discarded, even without a grid. -/
theorem interiors (E : Finset ℝ) {δ b : ℝ} {Q : ℕ}
    (hs : ∀ x ∈ E, ∀ y ∈ E, x ≠ y → δ ≤ |x-y|)
    (hQ : ∀ S : Finset ℝ, S ⊆ E →
      (∀ z ∈ S, ∀ w ∈ S, z ≠ w → b ≤ |z-w|) → S.card ≤ Q) :
    ∃ F : Finset ℝ, F ⊆ E ∧ E.card ≤ F.card + 2 * Q ∧
      ∀ z ∈ F, Bracket (↑E) δ b z := by
  classical
  let L := E.filter (fun x => ¬ ∃ y ∈ E, x - y ≤ b ∧ y < x)
  let R := E.filter (fun x => ¬ ∃ y ∈ E, y - x ≤ b ∧ x < y)
  have hL : L ⊆ E := filter_subset _ _
  have hR : R ⊆ E := filter_subset _ _
  have left : L.card ≤ Q := by
    apply hQ L hL
    intro x hx y hy he
    by_contra! h
    rcases lt_or_gt_of_ne he with hxy | hyx
    · rw [abs_sub_comm, abs_of_pos (sub_pos.mpr hxy)] at h
      exact (mem_filter.mp hy).2 ⟨x, hL hx, h.le, hxy⟩
    · rw [abs_of_pos (sub_pos.mpr hyx)] at h
      exact (mem_filter.mp hx).2 ⟨y, hL hy, h.le, hyx⟩
  have right : R.card ≤ Q := by
    apply hQ R hR
    intro x hx y hy he
    by_contra! h
    rcases lt_or_gt_of_ne he with hxy | hyx
    · rw [abs_sub_comm, abs_of_pos (sub_pos.mpr hxy)] at h
      exact (mem_filter.mp hx).2 ⟨y, hR hy, h.le, hxy⟩
    · rw [abs_of_pos (sub_pos.mpr hyx)] at h
      exact (mem_filter.mp hy).2 ⟨x, hR hx, h.le, hyx⟩
  refine ⟨E \ (L ∪ R), sdiff_subset, ?_, ?_⟩
  · have sub : L ∪ R ⊆ E := union_subset hL hR
    have := card_sdiff_add_card_eq_card sub
    have := card_union_le L R
    omega
  · intro z hz
    obtain ⟨hz, hn⟩ := mem_sdiff.mp hz
    obtain ⟨u, hu, he, hlt⟩ : ∃ u ∈ E, z - u ≤ b ∧ u < z :=
      by_contra fun no => hn (mem_union.mpr (Or.inl (mem_filter.mpr ⟨hz, no⟩)))
    obtain ⟨v, hv, he', hlt'⟩ : ∃ v ∈ E, v - z ≤ b ∧ z < v :=
      by_contra fun no => hn (mem_union.mpr (Or.inr (mem_filter.mpr ⟨hz, no⟩)))
    refine ⟨u, hu, v, hv, ?_, he, ?_, he'⟩
    · simpa only [abs_of_pos (sub_pos.mpr hlt)] using hs z hz u hu hlt.ne'
    · simpa only [abs_of_pos (sub_pos.mpr hlt')] using hs v hv z hz hlt'.ne'

private theorem gridInj (E : Finset ℝ) {δ : ℝ} (hd : 0 < δ)
    (hu : ∀ x ∈ E, 0 ≤ x) (hs : ∀ x ∈ E, ∀ y ∈ E, x ≠ y → δ ≤ |x-y|) :
    Set.InjOn (fun x => ⌊x / δ⌋₊) (↑E : Set ℝ) := by
  intro x hx y hy h
  by_contra hne
  apply not_lt_of_ge (hs x hx y hy hne)
  apply abs_lt.mpr
  exact ⟨by linarith only [sameCell (hu y hy) (hu x hx) hd h.symm],
    sameCell (hu x hx) (hu y hy) hd h⟩

/-- A rich finite packing gives a quantitatively large separated subset
with two-sided witnesses. The thinning uses fine cells modulo K*B. -/
theorem richPacking (E : Finset ℝ) {δ : ℝ} {B K Q : ℕ}
    (hd : 0 < δ) (hB : 1 ≤ B) (hK : 1 ≤ K)
    (hu : ∀ x ∈ E, 0 ≤ x) (hs : ∀ x ∈ E, ∀ y ∈ E, x ≠ y → δ ≤ |x-y|)
    (hQ : ∀ S : Finset ℝ, S ⊆ E →
      (∀ z ∈ S, ∀ w ∈ S, z ≠ w → B * δ ≤ |z-w|) → S.card ≤ Q)
    (hrich : 4 * Q ≤ E.card) :
    ∃ S : Finset ℝ, S ⊆ E ∧ E.card ≤ 2*K*B*S.card ∧
      (∀ z ∈ S, Bracket (↑E) δ (B*δ) z) ∧
      ∀ z ∈ S, ∀ w ∈ S, z ≠ w → ((K : ℝ)-1)*(B*δ) ≤ |z-w| := by
  have hBr : (1 : ℝ) ≤ B := by exact_mod_cast hB
  obtain ⟨F, sub, count, bracket⟩ := interiors E hs hQ
  have hinj := gridInj F hd (fun x hx => hu x (sub hx))
    (fun x hx y hy => hs x (sub hx) y (sub hy))
  obtain ⟨S, hS, size, gap'⟩ := cellSelection F hd (Nat.mul_pos hK hB)
    (fun x hx => hu x (sub hx))
  rw [card_image_of_injOn hinj] at size
  refine ⟨S, fun _ hx => sub (hS hx), ?_, fun z hz => bracket z (hS hz), ?_⟩
  · have half : E.card ≤ 2 * F.card := by omega
    exact half.trans (by simpa only [mul_assoc] using Nat.mul_le_mul_left 2 size)
  · intro z hz w hw hne
    have lower := gap' z hz w hw hne
    rw [Nat.cast_mul] at lower
    linarith only [lower, mul_le_mul_of_nonneg_right hBr hd.le]

/-- A second interface takes only the number of occupied width-Bδ parents.
Each such parent contains at most one point of any Bδ-separated subset. -/
theorem packing (E : Finset ℝ) {δ : ℝ} {B K : ℕ}
    (hd : 0 < δ) (hB : 1 ≤ B) (hK : 1 ≤ K)
    (hu : ∀ x ∈ E, 0 ≤ x) (hs : ∀ x ∈ E, ∀ y ∈ E, x ≠ y → δ ≤ |x-y|)
    (hfew : 4 * (E.image (fun x => ⌊x / (B * δ)⌋₊)).card ≤ E.card) :
    ∃ S : Finset ℝ, S ⊆ E ∧ E.card ≤ 2*K*B*S.card ∧
      (∀ z ∈ S, Bracket (↑E) δ (B*δ) z) ∧
      ∀ z ∈ S, ∀ w ∈ S, z ≠ w → ((K : ℝ)-1)*(B*δ) ≤ |z-w| := by
  apply richPacking E hd hB hK hu hs _ hfew
  intro S sub hS
  have hb : 0 < (B : ℝ) * δ := mul_pos (by exact_mod_cast (show 0 < B from hB)) hd
  exact card_le_card_of_injOn _ (fun x hx => mem_image_of_mem _ (sub hx))
    (gridInj S hb (fun x hx => hu x (sub hx)) hS)

#print axioms richPacking
#print axioms cellSelection
#print axioms interiors
#print axioms packing
end Mask
