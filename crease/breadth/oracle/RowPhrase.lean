import OracleRow

/-! Reuse the greedy packer, integer dictionary, start positions and
light sets. Unlike a relay, an oracle must hit each bit exactly once.
The equality of light count and mass makes all phrase splits disjoint. -/
namespace Crease.Law.Oracle
open Finset Relay
noncomputable section
variable {m k S B W : ℕ}

def masks (D : Finset (List (Tile k))) : Finset (Tile m) :=
  (univ ×ˢ D).image (fun z => lights (step k) pattern z.1 z.2) ∪
  univ.image (fun a : Fin m => {a})

def hits (a : Fin m) (l : List (Tile m)) :=
  (l.filter fun u => decide (a ∈ u)).length

private theorem inventory (j : Fin m) (l : List (Tile k)) :
    (lights (step k) pattern j l).card ≤ mass card l := by
  induction l generalizing j with
  | nil => simp [lights,mass]
  | cons x l ih =>
    rw [lights,mass_cons]
    exact (card_union_le _ _).trans (Nat.add_le_add (pattern_bound _ _) (ih _))

private theorem split_lights (j : Fin m) (p q : List (Tile k)) :
    lights (step k) pattern j (p++q) =
    lights (step k) pattern j p ∪ lights (step k) pattern (startAfter (step k) j p) q := by
  induction p generalizing j with
  | nil => simp [lights,startAfter]
  | cons x l ih => simp [lights,startAfter,ih,union_assoc]

private theorem separated (j : Fin m) (p q : List (Tile k))
    (tight : (lights (step k) pattern j (p++q)).card = mass card (p++q)) :
    Disjoint (lights (step k) pattern j p)
      (lights (step k) pattern (startAfter (step k) j p) q) ∧
    (lights (step k) pattern (startAfter (step k) j p) q).card = mass card q := by
  rw [split_lights,mass_append] at tight
  rw [← card_union_eq_card_add_card]
  have := inventory j p
  have := inventory (startAfter (step k) j p) q
  have := card_union_le (lights (step k) pattern j p)
      (lights (step k) pattern (startAfter (step k) j p) q)
  omega

theorem phrases (D : Finset (List (Tile k))) (j : Fin m) (l : List (List (Tile k)))
    (ok : ∀ x ∈ l, x ∈ D)
    (tight : (lights (step k) pattern j l.flatten).card = mass card l.flatten) :
    ∃ v : List (Tile m), (∀ u ∈ v, u ∈ masks D) ∧ v.length = l.length ∧
      ∀ a, hits a v = if a ∈ lights (step k) pattern j l.flatten then 1 else 0 := by
  induction l generalizing j with
  | nil => exact ⟨[],by simp,rfl,by simp [hits,lights]⟩
  | cons x l ih =>
    rw [List.flatten_cons] at tight
    obtain ⟨dis,tail⟩ := separated j x l.flatten tight
    obtain ⟨v,sub,hv,lit⟩ := ih _ (List.forall_mem_cons.mp ok).2 tail
    let u := lights (step k) pattern j x
    have h : u ∈ masks D := mem_union_left _ (mem_image.mpr
      ⟨(j,x),mem_product.mpr ⟨mem_univ _,(List.forall_mem_cons.mp ok).1⟩,rfl⟩)
    refine ⟨u::v,List.forall_mem_cons.mpr ⟨h,sub⟩,by simp [hv],?_⟩
    intro a
    rw [List.flatten_cons,split_lights]
    by_cases b : a ∈ u
    · have ny := disjoint_left.mp dis b
      have e := lit a
      rw [if_neg ny] at e
      rw [if_pos (mem_union_left _ b)]
      simpa [hits,b] using e
    have b' : a ∉ lights (step k) pattern j x := b
    simpa [hits,b,b'] using lit a

theorem vocabulary (f : Tile k → ℕ) (hf : ∀ x, 0 < f x)
    (bound : ∀ x, f x ≤ W) (kraft : ∑ x, 2^(W - f x) ≤ 2^W)
    (budget : ∀ x, S*x.card ≤ B*f x) (hs : 0 < S) (hb : 0 < B) :
    ∃ D : Finset (List (Tile k)), (masks (m:=m) D).card ≤ m*(2^(S+1)-1)+m ∧
      (∀ u ∈ masks (m:=m) D, u.card ≤ B) ∧
      (∀ p, mass f p ≤ S → p ∈ D) := by
  obtain ⟨D,sz,all⟩ := dictionary hf bound kraft S
  let A := D.filter (fun p => mass f p ≤ S)
  refine ⟨A,?_,?_,fun p h => mem_filter.mpr ⟨all p h,h⟩⟩
  · apply (card_union_le _ _).trans
    apply (Nat.add_le_add card_image_le card_image_le).trans
    rw [card_product,card_univ,Fintype.card_fin]
    exact Nat.add_le_add_right (Nat.mul_le_mul_left _ ((card_filter_le _ _).trans (by omega))) _
  · intro u hu
    rcases mem_union.mp hu with h|h
    · obtain ⟨⟨j,l⟩,hl,rfl⟩ := mem_image.mp h
      have hcost : mass f l ≤ S := (mem_filter.mp (mem_product.mp hl).2).2
      apply (inventory j l).trans
      apply Nat.le_of_mul_le_mul_left _ hs
      have fee (p : List (Tile k)) : S*mass card p ≤ B*mass f p := by
        induction p with
        | nil => simp [mass]
        | cons x p ih =>
          rw [mass_cons,mass_cons,Nat.mul_add,Nat.mul_add]
          exact Nat.add_le_add (budget _) ih
      exact (fee l).trans ((Nat.mul_le_mul_left _ hcost).trans (Nat.mul_comm B S).le)
    obtain ⟨a,_,rfl⟩ := mem_image.mp h
    simpa

end
end Crease.Law.Oracle
