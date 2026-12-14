import BlockPrepare

/-!
Carry a band down the first two parts of a packet. Until the fan, every
center is on a 3A grid. Heights and labels are scaled separately so that
the unscaled labels can use the existing pairing and selection theorems.
-/
namespace Crease.Entropy.Block
open AllPacket Crease.Credits.Peaks

def loc (a A : Int) (k : Nat) (u : Int) := a-2*k+A*u
def scaled (a A : Int) (k : Nat) (C : Sites) (x : Int) : Prop :=
  ∃ u, C u ∧ x = loc a A k u

def room (N : Nat) (T u : Int) := u % 3 = 0 ∧ T ≤ u ∧ u+T ≤ 6*((N:Int)-1)

structure Base (a A : Int) (k N : Nat) (fee : Nat) (C : Sites) (T : Int) : Prop where
  inside : ∀ u, C u → room N T u
  existsBand : ∃ (axes : List Int) (H : Int), axes.length = fee ∧
    legal (check (pending a A k N)) id axes ∧
    profile (applyAxes id axes) (scaled a A k C) H (A*T) ∧
    (∀ x, applyAxes id axes x ≤ H) ∧ ∃ u, C u

variable {a A H R T U d : Int} {k N fee : Nat} {C : Sites} {ds rs : List Int}

theorem mul6 (A u : Int) : A*(6*u) = 6*A*u := by
  rw [← Int.mul_assoc,Int.mul_comm A]

theorem loc_pending (hA : 0 ≤ A) {u : Int} (hp : room N 0 u) :
    pending a A k N (loc a A k u) := by
  obtain ⟨div,lo,hi⟩ := hp
  have l := Int.mul_le_mul_of_nonneg_left lo hA
  have r := Int.mul_le_mul_of_nonneg_left hi hA
  have e := congrArg (A*·) (show u=3*(u/3) by omega)
  dsimp only at e
  rw [← Int.mul_assoc,Int.mul_comm A 3] at e
  simp only [Int.mul_zero,Int.add_zero,mul6] at l r
  exact ⟨by unfold loc; omega,by unfold loc; omega, u/3,by unfold loc; omega,by unfold loc; omega⟩

theorem unit_axes (axes : List Int) : unitSlope (applyAxes id axes) := by
  suffices ∀ f, unitSlope f → unitSlope (applyAxes f axes) from
    this _ (fun _ => .inl rfl)
  induction axes with
  | nil => exact fun _ h => h
  | cons a as ih => exact fun f p => ih _ (unit_turn p _)

theorem root (hA : 0 ≤ A) (nn : 0 ≤ T) (hl : room N T H) :
    Base a A k N 1 (fun x => x=H) T := by
  obtain ⟨div,l,r⟩ := hl
  have e : scaled a A k (fun x => x=H) = (fun x => x=loc a A k H) := by
    funext x
    simp [scaled]
  refine ⟨?_,[loc a A k H],loc a A k H,rfl,?_,?_,cap _ _,H,rfl⟩
  · rintro u rfl
    exact ⟨div,l,r⟩
  · refine ⟨⟨⟨_,rfl⟩,?_⟩,?_,trivial⟩
    · intro x _
      simp only [id_eq]; omega
    · rintro x (rfl : x = _)
      exact loc_pending hA ⟨div,by omega,by omega⟩
  · rw [e]
    exact first _ _

private theorem shift_scaled (a A : Int) (k : Nat) (C : Sites) (x d : Int) :
    extend (scaled a A k C) (A*d) x ↔ scaled a A k (extend C d) x := by
  constructor
  · rintro (⟨u,cu,e⟩ | ⟨u,cu,e⟩)
    · refine ⟨u-d,.inl (by rwa [show u-d+d=u by omega]),?_⟩
      unfold loc at *
      rw [Int.mul_sub]; omega
    · refine ⟨u+d,.inr (by rwa [show u+d-d=u by omega]),?_⟩
      unfold loc at *
      rw [Int.mul_add]; omega
  · rintro ⟨u,h,rfl⟩
    rcases h with h|h
    · left; exact ⟨_,h,by unfold loc; rw [Int.mul_add]; omega⟩
    · right; exact ⟨_,h,by unfold loc; rw [Int.mul_sub]; omega⟩

private theorem pair_guard (hA : 0 ≤ A) (start : ∀ u, C u → room N T u)
    (div : d%3=0) (pos : 0 ≤ d) (lt : d ≤ T) {x : Int}
    (p : extend (scaled a A k C) (A*d) x) : pending a A k N x := by
  obtain ⟨u,h,rfl⟩ := (shift_scaled _ _ _ _ _ _).mp p
  apply loc_pending hA
  rcases h with h|h <;> obtain ⟨c,l,r⟩ := start _ h <;> unfold room <;> omega

