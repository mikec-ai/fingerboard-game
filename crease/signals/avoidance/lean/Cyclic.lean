import Mask

/-!
From separated real representatives to the first split of a cyclic digit set.
The inequalities use the actual witness radius b, grid R and base M. No
particular selection algorithm, tree, or probability law enters the proof.
-/
namespace Mask

/-- The geometric data supplied by selection and the choice of scales. -/
structure Guard {I : Type} (P : I → ℝ) (E S : Set ℝ) (D e g δ b : ℝ) (R M : ℤ) : Prop where
  avoid : Avoids P E e
  he : 0 < e
  hg : 0 < g
  hD : 0 ≤ D
  hδ : 0 < δ
  hb : δ ≤ b
  hR : 1 ≤ (R : ℝ)
  grid : 4 ≤ (R : ℝ)*δ
  base : 2*(R : ℝ) ≤ (M : ℝ)
  arc : 4*(R : ℝ)*(D+2*e+g) ≤ g*((M : ℝ) - 2*R)
  unit : ∀ z ∈ S, 0 ≤ z ∧ z ≤ 1
  bracket : ∀ z ∈ S, Bracket E δ b z
  sep : ∀ z ∈ S, ∀ w ∈ S, z ≠ w → (D+2*e+g)*b ≤ e*(|z-w| - b)

/-- Euclidean remainder gives a cyclic shift for every integer j. -/
noncomputable def digit (R M j : ℤ) (z : ℝ) : ℤ := (⌊(R : ℝ)*z⌋ + j) % M

variable {I : Type} {P : I → ℝ} {E S : Set ℝ} {D e g δ b : ℝ} {R M : ℤ}

private theorem Guard.posR (h : Guard P E S D e g δ b R M) : 0 < (R : ℝ) :=
  lt_of_lt_of_le zero_lt_one h.hR

private theorem Guard.posM (h : Guard P E S D e g δ b R M) : 0 < M := by
  have hm : 0 < (M : ℝ) := by linarith [h.base, h.hR]
  exact_mod_cast hm

theorem digitBounds (h : Guard P E S D e g δ b R M) (j : ℤ) (z : ℝ) :
    0 ≤ digit R M j z ∧ digit R M j z < M :=
  ⟨Int.emod_nonneg _ h.posM.ne', Int.emod_lt_of_pos _ h.posM⟩

private noncomputable def offset (R M j : ℤ) (z : ℝ) : ℝ :=
  (digit R M j z : ℝ) - ⌊(R : ℝ)*z⌋

private theorem floorBounds (h : Guard P E S D e g δ b R M) {z : ℝ} (hz : z ∈ S) :
    0 ≤ (⌊(R : ℝ)*z⌋ : ℝ) ∧ (⌊(R : ℝ)*z⌋ : ℝ) ≤ R := by
  obtain ⟨hz₀,hz₁⟩ := h.unit z hz
  have hf : 0 ≤ ⌊(R : ℝ)*z⌋ := Int.floor_nonneg.mpr (mul_nonneg h.posR.le hz₀)
  exact ⟨by exact_mod_cast hf,
    (Int.floor_le _).trans (mul_le_of_le_one_right h.posR.le hz₁)⟩

private theorem alternatives (h : Guard P E S D e g δ b R M) (j : ℤ)
    {z : ℝ} (hz : z ∈ S) :
    offset R M j z = (↑(j % M) : ℝ) ∨ offset R M j z = (↑(j % M) : ℝ) - M := by
  obtain ⟨h₁,h₂⟩ := floorBounds h hz
  have hf : 0 ≤ ⌊(R : ℝ)*z⌋ := by exact_mod_cast h₁
  have hm : ⌊(R : ℝ)*z⌋ < M := by
    have : (⌊(R : ℝ)*z⌋ : ℝ) < M := by linarith [h.base, h.hR]
    exact_mod_cast this
  have hj := Int.emod_nonneg j h.posM.ne'
  have hj' := Int.emod_lt_of_pos j h.posM
  unfold offset digit
  rw [← Int.add_emod_emod]
  by_cases hw : ⌊(R : ℝ)*z⌋ + j % M < M
  · left
    rw [Int.emod_eq_of_lt (add_nonneg hf hj) hw, Int.cast_add]
    linarith
  · right
    rw [← Int.sub_emod_right, Int.emod_eq_of_lt (by omega) (by omega),
      Int.cast_sub, Int.cast_add]
    linarith

