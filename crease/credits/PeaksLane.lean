import PeaksLabels
import PairCopies
import PairScale

/-!
The physical packet implements the translated lane requests in either
orientation. Only the list of radii must be reordered before this step.
-/
namespace Crease.Credits.Peaks
open AllPacket

variable {up : Bool} {x b : Nat} {xs ys hs : List Nat} {f R : Int} {rs : List Int}

def runSide (up : Bool) := if up then applyLeft else applyAxes
def legalSide (up : Bool) := if up then legalLeft else legal

/-- One lane request at each of the two endpoints, for every translated
center. The statement uses material coordinates on the whole line. -/
def requested (f : Int) (rs : List Int) (cs : List Nat) (z : Int) : Prop :=
  ∃ c ∈ cs, ∃ r ∈ rs, pair (f + 6*c) r z

def Phase (up : Bool) (f R : Int) (rs : List Int) (hs : List Nat)
    (b : Nat) (ys : List Nat) (T : Int) : Prop :=
  let lo := anchor up f b - lastRadius R rs - T
  let hi := anchor up f b + 6*hs.sum + lastRadius R rs + T
  ∃ ps ts : List Int,
    (ps++ts).length = 1+(R::rs).length+hs.length+ys.length ∧
    legalSide up (deferred lo hi) id ps ∧
    legalSide up (assigned lo hi 2) (runSide up id ps) ts ∧
    ∀ z, hits up (runSide up id ps) ts z ↔ requested f (R::rs) (Pairs.copies ys hs) z

private theorem at_label {y : Nat}
    (side : if up then b ≤ y else y ≤ b) (f z : Int) (rs : List Int) (hs : List Nat) :
    let ds := hs.map fun g : Nat => (3:Int)*g
    refined (anchor up f b + ds.sum) rs ds (shift up z (Fan.offset up b y)) ↔
      ∃ u : List Nat, u.Sublist hs ∧ ∃ r ∈ rs, pair (f + 6*((y+u.sum:Nat):Int)) r z := by
  intro ds
  have eq (r : Int) :
      cube (anchor up f b + ds.sum + r - ds.sum) ds (shift up z (Fan.offset up b y)) ↔
      ∃ u : List Nat, u.Sublist hs ∧ z = f + 6*((y+u.sum:Nat):Int) + r := by
    rw [show anchor up f b + ds.sum + r - ds.sum = anchor up f b + r by omega]
    exact label side f r z hs
  unfold refined
  constructor
  · rintro ⟨r,hr,h|h⟩
    · obtain ⟨u,sub,e⟩ := (eq (-r)).mp h
      exact ⟨u,sub,r,hr,.inl e⟩
    · obtain ⟨u,sub,e⟩ := (eq r).mp h
      exact ⟨u,sub,r,hr,.inr e⟩
  · rintro ⟨u,sub,r,hr,h|h⟩
    · exact ⟨r,hr,.inl ((eq (-r)).mpr ⟨u,sub,h⟩)⟩
    · exact ⟨r,hr,.inr ((eq r).mpr ⟨u,sub,h⟩)⟩

theorem lane_labels (side : ∀ y ∈ ys, if up then b ≤ y else y ≤ b)
    (f z : Int) (rs : List Int) (hs : List Nat) :
    let ds := hs.map fun g : Nat => (3:Int)*g
    (∃ t ∈ Fan.ticks up b ys, refined (anchor up f b + ds.sum) rs ds (shift up z t)) ↔
      requested f rs (Pairs.copies ys hs) z := by
  intro ds
  rw [ticks_iff (A:=refined _ _ ds)]
  constructor
  · rintro ⟨y,hy,p⟩
    obtain ⟨u,sub,h⟩ := (at_label (side y hy) f z rs hs).mp p
    exact ⟨_,(Pairs.mem_copies _).mpr ⟨y,hy,u,sub,rfl⟩,h⟩
  · rintro ⟨c,hc,h⟩
    obtain ⟨y,hy,u,sub,rfl⟩ := (Pairs.mem_copies _).mp hc
    exact ⟨y,hy,(at_label (side y hy) f z rs hs).mpr ⟨u,sub,h⟩⟩

theorem lane (fc : f%3=2) (inc : Fan.Increasing up (x::xs))
    (start : (x::xs).getLast? = some b)
    (sep : separated (Fan.offset up b x) (hs.map fun g : Nat => (3:Int)*g))
    (width : (hs.map fun g : Nat => (3:Int)*g).sum + Fan.offset up b x < R)
    (six : R % 6 = 0) (space : spaced R rs) :
    Phase up f R rs hs b (x::xs) (Fan.offset up b x) := by
  obtain ⟨ticks,terms,side,len⟩ := Fan.scaled inc start
  let ds := hs.map fun g : Nat => (3:Int)*g
  let H := anchor up f b + ds.sum
  let T := Fan.offset up b x
  let ts := Fan.ticks up b (x::xs)
  let ps := prepAxes H R rs ds
  let ls := tailAxes H R rs ds ts
  have step : ∀ d ∈ ds, d%3=0 := by
    intro d hd
    obtain ⟨g,_,rfl⟩ := List.mem_map.mp hd
    omega
  have hc : H%3=1 := by
    unfold H anchor ds
    rw [Pairs.scaled_sum]
    cases up <;> simp <;> omega
  have cost : (ps++ls).length = 1+(R::rs).length+hs.length+(x::xs).length := by
    rw [phase_length]
    simp only [ds,ts,List.length_map,len]
  have pos : 0 ≤ T := by unfold T Fan.offset; cases up <;> simp <;> omega
  have exactLabels := fun z => lane_labels side f z (R::rs) hs
  unfold Phase
  rw [show anchor up f b - lastRadius R rs - Fan.offset up b x =
        H - lastRadius R rs - ds.sum - T by unfold H T; omega,
      show anchor up f b + 6*hs.sum + lastRadius R rs + Fan.offset up b x =
        H + lastRadius R rs + ds.sum + T by unfold H T ds; rw [Pairs.scaled_sum]; omega]
  cases up with
  | false =>
    obtain ⟨a,c⟩ := guarded hc pos sep ticks width six space step terms
    obtain ⟨_,_,_,_,_,p⟩ := radial_packet H rs ds ts pos sep ticks width six space
    refine ⟨ps,ls,cost,a,c,?_⟩
    intro z
    change hits false (applyAxes id (prepAxes H R rs ds)) ls z ↔ _
    rw [prep_run]
    exact (hits_down p z).trans (exactLabels z)
  | true =>
    obtain ⟨a,c,p⟩ := mirrored_packet hc pos sep ticks width six space step terms
    refine ⟨ps.map (reflectSite H),ls.map (reflectSite H),?_,a,c,?_⟩
    · simp only [List.length_append,List.length_map] at cost ⊢
      exact cost
    intro z
    have tail : ls.map (reflectSite H) = ts.map fun t => H+lastRadius R rs+ds.sum+t := by
      simp only [ls,tailAxes,List.map_map]
      apply List.map_congr_left
      intro t _
      simp only [Function.comp, reflectSite]
      omega
    rw [tail]
    exact (hits_up p z).trans (exactLabels z)

#print axioms lane_labels
#print axioms lane
end Crease.Credits.Peaks
