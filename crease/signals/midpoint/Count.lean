import Bands

open Finset
namespace Midpoint

/-- The coordinates in a width-m window after translating its origin to zero. -/
def slice (A : Bag) (m : ℕ) (b : ℤ) := (win m).filter fun x => x + b ∈ A

def fine (A : Bag) (m : ℕ) (y : Quad) :=
  rect (slice A m y.1.1) (slice A m y.1.2) (slice A m y.2.1) (slice A m y.2.2)

private def piece (A : Bag) (m : ℕ) (y : Quad) :=
  (fine A m y).image fun z => (z + y, z)

private theorem piece_card {A I : Bag} {m cap : ℕ} (hc : ∀ i ∈ I, E (slice A m i) ≤ cap)
    {y : Quad} (hy : y ∈ boxQ I) : #(piece A m y) ≤ cap := by
  apply le_trans card_image_le
  obtain ⟨a,b,c,d,_⟩ := mem_rect.mp hy
  have h : 4 * #(fine A m y) ≤ _ := mixed_bound _ _ _ _
  have ha := hc _ a
  have hb := hc _ b
  have hcc := hc _ c
  have hd := hc _ d
  omega

private theorem in_piece {A : Bag} {m : ℕ} {x z : Quad} (hx : x ∈ boxQ A)
    (hz : z ∈ boxQ (win m)) : (x,z) ∈ piece A m (x-z) := by
  refine mem_image.mpr ⟨z, ?_, ?_⟩
  · obtain ⟨a,b,c,d,_⟩ := mem_rect.mp hx
    obtain ⟨a',b',c',d',e⟩ := mem_rect.mp hz
    simp only [fine, mem_rect, slice, mem_filter, Prod.fst_sub, Prod.snd_sub,
      add_sub_cancel]
    exact ⟨⟨a',by simpa using a⟩,⟨b',by simpa using b⟩,⟨c',by simpa using c⟩,
      ⟨d',by simpa using d⟩,e⟩
  · simp

private theorem in_big {n m : ℕ} {A : Bag} (ha : A ⊆ win n)
    {x z : Quad} (hx : x ∈ boxQ A) (hz : z ∈ boxQ (win m)) :
    x-z ∈ boxQ (Ico (-(m:ℤ)) (n:ℤ)) := by
  have mem : ∀ a ∈ A, ∀ b ∈ win m, a - b ∈ Ico (-(m:ℤ)) (n:ℤ) := by
    intro a h b hb
    have h' := mem_win.mp (ha h)
    rw [mem_win] at hb
    rw [mem_Ico]
    omega
  obtain ⟨a,b,c,d,e⟩ := mem_rect.mp hx
  obtain ⟨a',b',c',d',e'⟩ := mem_rect.mp hz
  apply mem_rect.mpr
  exact ⟨mem _ a _ a',mem _ b _ b',mem _ c _ c',mem _ d _ d',by
    change (x.1.1-z.1.1)+(x.1.2-z.1.2) = (x.2.1-z.2.1)+(x.2.2-z.2.2)
    omega⟩

theorem count_bound {n m cap : ℕ} {A : Bag} (ha : A ⊆ win n) (hm : 2^24*m ≤ n)
    (hc : ∀ i ∈ Ico (-(m:ℤ)) (n:ℤ), E (slice A m i) ≤ cap) :
    E A * D m ≤ #(hits A n) * D m +
      (E (Ico (-(m:ℤ)) (n:ℤ)) - #(special n)) * cap := by
  let I := Ico (-(m:ℤ)) (n:ℤ)
  let bad := boxQ I \ special n
  have hsp : special n ⊆ boxQ I := by
    have sub : win n ⊆ I := by
      intro i hi
      rw [mem_win] at hi
      exact mem_Ico.mpr ⟨by omega,hi.2⟩
    intro y hy
    obtain ⟨a,b,c,d,e⟩ := mem_rect.mp (mem_filter.mp hy).1
    exact mem_rect.mpr ⟨sub a,sub b,sub c,sub d,e⟩
  have hcover : boxQ A ×ˢ boxQ (win m) ⊆
      (hits A n ×ˢ boxQ (win m)) ∪ bad.biUnion (piece A m) := by
    rintro ⟨x,z⟩ h
    obtain ⟨hx,hz⟩ := mem_product.mp h
    by_cases hs : x-z ∈ special n
    · exact mem_union_left _ (mem_product.mpr ⟨special_hits hm hx hz hs,hz⟩)
    · exact mem_union_right _ (mem_biUnion.mpr
        ⟨x-z,mem_sdiff.mpr ⟨in_big ha hx hz,hs⟩,in_piece hx hz⟩)
  have hbad : #(bad.biUnion (piece A m)) ≤ #bad * cap := by
    apply le_trans card_biUnion_le
    simpa only [smul_eq_mul] using sum_le_card_nsmul bad
      (fun y => #(piece A m y)) cap (fun _ hy => piece_card hc (mem_sdiff.mp hy).1)
  have hh := (card_le_card hcover).trans ((card_union_le _ _).trans
    (Nat.add_le_add_left hbad _))
  rw [card_product, card_product, show #bad = #(boxQ I) - #(special n)
    from card_sdiff_of_subset hsp] at hh
  exact hh

end Midpoint