theorem Base.pair (hA : 0 < A) (nn : 0 ≤ T) (small : T < d) (div : d%3=0)
    (p : Base a A k N fee C (d+T)) : Base a A k N (fee+1) (extend C d) T := by
  obtain ⟨ps,H,len,ok,pf,top,u,cu⟩ := p.existsBand
  have per : ∃ c, scaled a A k C c := ⟨_,_,cu,rfl⟩
  have positive := Int.mul_lt_mul_of_pos_left (show 0 < d by omega) hA
  have bound := Int.mul_le_mul_of_nonneg_left (show d ≤ d+T by omega) (Int.le_of_lt hA)
  rw [Int.mul_zero] at positive
  refine ⟨?_,ps++[H-A*d], H-A*d,?_,?_,?_,?_,u-d,.inl (by rwa [show u-d+d=u by omega])⟩
  · intro v h
    rcases h with h|h <;> obtain ⟨dv,l,r⟩ := p.inside _ h <;> unfold room <;> omega
  · simp [len]
  · rw [legal_append]
    refine ⟨ok,atHeight pf per positive bound,?_,trivial⟩
    intro x hx
    exact pair_guard (Int.le_of_lt hA) p.inside div (by omega) (by omega)
      ((pf x (A*d) positive bound).1.mp hx)
  · rw [run_append,show scaled a A k (extend C d) = extend (scaled a A k C) (A*d) by
      funext x; exact propext (shift_scaled _ _ _ _ _ _).symm]
    rw [Int.mul_add] at pf
    exact grow pf (Int.mul_lt_mul_of_pos_left small hA)
  · rw [run_append]
    exact cap _ _

theorem Base.binary (hA : 0 < A) (nn : 0 ≤ T) (sep : separated T ds)
    (div : ∀ d ∈ ds, d%3=0) (p : Base a A k N fee C (ds.sum+T)) :
    Base a A k N (fee+ds.length) (centers C ds) T := by
  induction ds generalizing C fee with
  | nil =>
    simp only [List.sum_nil, Int.zero_add] at p
    exact p
  | cons d ds ih =>
    rw [List.sum_cons,Int.add_assoc] at p
    have := sum_nonneg nn sep.2
    have res := ih sep.2 (fun u hu => div u (List.mem_cons_of_mem _ hu))
      (p.pair hA (by omega) sep.1 (div d (by simp)))
    rw [List.length_cons,show fee+(ds.length+1)=fee+1+ds.length by omega]
    exact res

#print axioms Base.binary
end Crease.Entropy.Block

namespace Crease.Entropy.Block
open AllPacket Crease.Credits.Peaks

variable {a A H R T U d : Int} {k N : Nat} {rs : List Int}

def dilate (A : Int) (rs : List Int) := rs.map (A*·)

theorem last_scale (A R : Int) (rs : List Int) :
    lastRadius (A*R) (dilate A rs) = A*lastRadius R rs := by
  induction rs generalizing R with
  | nil => rfl
  | cons s ss ih => exact ih s

private theorem factors (six : R%6=0) (space : spaced R rs) (pos : 0 < R) :
    ∀ t ∈ R::rs, t%6=0 ∧ 0<t ∧ t ≤ lastRadius R rs := by
  induction rs generalizing R with
  | nil =>
    intro t ht
    rw [List.mem_singleton.mp ht]
    exact ⟨six,pos,Int.le_refl _⟩
  | cons s ss ih =>
    obtain ⟨gap,div,sp⟩ := space
    have p := ih div sp (by omega)
    have := p s (by simp)
    intro t ht
    rcases List.mem_cons.mp ht with rfl | h
    · rw [lastRadius]; omega
    · exact p _ h

theorem midway_iff {t : Int} (h : midway R rs t) :
    ∃ u ∈ R::rs, ∃ v ∈ R::rs, t=(u+v)/2 := by
  induction rs generalizing R with
  | nil => contradiction
  | cons s ss ih =>
    rcases h with h|h
    · exact ⟨R,by simp,s,by simp,h⟩
    · obtain ⟨u,hu,v,hv,e⟩ := ih h
      exact ⟨_,List.mem_cons_of_mem _ hu,_,List.mem_cons_of_mem _ hv,e⟩

