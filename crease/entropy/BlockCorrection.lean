import BlockLane
import Correction

/-!
Reuse the position selection, pairing depths and margins of Study 019
before paying for the contiguous endings. Output records the positions
including reused labels. Only fresh labels count toward the price bound.
-/
namespace Crease.Entropy.Block
open Crease.Credits Crease.Credits.Lane Crease.Credits.Law Crease.Credits.Colors
open Crease.Credits.Pairs Crease.Credits.Peaks Crease.Credits.Fan

variable {f : Color} {J N t C T m j P r k : Nat} {a A : Int}

private theorem inset {b : Nat} {height pad reach : Int}
    (bounds : 0+6*(margin N C : Int)-(0+2) ≤ anchor false 0 b-height-0 ∧
      anchor false 0 b+reach+height+0 ≤ 0+6*((N:Int)-1-margin N C)+(0+2))
    (short : pad ≤ 6*((cellWidth N C : Int)-1)+2) :
    0 ≤ 6*(b:Int)-height-pad ∧
    6*(b:Int)+reach+height+pad ≤ 6*((N:Int)-1) := by
  simp only [anchor,margin,Bool.false_eq_true,↓reduceIte] at bounds
  omega

theorem colored (s : Settings J N t C T m) (hk : 0 < k) (hA : 3*(k:Int) ≤ A)
    (inside : Interior f N C)
    (hj : J ≤ j) (hi : j < 2*J) (many : N ≤ den f N J)
    (fit : (256*J^6*(num f N J)^j)^(2^r) ≤ 2^P*((den f N J)^j)^(2^r))
    (reserve : T*C^r*2^P*C^(2^r) ≤ cellWidth N C*(C-37)^(2^r)) :
    ∃ ys h rlen, m ≤ h ∧ rlen ≤ 8*J^2 ∧ Output f N ys (h*j*2^r) ∧
      Writes a A k N ys (1+rlen+r+h) := by
  obtain ⟨len,up,x,b,xs,hs,R,rs,w,out,cov,perm,six,space,width⟩ :=
    dense s hj hi many fit reserve
  obtain ⟨low,high⟩ := inset (guard_bounds (pivot_mem w.pivot) perm cov
    (fun i hi => inside i (out.safe i hi).1 (out.safe i hi).2) false 0 0) w.window
  refine ⟨_,_,(R::rs).length,w.enough,?_,out,?_⟩
  · rw [perm.length_eq,List.length_map,Nat.pow_two,← Nat.mul_assoc]
    exact len
  rw [← w.depth]
  exact lane hk hA w.fan w.pivot w.sep width six space low high (requested_sites perm cov 0)

theorem sparse (s : Settings J N t C T m) (hk : 0 < k) (hA : 3*(k:Int) ≤ A)
    (inside : Interior f N C)
    (positive : 0 < r)
    (depth : N^(2^r) ≤ 2^P*(count f N true)^(2^r))
    (reserve : T*C^r*2^P*C^(2^r) ≤ N*(C-37)^(2^r)) :
    ∃ ys h, m ≤ h ∧ Output f N ys (h*2^r) ∧ Writes a A k N ys (1+0+r+h) := by
  let cs := (List.range N).filter fun i => f i == some true
  have nd : cs.Nodup := keepDistinct List.nodup_range _
  have mem : ∀ i ∈ cs, i < N ∧ f i = some true := by
    intro i hi
    exact ⟨List.mem_range.mp (List.mem_filter.mp hi).1,eq_of_beq (List.mem_filter.mp hi).2⟩
  have cp := s.small
  have cn := s.inside
  have bound : ∀ i ∈ cs, 0 ≤ i ∧ i < 0+N := fun i hi => ⟨Nat.zero_le _,by simpa using (mem i hi).1⟩
  obtain ⟨up,x,b,xs,hs,w,narrow⟩ := harvest nd bound cp (by omega) s.want s.target s.fan depth reserve
  obtain ⟨uniq,len,desc⟩ := copies_spec w.split w.unique
  have ok : ∀ i ∈ copies (x::xs) hs, i < N ∧ f i = some true := by
    intro i hi
    obtain ⟨y,hy,u,hu,rfl⟩ := (desc i).mp hi
    exact mem _ (w.valid y hy u hu)
  have out : Output f N (copies (x::xs) hs) ((x::xs).length*2^r) := by
    refine ⟨uniq,fun i hi => ⟨(ok i hi).1,by simp [(ok i hi).2]⟩,?_⟩
    unfold fresh
    rw [List.filter_eq_self.mpr (fun i hi => by simp [(ok i hi).2]),len,w.depth,Nat.mul_comm]
    exact Nat.le_refl _
  have pad := sparse_padding false 0 0
    (fun i hi => inside i (out.safe i hi).1 (out.safe i hi).2) (pivot_mem w.pivot)
  obtain ⟨low,high⟩ := inset (height:=0) (b:=b) (reach:=6*(hs.sum:Int))
    (by simpa using pad) (narrow positive)
  refine ⟨_,_,w.enough,out,?_⟩
  rw [←w.depth]
  exact sparse_lane hk hA w.fan w.pivot w.sep low high

/-- Directly exercise the sparse geometry below the astronomical pricing
    threshold. One binary split followed by the two-position ascending fan
    writes the same k-letter word on four distinct blocks in 4+k turns. -/
theorem sparse_control (a : Int) (hk : 0 < k) (hA : 3*(k:Int) ≤ A) :
    Writes a A k 8 [3,2,6,5] 4 := by
  have inc : Increasing true [3,2] := by simp [Increasing,jump]
  exact sparse_lane (x:=3) (xs:=[2]) (hs:=[3]) (b:=2) hk hA inc rfl
    (by simp [AllPacket.separated,offset,jump])
    (by decide) (by decide)

#print axioms colored
#print axioms sparse
#print axioms sparse_control
end Crease.Entropy.Block
