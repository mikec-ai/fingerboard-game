import Energy

/-!
The exact formula for the number of equal sums in a full interval is
unnecessary. Enlarging the interval by m positions adds only quadruples
with at least one entry in the new fringe. There are four ways to choose
that entry, and after two more entries are fixed the last one is forced.
-/
open Finset
namespace Midpoint

def big (n m : ℕ) : Bag := Ico (-(m:ℤ)) (n:ℤ)

private theorem rotate (B L : Bag) :
    #(rect B B B L) ≤ #B * #B * #L := by
  refine le_trans ?_ (three_free B B L B)
  refine card_le_card_of_injOn (fun x => (x.1,(x.2.2,x.2.1))) ?_ ?_
  · intro x hx
    obtain ⟨ha,hb,hc,hd,he⟩ := mem_rect.mp hx
    exact mem_rect.mpr ⟨ha,hb,hd,hc,by show x.1.1 + x.1.2 = x.2.2 + x.2.1; omega⟩
  · rintro ⟨⟨a,b⟩,c,d⟩ _ ⟨⟨e,f⟩,g,h⟩ _ he
    simp only [Prod.mk.injEq] at *
    tauto

private theorem grow (n m : ℕ) :
    E (big n m) ≤ D n + 4 * m * (n+m)^2 := by
  let B := big n m
  let L : Bag := Ico (-(m:ℤ)) 0
  have hb : #B = n + m := by simp [B, big, Int.card_Ico]; omega
  have hl : #L = m := by simp [L, Int.card_Ico]
  have h :
      boxQ B ⊆ boxQ (win n) ∪ rect L B B B ∪ rect B L B B ∪
        rect B B L B ∪ rect B B B L := by
    intro x hx
    simp only [boxQ, B, big, L, mem_union, mem_rect, mem_win, mem_Ico] at hx ⊢
    grind
  calc
    E B ≤ _ := card_le_card h
    _ ≤ #(boxQ (win n)) + #(rect L B B B) + #(rect B L B B) +
        #(rect B B L B) + #(rect B B B L) := by
      refine (card_union_le _ _).trans (Nat.add_le_add_right ?_ _)
      refine (card_union_le _ _).trans (Nat.add_le_add_right ?_ _)
      refine (card_union_le _ _).trans (Nat.add_le_add_right ?_ _)
      exact card_union_le _ _
    _ ≤ D n + (#L * #B * #B) + (#B * #L * #B) + (#B * #B * #L) + (#B * #B * #L) :=
      Nat.add_le_add (Nat.add_le_add (Nat.add_le_add
        (Nat.add_le_add le_rfl (three_free L B B B)) (three_free B L B B))
        (three_free B B L B)) (rotate B L)
    _ = D n + 4 * m * (n+m)^2 := by rw [hb, hl]; ring

theorem boundary {n m : ℕ} (hn : 0 < n) (hm : 2^24*m ≤ n) :
    1000000 * E (big n m) ≤ 1000001 * D n := by
  have he : 8 * (n+m) ≤ 9 * n := by omega
  have hf := Nat.mul_le_mul_left (8000000 * m) (Nat.pow_le_pow_left he 2)
  have hg := Nat.mul_le_mul_right (n^2) (show 648000000 * m ≤ 64 * n by omega)
  have hh : 8000000 * m * (n+m)^2 ≤ n^3 := by linarith only [hf,hg]
  linarith only [hh, dlow n hn, grow n m]

end Midpoint
