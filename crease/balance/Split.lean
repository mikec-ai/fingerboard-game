import Geometry

/-! Cut a compact set at the midpoint of its extreme points.
The boundary points of the cut pieces give the four-point input
to the geometric partition theorem. This includes singleton sets. -/
namespace Crease.Balance
open Set

theorem split_nonempty (S : Set ℝ) (c : IsCompact S) (ne : S.Nonempty)
    (safe : spaced S) : partitionRule S (Metric.diam S) := by
  obtain ⟨a,ha⟩ := c.exists_isLeast ne
  obtain ⟨b,hb⟩ := c.exists_isGreatest ne
  have ab : a ≤ b := ha.2 hb.1
  have diam : Metric.diam S = b-a := by
    apply le_antisymm
    · apply Metric.diam_le_of_forall_dist_le (sub_nonneg.mpr ab)
      intro x hx y hy
      rw [Real.dist_eq, abs_le]
      constructor <;> linarith [ha.2 hx, ha.2 hy, hb.2 hx, hb.2 hy]
    · have le := Metric.dist_le_diam_of_mem c.isBounded hb.1 ha.1
      rwa [Real.dist_eq, abs_of_nonneg (sub_nonneg.mpr ab)] at le
  let mid := (a+b)/2
  have hL : (S ∩ Iic mid).Nonempty := ⟨a, ha.1, show a ≤ mid by unfold mid; linarith⟩
  have hR : (S ∩ Ici mid).Nonempty := ⟨b, hb.1, show mid ≤ b by unfold mid; linarith⟩
  obtain ⟨p,hp⟩ := (c.inter_right isClosed_Iic).exists_isGreatest hL
  obtain ⟨q,hq⟩ := (c.inter_right isClosed_Ici).exists_isLeast hR
  have ap : a ≤ p := ha.2 hp.1.1
  have qb : q ≤ b := hb.2 hq.1.1
  have pl : p ≤ (a+b)/2 := hp.1.2
  have qr : (a+b)/2 ≤ q := hq.1.2
  rw [diam]
  refine geometry S safe a p q b ha.1 hp.1.1 hq.1.1 hb.1 ap (pl.trans qr) qb ?_ ?_ ?_
  · rcases safe a ha.1 p hp.1.1 b hb.1 ap (hb.2 hp.1.1) with h|h <;> linarith
  · rcases safe a ha.1 q hq.1.1 b hb.1 (ha.2 hq.1.1) qb with h|h <;> linarith
  · intro x hx
    rcases le_total x mid with h|h
    · exact Or.inl ⟨ha.2 hx, hp.2 ⟨hx,h⟩⟩
    · exact Or.inr ⟨hq.2 ⟨hx,h⟩, hb.2 hx⟩

theorem split (S : Set ℝ) (c : IsCompact S) (safe : spaced S) :
    partitionRule S (Metric.diam S) := by
  rcases S.eq_empty_or_nonempty with h|ne
  · subst S
    refine ⟨0,0,0,0,0,0,0,0,?_⟩
    simp
  exact split_nonempty S c ne safe

#print axioms split
end Crease.Balance
