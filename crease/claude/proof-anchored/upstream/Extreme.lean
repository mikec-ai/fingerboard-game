import Model

/-!
An extreme plausible hinge is forced to have compatible signs whenever
each nonempty subinterval admits some valid first move. In the open window
centered at h reaching the nearer boundary, any other plausible mark would
supply an earlier candidate, directly or after reflection through h.
-/

namespace Crease.Mixed

def Extreme (m : Nat → Bool) (l r h : Nat) : Prop :=
  Plausible m l r h ∧
  ((2*h ≤ l+r ∧ ∀ q, Plausible m l r q → h ≤ q) ∨
   (l+r ≤ 2*h ∧ ∀ q, Plausible m l r q → q ≤ h))

variable {m s : Nat → Bool} {l r h a b q : Nat}

-- Only the locations need to reflect. Assuming symmetry of signs here
-- would assume the conclusion we are trying to prove.
private theorem mirror (p : Plausible m l r h) (lo : l ≤ a) (hi : b ≤ r)
    (center : a+b = 2*h) (v : Plausible m a b q) :
    Plausible m a b (2*h-q) := by
  have refl : ∀ x, a < x → x < b → m x = m (2*h-x) := by
    intro x ax xb
    by_cases left : x < h
    · exact p.2.2.2 x _ (by omega) left (by omega) (by omega)
    by_cases right : h < x
    · exact (p.2.2.2 (2*h-x) x (by omega) (by omega) (by omega) (by omega)).symm
    rw [show 2*h-x = x by omega]
  obtain ⟨aq, qb, mark, test⟩ := v
  refine ⟨by omega, by omega, (refl q aq qb).symm.trans mark, ?_⟩
  intro x y ax xq yb sum
  rw [refl x ax (by omega), refl y (by omega) yb]
  exact (test _ _ (by omega) (by omega) (by omega) (by omega)).symm

theorem forced (ok : Good m s l r) (ex : Extreme m l r h) : Valid m s l r h := by
  obtain ⟨p, side⟩ := ex
  have lh := p.1
  have hr := p.2.1
  have mh := p.2.2.1
  rcases side with ⟨left, first⟩ | ⟨right, last⟩
  · obtain ⟨q, v⟩ := ok l (2*h-l) (by omega) (by omega) ⟨h, lh, by omega, mh⟩
    have early : ∀ i, i ≤ h → Plausible m l (2*h-l) i → h ≤ i := by
      rintro i ih ⟨li, _, mi, test⟩
      apply first
      refine ⟨li, by omega, mi, ?_⟩
      intro x y lx xi _ sum
      exact test x y lx xi (by omega) sum
    have reflected := mirror p (Nat.le_refl _) (by omega) (by omega) v.1
    have eq : q = h := by
      by_cases small : q ≤ h
      · exact Nat.le_antisymm small (early q small v.1)
      have := early _ (by omega) reflected
      omega
    subst q
    refine ⟨p, ?_⟩
    intro x y lx xh _ sum
    exact v.2 x y lx xh (by omega) sum
  · obtain ⟨q, v⟩ := ok (2*h-r) r (by omega) (by omega) ⟨h, by omega, hr, mh⟩
    have late : ∀ i, h ≤ i → Plausible m (2*h-r) r i → i ≤ h := by
      rintro i hi ⟨_, ir, mi, test⟩
      apply last
      refine ⟨by omega, ir, mi, ?_⟩
      intro x y _ xi yr sum
      exact test x y (by omega) xi yr sum
    have reflected := mirror p (by omega) (Nat.le_refl _) (by omega) v.1
    have eq : q = h := by
      by_cases big : h ≤ q
      · exact Nat.le_antisymm (late q big v.1) big
      have := late _ (by omega) reflected
      omega
    subst q
    refine ⟨p, ?_⟩
    intro x y _ xh yr sum
    exact v.2 x y (by omega) xh yr sum

#print axioms forced
end Crease.Mixed
