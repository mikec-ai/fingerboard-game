import SourcePlacement

/-! An exact answer for every target that agrees with the alternating
reference on its first two thirds. This includes every late layout. -/
namespace Crease.Law.Strip
open Crease.Reset Crease.Credits

def aligned (w : Int → Bool) (z : Int) := decide (w z = alternating z)

def coincident (l : Nat) (w : Int → Bool) (j : Int) :=
  decide (w j = w (j+2*l))

def packet (l : Nat) (w : Int → Bool) (j : Int) : Program :=
  if coincident l w j then direct [j,j+l,j+2*l] w else [triple j l w]

def pack (l : Nat) (w : Int → Bool) (xs : List Int) := xs.flatMap (packet l w)

theorem packet_cost (l : Nat) (w : Int → Bool) (xs : List Int) :
    cost (pack l w xs) = 2*xs.length + xs.countP (coincident l w) := by
  induction xs with
  | nil => rfl
  | cons j xs ih =>
    change cost (packet l w j ++ pack l w xs) = _
    rw [cost_append,ih,List.length_cons,List.countP_cons]
    have c : cost (packet l w j) = 2 + if coincident l w j then 1 else 0 := by
      unfold packet; split <;> rfl
    omega

private theorem packet_spec {l : Nat} {w : Int → Bool} {j : Int} (m : j ∈ sites l) :
    low (3*l) (packet l w j) ∧
    ∀ u z, play (packet l w j) u z =
      if z=j ∨ z=j+l ∨ z=j+2*l then some (w z) else u z := by
  have b := mem_sites.mp m
  have h : 0 < (l:Int) := by omega
  unfold packet
  split
  · refine ⟨⟨direct_certified _ _ _ ?_,?_⟩,?_⟩
    · intro x hx; simp at hx; omega
    · intro ts ht
      obtain ⟨x,_,rfl⟩ := List.mem_map.mp ht
      exact short_height (by simp)
    · intro u z; simp [direct_play]
  · rename_i no
    have opp : w j = !w (j+2*l) := by
      simp [coincident] at no
      cases x : w j <;> cases y : w (j+2*l) <;> simp_all
    refine ⟨⟨⟨?_,?_⟩,?_⟩,?_⟩
    · intro ts ht z hz
      simp only [List.mem_singleton] at ht
      subst ts
      rw [triple_ink j l h w opp] at hz
      split at hz <;> first | omega | contradiction
    · intro ts ht
      rw [List.mem_singleton.mp ht]
      exact triple_strict j l h w
    · intro ts ht
      rw [List.mem_singleton.mp ht]
      exact short_height (Nat.le_refl _)
    · intro u z
      simp only [play,overlay,triple_ink j l h w opp]
      split <;> rfl

theorem pack_spec {l : Nat} {w : Int → Bool}
    (xs : List Int) (good : ∀ x ∈ xs, x ∈ sites l) :
    low (3*l) (pack l w xs) ∧
    ∀ u z, play (pack l w xs) u z =
      if (z ∈ xs ∨ z-l ∈ xs ∨ z-2*l ∈ xs) then some (w z) else u z := by
  induction xs with
  | nil => exact ⟨⟨Certified.nil _, by simp [pack]⟩, by simp [pack,play]⟩
  | cons j xs ih =>
    have m := good j (by simp)
    obtain ⟨a,b⟩ := packet_spec (w:=w) m
    obtain ⟨c,d⟩ := ih (fun x hx => good x (by simp [hx]))
    change low _ (packet l w j ++ pack l w xs) ∧ _
    refine ⟨⟨a.1.append c.1, fun ts ht => (List.mem_append.mp ht).elim (a.2 _) (c.2 _)⟩,?_⟩
    intro u z
    change play (packet l w j ++ pack l w xs) u z = _
    rw [play_append,d,b]
    by_cases t : z ∈ xs ∨ z-l ∈ xs ∨ z-2*l ∈ xs
    · rw [if_pos t,if_pos (by simp only [List.mem_cons] at *; rcases t with a|b|c <;> simp [*])]
    · rw [if_neg t]
      have n1 : z ∉ xs := fun h => t (.inl h)
      have n2 : z-l ∉ xs := fun h => t (.inr (.inl h))
      have n3 : z-2*l ∉ xs := fun h => t (.inr (.inr h))
      simp only [List.mem_cons,n1,n2,n3,or_false]
      split <;> split <;> first | rfl | omega

theorem end_price {R : Regime} (between : Between R) {l : Nat} {w : Int → Bool}
    (front : ∀ z : Int, 1 ≤ z → z ≤ 2*l → w z = alternating z) :
    opt R (3*l) w = (sites (3*l)).countP (aligned w) := by
  apply Nat.le_antisymm
  · obtain ⟨a,b⟩ := pack_spec (w:=w) (sites l) (fun _ h => h)
    have good : Complete (3*l) (pack l w (sites l)) w := by
      intro u z hz he
      rw [b,if_pos (by simp only [mem_sites]; omega)]
    have counted : cost (pack l w (sites l)) = (sites (3*l)).countP (aligned w) := by
      have add : sites (3*l) = sites (2*l) ++ (sites l).map (fun j : Int => j+2*l) := by
        unfold sites
        rw [show 3*l = 2*l+l by omega,List.range_add,List.map_append,List.map_map,List.map_map]
        congr 1
        exact List.map_congr_left (by intro i _; simp; omega)
      have head : (sites (2*l)).countP (aligned w) = (sites (2*l)).length := by
        apply List.countP_eq_length.mpr
        intro j hj
        have := mem_sites.mp hj
        exact decide_eq_true (front j (by omega) (by omega))
      rw [packet_cost,add,List.countP_append,head,List.countP_map]
      have len (k : Nat) : (sites k).length = k := by simp [sites]
      rw [len,len]
      congr 1
      apply List.countP_congr
      intro j hj
      have bounds := mem_sites.mp hj
      have eq : alternating (j+2*l) = alternating j := by unfold alternating; simp
      simp only [coincident,aligned,Function.comp_apply,decide_eq_true_eq,eq,
        front j bounds.1 (by omega),eq_comm]
    exact Nat.sInf_le (show _ ∈ charges R (3*l) w from ⟨_,between.1 _ _ a,good,counted⟩)
  · obtain ⟨p,hp,out,e⟩ := (optimum between (3*l) w).1
    have h := playing alternating_reflects _ (sites_unique (3*l)) p (between.2 _ _ hp).2 blank
    rw [List.countP_eq_zero (p:=agrees alternating blank) |>.mpr (by intro x _; simp [agrees,blank]),Nat.add_zero,e] at h
    refine Nat.le_trans (Nat.le_of_eq (List.countP_congr ?_)) h
    intro x hx
    obtain ⟨lo,hi⟩ := mem_sites.mp hx
    simp [aligned,agrees,out blank x lo hi]

theorem late_exact {R : Regime} (between : Between R) {l s : Nat} (h : 4*s ≤ l)
    (w : Int → Bool) :
    opt R (3*l) (late l s w) = (sites (3*l)).countP (aligned (late l s w)) := by
  apply end_price between
  intro z _ hz
  unfold late insertAt
  rw [if_pos (by omega)]

#print axioms late_exact
end Crease.Law.Strip
