import Sharp
import Tolerance
import Decision

/-! Exact approximation threshold for all histories of a fixed safe
mask containing digits at distance two. -/
namespace Crease.Balance

noncomputable def window (m : Mask) : ℝ := 1 / (4*(m.M:ℝ)-2)

def avoidsAt (s : Set ℝ) (ε : ℝ) : Prop :=
  ∀ b r : ℝ, 0 < r → ∃ i : Fin 3, ∀ u ∈ s, ε*r ≤ |u - (b + i.val*r)|

def uniformGap (m : Mask) (ε : ℝ) : Prop :=
  ∀ a : ℕ → Level, a 0 = root →
    (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) → avoidsAt (limitSet a) ε

theorem window_pos (m : Mask) : 0 < window m := by
  have h : (2:ℝ) ≤ m.M := by exact_mod_cast m.base
  exact one_div_pos.mpr (by linarith)

theorem window_bound {m : Mask} (safe : delayedSafe m) : uniformGap m (window m) := by
  intro a start step b r hr
  unfold window
  rw [one_div,inv_mul_eq_div]
  exact guaranteed_gap m safe a start step b r hr

/-- A pass guarantees a positive gap. Failure permits a genuine nonconstant AP. -/
theorem decide_gap (m : Mask) : accepts m = true ↔ ∃ ε : ℝ, 0 < ε ∧ uniformGap m ε := by
  rw [decide_universal]
  constructor
  · intro h
    exact ⟨window m,window_pos m,window_bound ((universal_iff_delayed m).mp h)⟩
  rintro ⟨ε,he,h⟩ a start step x hx y hy z hz eq
  have rule := h a start step
  have order {p q : ℝ} (hp : p ∈ limitSet a) (hq : q ∈ limitSet a)
      (sum : p + q = 2*y) (lt : p < q) : False := by
    have pos : 0 < y-p := by linarith
    obtain ⟨i,miss⟩ := rule p (y-p) pos
    have strict := mul_pos he pos
    have val : i.val = 0 ∨ i.val = 1 ∨ i.val = 2 := by omega
    rcases val with h0|h1|h2
    · have := miss p hp
      rw [h0,Nat.cast_zero,zero_mul,add_zero,sub_self,abs_zero] at this
      exact not_le.mpr strict this
    · have := miss y hy
      rw [h1,Nat.cast_one,one_mul,show p+(y-p)=y by ring,sub_self,abs_zero] at this
      exact not_le.mpr strict this
    · have := miss q hq
      rw [h2,Nat.cast_ofNat,show p+2*(y-p)=q by linarith,sub_self,abs_zero] at this
      exact not_le.mpr strict this
  exact le_antisymm (le_of_not_gt (order hz hx (by linarith))) (le_of_not_gt (order hx hz eq))

theorem sharp_uniform (m : Mask) (safe : delayedSafe m) (pair : twoApart m) (ε : ℝ) :
    uniformGap m ε ↔ ε ≤ window m := by
  constructor
  · intro h
    obtain ⟨a,start,step,hx,hy,hz⟩ := sharp_points m pair
    obtain ⟨b,r,hr,hits⟩ := sharp_gap a m.M pair.base hx hy hz
    obtain ⟨i,miss⟩ := h a start step b r hr
    obtain ⟨u,hu,hit⟩ := hits i
    apply le_of_mul_le_mul_right _ hr
    unfold window
    rw [one_div,inv_mul_eq_div,← hit]
    exact miss _ hu
  · intro le a start step b r hr
    obtain ⟨i,hi⟩ := window_bound safe a start step b r hr
    exact ⟨i,fun u hu => (mul_le_mul_of_nonneg_right le hr.le).trans (hi u hu)⟩

#print axioms decide_gap
#print axioms sharp_uniform
end Crease.Balance
