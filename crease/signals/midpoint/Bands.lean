import Energy

open Finset
namespace Midpoint

/- A band describes the separation of the ordered pair, in hundredths of n.
   At scale S = n/2 this is also the radius in hundredths of S. -/
def band (A : Bag) (n : ℕ) (l r : ℤ) : Finset Pair :=
  (A ×ˢ A).filter fun p => l*n ≤ 100*(p.2-p.1) ∧ 100*(p.2-p.1) ≤ r*n

def near (A : Bag) (n : ℕ) := band A n 10 11
def far (A : Bag) (n : ℕ) := band A n 80 90
def hits (A : Bag) (n : ℕ) := collide total (near A n) (far A n)

def special (n : ℕ) := (boxQ (win n)).filter fun p =>
  101*(n:ℤ) ≤ 1000*(p.1.2-p.1.1) ∧ 1000*(p.1.2-p.1.1) ≤ 109*(n:ℤ) ∧
  805*(n:ℤ) ≤ 1000*(p.2.2-p.2.1) ∧ 1000*(p.2.2-p.2.1) ≤ 895*(n:ℤ)

private def spanZ (n a b : ℕ) := Ico (↑(a*n/1000) : ℤ) (↑(b*n/1000) : ℤ)

private theorem span_mem {n a b : ℕ} {x : ℤ} (hx : x ∈ spanZ n a b) :
    (a:ℤ)*n-1000 < 1000*x ∧ 1000*x < (b:ℤ)*n := by
  simp only [spanZ, mem_Ico] at hx
  rw [← Nat.cast_mul, ← Nat.cast_mul]
  omega

private def emit (v : ℤ × ℤ × ℤ) : Quad :=
  ((v.1 - v.2.1, v.1 + v.2.1), (v.1 - v.2.2, v.1 + v.2.2))

private theorem emit_le (n : ℕ) (hn : 2^24 ≤ n) :
    #(spanZ n 460 540) * (#(spanZ n 51 54) * #(spanZ n 405 445)) ≤ #(special n) := by
  rw [← card_product, ← card_product]
  refine card_le_card_of_injOn emit ?_ ?_
  · rintro ⟨z,t,u⟩ hv
    obtain ⟨hz,htu⟩ := mem_product.mp hv
    obtain ⟨ht,hu⟩ := mem_product.mp htu
    have h1 := span_mem hz
    have h2 := span_mem ht
    have h3 := span_mem hu
    norm_num at h1 h2 h3
    simp only [mem_coe, emit, special, mem_filter, boxQ, mem_rect, mem_win]
    omega
  · rintro ⟨z,t,u⟩ _ ⟨z',t',u'⟩ _ he
    simp only [emit, Prod.mk.injEq] at *
    omega

theorem special_large (n : ℕ) (hn : 2^24 ≤ n) :
    5 * D n ≤ 1000000 * #(special n) := by
  have z : 79*n ≤ 1000 * #(spanZ n 460 540) := by
    simp only [spanZ, Int.card_Ico]
    omega
  have t : 2*n ≤ 1000 * #(spanZ n 51 54) := by
    simp only [spanZ, Int.card_Ico]
    omega
  have u : 39*n ≤ 1000 * #(spanZ n 405 445) := by
    simp only [spanZ, Int.card_Ico]
    omega
  have prod := Nat.mul_le_mul z (Nat.mul_le_mul t u)
  have upper := emit_le n hn
  have lower := dhigh n
  linarith only [prod, upper, lower, Nat.zero_le (D n)]

theorem special_hits {n m : ℕ} (hm : 2^24*m ≤ n) {A : Bag} {x z : Quad}
    (hx : x ∈ boxQ A) (hz : z ∈ boxQ (win m)) (hs : x - z ∈ special n) :
    x ∈ hits A n := by
  obtain ⟨ha,hb,hc,hd,he⟩ := mem_rect.mp hx
  obtain ⟨za,zb,zc,zd,_⟩ := mem_rect.mp hz
  simp only [mem_win] at za zb zc zd
  have hh := (mem_filter.mp hs).2
  change 101*(n:ℤ) ≤ 1000*((x.1.2-z.1.2)-(x.1.1-z.1.1)) ∧
    1000*((x.1.2-z.1.2)-(x.1.1-z.1.1)) ≤ 109*(n:ℤ) ∧
    805*(n:ℤ) ≤ 1000*((x.2.2-z.2.2)-(x.2.1-z.2.1)) ∧
    1000*((x.2.2-z.2.2)-(x.2.1-z.2.1)) ≤ 895*(n:ℤ) at hh
  simp only [hits, collide, near, far, band, mem_filter, mem_product, total]
  exact ⟨⟨⟨⟨ha,hb⟩,by omega⟩,⟨⟨hc,hd⟩,by omega⟩⟩,he⟩

end Midpoint
