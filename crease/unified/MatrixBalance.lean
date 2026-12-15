import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith

/-! A tuple is balanced if its equal-value classes each carry zero total
coefficient in every row. The equivalent test by all scalar functions is
convenient for translations and requires no common permutation of digits. -/
namespace Crease.Transfer
open Finset
noncomputable section

variable {R I V W : Type*} [Fintype I] {A : R → I → ℝ}

noncomputable def rowValue (A : R → I → ℝ) (x : I → ℝ) (r : R) : ℝ :=
  ∑ i, A r i * x i

def Balanced (A : R → I → ℝ) (x : I → V) : Prop := by
  classical
  exact ∀ r v, (∑ i with x i = v, A r i) = 0

theorem balanced_iff {x : I → V} :
    Balanced A x ↔ ∀ f : V → ℝ, ∀ r, rowValue A (f ∘ x) r = 0 := by
  classical
  constructor
  · intro bal f r
    have mem : ∀ i ∈ (univ : Finset I), x i ∈ univ.image x :=
      fun i h => mem_image_of_mem _ h
    unfold rowValue
    rw [← sum_fiberwise_of_maps_to mem]
    refine sum_eq_zero fun v _ => ?_
    calc
      _ = (∑ i with x i = v, A r i) * f v := by
        rw [sum_mul]
        exact sum_congr rfl fun i h => by rw [Function.comp_apply, (mem_filter.mp h).2]
      _ = 0 := by rw [bal r v, zero_mul]
  · intro h r v
    have test := h (fun w => if w = v then 1 else 0) r
    simpa only [rowValue, Function.comp_apply, mul_ite, mul_zero, mul_one, sum_filter] using test

theorem Balanced.map {x : I → V} (bal : Balanced A x) (g : V → W) :
    Balanced A (g ∘ x) :=
  balanced_iff.mpr fun f => balanced_iff.mp bal (f ∘ g)

/-- On the finitely many entries used in a putative solution, it suffices
that knowing the label determines the target. -/
theorem Balanced.factor {x : I → V} {y : I → W} (bal : Balanced A x)
    (det : Function.FactorsThrough y x) : Balanced A y := by
  apply balanced_iff.mpr
  intro f
  have h : Function.FactorsThrough (f ∘ y) x := fun _ _ e => congrArg f (det e)
  rw [← h.extend_comp (fun _ => 0)]
  exact balanced_iff.mp bal _

theorem Balanced.zero {x : I → ℝ} (bal : Balanced A x) : ∀ r, rowValue A x r = 0 :=
  balanced_iff.mp bal id

/-- Strictly below the unit threshold in every row forces balance.
A nontrivial tuple with a gap of exactly one is allowed. -/
def UnitGap (A : R → I → ℝ) (S : Set ℝ) : Prop :=
  ∀ x : I → ℝ, (∀ i, x i ∈ S) → (∀ r, |rowValue A x r| < 1) → Balanced A x

def OnlyBalanced (A : R → I → ℝ) (S : Set ℝ) : Prop :=
  ∀ x : I → ℝ, (∀ i, x i ∈ S) → (∀ r, rowValue A x r = 0) → Balanced A x

theorem UnitGap.exact_solutions {S : Set ℝ} (gap : UnitGap A S) : OnlyBalanced A S :=
  fun x hx hz => gap x hx fun r => by rw [hz, abs_zero]; exact zero_lt_one

/-- Integer matrices on integer alphabets pay no separation penalty. -/
theorem integer_gap_iff (Z : R → I → ℤ) {S : Set ℝ}
    (lattice : ∀ s ∈ S, ∃ z : ℤ, (z : ℝ) = s) :
    UnitGap (fun r i => (Z r i : ℝ)) S ↔ OnlyBalanced (fun r i => (Z r i : ℝ)) S := by
  refine ⟨UnitGap.exact_solutions, ?_⟩
  intro clean x hx small
  choose z hz using fun i => lattice (x i) (hx i)
  apply clean x hx
  intro r
  have cast : rowValue (fun r i => (Z r i : ℝ)) x r = ((∑ i, Z r i * z i : ℤ) : ℝ) := by
    simp only [rowValue, Int.cast_sum, Int.cast_mul, hz]
  rw [cast]
  by_cases eq : (∑ i, Z r i * z i) = 0
  · rw [eq, Int.cast_zero]
  · have low : (1 : ℝ) ≤ |((∑ i, Z r i * z i : ℤ) : ℝ)| := by exact_mod_cast Int.one_le_abs eq
    exact (not_lt_of_ge low (cast ▸ small r)).elim

#print axioms balanced_iff
#print axioms integer_gap_iff
end
end Crease.Transfer
