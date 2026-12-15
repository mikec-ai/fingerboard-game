import CoverPartial

/-!
For a fixed integer table, each codeword can serve only a conditional
type class of inputs. The resulting upper estimate matches half_cover
to within one bit of log cardinality, without an asymptotic argument.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype
open scoped Classical
noncomputable section

variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

omit [Fintype A] [Fintype B] in
private theorem freq_eq (x : I → A) (y : I → B) (a : A) (b : B)
    (h : ∀ i, x i = a ↔ y i = b) : freq x a = freq y b :=
  card_congr (Equiv.subtypeEquivRight (p := fun i => x i = a) (q := fun i => y i = b) h)

omit [Fintype A] [Fintype B] in
private theorem freq_swap (x : I → A) (y : I → B) (a : A) (b : B) :
    freq (joint x y) (a,b) = freq (joint y x) (b,a) := by
  exact freq_eq _ _ _ _ (by intro i; simp [joint,and_comm])

omit [Fintype A] [Fintype B] in
theorem hit_swap {x : I → A} {y : I → B} {u : Words x} {v : Words y}
    (h : hit x y u v) : hit y x v u := by
  rintro ⟨b,a⟩
  rw [freq_swap,freq_swap y x]
  exact h (a,b)

/-- Biregularity of the joint type graph in both directions. -/
theorem edge_count (x : I → A) (y : I → B) :
    card (Words x) * hits x y = card (Words y) * hits y x := by
  let e : (Σ u : Words x, Matches x y u) ≃ (Σ v : Words y, Matches y x v) := {
    toFun := fun t => ⟨t.2.val,t.1,hit_swap t.2.property⟩
    invFun := fun t => ⟨t.2.val,t.1,hit_swap t.2.property⟩
    left_inv := fun _ => rfl
    right_inv := fun _ => rfl }
  have h := card_congr e
  rw [card_sigma,card_sigma] at h
  simpa only [matches_regular, Finset.sum_const, Finset.card_univ, Nat.nsmul_eq_mul] using h

private theorem one_hit_per_input (x : I → A) (y : I → B) (r : ℕ) (l : Fin r → Words y) :
    covered x y l ≤ r * hits y x := by
  let f : {u : Words x // ∃ i, hit x y u (l i)} → (Σ i, Matches y x (l i)) :=
    fun t => ⟨t.property.choose,t.val,hit_swap t.property.choose_spec⟩
  have hf : Function.Injective f := by
    intro u v h
    exact Subtype.ext (congrArg (fun t => t.2.val) h)
  have h := card_le_of_injective f hf
  rw [card_sigma] at h
  simpa only [covered,matches_regular,Finset.sum_const,Finset.card_univ,
    Fintype.card_fin,Nat.nsmul_eq_mul] using h

/-- Every list obeys the converse to half_cover. -/
theorem cover_upper (x : I → A) (y : I → B) (r : ℕ) (l : Fin r → Words y) :
    (covered x y l : ℝ) ≤ card (Words x) * min 1 (r * chance x y) := by
  have hy : (0:ℝ) < card (Words y) := Nat.cast_pos.mpr (words_pos y)
  have hm : (card (Words x) : ℝ) * hits x y = card (Words y) * hits y x := by
    exact_mod_cast edge_count x y
  have he : (card (Words x) : ℝ) * chance x y = hits y x := by
    unfold chance
    rw [← mul_div_assoc,hm,mul_div_cancel_left₀ _ hy.ne']
  rw [mul_min_of_nonneg _ _ (Nat.cast_nonneg _),mul_one,mul_left_comm,he]
  have h : covered x y l ≤ card (Words x) := card_subtype_le _
  exact le_min (Nat.cast_le.mpr h) (by exact_mod_cast one_hit_per_input x y r l)

end
end Crease.Entropy.Breadth.Cover
