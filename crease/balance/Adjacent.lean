import Barrier

/-! A cyclically adjacent pair can occupy 0 and 1 at the root, then
M−1 and 0 under a single common shift at all later levels. This allows both
ends of the first root cell and the right end of the second. -/
namespace Crease.Balance

private theorem consecutive (m : Mask) (s : Fin m.M) (i j : Fin m.K)
    (h : (residue m s i + 1) % m.M = residue m s j) : obstructed m := by
  have hm := m.base
  letI : NeZero m.M := ⟨by omega⟩
  let e : Fin m.M := ⟨1,hm⟩
  have next : m.digit i + e = m.digit j := by
    apply add_right_cancel (b := s)
    rw [add_right_comm]
    exact Fin.ext h
  have a : residue m (-m.digit i) i = 0 := by
    rw [residue_eq,add_neg_cancel,Fin.val_zero]
  have b : residue m (-m.digit i) j = 1 := by
    rw [residue_eq,← next,add_neg_cancel_comm]
  have lo : allows m (-m.digit j) 0 := by
    refine ⟨by decide,j,?_⟩
    rw [residue_eq,add_neg_cancel,Fin.val_zero,zero_mul]
  have hi : allows m (-m.digit j) 1 := by
    refine ⟨by decide,i,?_⟩
    rw [residue_eq,← next,neg_add,add_neg_cancel_left,Fin.coe_neg,one_mul]
    exact Nat.mod_eq_of_lt (by change m.M - 1 < m.M; omega)
  exact ⟨-m.digit i,fun _ => -m.digit j,i,i,j,0,1,1,lo,hi,hi,by omega,by omega⟩

theorem adjacent_obstruction (m : Mask) (s : Fin m.M) (i j : Fin m.K)
    (h : residue m s i + 1 = residue m s j) : obstructed m := by
  apply consecutive m s i j
  rw [h, Nat.mod_eq_of_lt (residue_lt m s j)]

theorem wrap_obstruction (m : Mask) (s : Fin m.M) (i j : Fin m.K)
    (hi : residue m s i = m.M - 1) (hj : residue m s j = 0) : obstructed m := by
  apply consecutive m s i j
  rw [hi,hj,Nat.sub_add_cancel (by have := m.base; omega),Nat.mod_self]

#print axioms adjacent_obstruction
#print axioms wrap_obstruction
end Crease.Balance
