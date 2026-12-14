import FanPhase
import PriceInit

/-! Executable majority initialization. One exact sparse packet for each
binary block, with resets between packets, including singleton blocks. -/
namespace Crease.Credits.Peaks
open AllPacket

/-- Work from the high bit down. -/
def powers : Nat → List Nat
  | 0 => []
  | e+1 => 2^e :: powers e

private theorem power_sum (e : Nat) : (powers e).sum + 1 = 2^e := by
  induction e with
  | zero => rfl
  | succ e ih =>
    rw [powers,List.sum_cons,Nat.pow_succ]
    omega

private theorem power_sep (e : Nat) :
    separated 2 ((powers e).map fun g : Nat => (3:Int)*g) := by
  induction e with
  | zero => trivial
  | succ e ih =>
    rw [powers,List.map_cons,separated,Pairs.scaled_sum]
    have := power_sum e
    exact ⟨by omega,ih⟩

theorem power_copies (e b : Nat) :
    Pairs.copies [b] (powers e) = List.range' b (2^e) := by
  induction e with
  | zero => rfl
  | succ e ih =>
    rw [powers,Pairs.copies,ih]
    have shift : (List.range' b (2^e)).map (fun x => x+2^e) =
        List.range' (b+2^e) (2^e) := by
      simpa only [Nat.add_comm (2^e)] using List.map_add_range' (a:=2^e) b (2^e) 1
    rw [shift,List.range'_append_1,Nat.pow_succ,Nat.mul_two]

/-- The two lists contain actual preparation and writing axes. -/
def background (f : Int) (p : Nat × Nat) : List Int × List Int :=
  let ds := (powers p.2).map fun g : Nat => (3:Int)*g
  let H := anchor false f p.1 + ds.sum
  (sparsePrep H ds, sparseTail H ds [2])

def duration (q : List Int × List Int) : Nat := (q.1 ++ q.2).length

theorem background_cost (f : Int) (p : Nat × Nat) :
    duration (background f p) = p.2 + 2 := by
  have len (e : Nat) : (powers e).length = e := by
    induction e with
    | zero => rfl
    | succ e ih => simp [powers,ih]
  simp only [duration,background,sparse_length,List.length_map,List.length_cons,
    List.length_nil,len]
  omega

/-- A block starting at b covers precisely the next 2^e sites in this lane.
The last mirror can reach four units beyond its last intended label. -/
theorem background_block {f : Int} (fc : f%3=2) (p : Nat × Nat) :
    let lo := f + 6*p.1
    let hi := f + 6*((p.1:Int)+(↑(2^p.2 : Nat):Int)-1)+4
    let q := background f p
    legal (deferred lo hi) id q.1 ∧
    legal (assigned lo hi 2) (applyAxes id q.1) q.2 ∧
    ∀ z, hits false (applyAxes id q.1) q.2 z ↔
      ∃ c ∈ Price.interval p, z = f + 6*c := by
  let ds := (powers p.2).map fun g : Nat => (3:Int)*g
  let H := anchor false f p.1 + ds.sum
  have step : ∀ d ∈ ds, d%3=0 := by
    intro d hd
    obtain ⟨g,_,rfl⟩ := List.mem_map.mp hd
    omega
  have hc : H%3=1 := by
    unfold H ds
    rw [Pairs.scaled_sum]
    simp [anchor]
    omega
  have inc : increasing 2 0 0 [2] := by simp [increasing]
  obtain ⟨a,c,t⟩ := sparse hc (by decide) (power_sep p.2) inc step
    (m:=2) (by simp)
  intro lo hi q
  have first : lo = H-ds.sum-2 := by
    simp [lo,H,anchor]
  have last : hi = H+ds.sum+2 := by
    unfold hi H ds
    rw [Pairs.scaled_sum]
    have := power_sum p.2
    simp only [anchor,Bool.false_eq_true,if_false]
    omega
  rw [first,last]
  refine ⟨a,c,?_⟩
  intro z
  apply (hits_down t z).trans
  have labels := sparse_labels (up:=false) (ys:=[p.1]) (b:=p.1) (by simp) f z (powers p.2)
  rw [power_copies] at labels
  rw [show H-ds.sum = anchor false f p.1 by unfold H; omega]
  simpa [Fan.ticks,Fan.offset,Fan.jump,shift,Price.interval] using labels

/-- A certificate for every phase of initialization. The hypothesis on m
is precisely the four-unit padding reserved by the trimmed lane. -/
theorem initialize_lane {N L : Nat} {f m : Int} (fc : f%3=2)
    (first : 1 ≤ f) (last : f + 6*((N:Int)-1)+4 ≤ m)
    (limit : N < 2^(L+1)) :
    let blocks := Price.offsets 0 (Price.blocks N L)
    let phases := blocks.map (background f)
    (phases.map duration).sum = ((Price.blocks N L).map (·+2)).sum ∧
    (phases.map duration).sum ≤ (L+1)*(L+2) ∧
    blocks.flatMap Price.interval = List.range N ∧
    (blocks.flatMap Price.interval).Nodup ∧
    ∀ p ∈ blocks,
      let q := background f p
      ∃ lo hi, 1 ≤ lo ∧ hi ≤ m ∧
        legal (deferred lo hi) id q.1 ∧
        legal (assigned lo hi 2) (applyAxes id q.1) q.2 ∧
        ∀ z, hits false (applyAxes id q.1) q.2 z ↔
          ∃ c ∈ Price.interval p, z = f + 6*c := by
  intro blocks phases
  obtain ⟨sum,desc,height⟩ := Price.init N L limit
  obtain ⟨cover,nd⟩ := Price.disjoint_cover N L limit
  have cost : (phases.map duration).sum = ((Price.blocks N L).map (·+2)).sum := by
    have shift : phases.map duration = (blocks.map Prod.snd).map (·+2) := by
      simp only [phases,List.map_map]
      exact List.map_congr_left (fun p _ => background_cost f p)
    rw [shift,Price.offsets_snd]
  refine ⟨cost,?_,cover,nd,?_⟩
  · rw [cost]
    exact Price.init_bound (L:=L+1) desc fun e he => Nat.lt_succ_of_le (height e he)
  intro p hp q
  have loc := Price.inside hp
  rw [sum] at loc
  exact ⟨_,_,by omega,by omega,background_block fc p⟩

#print axioms power_copies
#print axioms background_cost
#print axioms background_block
#print axioms initialize_lane
end Crease.Credits.Peaks
