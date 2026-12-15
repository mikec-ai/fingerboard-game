import PoolBookWeave
import SourceAssemblyFees
import PoolRates

/-! The finite interleaved product of independent lane codebooks. The
exceptional sets are marginal. No sampling or independence hypothesis
is needed for this combinatorial step. -/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth MeasureTheory Finset
open scoped Classical
noncomputable section
variable {d K m : ℕ} {c D η : ℝ}

private def productBook (A : Fin d → Finset (Pool.Word K)) :=
  (Fintype.piFinset A).image weave

private lemma product_count (A : Fin d → Finset (Pool.Word K)) (p : Fin d → ℕ)
    (card : ∀ i, (A i).card ≤ 2^(p i)) (cap : ∑ i, p i ≤ m) :
    (productBook A).card ≤ 2^m := by
  apply card_image_le.trans
  rw [Fintype.card_piFinset]
  apply (prod_le_prod (fun _ _ => Nat.zero_le _) (fun i _ => card i)).trans
  rw [prod_pow_eq_pow_sum]
  exact Nat.pow_le_pow_right (by decide) cap

private lemma product_weight (A : Fin d → Finset (Pool.Word K)) (r : Fin d → ℝ)
    (localWt : ∀ i v, v ∈ A i → Pool.weight v ≤ r i) (cap : ∑ i, r i ≤ c*m)
    (w : Pool.Word (K*d)) (hw : w ∈ productBook A) : Pool.weight w ≤ c*m := by
  obtain ⟨x,hx,rfl⟩ := mem_image.mp hw
  rw [weave_weight]
  exact (sum_le_sum fun i _ => localWt i (x i) (Fintype.mem_piFinset.mp hx i)).trans cap

private def exceptions (A : Finset (Pool.Word K)) (e : ℝ) :=
  univ.filter fun w => ¬∃ v ∈ A, Pool.hamming w v ≤ e*K

private lemma missed (μ : Measure Ω) (A : Finset (Pool.Word K)) (e : ℝ) :
    ∑ w ∈ exceptions A e, prob μ K w = Cover.miss μ e A := by
  simp only [exceptions,sum_filter,Cover.miss,ite_not]

private lemma product_cover (hd : 1 ≤ d) (A : Fin d → Finset (Pool.Word K)) (e : Fin d → ℝ)
    (cap : Pool.avg e ≤ D) (x : Fin d → Pool.Word K)
    (hx : ∀ i, x i ∉ exceptions (A i) (e i)) :
    ∃ v ∈ productBook A, Pool.hamming (weave x) v ≤ D*(K*d:ℕ) := by
  have one (i : Fin d) : ∃ v ∈ A i, Pool.hamming (x i) v ≤ e i*K :=
    by_contra fun no => hx i (mem_filter.mpr ⟨mem_univ _,no⟩)
  choose y hy fair using one
  refine ⟨weave y,mem_image.mpr ⟨y,Fintype.mem_piFinset.mpr hy,rfl⟩,?_⟩
  rw [weave_hamming]
  apply (sum_le_sum (fun i _ => fair i)).trans
  rw [← sum_mul,Nat.cast_mul]
  have b := (div_le_iff₀ (by positivity : (0:ℝ) < d)).mp cap
  exact (mul_le_mul_of_nonneg_right b (Nat.cast_nonneg K)).trans_eq (by ring)

/-- The component lists may use different rates and distortion budgets.
The interleaved book is charged one total number of bits and ones. -/
theorem combine_books (μ : Fin d → Measure Ω) (hd : 1 ≤ d)
    (p : Fin d → ℕ) (r e : Fin d → ℝ) (bits : ∑ i, p i ≤ m)
    (load : ∑ i, r i ≤ c*m) (errors : Pool.avg e ≤ D)
    (lists : ∀ i, ∃ A : Finset (Pool.Word K), A.card ≤ 2^(p i) ∧
      (∀ v ∈ A, Pool.weight v ≤ r i) ∧ Cover.miss (μ i) (e i) A < η) :
    ∃ (C : Finset (Pool.Word (K*d))) (bad : Fin d → Finset (Pool.Word K)),
      C.card ≤ 2^m ∧ (∀ v ∈ C, Pool.weight v ≤ c*m) ∧
      (∀ i, ∑ w ∈ bad i, prob (μ i) K w < η) ∧
      ∀ x : Fin d → Pool.Word K, (∀ i, x i ∉ bad i) →
        ∃ y ∈ C, Pool.hamming (weave x) y ≤ D*(K*d:ℕ) := by
  choose A card wt miss using lists
  refine ⟨productBook A,fun i => exceptions (A i) (e i),
    product_count A p card bits,product_weight A r wt load,?_,product_cover hd A e errors⟩
  intro i
  rw [missed]
  exact miss i

#print axioms combine_books
end
end Crease.Law.Oracle
