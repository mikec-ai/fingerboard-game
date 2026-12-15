import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Perm

/-! Signed 2m-th moments. Matching multiplicities in each column allow a
different permutation at every column. This is only a counting argument,
and does not assume consistency of the permutations across columns. -/
namespace Crease.Transfer
open Finset

variable {m r : ℕ}

/-- Group each of the two lists by its symbol, then match the two lists
inside each fiber. Repeated symbols are allowed. -/
theorem match_column {α : Type*} [DecidableEq α] (x y : Fin m → α)
    (h : ∀ a, #{k | x k = a} = #{k | y k = a}) :
    ∃ σ : Equiv.Perm (Fin m), ∀ k, x (σ k) = y k := by
  let e (a : α) : {k // y k = a} ≃ {k // x k = a} :=
    Fintype.equivOfCardEq (by rw [Fintype.card_subtype, Fintype.card_subtype, h])
  exact ⟨Equiv.ofFiberEquiv e, Equiv.ofFiberEquiv_map e⟩

/-- One fresh index for each of r coordinates, with different alphabet sizes. -/
abbrev IndexWord (L : Fin r → ℕ) := (i : Fin r) → Fin (L i)

/-- Positive and negative parts of a 2m-tuple of words. -/
abbrev MomentTerm (m : ℕ) (L : Fin r → ℕ) :=
  (Fin m → IndexWord L) × (Fin m → IndexWord L)

/-- The coefficient of every table entry is zero. -/
def SignedMatch (L : Fin r → ℕ) (p : MomentTerm m L) : Prop :=
  ∀ i a, #{k | p.1 k i = a} = #{k | p.2 k i = a}

theorem moment_term_card (m : ℕ) (L : Fin r → ℕ) :
    Fintype.card (MomentTerm m L) = (∏ i, L i)^(2*m) := by
  rw [Nat.two_mul, Nat.pow_add]
  simp only [MomentTerm, IndexWord, Fintype.card_prod, Fintype.card_fun,
    Fintype.card_pi, Fintype.card_fin]

/-- There are P^m choices of positive words. At most (m!)^r lists of
negative words survive for each of these choices, where P = ∏ i, L i. -/
theorem signed_match_count (m : ℕ) (L : Fin r → ℕ)
    [DecidablePred (SignedMatch (m:=m) L)] :
    #{p | SignedMatch (m:=m) L p} ≤ (∏ i, L i)^m * m.factorial^r := by
  let B := (Fin m → IndexWord L) × (Fin r → Equiv.Perm (Fin m))
  let decode (w : B) : MomentTerm m L := (w.1, fun k i => w.1 (w.2 i k) i)
  have cover : Set.SurjOn decode (↑(univ : Finset B))
      ↑(univ.filter (SignedMatch (m:=m) L)) := by
    intro p hp
    have matchAt (i : Fin r) := match_column (fun k => p.1 k i) (fun k => p.2 k i)
      ((mem_filter.mp hp).2 i)
    choose σ eq using matchAt
    exact ⟨(p.1,σ),mem_univ _,Prod.ext rfl (funext fun k => funext fun i => eq i k)⟩
  simpa only [B, card_univ, IndexWord, Fintype.card_prod, Fintype.card_fun,
    Fintype.card_pi, Fintype.card_perm, Fintype.card_fin] using
      card_le_card_of_surjOn decode cover

#print axioms signed_match_count
end Crease.Transfer
