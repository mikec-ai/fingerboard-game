import PoolLaw
import Mathlib.Logic.Equiv.Fin.Basic

/-! The product alphabet in physical column order. Interleaving the d
lanes permutes positions, preserving weight and Hamming loss exactly. -/
namespace Crease.Law.Oracle
open Finset
noncomputable section
variable {d K : ℕ}

def weave (x : Fin d → Pool.Word K) : Pool.Word (K*d) :=
  fun u => x (finProdFinEquiv.symm u).2 (finProdFinEquiv.symm u).1

lemma weave_get (x : Fin d → Pool.Word K) (i : Fin d) (j : Fin K) :
    weave x (finProdFinEquiv (j,i)) = x i j := by simp only [weave,Equiv.symm_apply_apply]

private lemma weave_sum (f : Fin (K*d) → ℝ) :
    ∑ t, f t = ∑ i : Fin d, ∑ j : Fin K, f (finProdFinEquiv (j,i)) := by
  rw [← Equiv.sum_comp finProdFinEquiv f,Fintype.sum_prod_type,sum_comm]

theorem weave_weight (x : Fin d → Pool.Word K) :
    Pool.weight (weave x) = ∑ i, Pool.weight (x i) := by
  unfold Pool.weight
  rw [weave_sum]
  simp only [weave_get]

theorem weave_hamming (x y : Fin d → Pool.Word K) :
    Pool.hamming (weave x) (weave y) = ∑ i, Pool.hamming (x i) (y i) := by
  unfold Pool.hamming
  rw [weave_sum]
  simp only [weave_get]

end
end Crease.Law.Oracle
