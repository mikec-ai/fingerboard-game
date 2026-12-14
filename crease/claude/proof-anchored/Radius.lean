import Anchored

/-!
# Radii, Lemma 5, and closure of the right-anchored intervals

`rad N s h` is the radius of `PROOF.md` section 0 on the strip `[0,N]`: the
largest `k ≤ min(h, N-h)` with `s (h-j) ≠ s (h+j)` for all `1 ≤ j < k`.
`valid_iff` shows that upstream `Valid` on a unit strip is exactly
"the shorter side is at most the radius".
-/

namespace Crease.Anchored
open Crease.Mixed Crease.Bounds

variable {m s : Nat → Bool} {l r h N : Nat}

/-- Mirrored signs about `h` are opposite at all distances `1 ≤ j < k`. -/
def Clear (s : Nat → Bool) (h k : Nat) : Prop :=
  ∀ j, 0 < j → j < k → s (h - j) ≠ s (h + j)

/-- `k` is an admissible radius at `h` on the strip `[0,N]`. -/
def Admissible (N : Nat) (s : Nat → Bool) (h k : Nat) : Prop :=
  k ≤ h ∧ k ≤ N - h ∧ Clear s h k

open Classical in
/-- The radius of `h`: the largest admissible `k`. -/
noncomputable def rad (N : Nat) (s : Nat → Bool) (h : Nat) : Nat :=
  if e : ∃ k, Admissible N s h k ∧ ∀ j, Admissible N s h j → j ≤ k
  then Classical.choose e else 0

/-- **Faithfulness of `rad`.** -/
theorem rad_spec (N : Nat) (s : Nat → Bool) (h : Nat) :
    Admissible N s h (rad N s h) ∧ ∀ j, Admissible N s h j → j ≤ rad N s h := by
  have e : ∃ k, Admissible N s h k ∧ ∀ j, Admissible N s h j → j ≤ k :=
    exists_greatest (b := h)
      ⟨0, Nat.zero_le _, Nat.zero_le _, fun j a b => by omega⟩ (fun k a => a.1)
  unfold rad
  rw [dif_pos e]
  exact Classical.choose_spec e

theorem rad_pos (h0 : 0 < h) (hN : h < N) : 1 ≤ rad N s h :=
  (rad_spec N s h).2 1 ⟨by omega, by omega, fun j a b => by omega⟩

/-- **A turn is legal iff its size is at most the radius of its hinge.**
On a unit strip inside `[0,N]`, `Valid m s l r h` says exactly that the
shorter side `min (h-l) (r-h)` is at most `rad h`. -/
theorem valid_iff (unit : AllMarked m l r) (lh : l < h) (hr : h < r) (rN : r ≤ N) :
    Valid m s l r h ↔ min (h - l) (r - h) ≤ rad N s h := by
  constructor
  · intro v
    apply (rad_spec N s h).2
    refine ⟨by omega, by omega, ?_⟩
    intro j j0 jk
    exact v.2 (h-j) (h+j) (by omega) (by omega) (by omega) (by omega)
      (unit _ (by omega) (by omega))
  · intro fits
    obtain ⟨⟨_, _, clear⟩, _⟩ := rad_spec N s h
    refine ⟨⟨lh, hr, unit _ lh hr, ?_⟩, ?_⟩
    · intro x y lx xh yr sum
      rw [unit x lx (by omega), unit y (by omega) yr]
    · intro x y lx xh yr sum _
      have := clear (h - x) (by omega) (by omega)
      rwa [show h - (h - x) = x by omega, show h + (h - x) = y by omega] at this

/-- **Lemma 5 (critical landings are anchored).** If the forced right step
`x → y` on `[l,x]` lands critically, then `y - l < 2·rad(y)`. -/
theorem critical_anchored {x y : Nat} (unit : AllMarked m l x) (xN : x ≤ N)
    (hinge : RightHinge m s l x y) (crit : Critical m s l x y) :
    y - l < 2 * rad N s y := by
  have ly := hinge.1.1.1
  have yx := hinge.1.1.2.1
  have reach := (valid_iff (s := s) unit ly yx xN).mp hinge.1
  have dir := hinge.2
  rcases crit with one | inside
  · have := rad_pos (s := s) (N := N) (show 0 < y by omega) (by omega)
    omega
  · by_cases w : y - l = 1
    · have := rad_pos (s := s) (N := N) (show 0 < y by omega) (by omega)
      omega
    · obtain ⟨vC, _⟩ := hL_spec (s := s)
        (sub_marked unit (Nat.le_refl l) (Nat.le_of_lt yx)) (show l + 2 ≤ y by omega)
      have := vC.2
      have : min (y - l) (x - y) = x - y := by omega
      omega

/-- Lemma 5 in the literal form tested by `check_theorems.mjs`: one forced
right step from `[l,r]`. -/
theorem lemma5 (unit : AllMarked m l r) (wide : l + 2 ≤ r) (rN : r ≤ N)
    (crit : hR m s l r - (r - hR m s l r) < hL m s l (hR m s l r)) :
    hR m s l r - l < 2 * rad N s (hR m s l r) :=
  critical_anchored unit rN (hR_spec unit wide).1 (.inr crit)

/-- The right-anchored states of `PROOF.md`: `r - l < 4·rad(r)`. (The proof
also keeps the `N` full-length states `(l,N)`.) -/
def RightAnchored (N : Nat) (s : Nat → Bool) (l r : Nat) : Prop := r - l < 4 * rad N s r

/-- **Exact values are only needed on right-anchored intervals.** For every
interval `[l,r] ⊆ [0,N]` with an interior mark there are a number of forced
right steps `k+1` and their landing `y` (computable without any optimum
value) such that

* `F(l,r) = min(1 + F(hL(l,r), r), (k+1) + F(l,y))`,
* `(hL(l,r), r)` has the same right end and is strictly narrower, hence is
  right-anchored whenever `(l,r)` is,
* `(l,y)` satisfies `y - l < 2·rad(y)`, hence is right-anchored. -/
theorem anchored_recurrence (unit : AllMarked m l r) (wide : l + 2 ≤ r) (rN : r ≤ N) :
    ∃ k y, y = run m s l r (k+1) ∧ l < y ∧ y < r ∧
      y - l < 2 * rad N s y ∧ RightAnchored N s l y ∧
      l < hL m s l r ∧ hL m s l r < r ∧
      (RightAnchored N s l r → RightAnchored N s (hL m s l r) r) ∧
      F m s l r = min (1 + F m s (hL m s l r) r) ((k+1) + F m s l y) := by
  obtain ⟨k, qv, lo, hi, top, hinge, crit, _, _⟩ := unrolled (s := s) unit wide
  obtain ⟨vL, _⟩ := hL_spec (s := s) unit wide
  have lh := vL.1.1.1
  have hr := vL.1.1.2.1
  have anch := critical_anchored (N := N)
    (sub_marked unit (Nat.le_refl l) top) (by omega) hinge crit
  refine ⟨k, _, rfl, lo, by omega, anch, ?_, lh, hr, ?_, ?_⟩
  · unfold RightAnchored; omega
  · unfold RightAnchored; omega
  · rw [← qv]
    exact (theoremA unit wide).2

#print axioms rad_spec
#print axioms valid_iff
#print axioms critical_anchored
#print axioms lemma5
#print axioms anchored_recurrence
end Crease.Anchored
