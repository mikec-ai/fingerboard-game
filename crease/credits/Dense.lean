import Harvest
import LawDistinct
import PeaksOrder

/-!
The first-hit prefix, the padded cell, all pairings, and the fan are
chosen here. The distinct sites include both reusable and pending sites.
Only pending labels count toward the lower bound on writes.
-/
namespace Crease.Credits
open Lane Law Colors Pairs Fan Peaks

def fresh (f : Color) (ys : List Nat) := (ys.filter fun y => f y == some true).length

structure Output (f : Color) (N : Nat) (ys : List Nat) (q : Nat) : Prop where
  unique : ys.Nodup
  safe : ∀ y ∈ ys, y < N ∧ (f y).isSome
  newMarks : q ≤ fresh f ys

structure Settings (J N t C T m : Nat) : Prop where
  hj : 257 ≤ J
  power : t = J^7
  small : 64 ≤ C
  wide : 2*t^(2*t+1) ≤ C
  inside : C ≤ N
  target : C^2 ≤ T
  want : 0 < m
  fan : 2^(2*m) ≤ T

variable {f : Color} {J N t C T m j P r : Nat}

/-- The selector's output is fixed before choosing a window or a fan.
    R and rs are the physical radii, in hinge order. The last inequality
    is precisely the clearance required by the geometric constructor. -/
theorem dense (s : Settings J N t C T m) (hj : J ≤ j) (hi : j < 2*J)
    (many : N ≤ den f N J)
    (fit : (256*J^6*(num f N J)^j)^(2^r) ≤ 2^P*((den f N J)^j)^(2^r))
    (reserve : T*C^r*2^P*C^(2^r) ≤ cellWidth N C*(C-37)^(2^r)) :
    let out := select f N J j t (scales N t)
    out.1.length ≤ 8*J*J ∧
    ∃ (up : Bool) (x b : Nat) (xs hs : List Nat) (R : Int) (rs : List Int),
      Harvest out.2 (cellWidth N C) r m up x b xs hs ∧
      Output f N (sites out.1 (copies (x::xs) hs)) ((x::xs).length*j*2^r) ∧
      (∀ c ∈ copies (x::xs) hs, covers f N c j out.1) ∧
      (R::rs).Perm (out.1.map fun x => (6:Int)*x.2) ∧
      R % 6 = 0 ∧ spaced R rs ∧
      (hs.map fun g : Nat => (3:Int)*g).sum + offset up b x < R := by
  intro out
  have Jbound := s.hj
  have cl := s.small
  have cn := s.inside
  have wide := s.wide
  have cp : 0 < C := by omega
  have big : t^(2*t+1) ≤ N := by omega
  have eight : 8 ≤ t := by
    rw [s.power]
    exact Nat.le_trans (by decide) (Nat.pow_le_pow_left Jbound 7)
  have tp : 0 < t := by omega
  have dp : 0 < den f N J := by omega
  obtain ⟨ok,len,apart,_,nd,cov,dens⟩ := selection Jbound hj hi s.power big many
  refine ⟨len,?_⟩
  obtain ⟨l,cs,uniq,loc,depth⟩ :=
    cellDepth cp cn nd (fun c hc => (cov c hc).1) dp dens fit
  have pos := (cell_bounds cp cn).1
  obtain ⟨up,x,b,xs,hs,h,_⟩ :=
    harvest uniq (fun c hc => (loc c hc).2) cl pos s.want s.target s.fan depth reserve
  obtain ⟨distinctCs,size,desc⟩ := copies_spec h.split h.unique
  have subset : ∀ c ∈ copies (x::xs) hs, c ∈ cs := by
    intro c hc
    obtain ⟨y,hy,u,hu,rfl⟩ := (desc c).mp hc
    exact h.valid y hy u hu
  have covered : ∀ c ∈ copies (x::xs) hs, covers f N c j out.1 :=
    fun c hc => (cov c (loc c (subset c hc)).1).2
  have live : out.1 ≠ [] := by
    have hit : covers f N x j out.1 := by
      apply covered
      exact (desc x).mpr ⟨x,by simp,[],List.nil_sublist _,by simp⟩
    intro e
    rw [e] at hit
    simp only [covers,tn] at hit
    omega
  have gap : ∀ z ∈ out.1, 9*(cellWidth N C-1)+2 < 6*z.2 := clearance tp big wide ok
  obtain ⟨R,rs,perm,six,space,_⟩ := order live eight apart (positive_radius tp big ok)
  refine ⟨up,x,b,xs,hs,R,rs,?_,⟨distinct eight apart gap distinctCs
    (fun c hc => (loc c (subset c hc)).2) covered,sites_covered covered,?_⟩,
    covered,perm,six,space,?_⟩
  · exact {h with valid := fun y hy u hu => (loc _ (h.valid y hy u hu)).1}
  · have freshCount := active covered
    rw [size,h.depth,Nat.mul_comm (2^r),←Nat.mul_assoc,Nat.mul_comm j] at freshCount
    exact freshCount
  · obtain ⟨z,hz,e⟩ := List.mem_map.mp (perm.mem_iff.mp (by simp : R ∈ R::rs))
    have := gap z hz
    have reach := h.reach
    omega

#print axioms dense
end Crease.Credits
