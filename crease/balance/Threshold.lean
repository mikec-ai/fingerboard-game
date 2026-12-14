import LocalCost
import Branch
import Necessary
import Budget

/-! The exact finite test for arbitrary fixed masks. Pair constraints
control the shared child at the first split. Three distinct children
give independent endpoint choices. -/
namespace Crease.Balance
open Set

private theorem cell_order {x y : ℝ} {i j : ℕ}
    (hx : x ∈ Icc (i:ℝ) (i+1)) (hy : y ∈ Icc (j:ℝ) (j+1)) (h : x < y) :
    i ≤ j := by
  by_contra! bad
  have le : (j:ℝ)+1 ≤ i := by exact_mod_cast bad
  linarith [hx.1, hy.2]

theorem gap_of_rating (m : Mask) (R : ℝ) (hr : 1 ≤ R) (cost : rating m R) :
    uniformGap m (1/(2*R)) := by
  classical
  apply (fit_iff m R hr).mpr
  intro a start step x hx y hy z hz xy yz
  -- Allow the singleton as well. For three ordered points the first
  -- split itself rules out the fallback case.
  let P := fun d : ℕ => ∃ i j : Fin m.K, 0 < gap m i j ∧ gap m i j = d
  obtain ⟨g,lower,attained⟩ : ∃ g : ℕ, (∀ i j : Fin m.K, 0 < gap m i j → g ≤ gap m i j)
      ∧ ((∃ d, P d) → P g) := by
    by_cases h : ∃ d, P d
    · exact ⟨Nat.find h,fun i j pos => Nat.find_min' h ⟨i,j,pos,rfl⟩,fun _ => Nat.find_spec h⟩
    exact ⟨0,fun _ _ _ => Nat.zero_le _,fun t => (h t).elim⟩
  obtain ⟨s,i,j,k,p,c,hp,ik,hx',hy',hz',left,right⟩ :=
    branch m g lower a start step hx hy hz xy yz
  have ij := cell_order hx' hy' (sub_lt_sub_right (mul_lt_mul_of_pos_right xy hp) c)
  have jk := cell_order hy' hz' (sub_lt_sub_right (mul_lt_mul_of_pos_right yz hp) c)
  have fw := gap_forward m s i k ik.le
  have positive : 0 < gap m i k := by omega
  obtain ⟨u,v,uv,eq⟩ := attained ⟨_,i,k,positive,rfl⟩
  have pair := cost.1 u v uv
  rw [eq] at pair
  have dist := lower i k positive
  have hm : 0 < (m.M:ℝ) := by exact_mod_cast (show 0 < m.M by have := m.base; omega)
  apply unscale_cost (c:=c) hp
  refine row_cost (i:=residue m s i) (j:=residue m s j) (k:=residue m s k)
    hr hm pair ?_ ?_ (by exact_mod_cast ij) (by exact_mod_cast jk) hx' hy' hz' ?_ ?_
  · rw [fw] at dist
    rw [← Nat.cast_sub ik.le]
    exact_mod_cast dist
  · intro e f
    have x1 : residue m s i < residue m s j := by exact_mod_cast e
    have x2 : residue m s j < residue m s k := by exact_mod_cast f
    have fw' := gap_forward m s i j ij
    have t := cost.2 i j k (by omega) (by omega)
    rwa [fw',fw,Nat.cast_sub ij,Nat.cast_sub ik.le] at t
  · intro e
    rw [sub_sub_sub_cancel_right, ← sub_mul]
    exact left (by exact_mod_cast e)
  · intro e
    rw [sub_sub_sub_cancel_right, ← sub_mul]
    exact right (by exact_mod_cast e)

theorem threshold (m : Mask) (R : ℝ) (hr : 1 ≤ R) :
    uniformGap m (1 / (2*R)) ↔ rating m R :=
  ⟨rating_of_gap m R hr,gap_of_rating m R hr⟩

/-- Integer decision for target radius q/(2p) in (0,1/2]. -/
theorem decide_threshold (m : Mask) (p q : ℕ) (hq : 0 < q) (hp : q ≤ p) :
    budget m p q = true ↔ uniformGap m ((q:ℝ)/(2*p)) := by
  have hq' : 0 < (q:ℝ) := by exact_mod_cast hq
  have hr : 1 ≤ (p:ℝ)/q := (one_le_div hq').mpr (by exact_mod_cast hp)
  rw [budget_iff m p q hq hp, ← threshold m _ hr, ← mul_div_assoc, one_div, inv_div]

#print axioms threshold
#print axioms decide_threshold
end Crease.Balance
