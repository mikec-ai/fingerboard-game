import Dense
import PeaksSites
import FanPhase

/-!
Meet in physical coordinates. One common interface for the two kinds
of phase records the entire interval of possible contact and the exact
set of forward hits. The starting map is flat in both directions.
-/
namespace Crease.Credits
open Lane Law Colors Pairs Peaks Fan

def margin (N C : Nat) := 2*cellWidth N C+1

def Interior (f : Color) (N C : Nat) :=
  ∀ i, i < N → (f i).isSome → margin N C ≤ i ∧ i+margin N C < N

def Writes (a : Int) (N : Nat) (ys : List Nat) (cost : Nat) : Prop :=
  ∃ (up : Bool) (lo hi : Int) (ps ts : List Int),
    a ≤ lo ∧ hi ≤ a + 6*((N:Int)-1) ∧ (ps++ts).length = cost ∧
    legalSide up (deferred lo hi) id ps ∧
    legalSide up (assigned lo hi 2) (runSide up id ps) ts ∧
    ∀ z, hits up (runSide up id ps) ts z ↔ ∃ y ∈ ys, z = a + 6*y

variable {f : Color} {J N t C T m j P r : Nat} {a : Int}

theorem pivot_mem {x b : Nat} {xs : List Nat} (last : (x::xs).getLast? = some b) :
    b ∈ x::xs := by
  obtain ⟨zs,eq⟩ := List.getLast?_eq_some_iff.mp last
  rw [eq]; simp

private theorem inset {lo hi endT : Int}
    (bounds : a+6*(margin N C : Int)-(endT+2) ≤ lo ∧
      hi ≤ a+6*((N:Int)-1-margin N C)+(endT+2))
    (short : endT ≤ 6*((cellWidth N C : Int)-1)+2) :
    a ≤ lo ∧ hi ≤ a + 6*((N:Int)-1) := by
  unfold margin at bounds
  omega

theorem colored (s : Settings J N t C T m) (fc : a%3=2) (inside : Interior f N C)
    (hj : J ≤ j) (hi : j < 2*J) (many : N ≤ den f N J)
    (fit : (256*J^6*(num f N J)^j)^(2^r) ≤ 2^P*((den f N J)^j)^(2^r))
    (reserve : T*C^r*2^P*C^(2^r) ≤ cellWidth N C*(C-37)^(2^r)) :
    ∃ ys h k, m ≤ h ∧ k ≤ 8*J^2 ∧ Output f N ys (h*j*2^r) ∧
      Writes a N ys (1+k+r+h) := by
  obtain ⟨len,up,x,b,xs,hs,R,rs,w,out,cov,perm,six,space,width⟩ :=
    dense s hj hi many fit reserve
  obtain ⟨ps,ts,cost,setup,tail,exactHits⟩ := lane fc w.fan w.pivot w.sep width six space
  obtain ⟨low,high⟩ := inset (guard_bounds (pivot_mem w.pivot) perm cov
    (fun i hi => inside i (out.safe i hi).1 (out.safe i hi).2) up a _) w.window
  refine ⟨_,_,(R::rs).length,w.enough,?_,out,up,_,_,ps,ts,low,high,?_,setup,tail,?_⟩
  · rw [perm.length_eq,List.length_map,Nat.pow_two,← Nat.mul_assoc]
    exact len
  · rw [cost,w.depth]
  · exact fun z => (exactHits z).trans (requested_sites perm cov a z)

theorem sparse (s : Settings J N t C T m) (fc : a%3=2) (inside : Interior f N C)
    (positive : 0 < r)
    (depth : N^(2^r) ≤ 2^P*(count f N true)^(2^r))
    (reserve : T*C^r*2^P*C^(2^r) ≤ N*(C-37)^(2^r)) :
    ∃ ys h, m ≤ h ∧ Output f N ys (h*2^r) ∧ Writes a N ys (1+0+r+h) := by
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
  obtain ⟨ps,ts,cost,setup,tail,exactHits⟩ := sparse_phase fc w.fan w.pivot w.sep
  obtain ⟨low,high⟩ := inset (sparse_padding up a _
    (fun i hi => inside i (out.safe i hi).1 (out.safe i hi).2) (pivot_mem w.pivot)) (narrow positive)
  refine ⟨_,_,w.enough,out,up,_,_,ps,ts,low,high,?_,setup,tail,exactHits⟩
  rw [cost,w.depth]

#print axioms colored
#print axioms sparse
end Crease.Credits
