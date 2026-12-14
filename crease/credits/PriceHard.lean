import PriceReset
import Script

/-! The counting lower bound in the exact interface of the upper bound. -/
namespace Crease.Credits.Lower
open Crease.Reset

variable {n k : Nat} {p : Program} {w : List Bool}

theorem productive (ok : Certified n p) : ∀ ts ∈ p, Productive ts := by
  intro ts hts pre t rest eq
  obtain ⟨⟨x,hit⟩,straight⟩ := ok.2 ts hts pre t rest eq
  exact ⟨x,decide_eq_true ⟨hit,straight x hit⟩⟩

/-- Extend a binary word to a target. Outside the strip the value is
arbitrary, and the first physical sign is stored at index zero. -/
def decode (w : List Bool) (z : Int) := w[(z-1).toNat]?.getD false

theorem recover (length : w.length = n) : (sites n).map (decode w) = w := by
  apply List.ext_getElem
  · simp [sites,length]
  · intro i hi hw
    simp [sites,decode,List.getElem?_eq_getElem hw]

theorem printed_of_complete (length : w.length = n) (ok : Certified n p)
    (done : Complete n p (decode w)) (budget : cost p ≤ k) : Printed n k w := by
  refine ⟨p,ok.1,productive ok,budget,?_⟩
  calc
    _ = ((sites n).map (decode w)).map some := by
      rw [List.map_map]
      apply List.map_congr_left
      intro x hx
      have ⟨l,h⟩ := mem_sites.mp hx
      exact done blank x l h
    _ = _ := by rw [recover length]

theorem hard_target (hn : 0 < n) :
    ∃ target : Int → Bool, ∀ p, Certified n p → Complete n p target →
      n ≤ (n.log2+4)*cost p := by
  obtain ⟨w,hw,hard⟩ := worst_case hn
  refine ⟨decode w,?_⟩
  intro p ok done
  by_cases goal : n ≤ (n.log2+4)*cost p
  · exact goal
  · apply False.elim
    apply hard (printed_of_complete hw ok done _)
    rw [Nat.le_div_iff_mul_le (by omega), Nat.mul_comm]
    omega

private theorem positive_size {e n : Nat} (he : 2 ≤ e) (hl : 4*e ≤ n.log2) : 0 < n := by
  apply Nat.pos_of_ne_zero
  intro zero
  rw [zero,Nat.log2_zero] at hl
  omega

theorem hard_ratio {e n : Nat} (he : 2 ≤ e) (hl : 4*e ≤ n.log2) :
    ∃ target : Int → Bool, ∀ p, Certified n p → Complete n p target →
      (e-1)*n ≤ e*n.log2*cost p := by
  have hn := positive_size he hl
  obtain ⟨target,hard⟩ := hard_target hn
  refine ⟨target,?_⟩
  intro p ok done
  calc
    _ ≤ (e-1)*((n.log2+4)*cost p) := Nat.mul_le_mul_left _ (hard p ok done)
    _ = ((e-1)*(n.log2+4))*cost p := (Nat.mul_assoc _ _ _).symm
    _ ≤ _ := by
      apply Nat.mul_le_mul_right
      rw [Nat.mul_add, Nat.sub_mul, Nat.one_mul]
      have := Nat.le_mul_of_pos_left n.log2 (show 0 < e by omega)
      omega

theorem certified_almost_all {ws : List (List Bool)} (hn : 0 < n) (nd : ws.Nodup)
    (small : ∀ w ∈ ws, w.length = n ∧ ∃ p, Certified n p ∧ Complete n p (decode w) ∧
      cost p ≤ (n-1-n.log2)/(n.log2+4)) : ws.length*n < 2*2^n := by
  apply almost_all hn nd
  intro w hw
  obtain ⟨len,p,ok,done,budget⟩ := small w hw
  exact printed_of_complete len ok done budget

