import CoverPool

/-!
Put a disjoint-block list back on the binary tape. The cardinality,
weight and distance tests below are those of a single fixed-fee tile.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real
open scoped Classical
noncomputable section

variable {M k m : ℕ} {P : Pool.Source k} {J : Pool.Joint P}

def flatten (v : Fin M → Pool.Word k) : Pool.Word (M*k) :=
  fun i => v (finProdFinEquiv.symm i).1 (finProdFinEquiv.symm i).2

@[simp] theorem flatten_pair (v : Fin M → Pool.Word k) (i : Fin M) (j : Fin k) :
    flatten v (finProdFinEquiv (i,j)) = v i j := by simp [flatten]

theorem weight_flatten (v : Fin M → Pool.Word k) :
    Pool.weight (flatten v) = ∑ i, Pool.weight (v i) := by
  unfold Pool.weight
  rw [← Equiv.sum_comp finProdFinEquiv,Fintype.sum_prod_type]
  simp only [flatten_pair]

theorem hamming_flatten (u v : Fin M → Pool.Word k) :
    Pool.hamming (flatten u) (flatten v) = ∑ i, Pool.hamming (u i) (v i) := by
  unfold Pool.hamming
  rw [← Equiv.sum_comp finProdFinEquiv,Fintype.sum_prod_type]
  simp only [flatten_pair]

variable {x y : Fin M → Pool.Word k}

theorem Realizes.weight (h : Realizes J x y) (v : Words y) :
    Pool.weight (flatten v.val) = M * Pool.load J.out := by
  have hv (i : Fin M) : y (reorder y v i) = v.val i := reorder_spec y v i
  have eq := Equiv.sum_comp (reorder y v) (fun i => Pool.weight (y i))
  simp only [hv] at eq
  have val := h.cost (fun _ b => Pool.weight b)
  rw [Pool.eval_out,card_fin] at val
  rw [weight_flatten, eq]
  exact val

/-- A finite dictionary in bit units which meets all three machine tests
on the given type. The cap and distortion hypotheses are scalar. -/
theorem flattened_codebook {c D : ℝ} (h : Realizes J x y) (hm : 0 < M)
    (budget : M * (Pool.info J * log 2) + listOverhead (Fin M) (Pool.Word k) (Pool.Word k) k
      ≤ m * log 2)
    (load : M * Pool.load J.out ≤ c * m)
    (error : Pool.distortion J ≤ D * k) :
    ∃ C : Finset (Pool.Word (M*k)), C.card ≤ 2^m ∧
      (∀ v ∈ C, Pool.weight v ≤ c*m) ∧
      ∀ u : Words x, ∃ v ∈ C, Pool.hamming (flatten u.val) v ≤ D*(M*k : ℕ) := by
  obtain ⟨C,hc,size,hit⟩ := optimizer_codebook h (by simpa using hm)
  rw [card_fin] at size
  have s := (log_le_iff_le_exp (Nat.cast_pos.mpr (Finset.card_pos.mpr hc))).mp
    (size.trans budget)
  rw [exp_nat_mul,exp_log (by norm_num : (0:ℝ) < 2)] at s
  refine ⟨C.image (fun v => flatten v.val),
      Finset.card_image_le.trans (by exact_mod_cast s),?_,?_⟩
  · intro w hw
    obtain ⟨v,_,rfl⟩ := Finset.mem_image.mp hw
    rw [h.weight v]
    exact load
  · intro u
    obtain ⟨v,hv,err,_⟩ := hit u
    refine ⟨flatten v.val,Finset.mem_image_of_mem _ hv,?_⟩
    rw [hamming_flatten,err,card_fin,Nat.cast_mul]
    exact (mul_le_mul_of_nonneg_left error (Nat.cast_nonneg M)).trans (le_of_eq (by ring))

end
end Crease.Entropy.Breadth.Cover
