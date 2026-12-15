import MatrixDimension
import MomentIntegral
import TagBridge

/-! Encode each entry by an n-fold finite average. Changing one table row
changes just one digit in the expansion of every fixed path. -/
namespace Crease.Transfer
open Finset MeasureTheory
noncomputable section

variable {L H K : ℕ → ℕ}

/-- Each entry at level n is the mean of n independent grid samples. -/
noncomputable def gridShift (t : GridTable L H id) (n i : ℕ) (a : Fin (L i)) : ℝ :=
  if hi : i < n then
    (∑ k, ((t n ⟨i,hi⟩ a k).val : ℝ)) / ((n:ℝ) * H n)
  else 0

theorem grid_shift_bounds (t : GridTable L H id) (n i : ℕ) (hi : i < n)
    (a : Fin (L i)) : gridShift t n i a ∈ Set.Icc (0:ℝ) 1 := by
  rw [gridShift,dif_pos hi]
  have den : 0 ≤ (n:ℝ) * H n := mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _)
  refine ⟨div_nonneg (sum_nonneg fun _ _ => Nat.cast_nonneg _) den,?_⟩
  have bound : (∑ k, ((t n ⟨i,hi⟩ a k).val : ℝ)) ≤ (n:ℝ) * H n := by
    simpa using sum_le_card_nsmul univ (fun k => ((t n ⟨i,hi⟩ a k).val:ℝ)) (H n:ℝ)
      (fun k _ => Nat.cast_le.mpr (t n ⟨i,hi⟩ a k).isLt.le)
  exact div_le_one_of_le₀ bound den

variable {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {C : ℝ} {N : ℕ → ℝ}

theorem grid_bit_bounds (pad : 2 ≤ C) (width : ∀ n, 1 ≤ N n)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) (N n - 1))
    (t : GridTable (fun i => K i / 2) H id) : BitBounds C N S (gridShift t) :=
  ⟨pad,width,letters,grid_shift_bounds t⟩

private theorem grid_digit_update (C : ℝ) (b : ℕ → BitPath K → ℝ)
    (t : GridTable (fun i => K i / 2) H id)
    (n : ℕ) (a : GridRow (fun i => K i / 2) H id n) (x : BitPath K) :
    bitDigit C b (gridShift (Function.update t n a)) x n =
      C * b n x + (∑ i, ∑ k, ((a i (x i.val) k).val : ℝ)) / ((n:ℝ)^2 * H n) := by
  unfold bitDigit
  rw [← Fin.sum_univ_eq_sum_range, sum_div]
  congr 1
  refine sum_congr rfl fun i _ => ?_
  rw [gridShift, dif_pos i.isLt, Function.update_self, div_div, sq,
    mul_right_comm (n:ℝ) (H n:ℝ) (n:ℝ)]

theorem grid_point_affine (code : TagCode S b) (pad : 2 ≤ C) (width : ∀ n, 1 ≤ N n)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) (N n - 1))
    (t : GridTable (fun i => K i / 2) H id)
    (n : ℕ) (blank : GridRow (fun i => K i / 2) H id n)
    (zero : ∀ i a k, (blank i a k).val = 0)
    (a : GridRow (fun i => K i / 2) H id n) (x : BitPath K) :
    bitPoint C N b (gridShift (Function.update t n a)) x =
      bitPoint C N b (gridShift (Function.update t n blank)) x +
      (∑ i, ∑ k, ((a i (x i.val) k).val : ℝ)) /
        ((n:ℝ)^2 * H n * radixLevel (fun i => C * N i) (n+1)) := by
  let g (d : GridRow (fun i => K i / 2) H id n) :=
    radixTerm (fun i => C * N i) (bitDigit C b (gridShift (Function.update t n d)) x)
  have summ (d) : Summable (g d) :=
    bit_summable code (grid_bit_bounds pad width letters _) x
  have agree (k : ℕ) (ne : k ≠ n) : g a k - g blank k = 0 := by
    simp only [g,radixTerm,bitDigit,gridShift,Function.update_of_ne ne,sub_self]
  change ∑' k, g a k = (∑' k, g blank k) + _
  rw [add_comm, ← sub_eq_iff_eq_add, ← (summ a).tsum_sub (summ blank), tsum_eq_single n agree]
  dsimp only [g,radixTerm]
  rw [grid_digit_update,grid_digit_update,← sub_div, add_sub_add_left_eq_sub]
  simp [zero,div_div]

/-- One conditional polynomial for every row and frequency, once the
prefix probabilities agree with uniform fresh choices. -/
theorem grid_bit_row {c : ℕ} {w : ℕ → ℕ} {ν : Measure (BitPath K)} [IsFiniteMeasure ν]
    (code : TagCode S b) (pad : 2 ≤ c) (width : ∀ n, 0 < w n)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) ((w n : ℝ) - 1))
    (hk : ∀ n, 2 ≤ K n)
    (uniform : ∀ (n : ℕ) (v : IndexWord (fun i : Fin n => K i.val / 2)),
      ν.real {x : BitPath K | ∀ i : Fin n, x i = v i} = (wordMass (fun i => K i / 2) n)⁻¹)
    (ξ : ℝ) (n : ℕ) :
    HasRowForm (fun t : GridTable (fun i => K i / 2) (rowSites (fun i => c*w i)) id =>
      fourierAt (ν.map (bitPoint c (fun i => w i) b (gridShift t))) ξ)
      n (rowAngle (fun i => c*w i) n ξ) := by
  let H := rowSites (fun i => c*w i)
  let N := fun i => (w i:ℝ)
  let L := fun i => K i / 2
  let X := fun t : GridTable L H id => bitPoint c N b (gridShift t)
  let word := fun x : BitPath K => (fun i : Fin n => x i)
  have hc : 2 ≤ (c:ℝ) := by exact_mod_cast pad
  have hw : ∀ i, 1 ≤ N i := fun i => Nat.one_le_cast.mpr (width i)
  have hL : ∀ i, 0 < L i := fun i => Nat.div_pos (hk i) (by decide)
  have meas (t) : Measurable (X t) :=
    (bit_continuous code (grid_bit_bounds hc hw letters t)).measurable
  have same (v : IndexWord (fun i : Fin n => L i.val)) :
      {x | word x = v} = {x : BitPath K | ∀ i : Fin n, x i = v i} := by
    ext x
    exact funext_iff
  have cells (v) : MeasurableSet {x | word x = v} := by
    rw [same,Set.setOf_forall]
    exact MeasurableSet.iInter fun i => (measurable_pi_apply i.val) measurableSet_eq
  have mass (v) : ν.real {x | word x = v} = (wordMass L n)⁻¹ := by
    rw [same]
    exact uniform n v
  have hH : 0 < H n :=
    pow_pos (prod_pos fun i _ => Nat.mul_pos (lt_of_lt_of_le (by decide) pad) (width i)) 2
  let blank : GridRow L H id n := fun _ _ _ => ⟨0,hH⟩
  have base : ((∏ i ∈ range (n+1), c*w i : ℕ):ℝ) =
      radixLevel (fun i => (c:ℝ) * N i) (n+1) := by
    simp only [radixLevel,N,Nat.cast_prod,Nat.cast_mul]
  rw [rowAngle, base]
  apply hasRowForm_of_affine hL word cells mass X meas
  intro t
  refine ⟨X (Function.update t n blank),meas _,?_⟩
  exact grid_point_affine code hc hw letters t n blank (fun _ _ _ => rfl)

#print axioms grid_point_affine
#print axioms grid_bit_row
end
end Crease.Transfer
