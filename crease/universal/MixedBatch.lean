import CoverCells
import MixedPass

/-!
# A full strict round for one residue

At stride P = pU, a round shifts the possibly wrong class c+d to c
and increases the stride to W = QP. This file builds the actual turns,
including every clipped address. The three singleton lists may overlap.
-/
namespace Crease.Universal
open Reset Lattice Transfer

structure Round where
  n : Nat
  p : Int
  U : Nat
  Q : Nat
  c : Int
  d : Int
  goal : Goal

namespace Round

variable (r : Round)

def P := scale r.p r.U
def W := scale r.p (r.U*r.Q)
def H := lastIndex r.n r.c r.W

structure Ready : Prop where
  lo : 0 < r.d
  hi : r.d < r.p
  u : 0 < r.U
  q : 0 < r.Q
  room : r.Q = 2 ∨ 2*r.Q^3 ≤ r.U
  first : 0 ≤ r.c
  last : r.c < r.W
  rep : Periodic r.p r.goal
  opposite : r.goal (r.c-r.d) = !r.goal (r.c+r.d)

def cell (b : Block) : List Turn :=
  let B := lastCenter r.c r.W b.1 b.2
  swept (middle r.c r.W b.1 b.2) r.W 0 b.2
    (batch B r.d r.p (r.goal (B+r.d)) r.U r.Q)

def cells := (gainBlocks 1 r.H).flatMap (fun b => [r.cell b])

def armSite (i : Int) (j : Nat) := r.c+r.W*i+(r.d+scale r.p (r.U*j))

def boundary (i : Int) : Program :=
  (List.range r.Q).flatMap (fun j => single r.n r.goal (r.armSite i j))

def edges := [-1,0,r.H+1].flatMap r.boundary

def plan : Program := r.cells ++ r.edges

variable {r} {b : Block} {i : Int} {j : Nat}

theorem Ready.pos (ok : r.Ready) : 0 < r.W := by
  have := ok.lo
  have := ok.hi
  exact Int.mul_pos (by omega) (by have := Nat.mul_pos ok.u ok.q; omega)

theorem Ready.gap (ok : r.Ready) (lt : j < r.Q) :
    0 < r.d+scale r.p (r.U*j) ∧ r.d+scale r.p (r.U*j) < r.W := by
  have lo := ok.lo
  have hi := ok.hi
  have pos : 0 ≤ r.p := by omega
  have bot := Int.mul_nonneg pos (Int.ofNat_nonneg (r.U*j))
  have top := Nat.mul_lt_mul_of_pos_left lt ok.u
  have le := Int.mul_le_mul_of_nonneg_left
    (show ((r.U*j:Nat):Int)+1 ≤ ((r.U*r.Q:Nat):Int) by omega) pos
  rw [Int.mul_add, Int.mul_one] at le
  unfold W scale
  omega

private theorem axis (r : Round) (b : Block) :
    middle r.c r.W b.1 b.2 + width r.W b.2 - r.W = lastCenter r.c r.W b.1 b.2 := by
  unfold middle lastCenter; omega

private theorem baseGrid (r : Round) (b : Block) :
    Grid r.c r.W (lastCenter r.c r.W b.1 b.2) := by
  refine ⟨b.1+(2^b.2-1)+(2^b.2-1),?_⟩
  unfold lastCenter width
  simp only [Int.mul_add, Int.mul_sub, Int.mul_one]; omega

private theorem Ready.block (ok : r.Ready) (mem : b ∈ gainBlocks 1 r.H) :
    MixedBlock r.n (middle r.c r.W b.1 b.2) r.d r.p r.U r.Q b.2 r.goal (r.cell b) := by
  obtain ⟨left,right,_⟩ := cells_fit ok.pos ok.first mem
  apply mixed_block ok.lo ok.hi ok.u ok.q ok.room (axis r b).symm left right ok.rep
  obtain ⟨z,h⟩ := baseGrid r b
  have leftG : Grid (r.c-r.d) r.p (lastCenter r.c r.W b.1 b.2-r.d) := by
    refine ⟨((r.U*r.Q:Nat):Int)*z,?_⟩
    rw [h]
    unfold W scale
    rw [← Int.mul_assoc]; omega
  have rightG : Grid (r.c+r.d) r.p (lastCenter r.c r.W b.1 b.2+r.d) := by
    refine ⟨((r.U*r.Q:Nat):Int)*z,?_⟩
    rw [h]
    unfold W scale
    rw [← Int.mul_assoc]; omega
  rw [ok.rep.agree leftG,ok.rep.agree rightG,ok.opposite]

