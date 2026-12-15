import MatrixBalance
import MomentCount
import Mathlib.Data.Fintype.Sum

/-! Use the same balance predicate for variable identification, ordered
decoding and unique unordered sums. The last proof shares the permutation
lemma used in the Fourier moment calculation. -/
namespace Crease.Transfer
open Finset
noncomputable section
variable {R I J : Type*} [Fintype I] [Fintype J] {E : Set ℝ}

/-- Identify variables along π, adding the columns in each fiber. -/
noncomputable def collapse (A : R → I → ℝ) (π : I → J) (r : R) (j : J) : ℝ := by
  classical
  exact ∑ i with π i = j, A r i

theorem collapse_row (A : R → I → ℝ) (π : I → J) (x : J → ℝ) (r : R) :
    rowValue (collapse A π) x r = rowValue A (x ∘ π) r := by
  classical
  unfold rowValue collapse
  refine Eq.trans ?_ (sum_fiberwise univ π (fun i => A r i * (x ∘ π) i))
  refine sum_congr rfl fun j _ => ?_
  rw [sum_mul]
  exact sum_congr rfl fun i hi => by rw [Function.comp_apply,(mem_filter.mp hi).2]

theorem collapse_balanced {V : Type*} (A : R → I → ℝ) (π : I → J) (x : J → V) :
    Balanced (collapse A π) x ↔ Balanced A (x ∘ π) := by
  simp only [balanced_iff, collapse_row, Function.comp_assoc]

theorem OnlyBalanced.collapse {A : R → I → ℝ} (h : OnlyBalanced A E) (π : I → J) :
    OnlyBalanced (Crease.Transfer.collapse A π) E := by
  intro x hx sol
  exact (collapse_balanced A π x).mpr
    (h _ (fun i => hx (π i)) fun r => (collapse_row A π x r).symm.trans (sol r))

/-- Write W x = W y as one homogeneous system. -/
noncomputable def paired (W : R → I → ℝ) (r : R) : I ⊕ I → ℝ :=
  Sum.elim (W r) (fun i => -W r i)

theorem paired_row (W : R → I → ℝ) (z : I ⊕ I → ℝ) (r : R) :
    rowValue (paired W) z r = rowValue W (z ∘ Sum.inl) r - rowValue W (z ∘ Sum.inr) r := by
  simp [rowValue, paired, Fintype.sum_sum_type, sum_neg_distrib, sub_eq_add_neg]

theorem paired_iff (W : R → I → ℝ) :
    OnlyBalanced (paired W) E ↔
      ∀ x y : I → ℝ, (∀ i, x i ∈ E) → (∀ i, y i ∈ E) →
        rowValue W x = rowValue W y → ∀ f : ℝ → ℝ, rowValue W (f ∘ x) = rowValue W (f ∘ y) := by
  constructor
  · intro h x y hx hy eq f
    have b := h (Sum.elim x y) (fun i => by cases i with
      | inl i => exact hx i
      | inr i => exact hy i) (fun r => by rw [paired_row]; exact sub_eq_zero.mpr (congrFun eq r))
    exact funext fun r => sub_eq_zero.mp ((paired_row W (f ∘ Sum.elim x y) r).symm.trans
      (balanced_iff.mp b f r))
  · intro h z hz sol
    apply balanced_iff.mpr
    have eq := funext fun r => sub_eq_zero.mp ((paired_row W z r).symm.trans (sol r))
    intro f r
    rw [paired_row]
    exact sub_eq_zero.mpr (congrFun (h _ _ (fun i => hz (.inl i)) (fun i => hz (.inr i)) eq f) r)

/-- Property N, phrased as injectivity on the vertices of a cube. -/
def SubsetUnique (W : R → I → ℝ) : Prop :=
  ∀ a b : I → ℝ, (∀ i, a i = 0 ∨ a i = 1) → (∀ i, b i = 0 ∨ b i = 1) →
    rowValue W a = rowValue W b → a = b

theorem ordered_iff {W : R → I → ℝ} (uniq : SubsetUnique W) :
    OnlyBalanced (paired W) E ↔
      ∀ x y : I → ℝ, (∀ i, x i ∈ E) → (∀ i, y i ∈ E) →
        rowValue W x = rowValue W y → x = y := by
  rw [paired_iff]
  constructor
  · intro h x y hx hy eq
    funext i
    let f := fun u : ℝ => if x i = u then (1:ℝ) else 0
    have binary (u) : f u = 0 ∨ f u = 1 := by unfold f; split <;> simp
    have e := uniq _ _ (fun j => binary (x j)) (fun j => binary (y j)) (h x y hx hy eq f)
    by_contra ne
    have hi : f (x i) = f (y i) := congrFun e i
    simp [f,ne] at hi
  · intro h x y hx hy eq f
    rw [h x y hx hy eq]

/-- Unique unordered sums of h elements, allowing repetitions. -/
def Bh (h : ℕ) (E : Set ℝ) : Prop :=
  ∀ x y : Fin h → ℝ, (∀ i, x i ∈ E) → (∀ i, y i ∈ E) →
    (∑ i, x i) = (∑ i, y i) → ∃ σ : Equiv.Perm (Fin h), ∀ i, x (σ i) = y i

theorem unordered_iff (h : ℕ) :
    OnlyBalanced (paired (fun (_ : Unit) (_ : Fin h) => (1:ℝ))) E ↔ Bh h E := by
  classical
  rw [paired_iff]
  simp only [rowValue, one_mul, funext_iff, Function.comp_apply, forall_const]
  constructor
  · intro H x y hx hy eq
    apply match_column
    intro v
    have e := H x y hx hy eq (fun z => if z = v then (1:ℝ) else 0)
    simp only [sum_boole] at e
    exact_mod_cast e
  · intro H x y hx hy eq f
    obtain ⟨σ,p⟩ := H x y hx hy eq
    exact (Equiv.sum_comp σ (fun i => f (x i))).symm.trans (sum_congr rfl fun i _ => congrArg f (p i))

#print axioms OnlyBalanced.collapse
#print axioms ordered_iff
#print axioms unordered_iff
end
end Crease.Transfer
