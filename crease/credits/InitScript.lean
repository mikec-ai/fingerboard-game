import FanInit
import ScriptOps
import ResetBridge

/-! Assemble complete-reset packets painting the same sign. Each packet
preserves every other site of the two lanes, whatever ink it started with. -/
namespace Crease.Credits
open Crease.Reset

/-- The cover may even overlap, since all component writes agree. -/
theorem paint_list {α : Type} {n : Nat} {a : Int} {b : Bool}
    (items : List α) (labels : α → List Nat) (price : α → Nat)
    (build : ∀ item ∈ items, ∃ p : Program,
      Certified n p ∧ cost p = price item ∧ Paints p a (labels item) b) :
    ∃ p : Program, Certified n p ∧ cost p = (items.map price).sum ∧
      Paints p a (items.flatMap labels) b := by
  induction items with
  | nil => exact ⟨[],Certified.nil _,rfl,Paints.nil _ _⟩
  | cons item items ih =>
    obtain ⟨p,hp,cp,pp⟩ := build item (by simp)
    obtain ⟨q,hq,cq,pq⟩ := ih (fun x hx => build x (List.mem_cons_of_mem _ hx))
    refine ⟨p++q,hp.append hq,?_,?_⟩
    · rw [cost_append,cp,cq,List.map_cons,List.sum_cons]
    · rw [List.flatMap_cons]
      exact pp.append pq

/-- Initial lane program, including the cost of setup and every assigned
turn. The last lane site has four units of room for the reversed crossing. -/
theorem init_script {N L n : Nat} {a : Int} (b : Bool) (fc : a%3=2)
    (first : 1 ≤ a) (last : a + 6*((N:Int)-1)+4 ≤ (n:Int)) (limit : N < 2^(L+1)) :
    ∃ p : Program, Certified n p ∧ cost p = ((Price.blocks N L).map (·+2)).sum ∧
      Paints p a (List.range N) b := by
  obtain ⟨exactCost,_,cover,_,valid⟩ := Peaks.initialize_lane fc first last limit
  let blocks := Price.offsets 0 (Price.blocks N L)
  let price := fun x => Peaks.duration (Peaks.background a x)
  have build (x) (hx : x ∈ blocks) :
      ∃ p : Program, Certified n p ∧ cost p = price x ∧ Paints p a (Price.interval x) b := by
    obtain ⟨lo,hi,le,ge,prep,write,labels⟩ := valid x hx
    exact paint_phase (up:=false) b le ge prep write labels fc
  obtain ⟨p,hp,cp,pp⟩ := paint_list blocks Price.interval price build
  rw [cover] at pp
  refine ⟨p,hp,cp.trans ?_,pp⟩
  rw [List.map_map] at exactCost
  exact exactCost

#print axioms paint_list
#print axioms init_script
end Crease.Credits