theorem Ready.safe (ok : r.Ready) :
    Pass r.n r.goal (Grid r.c r.W) r.plan := by
  apply Pass.append _ _ (fun _ _ _ h => .inl h)
  · apply Pass.collect
    intro b mem
    have blk := ok.block mem
    apply Pass.one blk.legal blk.clear
    intro i s hit
    apply Or.imp_left _ (blk.safe i s hit)
    change Grid (middle r.c r.W b.1 b.2 + width r.W b.2 - r.W) r.W i → _
    rw [axis]
    rintro ⟨t,eq⟩
    obtain ⟨z,h⟩ := baseGrid r b
    exact ⟨z+t, by rw [Int.mul_add]; omega⟩
  · apply Pass.collect
    intro k _
    apply Pass.collect
    exact fun j _ => single_pass _ _ _ _

private theorem Ready.interior (ok : r.Ready) (left : 1 ≤ i) (right : i ≤ r.H)
    (lt : j < r.Q) : Hit r.cells (r.armSite i j) := by
  obtain ⟨b,mem,z,zl,zh,eq⟩ := cells_cover left right
  apply hit_collect mem
  have covered := (ok.block mem).arm ok.lo ok.hi ok.u _ lt _ zl zh
  change (phase (r.cell b)).ink
    (middle r.c r.W b.1 b.2 + width r.W b.2 - r.W -
    2*(r.W*z) + r.d + scale r.p (r.U*j)) = _ at covered
  have a : middle r.c r.W b.1 b.2 + width r.W b.2 - r.W -
      2*(r.W*z) + r.d + scale r.p (r.U*j) = r.armSite i j := by
    rw [axis, armSite, eq]
    unfold lastCenter width
    simp only [Int.mul_add, Int.mul_sub, Int.mul_left_comm r.W 2, Int.mul_one]
    omega
  rw [a] at covered
  simp [Hit, play, overlay, covered]

theorem Ready.positiveArm (ok : r.Ready) (lt : j < r.Q)
    (lo : 1 ≤ r.armSite i j) (hi : r.armSite i j ≤ (r.n:Int)) :
    Hit r.plan (r.armSite i j) := by
  rw [plan,hit_append]
  by_cases good : 1 ≤ i ∧ i ≤ r.H
  · exact .inl (ok.interior good.1 good.2 lt)
  right
  obtain ⟨l,h⟩ := ok.gap lt
  have edge : i ∈ [-1,0,r.H+1] := by
    have := clipped_indices ok.first ok.last l h lo hi
    simp only [List.mem_cons,List.not_mem_nil,or_false]
    unfold H at *
    omega
  apply hit_collect edge
  exact hit_collect (List.mem_range.mpr lt) (single_hit lo hi)

def allowance (n Q : Nat) := 4*(n.log2+1)+2*(Q*(Q+1))+3*Q

theorem Ready.cost_bound (ok : r.Ready) : cost r.plan ≤ allowance r.n r.Q := by
  have cellBound : cost r.cells ≤ (gainBlocks 1 r.H).length *
      (r.n.log2+1+r.Q*(r.Q+1)/2) := by
    apply collect_cost
    intro b mem
    have h := (cells_fit ok.pos ok.first mem).2.2
    have k := (ok.block mem).cost
    change (r.cell b).length + 0 ≤ _
    omega
  have edgeBound : cost r.edges ≤ 3*r.Q := by
    change _ ≤ ([-1,0,r.H+1] : List Int).length*r.Q
    apply collect_cost
    intro i _
    have h : cost (r.boundary i) ≤ (List.range r.Q).length*1 :=
      collect_cost (fun j _ => single_cost _ _ _)
    simpa using h
  have four := Nat.mul_le_mul_right (r.n.log2+1+r.Q*(r.Q+1)/2) (gain_cost 1 r.H)
  rw [plan, joined_cost]
  unfold allowance
  omega

#print axioms Ready.safe
#print axioms Ready.positiveArm
#print axioms Ready.cost_bound

end Round
end Crease.Universal
