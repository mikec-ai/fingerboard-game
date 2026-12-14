import Mathlib.Data.Real.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-! Count words by symbol multiplicity. No arithmetic assumptions on the
alphabet beyond being a nonempty finite set of real numbers. -/

namespace Weights
open Finset

/-- Pigeonhole the complete domain, allowing empty fibers in the codomain. -/
theorem large_fiber {U V : Type*} [Fintype U] [Fintype V] [DecidableEq V]
    (f : U → V) (u : U) :
    ∃ v : V, (univ.filter fun x => f x = v).Nonempty ∧
      Fintype.card U ≤ (univ.filter fun x => f x = v).card * Fintype.card V := by
  let c := fun v : V => (univ.filter fun x => f x = v).card
  obtain ⟨v, _, hv⟩ := univ.exists_max_image c ⟨f u, mem_univ _⟩
  refine ⟨v, card_pos.mp (lt_of_lt_of_le ?_ (hv (f u) (mem_univ _))), ?_⟩
  · exact card_pos.mpr ⟨u, mem_filter.mpr ⟨mem_univ _, rfl⟩⟩
  · calc
      Fintype.card U = ∑ v, c v := by
        simpa [c] using (univ.sum_fiberwise f (fun _ => (1 : ℕ))).symm
      _ ≤ ∑ _ : V, c v := sum_le_sum hv
      _ = _ := by simp [c, Nat.mul_comm]

/-- A large sphere inside a Cartesian power, with a cardinality bound on
the real words themselves after dropping the alphabet membership proofs. -/
theorem exists_sphere (A : Finset ℝ) (ha : A.Nonempty) (n : ℕ) :
    ∃ (W : Finset (Fin n → ℝ)) (r : ℝ), W.Nonempty ∧
      A.card ^ n ≤ W.card * (n+1) ^ A.card ∧
      (∀ w ∈ W, ∀ j, w j ∈ A) ∧ (∀ w ∈ W, ∑ j, (w j)^2 = r) := by
  classical
  obtain ⟨a, ha'⟩ := ha
  let hist : (Fin n → ↥A) → (↥A → Fin (n+1)) :=
    fun w x => ⟨(univ.filter fun j => w j = x).card, Nat.lt_succ_of_le
      ((card_filter_le _ _).trans (by simp))⟩
  obtain ⟨v, hv, hc⟩ := large_fiber hist (fun _ => ⟨a, ha'⟩)
  let words := univ.filter fun w => hist w = v
  let forget : (Fin n → ↥A) → (Fin n → ℝ) := fun w j => (w j).val
  have hinj : Function.Injective forget := by
    intro w z heq
    exact funext fun j => Subtype.ext (congrFun heq j)
  refine ⟨words.image forget, ∑ x : ↥A, (v x).val • (x.val)^2, hv.image forget, ?_, ?_, ?_⟩
  · rw [card_image_of_injective _ hinj]
    simpa only [Fintype.card_fun, Fintype.card_fin, Fintype.card_coe] using hc
  · intro y hy j
    obtain ⟨w, _, rfl⟩ := mem_image.mp hy
    exact (w j).property
  · intro y hy
    obtain ⟨w, hw, rfl⟩ := mem_image.mp hy
    rw [← (mem_filter.mp hw).2]
    have h := sum_fiberwise_of_maps_to' (s := univ) (t := univ) (g := w)
      (fun _ _ => mem_univ _) (fun x => (x.val)^2)
    simpa only [sum_const] using h.symm

end Weights

#print axioms Weights.large_fiber
#print axioms Weights.exists_sphere
