import BlockFan
import RollCompile

/-! All original material contacts of the fan are either at the
selected predecessors or in the columns reserved for later work.
The period for the collateral is half the target stride. -/
namespace Crease.Entropy.Block
open AllPacket Crease.Credits.Peaks
variable {a A R T t u : Int} {k N b : Nat} {xs : List Nat} {rs : List Int} {C : Sites}

theorem last_mem (R : Int) (rs : List Int) : lastRadius R rs ∈ R::rs := by
  induction rs generalizing R with
  | nil => simp [lastRadius]
  | cons r rs ih => exact List.mem_cons_of_mem _ (ih r)

private theorem gap_residue (p : t ∈ radii A k b xs) :
    ∃ i : Int, 6*A*i-2*k ≤ t ∧ t ≤ 6*A*i+2*k := by
  obtain ⟨y,_,rfl⟩ := mem_radii.mp p
  simp only [gap,delta,mul6]
  split
  · refine ⟨-((y:Int)-b),?_⟩
    rw [Int.mul_neg]; omega
  · exact ⟨(y:Int)-b,by omega⟩

private theorem range (eq : radii A k b xs = R::rs)
    (h : midway R rs t ∨ t ∈ R::rs)
    (limit : ∀ v ∈ R::rs, 0 ≤ v ∧ v ≤ A*T) :
    0 ≤ t ∧ t ≤ A*T ∧ ∃ i : Int, 3*A*i-2*k ≤ t ∧ t ≤ 3*A*i+2*k := by
  have dbl (i : Int) : 6*A*i = 3*A*i+3*A*i := by
    simp only [Int.mul_assoc]; omega
  rcases h with h | h
  · obtain ⟨v,hv,w,hw,rfl⟩ := midway_iff h
    have := limit _ hv
    have := limit _ hw
    obtain ⟨i,lo,hi⟩ := gap_residue (eq.symm ▸ hv)
    obtain ⟨j,l,r⟩ := gap_residue (eq.symm ▸ hw)
    rw [dbl] at lo hi l r
    refine ⟨by omega,by omega,i+j,?_⟩
    rw [Int.mul_add]
    omega
  · obtain ⟨i,lo,hi⟩ := gap_residue (eq.symm ▸ h)
    rw [dbl] at lo hi
    refine ⟨(limit t h).1,(limit t h).2,i+i,?_⟩
    rw [Int.mul_add];omega

theorem fan_guard (hA : 0 ≤ A) (g : ∀ v, C v → room N T v)
    (eq : radii A k b xs = R::rs)
    (limit : ∀ v ∈ R::rs, 0 ≤ v ∧ v ≤ A*T)
    (t : Int) (ht : midway R rs t ∨ t ∈ R::rs)
    (x : Int) (hx : extend (scaled a A k C) t x) : pending a A k N x := by
  obtain ⟨_,_,i,lo,hi⟩ := range eq ht limit
  have bounds (v : Int) (hv : C v) :
      a-2*k+A*T ≤ loc a A k v ∧ loc a A k v + A*T ≤ a-2*k+6*A*((N:Int)-1) ∧
      loc a A k v = a-2*k + 3*A*(v/3) := by
    obtain ⟨div,l,r⟩ := g _ hv
    have := Int.mul_le_mul_of_nonneg_left l hA
    have r' := Int.mul_le_mul_of_nonneg_left r hA
    rw [Int.mul_add,mul6] at r'
    have e := congrArg (A*·) (show v=3*(v/3) by omega)
    dsimp only at e
    rw [← Int.mul_assoc,Int.mul_comm A 3] at e
    unfold loc; omega
  rcases hx with ⟨v,hv,p⟩ | ⟨v,hv,p⟩
  · obtain ⟨_,_,_⟩ := bounds _ hv
    refine ⟨by omega,by omega,v/3-i,?_⟩
    rw [Int.mul_sub]; omega
  · obtain ⟨_,_,_⟩ := bounds _ hv
    refine ⟨by omega,by omega,v/3+i,?_⟩
    rw [Int.mul_add]; omega

