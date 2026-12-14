import PeaksLane
import LawDistinct

/-!
The chronological radii and the physically ordered radii describe the
same sites. A bound on the intended sites protects the full phase,
including every earlier setup axis and all opposite-slope tail crossings.
-/
namespace Crease.Credits.Peaks

variable {R : Int} {rs : List Int} {ds : List Law.Draw} {cs ys hs : List Nat}
  {colors : Lane.Color} {N j b margin : Nat}

theorem requested_sites (perm : rs.Perm (ds.map fun x => (6:Int)*x.2))
    (cov : ∀ c ∈ cs, Lane.covers colors N c j ds) (f z : Int) :
    requested f rs cs z ↔ ∃ y ∈ Law.sites ds cs, z = f + 6*y := by
  constructor
  · rintro ⟨c,hc,r,hr,p⟩
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp (perm.mem_iff.mp hr)
    have := ((cov c hc).1 x hx).1
    rcases p with p|p
    · refine ⟨c-x.2,List.mem_flatMap.mpr ⟨c,hc,?_⟩,by omega⟩
      exact List.mem_flatMap.mpr ⟨x,hx,by simp⟩
    · refine ⟨c+x.2,List.mem_flatMap.mpr ⟨c,hc,?_⟩,by omega⟩
      exact List.mem_flatMap.mpr ⟨x,hx,by simp⟩
  · rintro ⟨y,hy,rfl⟩
    obtain ⟨c,hc,h⟩ := List.mem_flatMap.mp hy
    obtain ⟨x,hx,e⟩ := List.mem_flatMap.mp h
    have := ((cov c hc).1 x hx).1
    refine ⟨c,hc,_,perm.mem_iff.mpr (List.mem_map.mpr ⟨x,hx,rfl⟩),?_⟩
    simp only [List.mem_cons,List.not_mem_nil,or_false] at e
    unfold pair
    omega

private theorem last_mem (R : Int) (rs : List Int) : lastRadius R rs ∈ R::rs := by
  induction rs generalizing R with
  | nil => simp [lastRadius]
  | cons r rs ih => exact List.mem_cons_of_mem _ (ih r)

theorem guard_bounds (pivot : b ∈ ys) (perm : (R::rs).Perm (ds.map fun x => (6:Int)*x.2))
    (cov : ∀ c ∈ Pairs.copies ys hs, Lane.covers colors N c j ds)
    (bounds : ∀ y ∈ Law.sites ds (Pairs.copies ys hs), margin ≤ y ∧ y + margin < N)
    (up : Bool) (f T : Int) :
    f + 6*margin - (T+2) ≤ anchor up f b - lastRadius R rs - T ∧
    anchor up f b + 6*hs.sum + lastRadius R rs + T ≤ f + 6*((N:Int)-1-margin) + (T+2) := by
  have empty : b ∈ Pairs.copies ys hs :=
    (Pairs.mem_copies _).mpr ⟨b,pivot,[],List.nil_sublist _,by simp⟩
  have full : b+hs.sum ∈ Pairs.copies ys hs :=
    (Pairs.mem_copies _).mpr ⟨b,pivot,hs,.refl _,rfl⟩
  have left : requested f (R::rs) (Pairs.copies ys hs) (f+6*b-lastRadius R rs) :=
    ⟨b,empty,_,last_mem R rs,.inl rfl⟩
  have right : requested f (R::rs) (Pairs.copies ys hs) (f+6*((b+hs.sum:Nat):Int)+lastRadius R rs) :=
    ⟨_,full,_,last_mem R rs,.inr rfl⟩
  obtain ⟨i,hi,l⟩ := (requested_sites perm cov f _).mp left
  obtain ⟨k,hk,r⟩ := (requested_sites perm cov f _).mp right
  have := (bounds i hi).1
  have := (bounds k hk).2
  cases up <;> simp [anchor] <;> omega

theorem padded (pivot : b ∈ ys) (perm : (R::rs).Perm (ds.map fun x => (6:Int)*x.2))
    (cov : ∀ c ∈ Pairs.copies ys hs, Lane.covers colors N c j ds)
    (up : Bool) (f T : Int) :
    f-(T+2) ≤ anchor up f b-lastRadius R rs-T ∧
    anchor up f b+6*hs.sum+lastRadius R rs+T ≤ f+6*((N:Int)-1)+(T+2) := by
  simpa using guard_bounds (margin:=0) pivot perm cov
    (fun y hy => ⟨Nat.zero_le y,(Law.sites_covered cov y hy).1⟩) up f T

#print axioms requested_sites
#print axioms guard_bounds
#print axioms padded
end Crease.Credits.Peaks
