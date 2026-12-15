import CoverJoint
import Mathlib.Algebra.Order.BigOperators.Ring.Finset

/-!
Exact list averaging, including the partial coverage regime. Lists are
ordered draws with replacement. All cardinalities and comparisons are
integers, so rare hits and small lists need no asymptotic approximation.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype
open scoped Classical
noncomputable section

section Lists
variable {X Y : Type} [Fintype X] [Fintype Y] (R : X → Y → Prop) (r : ℕ)

def missed (l : Fin r → Y) := card {x // ∀ j, ¬ R x (l j)}

private def swap :
    (Σ l : Fin r → Y, {x // ∀ j, ¬ R x (l j)}) ≃
    (Σ x : X, {l : Fin r → Y // ∀ j, ¬ R x (l j)}) where
  toFun t := ⟨t.2.val, t.1, t.2.property⟩
  invFun t := ⟨t.2.val, t.1, t.2.property⟩
  left_inv _ := rfl
  right_inv _ := rfl

omit [Fintype X] in
private theorem avoid_count (x : X) :
    card {l : Fin r → Y // ∀ j, ¬ R x (l j)} = (card Y - card {y // R x y})^r := by
  rw [card_congr (Equiv.subtypePiEquivPi (p := fun (_ : Fin r) y => ¬ R x y))]
  rw [card_pi_const, card_subtype_compl]

/-- Double count missed (list,input) pairs by their input. -/
theorem list_average (h : ℕ) (regular : ∀ x, card {y // R x y} = h) :
    (∑ l : Fin r → Y, missed R r l) = card X * (card Y - h)^r := by
  have eq := card_congr (swap R r)
  rw [card_sigma,card_sigma] at eq
  simpa only [missed,avoid_count,regular,Finset.sum_const,Finset.card_univ,
    Nat.nsmul_eq_mul] using eq

theorem some_list [Nonempty Y] (h : ℕ) (regular : ∀ x, card {y // R x y} = h) :
    ∃ l : Fin r → Y, missed R r l * (card Y)^r ≤ card X * (card Y - h)^r := by
  have havg :
      (∑ l : Fin r → Y, missed R r l * (card Y)^r) ≤
      ∑ _ : Fin r → Y, card X * (card Y - h)^r := by
    rw [← Finset.sum_mul,list_average R r h regular,Finset.sum_const,
        Nat.nsmul_eq_mul, Finset.card_univ,card_pi_const,Nat.mul_comm]
  obtain ⟨l, _, hl⟩ := Finset.exists_le_of_sum_le Finset.univ_nonempty havg
  exact ⟨l, hl⟩

theorem full_list [Nonempty Y] (h : ℕ) (regular : ∀ x, card {y // R x y} = h)
    (small : card X * (card Y - h)^r < (card Y)^r) :
    ∃ l : Fin r → Y, ∀ x, ∃ j, R x (l j) := by
  obtain ⟨l, hl⟩ := some_list R r h regular
  refine ⟨l,fun x => ?_⟩
  by_contra bad
  have hm : 0 < missed R r l := card_pos_iff.mpr ⟨⟨x,not_exists.mp bad⟩⟩
  exact (not_le.mpr small) ((Nat.le_mul_of_pos_left _ hm).trans hl)

end Lists

variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

/-- Conditional type size as an exact factorial ratio. -/
def hits (x : I → A) (y : I → B) := multiplicity x / multiplicity (joint x y)

theorem matches_regular (x : I → A) (y : I → B) (u : Words x) :
    card (Matches x y u) = hits x y := by
  have hp : 0 < multiplicity (joint x y) := Finset.prod_pos fun _ _ => Nat.factorial_pos _
  unfold hits
  rw [← matches_count x y u, Nat.mul_div_cancel _ hp]

/-- A list meets the exact partial-coverage bound for every length,
including the zero-length list. -/
theorem type_list (x : I → A) (y : I → B) (r : ℕ) :
    ∃ l : Fin r → Words y, missed (hit x y) r l * (card (Words y))^r ≤
        card (Words x) * (card (Words y) - hits x y)^r := by
  letI : Nonempty (Words y) := ⟨⟨y,fun _ => rfl⟩⟩
  exact some_list (hit x y) r (hits x y) (matches_regular x y)

/-- One list covers *all* inputs of the given composition. Each selected
output has the exact output composition and the exact joint table. -/
theorem type_cover (x : I → A) (y : I → B) (r : ℕ)
    (small : card (Words x) * (card (Words y) - hits x y)^r < (card (Words y))^r) :
    ∃ l : Fin r → Words y, ∀ u : Words x, ∃ j, hit x y u (l j) := by
  letI : Nonempty (Words y) := ⟨⟨y,fun _ => rfl⟩⟩
  exact full_list (hit x y) r (hits x y) (matches_regular x y) small

end
end Crease.Entropy.Breadth.Cover