/-- The cost threshold in almost_all reserves l+1 bits for the tail.
Under 4e ≤ l the factor (e+1)(e-1)/e² leaves n/e² bits, enough since
16·2^l dominates l²(l+1). -/
private theorem cubic (l : Nat) (base : 8 ≤ l) : l*l*(l+1) ≤ 16*2^l := by
  induction base with
  | refl => decide
  | @step l h ih =>
    have step : (l+1)*(l+2) ≤ l*l*2 := by
      have lo : 8 ≤ l := h
      have := Nat.mul_le_mul_left l lo
      rw [Nat.succ_mul, Nat.mul_add]
      omega
    calc
      _ = (l+1)*((l+1)*(l+2)) := Nat.mul_assoc _ _ _
      _ ≤ (l+1)*(l*l*2) := Nat.mul_le_mul_left _ step
      _ = l*l*(l+1)*2 := by ac_rfl
      _ ≤ 16*2^l*2 := Nat.mul_le_mul_right _ ih
      _ = _ := by rw [Nat.pow_succ,Nat.mul_assoc]

private theorem room {e l n : Nat} (he : 2 ≤ e) (hl : 4*e ≤ l)
    (hn : 2^l ≤ n) : e*e*(l+1) ≤ n := by
  apply Nat.le_of_mul_le_mul_left _ (show 0 < 16 by decide)
  calc
    _ = (4*e)*(4*e)*(l+1) := by
      rw [show 16 = 4*4 by decide]
      ac_rfl
    _ ≤ l*l*(l+1) := Nat.mul_le_mul_right _ (Nat.mul_le_mul hl hl)
    _ ≤ 16*2^l := cubic l (by omega)
    _ ≤ _ := Nat.mul_le_mul_left _ hn

private theorem within_budget {e l n t : Nat} (he : 2 ≤ e) (hl : 4*e ≤ l)
    (hn : 2^l ≤ n) (fast : e*l*t ≤ (e-1)*n) :
    t ≤ (n-1-l)/(l+4) := by
  have term : e*(l+4) ≤ (e+1)*l := by
    rw [Nat.mul_add,Nat.succ_mul]
    omega
  have charge : e*e*(t*(l+4) + (l+1)) ≤ e*e*n := by
    rw [Nat.mul_add]
    calc
      _ = e*(l+4)*(e*t) + e*e*(l+1) := by ac_rfl
      _ ≤ (e+1)*l*(e*t)+n := Nat.add_le_add (Nat.mul_le_mul_right _ term) (room he hl hn)
      _ = (e+1)*(e*l*t)+n := by ac_rfl
      _ ≤ (e+1)*((e-1)*n)+n := Nat.add_le_add_right (Nat.mul_le_mul_left _ fast) _
      _ = _ := by
        have eq : (e+1)*(e-1)+1=e*e := by
          rw [Nat.succ_mul, Nat.mul_sub, Nat.mul_one]
          have := Nat.le_mul_of_pos_right e (show 0 < e by omega)
          omega
        rw [← Nat.mul_assoc, ← Nat.succ_mul, Nat.succ_eq_add_one, eq]
  have := Nat.le_of_mul_le_mul_left charge (Nat.mul_pos (by omega) (by omega))
  rw [Nat.le_div_iff_mul_le (by omega)]
  omega

theorem almost_ratio {e n : Nat} {ws : List (List Bool)} (he : 2 ≤ e) (hl : 4*e ≤ n.log2)
    (nd : ws.Nodup) (small : ∀ w ∈ ws, w.length = n ∧ ∃ p, Certified n p ∧
      Complete n p (decode w) ∧ e*n.log2*cost p ≤ (e-1)*n) :
    ws.length*n < 2*2^n := by
  have hn := positive_size he hl
  apply certified_almost_all hn nd
  intro w hw
  obtain ⟨len,p,ok,done,fast⟩ := small w hw
  exact ⟨len,p,ok,done,within_budget he hl (Nat.log2_self_le (Nat.ne_of_gt hn)) fast⟩

#print axioms almost_ratio
#print axioms productive
#print axioms recover
#print axioms printed_of_complete
#print axioms hard_target
#print axioms hard_ratio
#print axioms certified_almost_all

end Crease.Credits.Lower
