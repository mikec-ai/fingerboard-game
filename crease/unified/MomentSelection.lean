import MomentGrid
import Selection

/-! A common infinite table for any family of continuous tests admitting
a single-row representation and a summable budget below one. -/
namespace Crease.Transfer
open Finset
noncomputable section

/-- Row n has n columns. Each entry contains j(n) draws on an H(n)-site grid. -/
abbrev GridRow (L H j : ℕ → ℕ) (n : ℕ) :=
  SampleRow (fun i : Fin n => L i.val) (Fin (j n) → Fin (H n))

abbrev GridTable (L H j : ℕ → ℕ) := (n : ℕ) → GridRow L H j n

noncomputable def wordMass (L : ℕ → ℕ) (n : ℕ) : ℝ := ∏ i : Fin n, (L i.val : ℝ)

/-- Upper bound on the normalized loss at one test with threshold δ. -/
noncomputable def gridCost (L H j : ℕ → ℕ) (n m : ℕ) (θ δ : ℝ) : ℝ :=
  ((4 / ((H n:ℝ) * |θ|))^(j n) + (m.factorial:ℝ)^n / (wordMass L n)^m) /
    δ^(2*m)

variable {L H j : ℕ → ℕ}

/-- After fixing the other rows, all dependence on row n comes from
the product of phases. The same coefficients must work for every
replacement of that row. -/
def HasRowForm (F : GridTable L H j → ℂ) (n : ℕ) (θ : ℝ) : Prop :=
  ∀ t : GridTable L H j, ∃ b : IndexWord (fun i : Fin n => L i.val) → ℂ,
    (∀ w, ‖b w‖ ≤ 1) ∧ ∀ a : GridRow L H j n,
      F (Function.update t n a) =
        rowPolynomial b (fun i x => gridPhase θ (a i x)) / (wordMass L n:ℂ)

private theorem grid_average (hL : ∀ i, 0 < L i) (hH : ∀ i, 0 < H i)
    {n m : ℕ} {θ δ : ℝ} {F : GridTable L H j → ℂ}
    (hδ : 0 < δ) (hθ : 0 < |θ|) (small : (m:ℝ)*|θ| ≤ 1/2)
    (form : HasRowForm F n θ) (t : GridTable L H j) :
    averageRow (G:=GridRow L H j) (fun i a u => Function.update u i a) n
      (fun u => ‖F u‖^(2*m) / δ^(2*m)) t ≤ gridCost L H j n m θ δ := by
  obtain ⟨b,hb,eq⟩ := form t
  have mass : 0 ≤ wordMass L n := prod_nonneg fun _ _ => Nat.cast_nonneg _
  unfold averageRow
  simp_rw [eq, norm_div, Complex.norm_of_nonneg mass, div_pow]
  unfold gridCost
  rw [← sum_div, ← sum_div, div_right_comm _ _ (Fintype.card _ : ℝ),
    div_right_comm _ ((wordMass L n)^(2*m)) (Fintype.card _ : ℝ)]
  apply div_le_div_of_nonneg_right _ (pow_nonneg hδ.le _)
  exact finite_row_grid_bound (j n) (fun i => hL i.val) (hH n) hθ small b hb

/-- The test family can be infinite, and its tests may reuse a row.
The exponent m and the target norm δ may vary with the test. -/
theorem grid_table_selection {J : Type*}
    (hL : ∀ i, 0 < L i) (hH : ∀ i, 0 < H i)
    (F : J → GridTable L H j → ℂ) (slot m : J → ℕ) (θ δ : J → ℝ)
    (cont : ∀ k, Continuous (F k)) (form : ∀ k, HasRowForm (F k) (slot k) (θ k))
    (hm : ∀ k, 0 < m k) (hδ : ∀ k, 0 < δ k) (hθ : ∀ k, 0 < |θ k|)
    (small : ∀ k, (m k : ℝ)*|θ k| ≤ 1/2)
    (budget : ∀ s : Finset J, ∑ k ∈ s, gridCost L H j (slot k) (m k) (θ k) (δ k) < 1) :
    ∃ t : GridTable L H j, ∀ k, ‖F k t‖ ≤ δ k := by
  haveI : ∀ n, Nonempty (GridRow L H j n) :=
    fun n => ⟨fun _ _ _ => ⟨0, hH n⟩⟩
  let put := fun n (a : GridRow L H j n) (t : GridTable L H j) => Function.update t n a
  let f := fun k (t : GridTable L H j) => ‖F k t‖^(2*m k) / (δ k)^(2*m k)
  have positive (k : J) (t : GridTable L H j) : 0 ≤ f k t :=
    div_nonneg (pow_nonneg (norm_nonneg _) _) (pow_nonneg (hδ k).le _)
  have opens (k : J) : IsOpen {t | 1 < f k t} :=
    isOpen_lt continuous_const (((cont k).norm.pow _).div_const _)
  obtain ⟨t, ht⟩ := select_all_rows put
    (fun _ _ ne a b u => Function.update_comm ne.symm b a u)
    slot _ f budget positive opens
    (fun k u => grid_average hL hH (hδ k) (hθ k) (small k) (form k) u)
  refine ⟨t,fun k => ?_⟩
  have bound := (div_le_iff₀ (pow_pos (hδ k) (2*m k))).mp (ht k)
  rw [one_mul] at bound
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (hδ k).le
    (mul_pos (by decide : 0 < (2:ℕ)) (hm k)).ne').mp bound

#print axioms grid_table_selection
end
end Crease.Transfer
