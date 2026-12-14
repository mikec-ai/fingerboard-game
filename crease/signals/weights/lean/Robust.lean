import Safety
import Rotate
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Interval

/-! Closed-cell safety is an open condition in the relative interior of
the coefficient simplex, simultaneously for all shifts of one finite mask. -/

namespace Weights
open Finset
variable {ι : Type} [Fintype ι]

/-- The worst input offsets and the worst output offset each move the
weighted average by one. Equality at either endpoint matters. -/
theorem safe_iff_gap (t : ι → ℝ) (hp : ∀ i, 0 < t i) (ht : ∑ i, t i = 1) (D : Set ℤ) :
    Safe t D ↔ ∀ (d : ℤ) (b : ι → ℤ), d ∈ D → (∀ i, b i ∈ D) →
      (∃ i, b i ≠ d) → 1 < |err t d (fun i => b i)| := by
  constructor
  · intro hs d b hd hb hne
    obtain ⟨i, hi⟩ := hne
    by_contra! h
    let r := err t d (fun i => b i)
    have hlow : -1 ≤ r := (abs_le.mp h).1
    have hupp : r ≤ 1 := (abs_le.mp h).2
    let a := (1-r)/2
    let c := (1+r)/2
    have ha : 0 ≤ a ∧ a ≤ 1 := by unfold a; constructor <;> linarith
    have hc : 0 ≤ c ∧ c ≤ 1 := by unfold c; constructor <;> linarith
    apply hi
    refine hs d b hd hb (d+a) (fun j => b j+c)
      (by constructor <;> linarith) (by intro j; dsimp only; constructor <;> linarith) ?_ i
    rw [err_add t d a (fun j => b j) (fun _ => c)]
    change r + (a - ∑ j, t j*c) = 0
    rw [← sum_mul, ht, one_mul]
    unfold a c
    ring
  · intro hg d b hd hb w y hw hy he i
    by_contra hi
    have hgap := hg d b hd hb ⟨i, hi⟩
    have hbound := err_bound (fun j => (hp j).le) ht
      (a := 0) (b := 1) (z := w - d) (x := fun j => y j - b j)
      (by constructor <;> linarith) (by intro j; dsimp only; constructor <;> linarith [hy j])
    have h := err_add t (w-d) d (fun j => y j - b j) (fun j => b j)
    simp only [sub_add_cancel, he] at h
    rw [eq_neg_of_add_eq_zero_left h.symm, abs_neg] at hbound
    linarith

/-- An explicit radius for a single label test. -/
theorem preserve_gap (t : ι → ℝ) (d : ℤ) (b : ι → ℤ)
    (hg : 1 < |err t d (fun i => b i)|) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ u : ι → ℝ, (∀ i, |u i - t i| < ε) →
      1 < |err u d (fun i => b i)| := by
  let g := |err t d (fun i => b i)| - 1
  let C := ∑ i, |(b i:ℝ)|
  have hC : 0 ≤ C := sum_nonneg (fun _ _ => abs_nonneg _)
  let ε := g / (C+1)
  have he : 0 < ε := div_pos (sub_pos.mpr hg) (by linarith)
  refine ⟨ε, he, ?_⟩
  intro u hu
  have hid : err t d (fun i => b i) - err u d (fun i => b i) =
      ∑ i, (u i - t i) * (b i:ℝ) := by
    unfold err
    simp_rw [sub_mul, sum_sub_distrib]
    ring
  have hdiff : |err t d (fun i => b i) - err u d (fun i => b i)| < g := by
    rw [hid]
    calc
      _ ≤ ∑ i, |(u i - t i) * (b i:ℝ)| := abs_sum_le_sum_abs _ _
      _ ≤ ∑ i, ε * |(b i:ℝ)| := by
        apply sum_le_sum
        intro i _
        rw [abs_mul]
        exact mul_le_mul_of_nonneg_right (hu i).le (abs_nonneg _)
      _ = ε * C := (mul_sum _ _ _).symm
      _ < ε * (C+1) := mul_lt_mul_of_pos_left (lt_add_one _) he
      _ = g := div_mul_cancel₀ _ (by linarith : C+1 ≠ 0)
  have hh := abs_sub_abs_le_abs_sub (err t d (fun i => b i)) (err u d (fun i => b i))
  unfold g at hdiff
  linarith

/-- The same radius works for every shift and every choice of closed-cell
labels in the shifted mask, relative to the positive weight simplex. -/
theorem robust (t : ι → ℝ) (hp : ∀ i, 0 < t i) (ht : ∑ i, t i = 1)
    (D : Finset ℤ) (M : ℤ)
    (hs : ∀ j : ℤ, 0 ≤ j → j < M → Safe t (rotate D M j)) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ u : ι → ℝ, (∀ i, 0 < u i) → (∑ i, u i = 1) →
      (∀ i, |u i - t i| < ε) → ∀ j : ℤ, 0 ≤ j → j < M → Safe u (rotate D M j) := by
  classical
  let Q := ↥(Ico (0:ℤ) M) × ↥D × (ι → ↥D)
  let d (q : Q) := (q.2.1.val + q.1.val) % M
  let b (q : Q) (i : ι) := ((q.2.2 i).val + q.1.val) % M
  have local_gap (q : Q) : ∃ ε : ℝ, 0 < ε ∧ ∀ u : ι → ℝ, (∀ i, |u i - t i| < ε) →
      (∃ i, b q i ≠ d q) → 1 < |err u (d q) (fun i => b q i)| := by
    by_cases hne : ∃ i, b q i ≠ d q
    · have hj := mem_Ico.mp q.1.property
      have hg := (safe_iff_gap t hp ht _).mp (hs _ hj.1 hj.2) (d q) (b q)
        ⟨q.2.1.val, q.2.1.property, rfl⟩
        (fun i => ⟨(q.2.2 i).val, (q.2.2 i).property, rfl⟩) hne
      obtain ⟨ε, hε, hgu⟩ := preserve_gap _ _ _ hg
      exact ⟨ε, hε, fun u hu _ => hgu u hu⟩
    · exact ⟨1, one_pos, fun _ _ h => False.elim (hne h)⟩
  choose r hr hr' using local_gap
  let E := insert (1:ℝ) (univ.image r)
  have hE : E.Nonempty := ⟨1, mem_insert_self _ _⟩
  have he : 0 < E.min' hE := by
    have hm := E.min'_mem hE
    rcases mem_insert.mp hm with h | h
    · exact h.symm ▸ one_pos
    · obtain ⟨q, _, hq⟩ := mem_image.mp h
      exact hq ▸ hr q
  refine ⟨E.min' hE, he, ?_⟩
  intro u hu hsum hpert j hj hM
  apply (safe_iff_gap _ hu hsum _).mpr
  intro z x hz hx hne
  obtain ⟨a, ha, rfl⟩ := hz
  choose w hw heq using hx
  let q : Q := (⟨j, mem_Ico.mpr ⟨hj, hM⟩⟩, ⟨a, ha⟩, fun i => ⟨w i, hw i⟩)
  have hmin : E.min' hE ≤ r q :=
    E.min'_le _ (mem_insert_of_mem (mem_image.mpr ⟨q, mem_univ _, rfl⟩))
  have hbx : b q = x := funext heq
  rw [← hbx] at hne ⊢
  exact hr' q u (fun i => (hpert i).trans_le hmin) hne

end Weights
#print axioms Weights.safe_iff_gap
#print axioms Weights.preserve_gap
#print axioms Weights.robust
