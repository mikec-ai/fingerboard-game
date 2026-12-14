import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith

/-!
The deterministic part of the argument for avoiding approximate patterns.
All coordinates are real. No independence, counting or Fourier estimates are assumed
in the transfer lemmas. The descent theorem takes the geometric alternatives as data.
-/
namespace Mask
variable {I : Type} {P x : I → ℝ} {E : Set ℝ}
variable {a l e t D g b δ R : ℝ}

/-- A hit is strict, so equality at the window boundary is allowed by avoidance. -/
def Hits (P x : I → ℝ) (a l e : ℝ) : Prop :=
  ∀ i, |x i - (a + l * P i)| < e * l

def Avoids (P : I → ℝ) (E : Set ℝ) (e : ℝ) : Prop :=
  ∀ (a l : ℝ), 0 < l → ∀ x : I → ℝ, (∀ i, x i ∈ E) → ¬ Hits P x a l e

/-- A representative with actual source points on both sides. -/
def Bracket (E : Set ℝ) (δ b y : ℝ) : Prop :=
  ∃ u ∈ E, ∃ v ∈ E, δ ≤ y-u ∧ y-u ≤ b ∧ δ ≤ v-y ∧ v-y ≤ b

theorem recover {y z r : ℝ} (h : Bracket E δ b y) (hd : 0 < δ)
    (hr : b < r) (hy : |y-z| < r+δ/2) :
    ∃ w ∈ E, |w-z| < r := by
  obtain ⟨u,hu,v,hv,hu₁,hu₂,hv₁,hv₂⟩ := h
  obtain ⟨h₁,h₂⟩ := abs_lt.mp hy
  rcases le_total y z with h | h
  · exact ⟨v,hv,abs_lt.mpr ⟨by linarith, by linarith⟩⟩
  · exact ⟨u,hu,abs_lt.mpr ⟨by linarith, by linarith⟩⟩

theorem spread (hl : 0 < l) (hx : Hits P x a l t)
    (hD : ∀ i j, P i - P j ≤ D) (ht : 2*t ≤ 2*e+g) (i j : I) :
    x i - x j < (D+2*e+g)*l := by
  have hi := (abs_lt.mp (hx i)).2
  have hj := (abs_lt.mp (hx j)).1
  linarith [mul_le_mul_of_nonneg_left (hD i j) hl.le,
    mul_le_mul_of_nonneg_right ht hl.le]

/-- Single wrap class after undoing the shift and dividing by R.
Here b is the parent width Bδ. Only the displayed amount of separation is needed. -/
theorem oneClass (avoid : Avoids P E e) (he : 0 < e) (hg : 0 < g)
    (hd : 0 < δ) (ht : 2*t ≤ 2*e+g) (hslack : t-e ≤ g*δ/8)
    (hl : 0 < l) (hx : Hits P x a l t)
    (hD : ∀ i j, P i - P j ≤ D) (hdiam : ∃ i j, 2*(e+g) ≤ P i - P j)
    (hbound : ∀ i j, x i - x j ≤ 2)
    (hsep : ∃ i j, (D+2*e+g)*b ≤ e*(x i - x j))
    (hgrid : ∀ i, ∃ y, Bracket E δ b y ∧ |y-x i| ≤ δ/4) : False := by
  obtain ⟨p,q,hpq⟩ := hdiam
  have hT : 0 < D+2*e+g := by linarith [hD p q]
  obtain ⟨i,j,hij⟩ := hsep
  have hbig : b < e*l := by
    apply lt_of_mul_lt_mul_left _ hT.le
    linarith only [hij, mul_lt_mul_of_pos_left (spread hl hx hD ht i j) he]
  have hsmall : g*l ≤ 2 := by
    linarith only [(abs_lt.mp (hx p)).1, (abs_lt.mp (hx q)).2,
      mul_le_mul_of_nonneg_left hpq hl.le, mul_le_mul_of_nonneg_right ht hl.le,
      hbound p q]
  have hloss : (t-e)*l ≤ δ/4 := by
    linarith only [mul_le_mul_of_nonneg_right hslack hl.le,
      mul_le_mul_of_nonneg_left hsmall hd.le]
  have hrec : ∀ i, ∃ w ∈ E, |w-(a+l*P i)| < e*l := by
    intro k
    obtain ⟨y,hy,hnear⟩ := hgrid k
    apply recover hy hd hbig
    obtain ⟨h₁,h₂⟩ := abs_le.mp hnear
    obtain ⟨h₃,h₄⟩ := abs_lt.mp (hx k)
    exact abs_lt.mpr ⟨by linarith, by linarith⟩
  choose w hw hwin using hrec
  exact avoid a l hl w hw hwin

