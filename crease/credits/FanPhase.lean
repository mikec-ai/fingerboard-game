import FanSparse
import PeaksLane

/-! Exact forward sites of a phase without symmetric radii. -/
namespace Crease.Credits.Peaks
open AllPacket

/-- Same guards as Phase, with a single write per translation and no
radius turns. The top and bottom guards remain in material coordinates. -/
def SparsePhase (up : Bool) (f : Int) (hs : List Nat) (b : Nat) (ys : List Nat)
    (T : Int) : Prop :=
  let lo := anchor up f b - T
  let hi := anchor up f b + 6*hs.sum + T
  ∃ ps ts : List Int,
    (ps++ts).length = 1+hs.length+ys.length ∧
    legalSide up (deferred lo hi) id ps ∧
    legalSide up (assigned lo hi 2) (runSide up id ps) ts ∧
    ∀ z, hits up (runSide up id ps) ts z ↔ ∃ c ∈ Pairs.copies ys hs, z = f + 6*c

/-- The label algebra uses ±0 for a single copy. This is a statement about
sets of sites only. The actual sparse phase has no turn at radius zero. -/
theorem sparse_labels {up : Bool} {b : Nat} {ys : List Nat}
    (side : ∀ y ∈ ys, if up then b ≤ y else y ≤ b)
    (f z : Int) (hs : List Nat) :
    (∃ t ∈ Fan.ticks up b ys,
      cube (anchor up f b) (hs.map fun g : Nat => (3:Int)*g) (shift up z t)) ↔
      ∃ c ∈ Pairs.copies ys hs, z = f + 6*c := by
  simpa [refined,requested,pair] using lane_labels side f z [0] hs

theorem sparse_phase {up : Bool} {x b : Nat} {xs hs : List Nat} {f : Int}
    (fc : f%3=2) (inc : Fan.Increasing up (x::xs))
    (start : (x::xs).getLast? = some b)
    (sep : separated (Fan.offset up b x) (hs.map fun g : Nat => (3:Int)*g)) :
    SparsePhase up f hs b (x::xs) (Fan.offset up b x) := by
  obtain ⟨ticks,terms,side,len⟩ := Fan.scaled inc start
  let ds := hs.map fun g : Nat => (3:Int)*g
  let H := anchor up f b + ds.sum
  let T := Fan.offset up b x
  let ts := Fan.ticks up b (x::xs)
  let ps := sparsePrep H ds
  let ls := sparseTail H ds ts
  have step : ∀ d ∈ ds, d%3=0 := by
    intro d hd
    obtain ⟨g,_,rfl⟩ := List.mem_map.mp hd
    omega
  have hc : H%3=1 := by
    unfold H anchor ds
    rw [Pairs.scaled_sum]
    cases up <;> simp <;> omega
  have cost : (ps++ls).length = 1 + hs.length + (x::xs).length := by
    rw [sparse_length]
    simp only [ds,ts,List.length_map,len]
  have pos : 0 ≤ T := by unfold T Fan.offset; cases up <;> simp <;> omega
  have exactLabels (z : Int) :
      (∃ t ∈ ts, cube (H-ds.sum) ds (shift up z t)) ↔
      ∃ c ∈ Pairs.copies (x::xs) hs, z = f + 6*c := by
    rw [show H-ds.sum = anchor up f b by unfold H; omega]
    exact sparse_labels side f z hs
  unfold SparsePhase
  rw [show anchor up f b - Fan.offset up b x = H-ds.sum-T by unfold H T; omega,
      show anchor up f b + 6*hs.sum + Fan.offset up b x =
        H+ds.sum+T by unfold H T ds; rw [Pairs.scaled_sum]; omega]
  cases up with
  | false =>
    obtain ⟨a,c,p⟩ := sparse hc pos sep ticks step terms
    exact ⟨ps,ls,cost,a,c,fun z => (hits_down p z).trans (exactLabels z)⟩
  | true =>
    obtain ⟨a,c,p⟩ := sparse_mirrored hc pos sep ticks step terms
    refine ⟨ps.map (reflectSite H),ls.map (reflectSite H),?_,a,c,?_⟩
    · simp only [List.length_append,List.length_map] at cost ⊢
      exact cost
    intro z
    have tail : ls.map (reflectSite H) = ts.map fun t => H+ds.sum+t := by
      simp only [ls,sparseTail,List.map_map]
      apply List.map_congr_left
      intro t _
      simp only [Function.comp_apply, reflectSite]
      omega
    rw [tail]
    exact (hits_up p z).trans (exactLabels z)

/-- The extreme translations of the pivot alone certify exterior clearance. -/
theorem sparse_padding {ys hs : List Nat} {margin N b : Nat}
    (up : Bool) (f T : Int)
    (inside : ∀ y ∈ Pairs.copies ys hs, margin ≤ y ∧ y + margin < N)
    (pivot : b ∈ ys) :
    f + 6*margin - (T+2) ≤ anchor up f b - T ∧
    anchor up f b + 6*hs.sum + T ≤ f + 6*((N:Int)-1-margin) + (T+2) := by
  have lo := inside b ((Pairs.mem_copies _).mpr
    ⟨b,pivot,[],List.nil_sublist _,by simp⟩)
  have hi := inside (b+hs.sum) ((Pairs.mem_copies _).mpr
    ⟨b,pivot,hs,List.Sublist.refl _,rfl⟩)
  cases up <;> simp [anchor] <;> omega

#print axioms sparse_padding
#print axioms sparse_phase
end Crease.Credits.Peaks
