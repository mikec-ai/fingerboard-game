import Count
import Extract
import review.Boundary
import review.Scales

open Finset
namespace Midpoint

/-- If the enlarged interval does not contain a better normalized window,
a positive fraction of all equal sums have the required two distances. -/
private theorem force_hits {e d h w c b : ℕ} (hd : 0 < d) (hw : 0 < w)
    (count : e*w ≤ h*w + b*c)
    (few : 1000000*b ≤ 999996*d)
    (flat : 1000000*c*d ≤ 1000001*e*w) : e ≤ 1000000*h := by
  have h1 := Nat.mul_le_mul_right (1000000*d) count
  have h2 := Nat.mul_le_mul_right (1000000*c*d) few
  have h3 := Nat.mul_le_mul_left (999996*d) flat
  apply Nat.le_of_mul_le_mul_right _ (Nat.mul_pos hw hd)
  linarith only [h1,h2,h3,Nat.zero_le (e*w*d)]

private def score (A : Bag) (n : ℕ) : ℚ := (E A : ℚ) / D n

private theorem relative {A : Bag} {n a : ℕ} (hn : 0 < n) :
    1 ≤ 2 * ((2:ℚ)^a)^4 * score A n ↔ D n ≤ 2 * (2^a)^4 * E A := by
  have hp : (0:ℚ) < D n := by exact_mod_cast dpos hn
  unfold score
  rw [← mul_div_assoc, le_div_iff₀ hp, one_mul]
  norm_cast

private theorem score_bound {A : Bag} {n : ℕ} (h : A ⊆ win n) :
    score A n ≤ 1 := by
  have hle : E A ≤ D n := by
    unfold D
    rw [energy_eq, energy_eq]
    exact addEnergy_mono h h
  exact div_le_one_of_le₀ (by exact_mod_cast hle) (by positivity)

private theorem initial {A : Bag} {n a : ℕ} (ha : A ⊆ win n)
    (hn : 0 < n) (hd : n ≤ 2^a * #A) :
    1 ≤ 2 * ((2:ℚ)^a)^4 * score A n := by
  apply (relative hn).mpr
  apply Nat.le_of_mul_le_mul_left _ hn
  have p := Nat.pow_le_pow_left hd 4
  have q := Nat.mul_le_mul_left ((2^a)^4) (basic A ha)
  have r := Nat.mul_le_mul_left n (dhigh n)
  linarith only [p,q,r]

private def inside (A B : Bag) (n : ℕ) : Prop :=
  B ⊆ win n ∧ ∃ b : ℤ, ∀ i ∈ B, i+b ∈ A

private theorem advance {A B : Bag} {n a : ℕ}
    (hi : inside A B n) (hn : 2^24 ≤ n)
    (hd : 1 ≤ 2 * ((2:ℚ)^a)^4 * score B n) :
    many A n (2^26*(2^a)^2) ∨ ∃ B', inside A B' (n / 2^24) ∧
      (1000001:ℚ) * score B n ≤ 1000000 * score B' (n / 2^24) := by
  obtain ⟨hB,b,hb⟩ := hi
  let m := n / 2^24
  have hn' : 0 < n := by omega
  have hm' : 0 < m := by unfold m; omega
  have hm : 2^24*m ≤ n := Nat.mul_div_le ..
  have h0 : (0:ℤ) ∈ big n m := mem_Ico.mpr ⟨by omega,by omega⟩
  obtain ⟨i,_,hi⟩ := exists_max_image (big n m) (fun j => E (slice B m j)) ⟨0,h0⟩
  let C := slice B m i
  by_cases hg : 1000001 * E B * D m ≤ 1000000 * E C * D n
  · right
    refine ⟨C, ⟨filter_subset _ _, i+b, ?_⟩, ?_⟩
    · intro x hx
      rw [← add_assoc]
      exact hb _ (mem_filter.mp hx).2
    · have h1 : (0:ℚ) < D n := by exact_mod_cast dpos hn'
      have h2 : (0:ℚ) < D m := by exact_mod_cast dpos hm'
      change (1000001:ℚ) * score B n ≤ 1000000 * score C m
      unfold score
      rw [← mul_div_assoc, ← mul_div_assoc, div_le_div_iff₀ h1 h2]
      exact_mod_cast hg
  left
  have bd : 1000000 * (E (big n m) - #(special n)) ≤ 999996 * D n := by
    have := boundary hn' hm
    have := special_large n hn
    omega
  exact shift_many hb (extract hn' (Nat.two_pow_pos a) hB ((relative hn').mp hd)
    (force_hits (dpos hn') (dpos hm') (count_bound hB hm hi) bd (le_of_not_ge hg)))

/-- A dyadic form of the common-midpoint lemma, independent of folding.
At scale n/2 the two radius bands are [0.10,0.11] and [0.80,0.90]
times that scale. The common sum v is twice the midpoint. -/
theorem two_bands (A : Bag) (t : ℤ) (W a : ℕ)
    (hA : ∀ x ∈ A, t ≤ x ∧ x < t + (W:ℤ))
    (hd : W ≤ 2^a * #A)
    (hw : 2 ^ (16 + 2^29 * (a+1)) ≤ W) :
    ∃ n : ℕ, 2^24 ≤ n ∧ n ≤ W ∧ 2*W ≤ n * 2^(2^29 * (a+1)) ∧ ∃ v : ℤ,
      n ≤ 2^26 * (2^a)^2 * #(fiber total (near A n) v) ∧
      n ≤ 2^26 * (2^a)^2 * #(fiber total (far A n) v) := by
  have h0 : 0 < W := (Nat.two_pow_pos _).trans_le hw
  have hsub : slice A W t ⊆ win W := filter_subset _ _
  have aux : #A ≤ #(slice A W t) := by
    refine card_le_card_of_injOn (fun x => x-t) ?_ ?_
    · intro x hx
      have := hA x hx
      exact mem_filter.mpr ⟨mem_win.mpr (by dsimp; omega), by simpa using hx⟩
    · intro x _ y _ h
      simpa using h
  exact iterate (inside A) score (fun n => many A n (2^26 * (2^a)^2))
    a W (slice A W t) hw
    ⟨hsub, t, fun _ hx => (mem_filter.mp hx).2⟩
    (initial hsub h0 (hd.trans (Nat.mul_le_mul_left _ aux)))
    (fun _ _ h => score_bound h.1) (fun _ _ h hn h' => advance h hn h')

end Midpoint
