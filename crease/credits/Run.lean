import Correction
import Recolor
import Depth
import Reserve

/-!
Repeated corrections. Each inductive step supplies the same physical
witness and numerical data to the geometry and the price theorem.
-/
namespace Crease.Credits
open Lane Law Colors

structure Schedule (P J s L N t C T : Nat) : Prop where
  setup : Settings J N t C T (s^2)
  large : 2^s * 74 ≤ C
  room : 2*T*C^(s+1)*2^P ≤ N
  ceiling : P ≤ 2^s
  bits : 8 + 6*J + (J+1)*J ≤ P
  trim : L^4 ≤ 2^P

variable {f : Color} {P J s L N t C T q : Nat} {a : Int}

/-- A run ends with a list of singletons. The labels are allowed
    to repeat across phases, never within the same phase. -/
inductive Plan (a : Int) (N : Nat) : List Nat → Nat → Prop where
  | last (ys : List Nat) (valid : ∀ i ∈ ys, i < N) : Plan a N ys ys.length
  | next {ys zs : List Nat} {d e : Nat} (step : Writes a N ys d)
      (tail : Plan a N zs e) : Plan a N (ys++zs) (d+e)

private theorem numerator (balance : count f N true + count f N false = q)
    (size : q ≤ N) :
    num f N J = J*((N-q)+count f N true)+N := by
  have h : N = (N-q+count f N true) + count f N false := by omega
  have h' := congrArg (J*·) h
  dsimp only at h'
  rw [Nat.mul_add] at h'
  unfold num
  rw [Nat.succ_mul]
  omega

theorem step (supply : Schedule P J s L N t C T) (fc : a%3=2)
    (inside : Interior f N C) (balance : count f N true + count f N false = q)
    (size : q ≤ N) (live : N < count f N true*L^2) :
    ∃ ys h k d, s^2 ≤ h ∧ k ≤ 8*J^2 ∧ d ≤ s ∧
      Output f N ys 1 ∧ Writes a N ys (1+k+d+h) ∧
      Price.Batch P J N (N-q) (count f N true) (fresh f ys) h k d := by
  have spec := supply.setup
  have hj := spec.hj
  have hp : 0 < count f N true := Nat.pos_of_mul_pos_right (Nat.lt_of_le_of_lt (Nat.zero_le _) live)
  by_cases many : N ≤ J*count f N true
  · obtain ⟨d,j,bound,lo,hi,fit,fail⟩ :=
      Depth.dense (by omega) hp supply.ceiling
        (Depth.initial (a:=N-q) (by omega) many supply.bits)
    unfold Depth.Fits at fit
    rw [← numerator balance size] at fit
    obtain ⟨ys,h,k,big,small,out,axes⟩ := colored spec fc inside lo hi many fit
      (reserve spec.small supply.large supply.room bound)
    have pos := Nat.lt_of_lt_of_le spec.want big
    have one : 1 ≤ h*j*2^d := Nat.mul_pos (Nat.mul_pos pos (by omega)) (Nat.two_pow_pos _)
    exact ⟨ys,h,k,d,big,small,bound,{out with newMarks := Nat.le_trans one out.newMarks},
      axes,.colored j lo hi fail out.newMarks⟩
  · have few : count f N true*J ≤ N := by rw [Nat.mul_comm]; omega
    have fit : N^2 ≤ 2^P*(count f N true)^2 := by
      have cmp := Nat.pow_le_pow_left (Nat.le_of_lt live) 2
      rw [Nat.mul_pow,←Nat.pow_mul,Nat.mul_comm] at cmp
      exact Nat.le_trans cmp (Nat.mul_le_mul_right _ supply.trim)
    obtain ⟨d,positive,bound,depth,fail⟩ := Depth.sparse_pos (by omega) hp supply.ceiling few fit
    obtain ⟨ys,h,big,out,axes⟩ := sparse spec fc inside positive depth
      (reserve_sparse spec.small supply.large supply.room bound)
    have one : 1 ≤ h*2^d := Nat.mul_pos (Nat.lt_of_lt_of_le spec.want big) (Nat.two_pow_pos _)
    exact ⟨ys,h,0,d,big,Nat.zero_le _,bound,{out with newMarks := Nat.le_trans one out.newMarks},
      axes,.binary few fail out.newMarks⟩

/-- Reuse is allowed only on originally available labels. Every pending
    site receives a forward write. The residual price is for real sites. -/
theorem finish (supply : Schedule P J s L N t C T) (fc : a%3=2)
    (inside : Interior f N C) (balance : count f N true + count f N false = q)
    (size : q ≤ N) :
    ∃ ys H F r, Plan a N ys (F+r) ∧
      Price.Run P J s N (N-q) r (count f N true) H F ∧ r*L^2 ≤ N ∧
      (∀ i ∈ ys, i < N ∧ (f i).isSome) ∧ (∀ i, i < N → f i = some true → i ∈ ys) := by
  induction num : count f N true using Nat.strongRecOn generalizing f with
  | ind m ih =>
    subst m
    by_cases done : count f N true*L^2 ≤ N
    · let ys := (List.range N).filter fun i => f i == some true
      have mem : ∀ i ∈ ys, i < N ∧ f i = some true := fun i hi =>
        ⟨List.mem_range.mp (List.mem_filter.mp hi).1,eq_of_beq (List.mem_filter.mp hi).2⟩
      refine ⟨ys,0,0,ys.length,?_,.done,done,fun i hi => ⟨(mem i hi).1,by simp [(mem i hi).2]⟩,?_⟩
      · rw [Nat.zero_add]
        exact .last _ (fun i hi => (mem i hi).1)
      · intro i hi ok
        exact List.mem_filter.mpr ⟨List.mem_range.mpr hi, by simp [ok]⟩
    obtain ⟨ys,h,k,d,big,small,bound,out,axes,pay⟩ :=
      step supply fc inside balance size (Nat.lt_of_not_le done)
    obtain ⟨eq,eq',same⟩ := recolored out.unique out.safe
    have more := out.newMarks
    unfold fresh at more
    have less : count (recolor f ys) N true < count f N true := by omega
    have still : Interior (recolor f ys) N C := by
      intro i hi ok
      rw [same] at ok
      exact inside i hi ok
    obtain ⟨zs,H,F,r,tail,run,trim,safe,cover⟩ :=
      ih _ less still (by omega) rfl
    refine ⟨ys++zs,h+H,(1+k+d+h)+F,r,?_,.next (by omega) eq big small bound pay run,
      trim,?_,?_⟩
    · rw [Nat.add_assoc]
      exact .next axes tail
    · intro i hi
      rcases List.mem_append.mp hi with hy|hz
      · exact out.safe i hy
      · exact ⟨(safe i hz).1,by rw [←same]; exact (safe i hz).2⟩
    · intro i hi hit
      by_cases yes : i ∈ ys
      · exact List.mem_append.mpr (.inl yes)
      · exact List.mem_append.mpr (.inr (cover i hi (by simp [recolor,yes,hit])))

#print axioms step
#print axioms finish
end Crease.Credits
