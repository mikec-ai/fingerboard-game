import Run
import Margins
import InitScript
import Side

/-! Join the minority program to its majority background.
    Exact costs in the program are the ones used by the price tree. -/
namespace Crease.Credits
open Crease.Reset Colors

variable {P J s L N t T n : Nat} {a : Int}

theorem Plan.compile {ys : List Nat} {k : Nat} (plan : Plan a N ys k)
    (b : Bool) (fc : a%3=2) (first : 1 ≤ a) (last : a+6*((N:Int)-1) ≤ n) :
    ∃ p, Certified n p ∧ cost p = k ∧ Paints p a ys b := by
  induction plan with
  | last ys valid =>
    apply singletons
    intro i hi
    have := valid i hi
    omega
  | next step _ ih =>
    obtain ⟨up,lo,hi,ps,ts,l,r,len,prep,tail,hit⟩ := step
    obtain ⟨p,ok,fee,writes⟩ := paint_phase (n:=n) b (by omega) (by omega) prep tail hit fc
    obtain ⟨q,qok,qfee,rest⟩ := ih
    exact ⟨_,ok.append qok,by rw [cost_append,fee,qfee,len],writes.append rest⟩

/-- The only excluded site here is the optional clipped endpoint. -/
theorem slots (supply : Schedule P J s L N t (L^4) T) (limit : N < 2^(L+1))
    (fc : a%3=2) (first : 1 ≤ a) (last : a+6*((N:Int)-1)+4 ≤ (n:Int))
    (target : Int → Bool) (b : Bool)
    (minority : 2*(pending (fun i => target (a+6*i) == b) N).length ≤ N) :
    ∃ (x : Price.Lane P J s L) (p : Program), x.N = N ∧ x.clip = 0 ∧
      Certified n p ∧ cost p = x.cost ∧
      ∀ (u : Memory) (z : Int), z%3=2 →
        (∀ i : Nat, i < N → z = a+6*i → play p u z = some (target z)) ∧
        ((¬ ∃ i : Nat, i < N ∧ z = a+6*i) → play p u z = u z) := by
  let g : Nat → Bool := fun i => target (a+6*i) == b
  let w := margin N (L^4)
  let f := initial g N w
  let edge := dropped g N w
  obtain ⟨_,le,empty,short,_,decomp⟩ := margins g N w
  change 2*(pending g N).length ≤ N at minority
  have few : 2*count f N true ≤ N := by unfold f; omega
  have inner : Interior f N (L^4) := by
    intro i _ ok
    unfold f initial at ok
    split at ok
    · rename_i h
      exact ⟨h.1,h.2.1⟩
    · contradiction
  have initial_hit (i : Nat) (h : (f i).isSome) : f i = some true := by
    unfold f initial at *
    split at h <;> simp_all
  obtain ⟨ys,H,F,r,plan,run,trim,safe,cover⟩ :=
    finish (q:=count f N true) supply fc inner (by simp [f,empty]) (by omega)
  have spec : ∀ i, i ∈ ys++edge ↔ i < N ∧ g i = true := by
    intro i
    rw [List.mem_append]
    constructor
    · rintro (hi|hi)
      · exact ⟨(safe i hi).1, (decomp i (safe i hi).1).mpr (.inl (initial_hit _ (safe i hi).2))⟩
      · have here := (dropped_mem g N w i).mp hi
        exact ⟨here.1,here.2.1⟩
    · rintro ⟨hi,yes⟩
      exact Or.imp_left (cover i hi) ((decomp i hi).mp yes)
  obtain ⟨p,ok,cost₀,pa⟩ := init_script (!b) fc first last limit
  obtain ⟨q,oq,cost₁,qa⟩ := plan.compile (n:=n) b fc first (by omega)
  obtain ⟨v,ov,cost₂,va⟩ := singletons n a edge b (by
    intro i hi
    have := ((dropped_mem g N w i).mp hi).1
    omega)
  have repair := qa.append va
  obtain ⟨sum,desc,height⟩ := Price.init N L limit
  have small : edge.length ≤ 4*((N+L^4-1)/L^4) + 2 := by
    unfold w margin Law.cellWidth at short
    exact Nat.le_trans short (by omega)
  let x : Price.Lane P J s L :=
    ⟨N,_,few,H,F,r,run,trim,_,sum,desc,height,0,by decide,edge.length,small⟩
  refine ⟨x,_,rfl,rfl,ok.append (oq.append ov),?_,?_⟩
  · rw [cost_append,cost_append,cost₀,cost₁,cost₂]
    change _ = F + r + (((Price.blocks N L).map (·+2)).sum + 0 + edge.length)
    omega
  · intro u z z2
    rw [play_append]
    have h := repair (play p u) z z2
    constructor
    · intro i hi ei
      by_cases bit : target z = b
      · rw [bit]
        exact h.1 ⟨i,(spec i).mpr ⟨hi,by simp [g,←ei,bit]⟩,ei⟩
      · have no : ¬ ∃ y ∈ ys++edge, z = a+6*y := by
          rintro ⟨y,hy,ey⟩
          have := (spec y).mp hy
          exact bit (by rw [ey]; exact eq_of_beq this.2)
        rw [h.2 no,(pa u z z2).1 ⟨i,List.mem_range.mpr hi,ei⟩]
        cases hz : target z <;> cases b <;> simp_all
    · intro outside
      rw [h.2 (by
        rintro ⟨i,hi,eq⟩
        exact outside ⟨i,((spec i).mp hi).1,eq⟩)]
      exact (pa u z z2).2 (by simpa using outside)

#print axioms Plan.compile
#print axioms slots
end Crease.Credits
