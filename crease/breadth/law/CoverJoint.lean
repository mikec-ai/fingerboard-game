import CoverTypes

/-!
The size of a conditional type class is independent of the input
representative. Count joint words once directly and once by projection.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype
open scoped Classical
noncomputable section

variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

def joint (x : I → A) (y : I → B) (i : I) := (x i, y i)

/-- The measured input/output table agrees in every cell, including zeros. -/
def hit (x : I → A) (y : I → B) (u : Words x) (v : Words y) : Prop :=
  ∀ ab, freq (joint u.val v.val) ab = freq (joint x y) ab

abbrev Matches (x : I → A) (y : I → B) (u : Words x) :=
  {v : Words y // hit x y u v}

private def split (x : I → A) (y : I → B) :
    Words (joint x y) ≃ Σ u : Words x, Matches x y u where
  toFun w := by
    have hw := reorder_spec (joint x y) w
    have h₁ : (fun i => (w.val i).1) = x ∘ reorder (joint x y) w :=
      funext fun i => congrArg Prod.fst (hw i).symm
    have h₂ : (fun i => (w.val i).2) = y ∘ reorder (joint x y) w :=
      funext fun i => congrArg Prod.snd (hw i).symm
    exact ⟨⟨fun i => (w.val i).1, by rw [h₁]; exact freq_perm x _⟩,
           ⟨⟨fun i => (w.val i).2, by rw [h₂]; exact freq_perm y _⟩,w.property⟩⟩
  invFun w := ⟨joint w.fst.val w.snd.val.val, w.snd.property⟩
  left_inv _ := rfl
  right_inv _ := rfl

private def changeInput (x : I → A) (y : I → B) (u w : Words x)
    (e : Equiv.Perm I) (he : ∀ i, u.val (e i) = w.val i) (v : Matches x y u) :
    Matches x y w :=
  ⟨⟨v.val.val ∘ e, fun b => (freq_perm v.val.val e b).trans (v.val.property b)⟩, by
    intro ab
    have h : joint w.val (v.val.val ∘ e) = joint u.val v.val.val ∘ e := by
      funext i
      exact Prod.ext (he i).symm rfl
    change freq (joint w.val (v.val.val ∘ e)) ab = _
    rw [h,freq_perm]
    exact v.property ab⟩

private def matchEquiv (x : I → A) (y : I → B) (u w : Words x) :
    Matches x y u ≃ Matches x y w := by
  let e := (reorder x w).trans (reorder x u).symm
  have he (i : I) : u.val (e i) = w.val i := by
    rw [← reorder_spec x u]
    simp [e, reorder_spec]
  have hf (i : I) : w.val (e.symm i) = u.val i := by
    rw [← he,Equiv.apply_symm_apply]
  exact {
    toFun := changeInput x y u w e he
    invFun := changeInput x y w u e.symm hf
    left_inv v := by
      apply Subtype.ext
      apply Subtype.ext
      funext i
      exact congrArg v.val.val (e.apply_symm_apply i)
    right_inv v := by
      apply Subtype.ext
      apply Subtype.ext
      funext i
      exact congrArg v.val.val (e.symm_apply_apply i)
  }

/-- Every u of the prescribed type permits exactly ∏ₐ nₐ! / ∏ₐᵦ nₐᵦ!
outputs of the prescribed marginal and joint type. No rounding. -/
theorem matches_count (x : I → A) (y : I → B) (u : Words x) :
    card (Matches x y u) * multiplicity (joint x y) = multiplicity x := by
  have h := card_congr (split x y)
  rw [card_sigma] at h
  have hc (w : Words x) : card (Matches x y w) = card (Matches x y u) :=
    card_congr (matchEquiv x y w u)
  simp only [hc, Finset.sum_const, Finset.card_univ, Nat.nsmul_eq_mul] at h
  apply Nat.eq_of_mul_eq_mul_left (card_pos_iff.mpr ⟨u⟩)
  rw [← Nat.mul_assoc,← h,words_count,words_count]

end
end Crease.Entropy.Breadth.Cover
