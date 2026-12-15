import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.EquivFin

/-!
One bit per letter suffices to test every finite prefix. A path is indexed
from zero. The pair of a prefix length and a serial number is itself the
stage at which to test for that prefix, necessarily after reading it.
-/
namespace Crease.Transfer

/-- Quotient by two recovers the fresh index. At the appropriate stage,
parity tests membership of any prescribed prefix cylinder. -/
theorem one_bit_tags (K : ℕ → ℕ) :
    ∃ symbol : (j : ℕ) → ((i : ℕ) → Fin (K i / 2)) → Fin (K j),
      (∀ j a b, symbol j a = symbol j b → a j = b j) ∧
      (∀ j a b, (∀ i ≤ j, a i = b i) → symbol j a = symbol j b) ∧
      (∀ n : ℕ, ∀ a : (i : ℕ) → Fin (K i / 2), ∃ j ≥ n, ∃ read : Fin (K j) → Prop,
        ∀ b, read (symbol j b) ↔ ∀ i < n, b i = a i) := by
  let Path := (i : ℕ) → Fin (K i / 2)
  let Word (n : ℕ) := (i : Fin n) → Fin (K i / 2)
  let number (n : ℕ) (a : Path) := ((Fintype.equivFin (Word n)) (fun i => a i)).val
  have same (n : ℕ) (a b : Path) :
      number n a = number n b ↔ ∀ i < n, a i = b i := by
    constructor
    · intro e i hi
      exact congrFun ((Fintype.equivFin (Word n)).injective
        (a₁ := fun i => a i) (a₂ := fun i => b i) (Fin.ext e)) ⟨i,hi⟩
    · intro h
      have eq : (fun i : Fin n => a i) = (fun i : Fin n => b i) :=
        funext fun i => h i i.isLt
      unfold number
      rw [eq]
  let bit (j : ℕ) (a : Path) :=
    if number (Nat.unpair j).1 a = (Nat.unpair j).2 then 1 else 0
  have small (j : ℕ) (a : Path) : bit j a ≤ 1 := by unfold bit; split <;> decide
  let code (j : ℕ) (a : Path) : Fin (K j) :=
    ⟨2 * (a j).val + bit j a, by have := small j a; have := (a j).isLt; omega⟩
  refine ⟨code, ?_, ?_, ?_⟩
  · intro j a b h
    have value : 2 * (a j).val + bit j a = 2 * (b j).val + bit j b := congrArg Fin.val h
    have ha := small j a
    have hb := small j b
    exact Fin.ext (by omega)
  · intro j a b h
    have eq := (same (Nat.unpair j).1 a b).mpr
      (fun i hi => h i (hi.le.trans (Nat.unpair_left_le j)))
    apply Fin.ext
    simp only [code, bit, eq, h j le_rfl]
  · intro n a
    let j := Nat.pair n (number n a)
    refine ⟨j, Nat.left_le_pair _ _, fun s => s.val % 2 = 1, ?_⟩
    intro b
    have parity : (code j b).val % 2 = bit j b := by
      have := small j b
      simp only [code]
      omega
    change (code j b).val % 2 = 1 ↔ _
    rw [parity, ← same n b a]
    simp [bit, j, Nat.unpair_pair]

#print axioms one_bit_tags
end Crease.Transfer
