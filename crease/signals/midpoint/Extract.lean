import Bands

open Finset
namespace Midpoint

def many (A : Bag) (n k : ℕ) : Prop :=
  ∃ v : ℤ, n ≤ k * #(fiber total (near A n) v) ∧ n ≤ k * #(fiber total (far A n) v)

private theorem pair_mass {A : Bag} (P : Finset Pair) (hP : P ⊆ A ×ˢ A) (t : Bag) :
    ∑ v ∈ t, #(fiber total P v) ≤ #A^2 := by
  unfold fiber
  rw [sum_card_fiberwise_eq_card_filter]
  exact (card_filter_le _ _).trans ((card_le_card hP).trans (by rw [card_product, sq]))

private theorem unpopular {A : Bag} {n k : ℕ} (h : ¬many A n k) :
    k * #(hits A n) ≤ 2 * n * #A^2 := by
  let t := (near A n).image total
  have hn : ∀ p ∈ near A n, total p ∈ t := fun _ hp => mem_image_of_mem _ hp
  have an := pair_mass (A := A) (near A n) (filter_subset _ _) t
  have af := pair_mass (A := A) (far A n) (filter_subset _ _) t
  unfold hits
  rw [histogram _ _ _ hn, mul_sum]
  calc
    _ ≤ ∑ v ∈ t, (n * #(fiber total (far A n) v) + n * #(fiber total (near A n) v)) := by
      refine sum_le_sum fun v _ => ?_
      by_cases hv : n ≤ k * #(fiber total (near A n) v)
      · have hf : k * #(fiber total (far A n) v) ≤ n :=
          le_of_not_ge fun he => h ⟨v,hv,he⟩
        rw [mul_comm (#(fiber total (near A n) v)), ← mul_assoc]
        exact le_add_left (Nat.mul_le_mul_right _ hf)
      · rw [← mul_assoc]
        exact le_add_right (Nat.mul_le_mul_right _ (le_of_not_ge hv))
    _ ≤ _ := by
      rw [sum_add_distrib, ← mul_sum, ← mul_sum]
      have := Nat.add_le_add (Nat.mul_le_mul_left n af) (Nat.mul_le_mul_left n an)
      convert this using 1
      ring

private theorem enough {n h q e : ℕ} (hn : 0 < n) (hq : 0 < q)
    (low : n^3 ≤ 4*q^4*e) (high : h^4 ≤ 2*n*e)
    (bad : 2^26*q^2*e ≤ 2000000*n*h^2) : False := by
  have he : 0 < e := Nat.pos_of_mul_pos_left ((show 0 < n^3 by positivity).trans_le low)
  have sqb := Nat.pow_le_pow_left bad 2
  have up := Nat.mul_le_mul_left (4000000000000*n^2) high
  have down := Nat.mul_le_mul_right (8000000000000*e) low
  have pos : 0 < q^4*e^2 := by positivity
  linarith only [sqb,up,down,pos]

theorem extract {A : Bag} {n q : ℕ} (hn : 0 < n) (hq : 0 < q)
    (ha : A ⊆ win n) (hd : D n ≤ 2*q^4*E A)
    (hc : E A ≤ 1000000 * #(hits A n)) : many A n (2^26 * q^2) := by
  by_contra h
  apply enough (h := #A) (q := q) (e := E A) hn hq _ (basic A ha)
  · have u := unpopular h
    have v := Nat.mul_le_mul_left (2^26 * q^2) hc
    linarith only [u,v]
  · linarith only [hd,dlow n hn]

private def shiftPair (b : ℤ) (p : Pair) := (p.1+b, p.2+b)

theorem shift_count {A B : Bag} {n : ℕ} {b : ℤ} (h : ∀ i ∈ A, i+b ∈ B) (l r v : ℤ) :
    #(fiber total (band A n l r) v) ≤ #(fiber total (band B n l r) (v+2*b)) := by
  refine card_le_card_of_injOn (shiftPair b) ?_ ?_
  · rintro ⟨x,y⟩ hp
    simp only [mem_coe, fiber, band, total, mem_filter, mem_product, shiftPair] at *
    exact ⟨⟨⟨h _ hp.1.1.1,h _ hp.1.1.2⟩,by omega⟩,by omega⟩
  · rintro ⟨x,y⟩ _ ⟨x',y'⟩ _ he
    simp only [shiftPair, Prod.mk.injEq] at *
    omega

theorem shift_many {A B : Bag} {n k : ℕ} {b : ℤ} (h : ∀ i ∈ A, i+b ∈ B)
    (hg : many A n k) : many B n k := by
  obtain ⟨v,hv,hw⟩ := hg
  exact ⟨v+2*b,hv.trans (Nat.mul_le_mul_left k (shift_count (n:=n) h 10 11 v)),
    hw.trans (Nat.mul_le_mul_left k (shift_count (n:=n) h 80 90 v))⟩

end Midpoint
