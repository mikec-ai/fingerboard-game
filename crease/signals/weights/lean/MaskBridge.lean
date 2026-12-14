import Safety
import Rotate
import Alphabet

namespace Weights
open Finset
variable {ι : Type} [Fintype ι] {n k0 k : ℕ} {T : Finset ℝ}
    {δ L c K α : ℝ} {M : ℤ} {p : Fin n → ℕ}

def Projector (B : Finset ℝ) (p : Fin n → ℕ) (δ : ℝ) : Prop :=
    ∀ u : Fin n → ℝ, (∀ i, u i ∈ B) → (∃ i, u i ≠ 0) → δ / 4 < |dot p u|

noncomputable def label (p : Fin n → ℕ) (L c : ℝ) (w : Fin n → ℝ) : ℤ :=
    ⌊L * dot p w + c⌋

theorem inject_labels (hp : Projector (alphabet T k0 (k+1)) p δ)
    (hL : 0 < L) (hs : L * (δ/4) = 8) (c : ℝ)
    {u v : Fin n → ℝ} (hu : ∀ j, u j ∈ alphabet T k0 k)
    (hv : ∀ j, v j ∈ alphabet T k0 k)
    (hh : label p L c u = label p L c v) : u = v := by
  by_contra hn
  obtain ⟨j,hj⟩ := Function.ne_iff.mp hn
  have h := hp (fun j => u j - v j)
    (fun j => alphabet_sub (hu j) (hv j)) ⟨j, sub_ne_zero.mpr hj⟩
  have hgap := mul_lt_mul_of_pos_left h hL
  have hd : dot p (fun j => u j - v j) = dot p u - dot p v := by
    simp only [dot, mul_sub, sum_sub_distrib]
  rw [hs, hd, ← abs_of_pos hL, ← abs_mul, mul_sub] at hgap
  unfold label at hh
  have hu' := Int.floor_le (L * dot p u + c)
  have hv' := Int.lt_floor_add_one (L * dot p u + c)
  rw [hh] at hu' hv'
  apply (not_le.mpr hgap)
  apply abs_le.mpr
  constructor <;> linarith [Int.floor_le (L * dot p v + c),
    Int.lt_floor_add_one (L * dot p v + c)]

theorem projected (t : ι → ℝ) (ha : ∀ i, 0 < t i) (ht : ∑ i, t i = 1)
    (hT : ∀ i, t i ∈ T) (hc : Fintype.card ι ≤ k0)
    (hp : Projector (alphabet T k0 (k+1)) p δ)
    (hL : 0 < L) (hs : L * (δ/4) = 8)
    {z : Fin n → ℝ} {x : ι → Fin n → ℝ}
    (hz : ∀ j, z j ∈ alphabet T k0 k)
    (hx : ∀ i j, x i j ∈ alphabet T k0 k)
    (hr : ∀ i, ∑ j, (x i j)^2 = ∑ j, (z j)^2)
    (hb : |err t (L * dot p z + c) (fun i => L * dot p (x i) + c)| ≤ 2) :
    ∀ i, x i = z := by
  apply sphere t ha ht z x hr
  intro j
  by_contra hf
  have hh := hp (fun j => err t (z j) (fun i => x i j))
    (fun j => alphabet_err t hT (fun i => (ha i).ne') hc (hz j) (fun i => hx i j))
    ⟨j, hf⟩
  rw [err_affine t ht (dot p z) (fun i => dot p (x i)) L c,
    dot_err t p z x, abs_mul, abs_of_pos hL] at hb
  have hu := mul_lt_mul_of_pos_left hh hL
  rw [hs] at hu
  exact (not_lt.mpr hb) (lt_trans (by norm_num) hu)

theorem rotated_safe (t : ι → ℝ) (ht : ∑ i, t i = 1)
    (ha : 0 < α) (hl : ∀ i, α ≤ t i)
    (hT : ∀ i, t i ∈ T) (hc : Fintype.card ι ≤ k0)
    (hp : Projector (alphabet T k0 (k+1)) p δ)
    (hL : 0 < L) (hs : L * (δ/4) = 8)
    (hK : 0 < K) (hM : K < (M:ℝ)) (hα : K < (M:ℝ)*α)
    (W : Finset (Fin n → ℝ)) (r : ℝ)
    (hw : ∀ w ∈ W, ∀ j, w j ∈ alphabet T k0 k)
    (hr : ∀ w ∈ W, ∑ j, (w j)^2 = r)
    (hd : ∀ w ∈ W, 0 ≤ label p L c w ∧ (label p L c w : ℝ)+1 ≤ K)
    (j : ℤ) (hj : 0 ≤ j ∧ j < M) :
    Safe t (rotate (W.image (label p L c)) M j) := by
  intro d b h1 h2 w y h3 h4 he
  obtain ⟨_,hz0,rfl⟩ := h1
  obtain ⟨z,hz,rfl⟩ := mem_image.mp hz0
  have xb (i : ι) : ∃ x ∈ W, (label p L c x+j)%M = b i := by
    obtain ⟨_,hu,hi⟩ := h2 i
    obtain ⟨x,hx,rfl⟩ := mem_image.mp hu
    exact ⟨x,hx,hi⟩
  choose x hx hb using xb
  obtain ⟨u,e,hu,he0,hw0⟩ := unrotate hM (hd z hz).1 (hd z hz).2 hj h3
  choose v f hv hf hy using fun i => unrotate hM
    (hd (x i) (hx i)).1 (hd (x i) (hx i)).2 hj (x := y i) (by rw [hb i]; exact h4 i)
  have hwy : y = fun i => v i + ((j:ℝ) - (M:ℝ)*f i) := funext hy
  rw [hw0, hwy] at he
  have range {a : Fin n → ℝ} (h : a ∈ W) {q : ℝ}
      (hh : (label p L c a : ℝ) ≤ q ∧ q ≤ (label p L c a : ℝ)+1) : 0 ≤ q ∧ q ≤ K :=
    ⟨(Int.cast_nonneg.mpr (hd a h).1).trans hh.1, hh.2.trans (hd a h).2⟩
  have eo := undo ha hl ht (hK.trans hM) hα (range hz hu)
    (fun i => range (hx i) (hv i)) he0 hf he
  have pos (i : ι) := ha.trans_le (hl i)
  have hb' := round_err (fun i => (pos i).le) ht (z := L * dot p z + c)
    (x := fun i => L * dot p (x i) + c) hu hv eo
  have same := projected t pos ht hT hc hp hL hs (hw z hz) (fun i => hw _ (hx i))
    (fun i => (hr _ (hx i)).trans (hr _ hz).symm) hb'
  intro i
  rw [← hb i, same i]

#print axioms inject_labels
#print axioms projected
#print axioms rotated_safe
end Weights
