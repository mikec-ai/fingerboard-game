import Gaps

/-! Place the pair at 0 and d on the first grid. The
left parent then retains d−1 and M−1 while the other retains 0. -/
namespace Crease.Balance

private theorem retained (a : Level) (m : Mask) (f : Fin a.N → Fin m.M)
    (p : Fin a.N) (i : Fin m.K) :
    ∃ j, ((refineLevel a m f).labels j).val =
      residue m (f p) i + m.M * (a.labels p).val := by
  let j : Fin (a.N*m.K) := finProdFinEquiv (p,i)
  have h : finProdFinEquiv.symm j = (p,i) := finProdFinEquiv.symm_apply_apply _
  refine ⟨j,?_⟩
  change residue m (f j.divNat) j.modNat + m.M * (a.labels j.divNat).val = _
  rw [show j.divNat = p from congrArg Prod.fst h,
      show j.modNat = i from congrArg Prod.snd h]

theorem pair_cells (m : Mask) (d : ℕ) (hd : 2 ≤ d)
    (pair : ∃ i j : Fin m.K, gap m i j = d) :
    ∃ s : Fin m.M, ∃ g : Fin (refineLevel root m (fun _ => s)).N → Fin m.M,
      let a := refineLevel (refineLevel root m (fun _ => s)) m g
      (∃ i, (a.labels i).val = d-1) ∧ (∃ i, (a.labels i).val = m.M-1) ∧
      (∃ i, (a.labels i).val = d*m.M) := by
  obtain ⟨i,j,h⟩ := pair
  have hm := m.base
  letI : NeZero m.M := ⟨by omega⟩
  let s := -m.digit i
  let e : Fin m.M := ⟨1,hm⟩
  let t := s - e
  have hi : residue m s i = 0 := by
    rw [residue_eq, show m.digit i + s = 0 from add_neg_cancel _, Fin.val_zero]
  have hj : residue m s j = d := by
    rw [residue_eq, ← sub_eq_add_neg, Fin.coe_sub]
    exact h
  have ti : residue m t i = m.M - 1 := by
    rw [residue_eq, show m.digit i + t = -e by
      unfold t s
      rw [← add_sub_assoc, add_neg_cancel, zero_sub], Fin.coe_neg]
    exact Nat.mod_eq_of_lt (by change m.M - 1 < m.M; omega)
  have tj : residue m t j = d - 1 := by
    have h₂ : (m.digit j + s).val = d := hj
    unfold t
    rw [residue_eq, ← add_sub_assoc, Fin.sub_val_of_le, h₂]
    · change 1 ≤ (m.digit j + s).val
      omega
  let level := refineLevel root m (fun _ => s)
  obtain ⟨p,hp⟩ := retained root m (fun _ => s) (0 : Fin 1) i
  obtain ⟨q,hq⟩ := retained root m (fun _ => s) (0 : Fin 1) j
  change (level.labels p).val = residue m s i + m.M * 0 at hp
  change (level.labels q).val = residue m s j + m.M * 0 at hq
  rw [hi,mul_zero,add_zero] at hp
  rw [hj,mul_zero,add_zero] at hq
  let g : Fin level.N → Fin m.M := fun u => if (level.labels u).val = 0 then t else s
  have gp : g p = t := if_pos hp
  have gq : g q = s := if_neg (by omega)
  obtain ⟨u,hu⟩ := retained level m g p j
  obtain ⟨v,hv⟩ := retained level m g p i
  obtain ⟨w,hw⟩ := retained level m g q i
  rw [gp,tj,hp,mul_zero,add_zero] at hu
  rw [gp,ti,hp,mul_zero,add_zero] at hv
  rw [gq,hi,hq,zero_add,mul_comm] at hw
  exact ⟨s,g,⟨u,hu⟩,⟨v,hv⟩,⟨w,hw⟩⟩

theorem sharp_cells (m : Mask)
    (pair : ∃ i j : Fin m.K, gap m i j = 2) :
    ∃ s : Fin m.M, ∃ g : Fin (refineLevel root m (fun _ => s)).N → Fin m.M,
      let a := refineLevel (refineLevel root m (fun _ => s)) m g
      (∃ i, (a.labels i).val = 1) ∧ (∃ i, (a.labels i).val = m.M-1) ∧
      (∃ i, (a.labels i).val = 2*m.M) := by
  exact pair_cells m 2 (by decide) pair

#print axioms pair_cells
#print axioms sharp_cells
end Crease.Balance
