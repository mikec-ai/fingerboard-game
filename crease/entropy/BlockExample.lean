import BlockLane

/-!
A decreasing fan uses opposite signs for the displacements of the
two base points. Check that the formal construction is usable on a
concrete lane and that the literal turns distinguish the two signs.
-/
namespace Crease.Entropy.Block.Example
open Crease.Reset Crease.Credits Crease.Credits.Peaks

def rows : List Nat := [1,2,4,5,7,8,10,11]

/-- Two symmetric endpoints, two binary copies, two fan bases. This is
a local construction and does not require the asymptotic size gates. -/
theorem eight_pairs : Block.Writes 11 6 2 14 rows 5 := by
  apply Block.lane (up:=false) (x:=4) (b:=5) (xs:=[5]) (hs:=[3]) (R:=18) (rs:=[])
  · decide
  · decide
  · simp [Fan.Increasing,Fan.jump]
  · rfl
  · simp [AllPacket.separated,Fan.offset,Fan.jump]
  · decide
  · decide
  · trivial
  · decide
  · decide
  intro z
  simp [requested,Pairs.copies,pair,rows]
  omega

def packet (radius : Int) : List Turn :=
  let top := 79-radius
  ([241,133,79,79-(4+radius)/2,top] : List Int).map (fun h => ⟨h,false,false⟩) ++
    Roll.turns top (fun j => j==1) 2

def pairInk (radius : Int) (i : Nat) :=
  let s := phase (packet radius)
  (s.ink (12+36*i),s.ink (13+36*i))

/-- Check the requested signs at the first base and at the pivot. -/
theorem first_pair : pairInk 32 1 = (some true, some false) := by decide
theorem pivot_pair : pairInk 32 2 = (some true, some false) := by decide

/-- Using the increasing fan's radius 36+4 instead of 36−4 loses a
whole block while leaving the pivot block intact. -/
theorem wrong_sign : pairInk 40 1 = (none,none) ∧
    pairInk 40 2 = (some true, some false) := by decide

#print axioms eight_pairs
#print axioms wrong_sign
end Crease.Entropy.Block.Example
