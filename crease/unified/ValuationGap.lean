import ValuationAlphabet
import Specialize

/-! Give the prime-power alphabets to the common real matrix interface. -/
namespace Crease.Transfer
open Finset
noncomputable section

noncomputable def primeMatrix (p h r : ℕ) (k : Fin r) (i : Fin h) : ℝ :=
  (p : ℝ)^i.val * (i.val : ℝ)^k.val

theorem prime_gap_iff (p h r : ℕ) {S : Set ℝ} (lat : ∀ x ∈ S, ∃ z : ℤ, (z:ℝ) = x) :
    UnitGap (paired (primeMatrix p h r)) S ↔ OnlyBalanced (paired (primeMatrix p h r)) S := by
  let V (k : Fin r) (i : Fin h) : ℤ := (p : ℤ)^i.val * (i.val : ℤ)^k.val
  let Z (k : Fin r) : Fin h ⊕ Fin h → ℤ := Sum.elim (V k) (fun i => -V k i)
  have eqZ : (fun k i => (Z k i : ℝ)) = paired (primeMatrix p h r) := by
    funext k z
    cases z <;> simp [paired, Z, V, primeMatrix]
  have bridge := integer_gap_iff Z lat
  rw [eqZ] at bridge
  exact bridge

/-- Exact integer uniqueness implies the required gap for one shared
alphabet in the paired system, with r/h attained in the unpadded width. -/
theorem valuation_gap {p h r : ℕ} [Fact p.Prime] (hr : 0 < r)
    (rh : r ≤ h) (hp : h ≤ p) (b : ℕ) :
    ∃ a : Fin (p^(r*b)) ↪ ℝ,
      (∀ j, a j ∈ Set.Icc 0 ((↑(p^(h*b) : ℕ) : ℝ) - 1)) ∧
      (∀ j, ∃ z : ℤ, (z : ℝ) = a j) ∧
      UnitGap (paired (primeMatrix p h r)) (Set.range a) := by
  obtain ⟨A, inject⟩ := valuation_alphabet hr rh hp b
  let a : Fin (p^(r*b)) ↪ ℝ := ⟨fun i => (A i).val, by
    intro x y eq
    exact A.injective (Fin.ext (Nat.cast_injective eq))⟩
  refine ⟨a, ?_, fun j => ⟨(A j).val, Int.cast_natCast _⟩, ?_⟩
  · intro j
    change (↑(A j).val : ℝ) ∈ _
    exact ⟨Nat.cast_nonneg _, le_sub_iff_add_le.mpr (by exact_mod_cast (A j).isLt)⟩
  have lattice : ∀ x ∈ Set.range a, ∃ n : ℤ, (n : ℝ) = x := by
    rintro _ ⟨j, rfl⟩
    exact ⟨(A j).val, Int.cast_natCast _⟩
  apply (prime_gap_iff p h r lattice).mpr
  rw [paired_iff]
  intro x y hx hy eq f
  choose u hu using hx
  choose v hv using hy
  have recover : u = v := by
    apply inject
    funext k
    have row := congrFun eq k
    simp only [rowValue, primeMatrix, ← hu, ← hv, a, Function.Embedding.coeFn_mk] at row
    dsimp only
    exact_mod_cast row
  have same : x = y := by
    funext i
    rw [← hu, ← hv, recover]
  rw [same]

#print axioms valuation_gap
end
end Crease.Transfer
