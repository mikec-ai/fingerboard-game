import CoverExponent

/-!
A converse for arbitrary output lists, including mixed compositions.
A criterion on joint counts can impose simultaneous weight and error
budgets. One minimizing empirical channel controls every admissible
table up to a polynomial factor.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype Real
open scoped Classical
noncomputable section
variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B] {r : ℕ}

/-- Accept a target if some single output meets the whole criterion. -/
def served (x : I → A) (R : (A × B → ℕ) → Prop) (l : Fin r → I → B) :=
  Finset.univ.filter (fun u : Words x => ∃ j, R (freq (joint u.val (l j))))

private abbrev Profiles (I A B : Type) [Fintype I] := A × B → Fin (card I + 1)

omit [Fintype A] in
private lemma freq_le (x : I → A) (a : A) : freq x a ≤ card I := card_subtype_le _

private def profileOf (x : I → A) (y : I → B) : Profiles I A B :=
  fun ab => ⟨freq (joint x y) ab,Nat.lt_succ_of_le (freq_le _ _)⟩

private def group (x : I → A) (R : (A × B → ℕ) → Prop) (l : Fin r → I → B)
    (t : Profiles I A B) :=
  Finset.univ.filter (fun u : Words x =>
    ∃ j, R (freq (joint u.val (l j))) ∧ profileOf u.val (l j) = t)

omit [Fintype A] [Fintype B] in
private theorem output_type {x : I → A} {y : I → B} (u : Words x) (v : I → B)
    (h : profileOf u.val v = profileOf x y) : ∀ b, freq v b = freq y b := by
  let w : Words (joint x y) := ⟨joint u.val v,fun ab => congrArg Fin.val (congrFun h ab)⟩
  have hv : v = y ∘ reorder (joint x y) w :=
    funext fun i => congrArg Prod.snd (reorder_spec (joint x y) w i).symm
  intro b
  rw [hv,freq_perm]

omit [Fintype A] [Fintype B] in
private theorem reference {x : I → A} (u : Words x) (v : I → B) :
    ∃ y : I → B, profileOf x y = profileOf u.val v := by
  let e := reorder x u
  let y := v ∘ e.symm
  have h : joint x y ∘ e = joint u.val v := by
    funext i
    exact Prod.ext (reorder_spec x u i) (congrArg v (e.symm_apply_apply i))
  refine ⟨y,funext fun ab => Fin.ext ?_⟩
  change freq (joint x y) ab = freq (joint u.val v) ab
  rw [← h,freq_perm]

private theorem group_count (x : I → A) (y : I → B) (R : (A × B → ℕ) → Prop)
    (l : Fin r → I → B) (hr : 0 < r) (hm : 0 < card I) :
    ((group x R l (profileOf x y)).card : ℝ) ≤
      exp (prediction x y r + uncertainty I A B) := by
  let v : Fin r → Words y := fun i =>
    if h : ∀ b, freq (l i) b = freq y b then ⟨l i,h⟩ else ⟨y,fun _ => rfl⟩
  apply le_trans _ ((sandwich x y hr hm).2 v)
  apply Nat.cast_le.mpr
  unfold covered
  rw [card_subtype]
  apply Finset.card_le_card
  intro u hu
  obtain ⟨i,_,eq⟩ := (Finset.mem_filter.mp hu).2
  refine Finset.mem_filter.mpr ⟨Finset.mem_univ _,i,?_⟩
  dsimp only [v]
  rw [dif_pos (output_type u (l i) eq)]
  exact fun ab => congrArg Fin.val (congrFun eq ab)

/-- An arbitrary list can meet the predicted count only up to a type
factor. In particular outputs may have different marginal types. -/
theorem mixed_upper (x : I → A) (y : I → B) (R : (A × B → ℕ) → Prop)
    (least : ∀ z, R (freq (joint x z)) → information x y ≤ information x z)
    (l : Fin r → I → B) (hr : 0 < r) (hm : 0 < card I) :
    ((served x R l).card : ℝ) ≤
      (card I + 1 : ℝ) ^ (card A * card B) * exp (prediction x y r + uncertainty I A B) := by
  have per (p : Profiles I A B) : ((group x R l p).card : ℝ) ≤
      exp (prediction x y r + uncertainty I A B) := by
    by_cases some : (group x R l p).Nonempty
    · obtain ⟨u,hu⟩ := some
      obtain ⟨i,hi,eq⟩ := (Finset.mem_filter.mp hu).2
      obtain ⟨z,hz⟩ := reference u (l i)
      have hz' : freq (joint x z) = freq (joint u.val (l i)) :=
        funext fun ab => congrArg Fin.val (congrFun hz ab)
      have cmp := least z (hz'.symm ▸ hi)
      rw [← eq,← hz]
      apply (group_count x z R l hr hm).trans
      apply exp_le_exp.mpr
      exact add_le_add_right (sub_le_sub_left
        (max_le_max le_rfl (sub_le_sub_right
          (mul_le_mul_of_nonneg_left cmp (Nat.cast_nonneg _)) _)) _) _
    · rw [Finset.not_nonempty_iff_eq_empty.mp some,Finset.card_empty,Nat.cast_zero]
      exact (exp_pos _).le
  have sub : served x R l ⊆ Finset.univ.biUnion (group x R l) := by
    intro u hu
    obtain ⟨i,hi⟩ := (Finset.mem_filter.mp hu).2
    exact Finset.mem_biUnion.mpr ⟨_,Finset.mem_univ _,
      Finset.mem_filter.mpr ⟨Finset.mem_univ _,i,hi,rfl⟩⟩
  apply (Nat.cast_le.mpr ((Finset.card_le_card sub).trans Finset.card_biUnion_le)).trans
  rw [Nat.cast_sum]
  apply (Finset.sum_le_sum (fun p _ => per p)).trans
  simp only [Finset.sum_const, Finset.card_univ,nsmul_eq_mul,Profiles,card_fun,
    card_fin,card_prod,Nat.cast_pow,Nat.cast_add,Nat.cast_one,le_refl]

end
end Crease.Entropy.Breadth.Cover
