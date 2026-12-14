import Model

/-!
# Restricting a signed folding route

A subinterval that lies entirely on a discarded flap reflects into the
retained side. The original fold preserves the presence of a mark and
complements each known sign there. This lets us transport a legal hinge
back from the smaller problem, even if the two intervals touch at the
original hinge or extend all the way to the edge of the strip.
-/

namespace Crease.Mixed

variable {m s : Nat → Bool} {l r h a b : Nat}

-- A subinterval containing the original hinge only tests a subset of pairs.
private theorem restrictHinge (v : Valid m s l r h)
    (la : l ≤ a) (br : b ≤ r) (ah : a < h) (hb : h < b) :
    Valid m s a b h := by
  obtain ⟨⟨_, _, mark, geometry⟩, signs⟩ := v
  refine ⟨⟨ah, hb, mark, ?_⟩, ?_⟩
  · intro x y _ xh _ pair
    exact geometry x y (by omega) xh (by omega) pair
  · intro x y _ xh _ pair
    exact signs x y (by omega) xh (by omega) pair

-- The fold relation can be read in either direction.
private theorem across (v : Valid m s l r h) {x y : Nat}
    (lx : l < x) (xr : x < r) (ly : l < y) (yr : y < r)
    (away : x ≠ h) (pair : x+y = 2*h) :
    m x = m y ∧ (m x = true → s x ≠ s y) := by
  obtain ⟨⟨_, _, _, geometry⟩, signs⟩ := v
  by_cases xh : x < h
  · exact ⟨geometry x y lx xh yr pair, signs x y lx xh yr pair⟩
  · have yh : y < h := by omega
    have eq := geometry y x ly yh xr (Nat.add_comm y x |>.trans pair)
    exact ⟨eq.symm, fun mark =>
      (signs y x ly yh xr (by omega) (eq.trans mark)).symm⟩

private theorem threeFlips : ∀ w x y z : Bool,
    w ≠ x → x ≠ y → y ≠ z → w ≠ z := by decide

-- The two sum inequalities guarantee that the reflected interval fits
-- inside (l,r). In particular the natural subtractions never truncate.
private theorem reflectedHinge (v : Valid m s l r h)
    (la : l ≤ a) (br : b ≤ r) (side : b ≤ h ∨ h ≤ a)
    (fitsLeft : l+b ≤ 2*h) (fitsRight : 2*h ≤ a+r)
    (ih : Has m (2*h-b) (2*h-a) → ∃ k, Valid m s (2*h-b) (2*h-a) k)
    (marked : Has m a b) : ∃ k, Valid m s a b k := by
  have mirror (x : Nat) (ax : a < x) (xb : x < b) :
      m x = m (2*h-x) ∧ (m x = true → s x ≠ s (2*h-x)) :=
    across v (by omega) (by omega) (by omega) (by omega) (by omega) (by omega)
  obtain ⟨i, ai, ib, mi⟩ := marked
  obtain ⟨k, ⟨lo, hi, mk, geometry⟩, signs⟩ :=
    ih ⟨2*h-i, by omega, by omega, (mirror i ai ib).1.symm.trans mi⟩
  have center := (mirror (2*h-k) (by omega) (by omega)).1
  rw [show 2*h-(2*h-k) = k by omega] at center
  refine ⟨2*h-k, ⟨by omega, by omega, center.trans mk, ?_⟩, ?_⟩
  · intro x y ax _ yb _
    have eq := geometry (2*h-y) (2*h-x) (by omega) (by omega) (by omega) (by omega)
    exact (mirror x ax (by omega)).1.trans (eq.symm.trans (mirror y (by omega) yb).1.symm)
  · intro x y ax _ yb _ mx
    obtain ⟨gx, sx⟩ := mirror x ax (by omega)
    obtain ⟨gy, sy⟩ := mirror y (by omega) yb
    have eq := geometry (2*h-y) (2*h-x) (by omega) (by omega) (by omega) (by omega)
    have my' := eq.trans (gx.symm.trans mx)
    have opposite := signs (2*h-y) (2*h-x) (by omega) (by omega) (by omega) (by omega) my'
    exact threeFlips _ _ _ _ (sx mx) opposite.symm (sy (gy.trans my')).symm

theorem hereditary (p : Route m s l r) : Good m s l r := by
  induction p with
  | done empty =>
    intro a b _ _ marked
    obtain ⟨i, _, _, mi⟩ := marked
    exact False.elim (empty ⟨i, by omega, by omega, mi⟩)
  | @left l r h v dir _ ih =>
    intro a b la br marked
    by_cases ha : h ≤ a
    · exact ih a b ha br marked
    by_cases hb : h < b
    · exact ⟨h, restrictHinge v la br (by omega) hb⟩
    · exact reflectedHinge v la br (by omega) (by omega) (by omega)
        (ih _ _ (by omega) (by omega)) marked
  | @right l r h v dir _ ih =>
    intro a b la br marked
    by_cases bh : b ≤ h
    · exact ih a b la bh marked
    by_cases ah : a < h
    · exact ⟨h, restrictHinge v la br ah (by omega)⟩
    · exact reflectedHinge v la br (by omega) (by omega) (by omega)
        (ih _ _ (by omega) (by omega)) marked

#print axioms hereditary

end Crease.Mixed
