import SourceEndpoint

/-! A one-parameter control. Moving a single break in alternation gives an
exact price for every cut. The word has a very short description. -/
namespace Crease.Law.Strip
open Crease.Reset Crease.Credits

def seam (a : Nat) (z : Int) :=
  if z ≤ a then alternating z else !(alternating z)

private theorem intervals (l a : Nat) :
    (sites l).countP (fun j : Int => decide (j ≤ a)) = min l a ∧
    (sites l).countP (fun j : Int => decide (a < j)) = l-a := by
  induction l with
  | zero => simp [sites]
  | succ l ih =>
    rw [show sites (l+1) = sites l ++ [(l:Int)+1] by simp [sites,List.range_succ]]
    simp only [List.countP_append,ih.1,ih.2,List.countP_cons,List.countP_nil,decide_eq_true_eq]
    by_cases h : l < a
    · rw [if_pos (by omega), if_neg (by omega)]; omega
    · rw [if_neg (by omega), if_pos (by omega)]; omega

private theorem seam_count (l a : Nat) (ha : a ≤ 3*l) :
    2*l + (sites l).countP (coincident l (seam a)) = max (2*l) (max a (3*l-a)) := by
  have iff (j : Int) : coincident l (seam a) j ↔ (j+2*l ≤ a ∨ (a:Int) < j) := by
    have eq : alternating (j+2*l) = alternating j := by unfold alternating; simp
    simp only [coincident,decide_eq_true_eq,seam,eq]
    split <;> split <;> simp <;> omega
  by_cases h : a ≤ 2*l
  · have e : (sites l).countP (coincident l (seam a)) = l-a := by
      refine Eq.trans (List.countP_congr ?_) (intervals l a).2
      intro j m
      have := mem_sites.mp m
      rw [iff,decide_eq_true_eq]; omega
    omega
  · have e : (sites l).countP (coincident l (seam a)) = min l (a-2*l) := by
      refine Eq.trans (List.countP_congr ?_) (intervals l (a-2*l)).1
      intro j m
      have := mem_sites.mp m
      rw [iff,decide_eq_true_eq]; omega
    omega

theorem seam_price (l a : Nat) (ha : a ≤ 3*l) :
    opt low (3*l) (seam a) = max (2*l) (max a (3*l-a)) := by
  apply Nat.le_antisymm
  · obtain ⟨h,b⟩ := pack_spec (w:=seam a) (sites l) (fun _ h => h)
    have out : Complete (3*l) (pack l (seam a) (sites l)) (seam a) := by
      intro u z hz he
      rw [b,if_pos (by simp only [mem_sites]; omega)]
    exact Nat.sInf_le (show _ ∈ charges low (3*l) (seam a) from
      ⟨_,h,out,by rw [packet_cost,show (sites l).length = l by simp [sites],seam_count _ _ ha]⟩)
  obtain ⟨p,hp,out,e⟩ := (optimum low_between (3*l) (seam a)).1
  have h := hp.bound out
  have pre := prefix_lower ha hp.capped out (by intro x _ hx; exact if_pos hx)
  let inv (x : Int) := !(alternating x)
  have sym : Reflects inv := by intro c x; unfold inv; rw [alternating_reflects c x]
  have q := playing sym _ (sites_unique (3*l)) p hp.capped.2 blank
  rw [List.countP_eq_zero (p:=agrees inv blank) |>.mpr (by intro x _; simp [agrees,blank]),Nat.add_zero] at q
  have ef : (sites (3*l)).countP (agrees inv (play p blank)) = 3*l-a := by
    refine Eq.trans (List.countP_congr ?_) (intervals (3*l) a).2
    intro x hx
    obtain ⟨lo,hi⟩ := mem_sites.mp hx
    simp only [agrees,decide_eq_true_eq,out blank x lo hi,Option.some.injEq,inv,seam]
    split <;> simp <;> omega
  omega

#print axioms seam_price
end Crease.Law.Strip
