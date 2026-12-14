import Select

open Finset
namespace Midpoint

/-- Doubled radii of increasing pairs with sum v. Together with the midpoint
v/2 a doubled radius determines the ordered pair. -/
def radii (A : Bag) (n : ℕ) (l r v : ℤ) : Bag :=
  (fiber total (band A n l r) v).image fun p => p.2 - p.1

theorem mem_radii {A : Bag} {n : ℕ} {l r v d : ℤ} :
    d ∈ radii A n l r v ↔ l*n ≤ 100*d ∧ 100*d ≤ r*n ∧
    ∃ x ∈ A, ∃ y ∈ A, x + y = v ∧ y - x = d := by
  constructor
  · intro hd
    obtain ⟨⟨x,y⟩,hp,rfl⟩ := mem_image.mp hd
    simp only [fiber, band, total, mem_filter, mem_product] at hp
    exact ⟨hp.1.2.1,hp.1.2.2,x,hp.1.1.1,y,hp.1.1.2,hp.2,rfl⟩
  · rintro ⟨h1,h2,x,hx,y,hy,hv,rfl⟩
    exact mem_image.mpr ⟨(x,y),mem_filter.mpr ⟨mem_filter.mpr
      ⟨mem_product.mpr ⟨hx,hy⟩,h1,h2⟩,hv⟩,rfl⟩

theorem radii_card (A : Bag) (n : ℕ) (l r v : ℤ) :
    #(radii A n l r v) = #(fiber total (band A n l r) v) := by
  apply card_image_of_injOn
  rintro ⟨x,y⟩ hp ⟨x',y'⟩ hq he
  simp only [mem_coe, fiber, total, mem_filter, Prod.mk.injEq] at *
  omega

private theorem dyadic {W h : ℕ} (hp : 0 < h) (hw : h ≤ W) :
    ∃ a : ℕ, W ≤ 2^a*h ∧ 2^a*h ≤ 2*W := by
  have he : ∃ k : ℕ, W ≤ 2^k*h :=
    ⟨W,(show W < 2^W from Nat.lt_two_pow_self).le.trans (Nat.le_mul_of_pos_right _ hp)⟩
  refine ⟨Nat.find he,Nat.find_spec he,?_⟩
  cases hg : Nat.find he with
  | zero => simpa using (show h ≤ 2*W by omega)
  | succ i =>
    have hm : 2^i*h < W := lt_of_not_ge (Nat.find_min he (m:=i) (by omega))
    rw [pow_succ',mul_assoc]
    exact Nat.mul_le_mul_left _ hm.le

private theorem compare_pow {L a h W : ℕ} (hd : h ≤ W) (hq : 2^a * h ≤ 2*W) :
    2^(L*(a+1)) * h^(2*L) ≤ 2^(2*L) * W^(2*L) := by
  have h1 : 2^(a+1)*h^2 ≤ 2^2*W^2 := by
    rw [pow_succ']
    have h2 := Nat.mul_le_mul hq hd
    linarith only [h2]
  have h2 := Nat.pow_le_pow_left h1 L
  rw [Nat.mul_comm L, pow_mul, pow_mul h, pow_mul 2 2, pow_mul W, ← mul_pow, ← mul_pow]
  exact h2

private theorem many_radii {h a k n W : ℕ}
    (hq : 2^a*h ≤ 2*W) (hk : n ≤ 2^26*(2^a)^2*k) :
    n*h^2 ≤ 2^28*W^2*k := by
  have h1 := Nat.mul_le_mul_right (h^2) hk
  have h2 := Nat.mul_le_mul_right (2^26*k) (Nat.pow_le_pow_left hq 2)
  linarith only [h1,h2]

/-- Integer-only version of the height manuscript's Lemma 3. Take L = 2^29,
S = n/2 and μ = v/2. The hypothesis is W ≥ 2^16 (2W/|A|)^(2L).
The conclusion keeps the same scale loss, with at least 2^(-27) α² S
distinct radii in each band, where α = |A|/W. -/
theorem selection (A : Bag) (t : ℤ) (W L : ℕ)
    (hL : 2^29 ≤ L) (hne : A.Nonempty)
    (hA : ∀ x ∈ A, t ≤ x ∧ x < t + (W:ℤ))
    (hw : 2^(16 + 2*L)*W^(2*L) ≤ W*(#A)^(2*L)) :
    ∃ n : ℕ, 2^24 ≤ n ∧ n ≤ W ∧
      2*W*(#A)^(2*L) ≤ n * (2^(2*L)*W^(2*L)) ∧
      ∃ v : ℤ, n*(#A)^2 ≤ 2^28*W^2 * #(radii A n 10 11 v) ∧
               n*(#A)^2 ≤ 2^28*W^2 * #(radii A n 80 90 v) := by
  have hs : A ⊆ Ico t (t+(W:ℤ)) := fun x hx => mem_Ico.mpr (hA x hx)
  have hsize : #A ≤ W := by simpa [Int.card_Ico] using card_le_card hs
  obtain ⟨a,ha,hq⟩ := dyadic hne.card_pos hsize
  have comp : 2^(2^29*(a+1)) * (#A)^(2*L) ≤ 2^(2*L) * W^(2*L) :=
    (Nat.mul_le_mul_right _ (Nat.pow_le_pow_right Nat.zero_lt_two
      (Nat.mul_le_mul_right _ hL))).trans (compare_pow hsize hq)
  have hneed : 2^(16+2^29*(a+1)) ≤ W := by
    apply Nat.le_of_mul_le_mul_right _ (pow_pos hne.card_pos (2*L))
    rw [pow_add, mul_assoc]
    rw [pow_add, mul_assoc] at hw
    exact (Nat.mul_le_mul_left _ comp).trans hw
  obtain ⟨n,hn,hupper,hscale,v,hnear,hfar⟩ := two_bands A t W a hA ha hneed
  refine ⟨n,hn,hupper,?_,v,?_,?_⟩
  · exact (Nat.mul_le_mul_right _ hscale).trans (by rw [mul_assoc]; exact Nat.mul_le_mul_left _ comp)
  · rw [radii_card]
    exact many_radii hq hnear
  · rw [radii_card]
    exact many_radii hq hfar

end Midpoint
