import Contracts20

/-!
Recolor a whole block at a time. Each stage works on a single label
class. Batches may touch already processed rows of the same class.
Singleton cleanup really spends k turns per remaining row.
-/
namespace Crease.Entropy
open Crease.Credits Crease.Credits.Lane Crease.Credits.Colors Crease.Reset

variable {e W k L N C J s P n : Nat} {a A : Int} {target : Int → Bool}

/-- One physical batch together with the evidence needed for the price recurrence. -/
def Maker (a A : Int) (k L N C J s P : Nat) : Prop :=
  ∀ {f : Color} {q : Nat}, Interior f N C →
    count f N true + count f N false = q → q ≤ N → N < count f N true*L^2 →
    ∃ ys h v d, s^2 ≤ h ∧ v ≤ 8*J^2 ∧ d ≤ s ∧
      Output f N ys 1 ∧ Block.Writes a A k N ys (1+v+d+h) ∧
      Price.Batch P J N (N-q) (count f N true) (fresh f ys) h v d

private theorem series {f : Color} {q : Nat} {bit : Nat → Bool}
    (room : Room n a A k N) (make : Maker a A k L N C J s P)
    (extra : e*(1+8*J^2+s+k) ≤ s^2)
    (inside : Interior f N C) (balance : count f N true + count f N false = q)
    (size : q ≤ N)
    (fits : ∀ i, i < N → (f i).isSome → ∀ j : Nat, 1 ≤ j → j ≤ k →
      target (a+6*A*i+j) = bit j) :
    ∃ p H F U r, Writes n target (AtClass a A k N f) (Junk a A k) p ∧
      cost p = U + r*k ∧ e*U ≤ (e+1)*H ∧ r*L^2 ≤ N ∧
      Price.Run P J s N (N-q) r (count f N true) H F := by
  induction num : count f N true using Nat.strongRecOn generalizing f with
  | ind m ih =>
    subst m
    by_cases done : count f N true*L^2 ≤ N
    · let ys := (List.range N).filter fun i => f i == some true
      have mem (i : Nat) : i ∈ ys ↔ i < N ∧ f i = some true := by simp [ys]
      obtain ⟨p,w,fee⟩ := from_direct room (ys:=ys)
        (fun i hi => ((mem i).mp hi).1) target
      have eq : (fun i => i ∈ ys) = (fun i => i < N ∧ f i = some true) :=
        funext fun i => propext (mem i)
      rw [eq] at w
      exact ⟨p,0,0,0,ys.length,w,by rw [Nat.zero_add,fee],by simp,done,.done⟩
    obtain ⟨ys,h,v,d,big,small,bound,out,axes,pay⟩ :=
      make inside balance size (Nat.lt_of_not_le done)
    obtain ⟨p,w,fee⟩ := from_phase room axes (bit:=bit) (target:=target)
      (fun i hi => fits i (out.safe i hi).1 (out.safe i hi).2)
    obtain ⟨eq,eq',same⟩ := recolored out.unique out.safe
    have more := out.newMarks
    unfold fresh at more
    have less : count (recolor f ys) N true < count f N true := by omega
    have still : Interior (recolor f ys) N C :=
      fun i hi ok => inside i hi (by rwa [←same])
    obtain ⟨p',H,F,U,r,w',fee',eff,trim,run⟩ :=
      ih _ less still (by omega) (fun i hi ok => fits i hi (by rwa [←same])) rfl
    refine ⟨p++p',h+H,(1+v+d+h)+F, (1+v+d+h+k)+U,r,?_,?_,?_,trim,
      .next (by omega) eq big small bound pay run⟩
    · obtain ⟨legal,live,write⟩ := w.append w'
      refine ⟨legal,live,?_⟩
      intro u z safe need
      apply write u z safe
      apply need.imp_left
      rintro ⟨i,⟨hi,pending⟩,hit⟩
      by_cases mem : i ∈ ys
      · exact .inl ⟨i,mem,hit⟩
      exact .inr ⟨i,⟨hi,by simp [recolor,mem,pending]⟩,hit⟩
    · rw [cost_append,fee,fee']; omega
    · have cap := Nat.le_trans (Nat.mul_le_mul_left e
        (show 1+v+d+k ≤ 1+8*J^2+s+k by omega)) (Nat.le_trans extra big)
      rw [Nat.mul_add e _ U, Nat.mul_add (e+1)]
      apply Nat.add_le_add _ eff
      rw [show 1+v+d+h+k = 1+v+d+k+h by omega,Nat.mul_add,Nat.succ_mul]
      omega

theorem slice_of_maker {B D : Nat}
    (room : Room n a A k N) (make : Maker a A k L N C J s P)
    (extra : e*(1+8*J^2+s+k) ≤ s^2) (gate : WeightGate e L P J B D W) :
    Slice n e W k L N C a A target := by
  intro f bit ℓ width inside none small fits
  obtain ⟨p,H,F,U,r,w,fee,eff,trim,run⟩ :=
    series room make extra inside (q:=count f N true) (by omega) (by omega) fits
  have bound := weighted_wide gate width small (by omega) run eff
  refine ⟨p,w,?_⟩
  rw [fee,Nat.mul_add]
  apply Nat.add_le_add
  · have h := Nat.mul_le_mul_left L bound
    rw [← Nat.mul_assoc L (e+5)] at h
    apply Nat.le_trans (Nat.le_of_eq _) h
    rw [Nat.pow_two]
    ac_rfl
  · apply Nat.le_trans (Nat.le_of_eq _) (Nat.mul_le_mul_left (e*2^W*k) trim)
    ac_rfl

#print axioms slice_of_maker
end Crease.Entropy