/-- The selected arm ends immediately before the desired block.
The other arm has a four-block offset into the unprocessed region. -/
theorem arms (a A : Int) (k b : Nat) (xs : List Nat) (C : Sites) (z : Int) :
    both (scaled a A k C) (radii A k b xs) z ↔
      ∃ y ∈ xs, ∃ v, C v ∧
        (z = a+A*(v+delta b y) ∨ z = a+A*(v-delta b y)-4*k) := by
  constructor
  · rintro ⟨r,hr,p⟩
    obtain ⟨y,hy,rfl⟩ := mem_radii.mp hr
    rcases p with ⟨v,hv,e⟩ | ⟨v,hv,e⟩ <;> refine ⟨y,hy,v,hv,?_⟩ <;>
      rw [Int.mul_add,Int.mul_sub] <;> simp only [loc,gap] at e <;> split at e <;> omega
  · rintro ⟨y,hy,v,hv,p⟩
    refine ⟨gap A k b y,mem_radii.mpr ⟨y,hy,rfl⟩,?_⟩
    rw [Int.mul_add,Int.mul_sub] at p
    by_cases h : y < b <;> rcases p with h'|h'
    · left; exact ⟨v,hv,by simp only [loc,gap,if_pos h]; omega⟩
    · right; exact ⟨v,hv,by simp only [loc,gap,if_pos h]; omega⟩
    · right; exact ⟨v,hv,by simp only [loc,gap,if_neg h]; omega⟩
    · left; exact ⟨v,hv,by simp only [loc,gap,if_neg h]; omega⟩

def Labels (C : Sites) (b : Nat) (xs ys : List Nat) :=
  ∀ z : Int, (∃ y ∈ xs, C (z-delta b y)) ↔ ∃ i ∈ ys, z=6*i

theorem Base.fan {fee x : Nat} {up : Bool} {ys : List Nat}
    (hk : 0 < k) (hA : 3*(k:Int) ≤ A) (inc : Crease.Credits.Fan.Increasing up (x::xs))
    (start : (x::xs).getLast? = some b)
    (p : Base a A k N fee C (Crease.Credits.Fan.offset up b x))
    (labels : Labels C b (x::xs) ys) :
    Writes a A k N ys (fee+(x::xs).length) := by
  obtain ⟨R,rs,eq,first,iv,bound⟩ := layout hk hA inc start
  have hA' : 0 ≤ A := by omega
  obtain ⟨ps,H,len,ok,pf,top,u,cu⟩ := p.existsBand
  have limit : ∀ v ∈ R::rs, 0 ≤ v ∧ v ≤ A*Crease.Credits.Fan.offset up b x := by
    intro v hv
    have := bound v hv
    rw [← eq] at hv
    obtain ⟨y,_,rfl⟩ := mem_radii.mp hv
    have := gap_low hk hA b y
    omega
  have guard := fan_guard (a:=a) hA' p.inside eq limit
  obtain ⟨leg,band,live,cap⟩ := join (unit_axes ps) top pf ⟨_,u,cu,rfl⟩
    (by omega) first iv (bound _ (last_mem _ _)) guard
  have e := congrArg List.length eq
  simp [radii] at e
  apply Ready.writes (axes:=ps++joinAxes H R rs)
    (centers:=both (scaled a A k C) (R::rs)) (top:=H-lastRadius R rs)
  refine ⟨by rw [List.length_append,len,join_length];simp [e],
    (legal_append _ _ _ _).mpr ⟨ok,leg⟩,by rw [run_append];exact band,
    by rw [run_append];exact cap,live,?_,?_,?_⟩
  · rintro z ⟨r,hr,h⟩
    exact guard _ (.inr hr) _ h
  · intro i hi
    rw [← eq,arms]
    obtain ⟨y,hy,h⟩ := (labels (6*i)).mpr ⟨_,hi,rfl⟩
    exact ⟨y,hy,_,h,.inl (by rw [Int.sub_add_cancel,mul6])⟩
  · intro z h
    rw [← eq,arms] at h
    obtain ⟨y,hy,v,hv,hz|hz⟩ := h
    · obtain ⟨i,hi,e⟩ := (labels (v+delta b y)).mp
        ⟨_,hy,by rwa [Int.add_sub_cancel]⟩
      exact .inl ⟨i,hi,by rw [hz,e,mul6]⟩
    · have := (p.inside _ hv).1
      have q : (v-delta b y) = 3*((v-delta b y)/3) := by unfold delta; omega
      right
      refine ⟨(v-delta b y)/3,?_⟩
      conv => lhs; rw [hz, q,← Int.mul_assoc, Int.mul_comm A 3]

#print axioms Base.fan
end Crease.Entropy.Block