/-- A shift cannot merge digits or turn them into adjacent children. -/
theorem cyclicSeparated (h : Guard P E S D e g δ b R M) (j : ℤ)
    {z w : ℝ} (hz : z ∈ S) (hw : w ∈ S) (hne : z ≠ w) :
    1 < |(digit R M j z : ℝ) - digit R M j w| := by
  have hb : 0 < b := h.hδ.trans_le h.hb
  have ht : 0 < D+2*e+g := by linarith [h.hD, h.he, h.hg]
  have hsep := lt_of_lt_of_le (mul_pos ht hb) (h.sep z hz w hw hne)
  have hzw : δ < |z-w| := by
    linarith [pos_of_mul_pos_right hsep h.he.le, h.hb]
  have gap : 4 < |(R : ℝ)*z - R*w| := by
    rw [← mul_sub, abs_mul, abs_of_pos h.posR]
    exact h.grid.trans_lt (mul_lt_mul_of_pos_left hzw h.posR)
  have raw : 3 < |(⌊(R : ℝ)*z⌋ : ℝ) - ⌊(R : ℝ)*w⌋| := by
    rcases lt_abs.mp gap with hp | hn
    · apply lt_abs.mpr
      left
      linarith only [hp, Int.lt_floor_add_one ((R : ℝ)*z), Int.floor_le ((R : ℝ)*w)]
    · apply lt_abs.mpr
      right
      linarith only [hn, Int.lt_floor_add_one ((R : ℝ)*w), Int.floor_le ((R : ℝ)*z)]
  obtain ⟨hz₀,hz₁⟩ := floorBounds h hz
  obtain ⟨hw₀,hw₁⟩ := floorBounds h hw
  have hz' := alternatives h j hz
  have hw' := alternatives h j hw
  unfold offset at hz' hw'
  have hM := h.base
  by_contra! hbad
  obtain ⟨h₁,h₂⟩ := abs_le.mp hbad
  rcases lt_abs.mp raw with hgap | hgap <;>
    rcases hz' with hz' | hz' <;> rcases hw' with hw' | hw' <;> linarith

private theorem shiftedBounds (h : Guard P E S D e g δ b R M) {j : ℤ}
    {z y : ℝ} (hz : z ∈ S)
    (hy : (digit R M j z : ℝ) ≤ y ∧ y ≤ (digit R M j z : ℝ) + 1) :
    0 ≤ y - offset R M j z ∧ y - offset R M j z ≤ 2*(R : ℝ) := by
  obtain ⟨h₁,h₂⟩ := floorBounds h hz
  unfold offset
  constructor <;> linarith [hy.1, hy.2, h.hR]

private theorem rounded (h : Guard P E S D e g δ b R M) {j : ℤ} {z x y : ℝ}
    (hy : (digit R M j z : ℝ) ≤ y ∧ y ≤ (digit R M j z : ℝ) + 1)
    (hx : (R : ℝ) * x = y - offset R M j z) :
    |z-x| ≤ δ/4 := by
  unfold offset at hx
  apply le_of_mul_le_mul_left _ h.posR
  rw [← abs_of_pos h.posR, ← abs_mul, abs_of_pos h.posR]
  apply abs_le.mpr
  constructor <;> linarith only [hx, hy.1, hy.2, h.grid,
    Int.floor_le ((R : ℝ)*z), Int.lt_floor_add_one ((R : ℝ)*z)]

private theorem subtractLoss {z w x y : ℝ}
    (hd : 0 < δ) (hb : δ ≤ b) (hx : |z-x| ≤ δ/4) (hy : |w-y| ≤ δ/4) :
    z - w - b ≤ x - y := by
  linarith only [hd, hb, (abs_le.mp hx).2, (abs_le.mp hy).1]

/-- With one translation all coordinates can be brought back to the source
scale. Distinct representatives give the separation required by oneClass. -/
private theorem common (h : Guard P E S D e g δ b R M) (j : ℤ) {z y : I → ℝ}
    (hz : ∀ i, z i ∈ S)
    (hy : ∀ i, (digit R M j (z i) : ℝ) ≤ y i ∧ y i ≤ (digit R M j (z i) : ℝ) + 1)
    (hne : ∃ i k, z i ≠ z k) (c : ℝ) (hc : ∀ i, offset R M j (z i) = c) :
    Split P y D e g := by
  let s := (R : ℝ)⁻¹
  let x := fun i => s*y i + (-(s*c))
  have scale (i : I) : (R : ℝ)*x i = y i - offset R M j (z i) := by
    rw [hc]
    dsimp only [x, s]
    rw [mul_add, mul_neg, ← mul_assoc, mul_inv_cancel₀ h.posR.ne',
      ← mul_assoc, mul_inv_cancel₀ h.posR.ne', one_mul, one_mul, sub_eq_add_neg]
  have near (i : I) : |z i-x i| ≤ δ/4 := rounded h (hy i) (scale i)
  have bound (i : I) : 0 ≤ x i ∧ x i ≤ 2 := by
    obtain ⟨h₁,h₂⟩ := shiftedBounds h (hz i) (hy i)
    rw [← scale i] at h₁ h₂
    exact ⟨nonneg_of_mul_nonneg_right h₁ h.posR,
      le_of_mul_le_mul_left (by linarith only [h₂]) h.posR⟩
  refine ⟨s, -(s*c), inv_pos.mpr h.posR, ?_⟩
  dsimp only
  left
  refine ⟨E,δ,b,h.avoid,h.hδ,?_,?_,fun i => ⟨z i,h.bracket (z i) (hz i),near i⟩⟩
  · intro i k
    change x i - x k ≤ 2
    linarith only [(bound i).2, (bound k).1]
  · obtain ⟨i,k,hik⟩ := hne
    have hsep := h.sep (z i) (hz i) (z k) (hz k) hik
    rcases le_total (z k) (z i) with hp | hn
    · rw [abs_of_nonneg (sub_nonneg.mpr hp)] at hsep
      exact ⟨i,k,hsep.trans (mul_le_mul_of_nonneg_left
        (subtractLoss h.hδ h.hb (near i) (near k)) h.he.le)⟩
    · rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr hn)] at hsep
      exact ⟨k,i,hsep.trans (mul_le_mul_of_nonneg_left
        (subtractLoss h.hδ h.hb (near k) (near i)) h.he.le)⟩

