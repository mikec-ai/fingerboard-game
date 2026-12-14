import Slice20
import BlockCorrection

/-!
Connect the real block writer to the numerical batch charges. The same
density split as in Study 019 applies here since the number of labels
charged is independent of the k single-depth turns at the end.
-/
namespace Crease.Entropy
open Crease.Credits Crease.Credits.Lane Crease.Credits.Law Crease.Credits.Colors

theorem maker {a A : Int} {P J s L N t C T k : Nat}
    (supply : Schedule P J s L N t C T) (hk : 0 < k) (hA : 3*(k:Int) ≤ A) :
    Maker a A k L N C J s P := by
  intro f q inside balance size live
  have spec := supply.setup
  have hj := spec.hj
  have hp : 0 < count f N true := Nat.pos_of_mul_pos_right (Nat.lt_of_le_of_lt (Nat.zero_le _) live)
  by_cases many : N ≤ J*count f N true
  · obtain ⟨d,j,bound,lo,hi,fit,fail⟩ :=
      Depth.dense (by omega) hp supply.ceiling
        (Depth.initial (a:=N-q) (by omega) many supply.bits)
    have num_eq : num f N J = J*((N-q)+count f N true)+N := by
      have h : N = (N-q+count f N true) + count f N false := by omega
      have p := congrArg (J*·) h
      dsimp only at p
      rw [Nat.mul_add] at p
      unfold num
      rw [Nat.succ_mul]
      omega
    unfold Depth.Fits at fit
    rw [← num_eq] at fit
    obtain ⟨ys,h,v,big,small,out,axes⟩ := Block.colored (a:=a) spec hk hA inside lo hi many fit
      (reserve spec.small supply.large supply.room bound)
    have pos := Nat.lt_of_lt_of_le spec.want big
    have one : 1 ≤ h*j*2^d := Nat.mul_pos (Nat.mul_pos pos (by omega)) (Nat.two_pow_pos _)
    exact ⟨ys,h,v,d,big,small,bound,{out with newMarks := Nat.le_trans one out.newMarks},
      axes,.colored j lo hi fail out.newMarks⟩
  · have few : count f N true*J ≤ N := by rw [Nat.mul_comm]; omega
    have fit : N^2 ≤ 2^P*(count f N true)^2 := by
      have cmp := Nat.pow_le_pow_left (Nat.le_of_lt live) 2
      rw [Nat.mul_pow,←Nat.pow_mul,Nat.mul_comm] at cmp
      exact Nat.le_trans cmp (Nat.mul_le_mul_right _ supply.trim)
    obtain ⟨d,positive,bound,depth,fail⟩ := Depth.sparse_pos (by omega) hp supply.ceiling few fit
    obtain ⟨ys,h,big,out,axes⟩ := Block.sparse (a:=a) spec hk hA inside positive depth
      (reserve_sparse spec.small supply.large supply.room bound)
    have one : 1 ≤ h*2^d := Nat.mul_pos (Nat.lt_of_lt_of_le spec.want big) (Nat.two_pow_pos _)
    exact ⟨ys,h,0,d,big,Nat.zero_le _,bound,{out with newMarks := Nat.le_trans one out.newMarks},
      axes,.binary few fail out.newMarks⟩

theorem slice {a A : Int} {e W k L N C n : Nat} {target : Int → Bool}
    (bs : BatchScale e W k L N C) (hk : 0 < k) (room : Room n a A k N) :
    Slice n e W k L N C a A target := by
  obtain ⟨s,J,B,D,t,T,P,gate,schedule,extra⟩ := bs.gates
  exact slice_of_maker room (maker schedule hk room.pitch) extra gate

#print axioms maker
#print axioms slice
end Crease.Entropy
