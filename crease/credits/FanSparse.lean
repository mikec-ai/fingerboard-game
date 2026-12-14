import PeaksMirror

/-!
When a phase has no symmetric radii, its first turn is already the apex.
Removing the radius turns preserves the same exterior and residue guards.
-/
namespace Crease.Credits.Peaks
open AllPacket

def sparsePrep (H : Int) (ds : List Int) := H :: binaryAxes H ds

def sparseTail (H : Int) (ds ts : List Int) := ts.map fun t => H-ds.sum-t

theorem sparse_length (H : Int) (ds ts : List Int) :
    (sparsePrep H ds ++ sparseTail H ds ts).length = 1 + ds.length + ts.length := by
  simp only [sparsePrep,sparseTail,List.length_append,List.length_cons,
    List.length_map,binary_length]
  omega

/-- No radius turns. All sites of the setup lie in the deferred residue.
No turn reaches a site outside the symmetric interval. -/
theorem sparse {H T m : Int} {ds ts : List Int}
    (hc : H % 3 = 1) (radius : 0 ≤ T) (sep : separated T ds)
    (inc : increasing T 0 0 ts)
    (step : ∀ d ∈ ds, d % 3 = 0) (terms : ∀ t ∈ ts, t % 3 = m) :
    let lo := H-ds.sum-T
    let hi := H+ds.sum+T
    let ps := sparsePrep H ds
    let ls := sparseTail H ds ts
    legal (deferred lo hi) id ps ∧
    legal (assigned lo hi m) (applyAxes id ps) ls ∧
    delivered (applyAxes id ps) (cube (H-ds.sum) ds) (H-ds.sum) ts := by
  intro lo hi ps ls
  obtain ⟨ap,binary,tail⟩ := packet H ds ts radius sep inc
  have d0 := sum_nonneg radius sep
  obtain ⟨div,range⟩ := binary_guard hc radius sep step
  have residue : ∀ x, turn id H x % 3 = 1 → x % 3 = 1 := by
    intro x
    simp only [turn,id_eq]
    omega
  have guards : ∀ h ∈ binaryAxes H ds, lo ≤ h ∧ h % 3 = 1 := by
    intro h hh
    have := range h hh
    unfold lo
    omega
  obtain ⟨good,e⟩ := outside_setup (H:=H) start_exterior residue (binary_ok binary) guards
  have run : applyAxes id ps = setup (turn id H) H ds := axes_run _ _ _
  rw [run, show hi = 2*H-lo by unfold lo hi; omega]
  refine ⟨⟨ap,?_,good⟩,?_,tail⟩
  · intro x eq
    simp only [id_eq] at eq
    unfold deferred lo
    omega
  · rw [axes_run] at e
    exact tail_ok e (fun _ p => cube_div (h:=H-ds.sum) (by omega) step p)
      tail (Int.le_refl _) inc terms

/-- Reflection makes increasing material labels forward. The changed
offset residue keeps all forward crossings in the same desired lane. -/
theorem sparse_mirrored {H T : Int} {ds ts : List Int}
    (hc : H % 3 = 1) (radius : 0 ≤ T) (sep : separated T ds)
    (inc : increasing T 0 0 ts)
    (step : ∀ d ∈ ds, d % 3 = 0) (terms : ∀ t ∈ ts, t % 3 = 1) :
    let lo := H-ds.sum-T
    let hi := H+ds.sum+T
    let ps := (sparsePrep H ds).map (reflectSite H)
    let ls := (sparseTail H ds ts).map (reflectSite H)
    legalLeft (deferred lo hi) id ps ∧
    legalLeft (assigned lo hi 2) (applyLeft id ps) ls ∧
    deliveredLeft (applyLeft id ps) (cube (H-ds.sum) ds) (H+ds.sum) ts := by
  intro lo hi ps ls
  obtain ⟨a,b,c⟩ := sparse hc radius sep inc step terms
  have run : applyLeft id ps = flip H (applyAxes id (sparsePrep H ds)) := by
    have q := flip_run id H (sparsePrep H ds)
    rw [flip_id] at q
    exact q
  rw [run]
  refine ⟨?_,?_,?_⟩
  · have guard : ∀ f h x, deferred lo hi f h (2*H-x) →
        deferred lo hi (flip H f) (2*H-h) x := by
      unfold deferred lo hi
      intro f h x z
      omega
    have q := flip_legal guard a
    rw [flip_id] at q
    exact q
  · apply flip_legal _ b
    intro f h x q
    unfold assigned lo hi at *
    refine ⟨by omega,by omega,?_⟩
    rcases q.2.2 with ⟨u,v⟩|⟨u,v⟩
    · exact .inl ⟨flip_cross u,by omega⟩
    · exact .inr ⟨flip_cross u,by omega⟩
  · have sym : ∀ z, cube (H-ds.sum) ds (2*H-z) ↔ cube (H-ds.sum) ds z := by
      rw [← cube_eq]
      intro z
      exact symmetric (C:=fun y => y = H) (H:=H) (by intro y; omega) z ds
    rw [show H+ds.sum = 2*H-(H-ds.sum) by omega]
    exact flip_delivered sym c

#print axioms sparse_length
#print axioms sparse
#print axioms sparse_mirrored
end Crease.Credits.Peaks