/-- The two different translations exhibit a long gap and a two-center cover.
In this branch coordinates remain in units of one digit. -/
private theorem mixed (h : Guard P E S D e g δ b R M) (j : ℤ) {z y : I → ℝ}
    (hz : ∀ i, z i ∈ S)
    (hy : ∀ i, (digit R M j (z i) : ℝ) ≤ y i ∧ y i ≤ (digit R M j (z i) : ℝ) + 1)
    (i k : I) (hi : offset R M j (z i) = (↑(j % M) : ℝ))
    (hk : offset R M j (z k) = (↑(j % M) : ℝ) - M) :
    Split P y D e g := by
  have bound (p : I) := shiftedBounds h (hz p) (hy p)
  refine ⟨1, 0, zero_lt_one, ?_⟩
  dsimp only
  right
  simp only [one_mul, add_zero]
  refine ⟨R, ⟨i,k,h.arc.trans (mul_le_mul_of_nonneg_left ?_ h.hg.le)⟩,
    (↑(j % M) : ℝ), (↑(j % M) : ℝ) - M, ?_⟩
  · linarith only [hi,hk,(bound i).1,(bound k).2]
  · intro p
    have hb := bound p
    have hnear := (abs_of_nonneg hb.1).le.trans hb.2
    rcases alternatives h j (hz p) with hp | hp
    · exact .inl (hp ▸ hnear)
    · exact .inr (hp ▸ hnear)

/-- A nonconstant selection of representatives from this mask always
supplies a split, including at closed endpoints and for negative shifts. -/
theorem cyclicSplit (h : Guard P E S D e g δ b R M) (j : ℤ) {z y : I → ℝ}
    (hz : ∀ i, z i ∈ S)
    (hy : ∀ i, (digit R M j (z i) : ℝ) ≤ y i ∧ y i ≤ (digit R M j (z i) : ℝ) + 1)
    (hne : ∃ i k, z i ≠ z k) : Split P y D e g := by
  by_cases ha : ∃ i, offset R M j (z i) = (↑(j % M) : ℝ)
  · by_cases hb : ∃ k, offset R M j (z k) = (↑(j % M) : ℝ) - M
    · obtain ⟨i,hi⟩ := ha
      obtain ⟨k,hk⟩ := hb
      exact mixed h j hz hy i k hi hk
    · exact common h j hz hy hne _ fun i =>
        (alternatives h j (hz i)).resolve_right fun he => hb ⟨i,he⟩
  · exact common h j hz hy hne _ fun i =>
      (alternatives h j (hz i)).resolve_left fun he => ha ⟨i,he⟩

/-- A finite selection loses no representatives on rounding and rotating. -/
theorem cyclicCard {S : Finset ℝ}
    (h : Guard P E (S : Set ℝ) D e g δ b R M) (j : ℤ) :
    (S.image (digit R M j)).card = S.card := by
  apply Finset.card_image_of_injOn
  intro z hz w hw heq
  by_contra hne
  have hgap := cyclicSeparated h j hz hw hne
  rw [heq, sub_self, abs_zero] at hgap
  exact not_lt_of_ge zero_le_one hgap

/-- Even closed tolerance-e windows must choose a common representative. -/
theorem cyclicUnique (h : Guard P E S D e g δ b R M) (j : ℤ)
    (hD : ∀ i k, P i - P k ≤ D) (hdiam : ∃ i k, 2*(e+g) ≤ P i - P k)
    (hn : ∀ u v : ℝ, ∃ i, e+g ≤ |P i-u| ∧ e+g ≤ |P i-v|)
    {z y : I → ℝ} (hz : ∀ i, z i ∈ S)
    (hy : ∀ i, (digit R M j (z i) : ℝ) ≤ y i ∧ y i ≤ (digit R M j (z i) : ℝ) + 1)
    {a l : ℝ} (hl : 0 < l) (hw : ∀ i, |y i - (a + l * P i)| ≤ e*l) :
    ∀ i k, z i = z k := by
  intro i k
  by_contra hne
  exact splitImpossible h.he h.hg hD hdiam hn hl hw
    (cyclicSplit h j hz hy ⟨i,k,hne⟩)

#print axioms digitBounds
#print axioms cyclicSeparated
#print axioms cyclicSplit
#print axioms cyclicCard
#print axioms cyclicUnique
end Mask
