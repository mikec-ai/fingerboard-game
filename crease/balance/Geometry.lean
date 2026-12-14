import Region

/-! A gap dichotomy at the relative tolerance 1/14. In the dense
case, the two inner endpoints force a further hole on each side. -/
namespace Crease.Balance
open Set

private theorem widths {D u v w t : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w) (ht : 0 ≤ t)
    (total : u+v+w+t ≤ 10/33*D) :
    u ≤ D/2 ∧ v ≤ D/2 ∧ w ≤ D/2 ∧ t ≤ D/2 ∧ u+v+w+t ≤ 36/100*D := by
  exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith⟩

theorem geometry (S : Set ℝ) (safe : spaced S) (a p q b : ℝ)
    (ha : a ∈ S) (hp : p ∈ S) (hq : q ∈ S) (hb : b ∈ S)
    (ap : a ≤ p) (pq : p ≤ q) (qb : q ≤ b)
    (left : 7*(p-a) ≤ 3*(b-a)) (right : 7*(b-q) ≤ 3*(b-a))
    (sub : S ⊆ Icc a p ∪ Icc q b) : partitionRule S (b-a) := by
  by_cases sparse : p-a+(b-q) ≤ 6/10*(b-a)
  · refine ⟨a,q,a,a,p-a,b-q,0,0,?_,sub_nonneg.mpr ap,sub_nonneg.mpr qb,
      le_rfl,le_rfl,by linarith,by linarith,by linarith,by linarith,
      Or.inl ⟨sparse,rfl,rfl⟩⟩
    intro x hx
    exact Or.inl (Or.inl (by simpa using sub hx))
  -- Neither outer interval can be the short side of a split.
  have pos : 0 < b-a := by linarith
  have dense : 4*(q-p) ≤ 3*(p-a) ∧ 4*(q-p) ≤ 3*(b-q) := by
    rcases safe a ha p hp q hq ap pq with h|h <;>
      rcases safe p hp q hq b hb pq qb with k|k <;> constructor <;> linarith
  -- Cover from left to right. The two outer widths use the opposite
  -- side's length. The inner widths use the opposite inner endpoint.
  let u := b-a - 7/3*(b-q)
  let v := p-a - 4/7*(q-a)
  let w := b-q - 4/7*(b-p)
  let t := b-a - 7/3*(p-a)
  have total : u+v+w+t ≤ 10/33*(b-a) := by
    unfold u v w t
    linarith [dense.1,dense.2]
  have hu : 0 ≤ u := by unfold u; linarith
  have hv : 0 ≤ v := by unfold v; linarith [dense.1]
  have hw : 0 ≤ w := by unfold w; linarith [dense.2]
  have ht : 0 ≤ t := by unfold t; linarith
  obtain ⟨su,sv,sw,st,small⟩ := widths hu hv hw ht total
  refine ⟨a,p-v,q,b-t,u,v,w,t,?_,hu,hv,hw,ht,su,sv,sw,st,Or.inr small⟩
  intro x hx
  rcases sub hx with ⟨ax,xp⟩|⟨qx,xb⟩
  · left; left
    rcases safe x hx q hq b hb (xp.trans pq) qb with h|h
    · right
      rcases safe a ha x hx q hq ax (xp.trans pq) with k|k
      · exfalso; linarith only [h,k,right,pos]
      · unfold v
        exact ⟨by linarith,by linarith⟩
    · left
      unfold u
      exact ⟨ax,by linarith⟩
  · rcases safe a ha p hp x hx ap (pq.trans qx) with h|h
    · right
      unfold t
      exact ⟨by linarith,by linarith⟩
    · left; right
      rcases safe p hp x hx b hb (pq.trans qx) xb with k|k
      · unfold w
        exact ⟨qx,by linarith⟩
      · exfalso; linarith only [h,k,left,pos]

#print axioms geometry
end Crease.Balance
