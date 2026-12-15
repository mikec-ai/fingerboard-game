import Mathlib.Data.Fintype.Perm
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Logic.Equiv.Basic

/-!
Exact type classes for disjoint blocks. The finite position type I can
be Fin M and the letter types can be binary k-blocks. A reference word
specifies integer counts without imposing any positivity hypothesis.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype
open scoped Classical
noncomputable section

variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

/-- Number of occurrences of a given symbol. -/
def freq (x : I → A) (a : A) : ℕ := card {i // x i = a}

abbrev Words (x : I → A) := {u : I → A // ∀ a, freq u a = freq x a}

def multiplicity (x : I → A) := ∏ a, (freq x a).factorial

omit [Fintype A] in
theorem freq_perm (x : I → A) (e : Equiv.Perm I) (a : A) :
    freq (x ∘ e) a = freq x a :=
  card_congr (Equiv.subtypeEquivOfSubtype (p := fun i => x i = a) e)

/-- Rearrange the reference word to obtain any other member of the class. -/
def reorder (x : I → A) (u : Words x) : Equiv.Perm I :=
  Equiv.ofFiberEquiv (f := u.val) (g := x) (fun a => equivOfCardEq (u.property a))

omit [Fintype A] in
theorem reorder_spec (x : I → A) (u : Words x) (i : I) :
    x (reorder x u i) = u.val i :=
  Equiv.ofFiberEquiv_map (f := u.val) (g := x) (fun a => equivOfCardEq (u.property a)) i

private def orbit (x : I → A) (e : Equiv.Perm I) : Words x :=
  ⟨x ∘ e, freq_perm x e⟩

private def onLetters (x : I → A) (u : Words x) :
    {e // orbit x e = u} ≃ (∀ a, {i // u.val i = a} ≃ {i // x i = a}) where
  toFun p a := Equiv.subtypeEquiv p.val fun i => by
    have h : x (p.val i) = u.val i := congrFun (congrArg Subtype.val p.property) i
    exact h.symm ▸ Iff.rfl
  invFun g := ⟨Equiv.ofFiberEquiv g, Subtype.ext (funext (Equiv.ofFiberEquiv_map g))⟩
  left_inv p := by
    apply Subtype.ext
    apply Equiv.ext
    intro i
    rfl
  right_inv g := by
    funext a
    apply Equiv.ext
    rintro ⟨i, rfl⟩
    rfl

private theorem fiber_size (x : I → A) (u : Words x) :
    card {e // orbit x e = u} = multiplicity x := by
  rw [card_congr (onLetters x u),card_pi]
  apply Finset.prod_congr rfl
  intro a _
  rw [card_equiv (equivOfCardEq (u.property a))]
  exact congrArg Nat.factorial (u.property a)

/-- The integer identity |T(x)| ∏ₐ nₐ! = M!. -/
theorem words_count (x : I → A) :
    card (Words x) * multiplicity x = (card I).factorial := by
  have h := card_congr (Equiv.sigmaFiberEquiv (orbit x))
  rw [card_sigma,card_perm] at h
  simpa only [fiber_size, Finset.sum_const, Finset.card_univ, Nat.nsmul_eq_mul] using h

end
end Crease.Entropy.Breadth.Cover