/-- Two separated clusters cannot cover the pattern at the stated tolerance. -/
theorem twoClasses (hl : 0 < l) (hx : Hits P x a l t)
    (hg : 0 < g) (hD : ∀ i j, P i - P j ≤ D) (ht : 2*t ≤ 2*e+g)
    (hn : ∀ u v : ℝ, ∃ i, e+g ≤ |P i-u| ∧ e+g ≤ |P i-v|)
    (hsep : ∃ i j, 4*R*(D+2*e+g) ≤ g*(x i - x j))
    (hpair : ∃ u v, ∀ i, |x i-u| ≤ 2*R ∨ |x i-v| ≤ 2*R) : False := by
  obtain ⟨i,j,hij⟩ := hsep
  have hT : 0 < D+2*e+g := by
    have ht' := lt_of_le_of_lt (abs_nonneg _) (hx i)
    have hp : 0 < t := pos_of_mul_pos_left ht' hl.le
    linarith [hD i i]
  have hgap : 4*R < g*l := by
    apply lt_of_mul_lt_mul_right _ hT.le
    linarith only [hij, mul_lt_mul_of_pos_left (spread hl hx hD ht i j) hg]
  obtain ⟨u,v,hpair⟩ := hpair
  obtain ⟨k,hku,hkv⟩ := hn ((u-a)/l) ((v-a)/l)
  have close : ∀ c : ℝ, |x k-c| ≤ 2*R → |P k-(c-a)/l| < e+g := by
    intro c hc
    obtain ⟨h₁,h₂⟩ := abs_le.mp hc
    obtain ⟨h₃,h₄⟩ := abs_lt.mp (hx k)
    have h₅ := mul_le_mul_of_nonneg_right ht hl.le
    have hm := div_mul_cancel₀ (c-a) hl.ne'
    apply abs_lt.mpr
    constructor
    · apply lt_of_mul_lt_mul_right _ hl.le
      linarith only [hgap, h₁,h₂,h₃,h₄,h₅,hm]
    · apply lt_of_mul_lt_mul_right _ hl.le
      linarith only [hgap, h₁,h₂,h₃,h₄,h₅,hm]
  exact (hpair k).elim (fun h => not_lt_of_ge hku (close u h)) (fun h => not_lt_of_ge hkv (close v h))


/-- Geometry supplied by a first split. The same positive affine change of
coordinates must apply to *all* hits. The two branches may use different units. -/
def Split (P x : I → ℝ) (D e g : ℝ) : Prop :=
  ∃ s c : ℝ, 0 < s ∧
    let y := fun i => s*x i+c
    ((∃ E : Set ℝ, ∃ δ b : ℝ, Avoids P E e ∧ 0 < δ ∧
      (∀ i j, y i - y j ≤ 2) ∧
      (∃ i j, (D+2*e+g)*b ≤ e*(y i - y j)) ∧
      (∀ i, ∃ z, Bracket E δ b z ∧ |z-y i| ≤ δ/4)) ∨
    (∃ R : ℝ, (∃ i j, 4*R*(D+2*e+g) ≤ g*(y i - y j)) ∧
      (∃ u v, ∀ i, |y i-u| ≤ 2*R ∨ |y i-v| ≤ 2*R)))

/-- Each fixed configuration fails even at the closed-window boundary. -/
theorem splitImpossible (he : 0 < e) (hg : 0 < g)
    (hD : ∀ i j, P i - P j ≤ D) (hdiam : ∃ i j, 2*(e+g) ≤ P i - P j)
    (hn : ∀ u v : ℝ, ∃ i, e+g ≤ |P i-u| ∧ e+g ≤ |P i-v|)
    (hl : 0 < l) (hw : ∀ i, |x i - (a + l * P i)| ≤ e*l)
    (hs : Split P x D e g) : False := by
  obtain ⟨s,c,hs,hcase⟩ := hs
  have hsl := mul_pos hs hl
  have hit : ∀ t, e < t → Hits P (fun i => s*x i+c) (s*a+c) (s*l) t := by
    intro t ht i
    have h₁ := mul_le_mul_of_nonneg_left (abs_le.mp (hw i)).1 hs.le
    have h₂ := mul_le_mul_of_nonneg_left (abs_le.mp (hw i)).2 hs.le
    have h₃ := mul_lt_mul_of_pos_right ht hsl
    dsimp only
    exact abs_lt.mpr ⟨by linarith, by linarith⟩
  dsimp only at hcase
  rcases hcase with ⟨F,d,w,hF,hd,hb,hsep,hgrid⟩ | ⟨r,hsep,hpair⟩
  · let u := min (g/2) (g*d/8)
    have hu : 0 < u := lt_min (by linarith) (by positivity)
    have h₁ : u ≤ g/2 := min_le_left _ _
    have h₂ : u ≤ g*d/8 := min_le_right _ _
    exact oneClass hF he hg hd (by linarith : 2*(e+u) ≤ 2*e+g) (by linarith)
      hsl (hit (e+u) (by linarith)) hD hdiam hb hsep hgrid
  · exact twoClasses hsl (hit (e+g/2) (by linarith)) hg hD (by linarith) hn hsep hpair

/-- A nested construction can certify shrinking without choosing a uniform
separation scale. C n says the tuple can still fit in a single level n cell. -/
theorem descent (he : 0 < e) (hg : 0 < g)
    (hD : ∀ i j, P i - P j ≤ D) (hdiam : ∃ i j, 2*(e+g) ≤ P i - P j)
    (hn : ∀ u v : ℝ, ∃ i, e+g ≤ |P i-u| ∧ e+g ≤ |P i-v|)
    (C : ℕ → Prop) (base : C 0) (step : ∀ n, C n → C (n+1) ∨ Split P x D e g)
    (shrink : ∀ r : ℝ, 0 < r → ∃ n, C n → ∀ i j, x i - x j ≤ r)
    (hl : 0 < l) : ∃ i, e*l < |x i - (a + l * P i)| := by
  by_contra! hw
  have hall : ∀ n, C n := by
    intro n
    induction n with
    | zero => exact base
    | succ n ih =>
      exact (step n ih).resolve_right (splitImpossible he hg hD hdiam hn hl hw)
  obtain ⟨n,hsmall⟩ := shrink (g*l) (mul_pos hg hl)
  obtain ⟨i,j,hij⟩ := hdiam
  linarith only [(abs_le.mp (hw i)).1, (abs_le.mp (hw j)).2,
    mul_le_mul_of_nonneg_right hij hl.le, hsmall (hall n) i j, mul_pos hg hl]

#print axioms oneClass
#print axioms twoClasses
#print axioms splitImpossible
#print axioms descent
end Mask