private theorem scale_growth (hA : 0 < A) (six : R%6=0) (space : spaced R rs)
    (nn : 0 ≤ U) (width : U<R) : intervals (A*U) (A*R) (dilate A rs) := by
  induction rs generalizing R with
  | nil => trivial
  | cons s ss ih =>
    obtain ⟨gap,div,sp⟩ := space
    have q := Int.mul_lt_mul_of_pos_left (show R+R+U<s by omega) hA
    rw [Int.mul_add,Int.mul_add] at q
    have e := congrArg (A*·) (show R+s=(R+s)/2 + (R+s)/2 by omega)
    dsimp only at e
    rw [Int.mul_add,Int.mul_add] at e
    change intervals (A*U) (A*R) (A*s::dilate A ss)
    exact ⟨by omega,by omega,ih div sp (by omega)⟩

private theorem scale_points (a A H R : Int) (k : Nat) (rs : List Int) :
    both (scaled a A k (fun x => x=H)) (A*R::dilate A rs) =
      scaled a A k (points H (R::rs)) := by
  funext x
  apply propext
  rw [show A*R::dilate A rs = (R::rs).map (A*·) by rfl]
  constructor
  · rintro ⟨r,hr,h⟩
    obtain ⟨t,ht,rfl⟩ := List.mem_map.mp hr
    obtain ⟨u,hu,q⟩ := (shift_scaled _ _ _ _ _ _).mp h
    exact ⟨u,⟨t,ht,by unfold extend at hu; unfold pair; omega⟩,q⟩
  · rintro ⟨u,⟨t,ht,h⟩,q⟩
    refine ⟨_,List.mem_map.mpr ⟨t,ht,rfl⟩,(shift_scaled _ _ _ _ _ _).mpr ⟨u,?_,q⟩⟩
    unfold pair at h; unfold extend; omega

theorem radial (hA : 0 < A) (nn : 0 ≤ U) (width : U < R) (six : R%6=0)
    (space : spaced R rs) (hl : room N (lastRadius R rs + U) H) :
    Base a A k N (1+(R::rs).length) (points H (R::rs)) U := by
  have facts := factors six space (by omega)
  have := facts R (by simp)
  have init := root (a:=a) (k:=k) (Int.le_of_lt hA) (by omega) hl
  obtain ⟨ps,h,len,ok,pf,top,u,cu⟩ := init.existsBand
  have guard (t : Int) (ht : midway (A*R) (dilate A rs) t ∨ t ∈ A*R::dilate A rs) :
      ∀ x, extend (scaled a A k (fun z => z=H)) t x → pending a A k N x := by
    have atR (w : Int) (hw : w ∈ A*R::dilate A rs) :
        ∃ v ∈ R::rs, w=A*v := by
      obtain ⟨v,hv,rfl⟩ := List.mem_map.mp (show w ∈ (R::rs).map (A*·) from hw)
      exact ⟨v,hv,rfl⟩
    rcases ht with ht|ht
    · obtain ⟨i,hi,j,hj,rfl⟩ := midway_iff ht
      obtain ⟨r,hr,rfl⟩ := atR _ hi
      obtain ⟨s,hs,rfl⟩ := atR _ hj
      obtain ⟨_,_,_⟩ := facts r hr
      obtain ⟨_,_,_⟩ := facts s hs
      rw [← Int.mul_add, Int.mul_ediv_assoc A (show (2:Int) ∣ r+s by omega)]
      exact fun _ p => pair_guard (d:=(r+s)/2) (Int.le_of_lt hA) init.inside
        (by omega) (by omega) (by omega) p
    · obtain ⟨d,hd,rfl⟩ := atR _ ht
      obtain ⟨_,_,_⟩ := facts d hd
      exact fun _ p => pair_guard (d:=d) (Int.le_of_lt hA) init.inside
        (by omega) (by omega) (by omega) p
  obtain ⟨valid,band,live,cap⟩ := join (unit_axes ps) top pf ⟨_,u,cu,rfl⟩
    (Int.mul_nonneg (Int.le_of_lt hA) nn) (Int.mul_lt_mul_of_pos_left width hA)
    (scale_growth hA six space nn width)
    (by rw [last_scale,Int.mul_add]; omega) guard
  rw [scale_points] at band live
  obtain ⟨_,z,cz,_⟩ := live
  refine ⟨?_,ps++joinAxes h (A*R) (dilate A rs),_,?_,(legal_append _ _ _ _).mpr ⟨ok,valid⟩,
    by rw [run_append]; exact band,by rw [run_append]; exact cap,z,cz⟩
  · rintro v ⟨d,hd,hv⟩
    obtain ⟨_,_,_⟩ := facts d hd
    unfold room at *
    unfold pair at hv
    omega
  · simp [join_length,len,dilate]

#print axioms radial
end Crease.Entropy.Block
