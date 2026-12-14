import PairCopies
import LawCell
import FanScale
import PairScale

/-!
The same finite argument works for a cell of successful centers and for
a sparse list of pending sites. No geometric parameters are inputs.
-/
namespace Crease.Credits
open Fan Pairs

structure Harvest (cs : List Nat) (M r m : Nat) (up : Bool) (x b : Nat)
    (xs hs : List Nat) : Prop where
  depth : hs.length = r
  enough : m ≤ (x::xs).length
  unique : (x::xs).Nodup
  fan : Increasing up (x::xs)
  pivot : (x::xs).getLast? = some b
  split : Separated (x::xs) hs
  valid : ∀ y ∈ x::xs, ∀ u : List Nat, u.Sublist hs → y+u.sum ∈ cs
  sep : AllPacket.separated (offset up b x) (hs.map fun g : Nat => (3:Int)*g)
  window : offset up b x ≤ 6*((M:Int)-1)+2
  reach : (hs.map fun g : Nat => (3:Int)*g).sum + offset up b x ≤ 9*((M:Int)-1)+2

/-- Finite reserve, with no logarithms and no premise about the existence
    of any pairing, fan or positive gap. The list cs can be unsorted. -/
theorem harvest {cs : List Nat} {l M r m C T P : Nat}
    (nd : cs.Nodup) (loc : ∀ c ∈ cs, l ≤ c ∧ c < l+M)
    (hc : 64 ≤ C) (mp : 0 < M) (want : 0 < m) (target : C^2 ≤ T)
    (size : 2^(2*m) ≤ T) (depth : M^(2^r) ≤ 2^P*cs.length^(2^r))
    (reserve : T*C^r*2^P*C^(2^r) ≤ M*(C-37)^(2^r)) :
    ∃ up x b xs hs, Harvest cs M r m up x b xs hs ∧
      (0 < r → offset up b x ≤ 6*((Law.cellWidth M C : Int)-1)+2) := by
  have budget := Crease.Referee.Mass.start depth reserve
  obtain ⟨ys,hs,count,uniq,big,sep,valid,span⟩ := moving_span nd loc hc target budget mp
  obtain ⟨up,selected,many,unique,sub,inc⟩ := Fan.fan uniq (Nat.le_trans size big)
  cases selected with
  | nil => simp at many; omega
  | cons x xs =>
    let b := (x::xs).getLast (by simp)
    have hx : x ∈ ys := sub _ (by simp)
    have hb : b ∈ ys := sub b (List.getLast_mem _)
    have inside : ∀ y ∈ ys, l ≤ y ∧ y < l+M := by
      intro y hy
      have := valid y hy [] (List.nil_sublist hs)
      simp at this
      exact loc y this
    have far := loc _ (valid x hx hs (List.Sublist.refl _))
    have near := inside x hx
    have h := Fan.bound (up:=up) near (inside b hb)
    have tt : offset up b x ≤ 6*((x:Int)-b).natAbs+2 := by
      cases up <;> simp [offset, jump] <;> omega
    refine ⟨up,x,b,xs,hs,⟨count,many,unique,inc,List.getLast?_eq_getLast _,
      sep.restrict sub,fun y hy => valid y (sub y hy),scaled_sep sep hx hb tt,h.2,?_⟩,?_⟩
    · rw [scaled_sum]
      omega
    · intro rpos
      have ab := span (by omega) x hx b hb
      have ba := span (by omega) b hb x hx
      unfold Law.cellWidth
      omega

#print axioms harvest
end Crease.Credits
