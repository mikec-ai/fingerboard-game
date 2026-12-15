import SourceRelayLaw
import SourceLanes

/-! Stack d words of length r·m into equal r-row bands, m=d·r.
Restriction to arbitrary bands is exactly the requested tuple projection. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {d r : ℕ}

def bandRow (i : Fin d) (j : Fin r) : Fin (d*r) := finProdFinEquiv (i,j)

def band (a : Fin (d*r)) := (finProdFinEquiv.symm a : Fin d × Fin r).1

def within (a : Fin (d*r)) := (finProdFinEquiv.symm a : Fin d × Fin r).2

@[simp] theorem band_row (i : Fin d) (j : Fin r) : band (bandRow i j) = i := by
  simp [band,bandRow]

@[simp] theorem within_row (i : Fin d) (j : Fin r) : within (bandRow i j) = j := by
  simp [within,bandRow]

@[simp] theorem row_band (a : Fin (d*r)) : bandRow (band a) (within a) = a := by
  exact finProdFinEquiv.apply_symm_apply a

theorem row_inj (i : Fin d) : Function.Injective (bandRow (r:=r) i) :=
  Function.LeftInverse.injective (within_row i)

def display (v : Fin d → Word (r*(d*r))) : Matrix (d*r) :=
  univ.filter (fun z => v (band z.1) (finProdFinEquiv (within z.1,z.2)))

def slice (i : Fin d) (v : Word (r*(d*r))) : Matrix (d*r) :=
  univ.filter (fun z => band z.1 = i ∧ v (finProdFinEquiv (within z.1,z.2)))

theorem slice_active (i : Fin d) (v : Word (r*(d*r))) :
    ∀ a b, (a,b) ∈ slice i v → a ∈ univ.image (bandRow i) := by
  intro a b h
  obtain rfl : band a = i := (mem_filter.mp h).2.1
  exact mem_image.mpr ⟨within a,mem_univ _,row_band _⟩

theorem slice_card (i : Fin d) (v : Word (r*(d*r))) :
    (slice i v).card = Join.wt (List.ofFn v) := by
  let e := fun z : Fin r × Fin (d*r) => (bandRow i z.1,z.2)
  have inj : Function.Injective e := fun _ _ eq =>
    Prod.ext (row_inj _ (congrArg Prod.fst eq)) (congrArg (fun z : Fin (d*r) × Fin (d*r) => z.2) eq)
  have eq : slice i v = (univ.filter fun z => v (finProdFinEquiv z)).image e := by
    ext ⟨a,b⟩
    simp only [slice,mem_filter,mem_univ,true_and,mem_image]
    constructor
    · rintro ⟨rfl,h⟩
      exact ⟨(within a,b),h,by simp [e]⟩
    rintro ⟨⟨x,y⟩,h,eq⟩
    simp [e] at eq
    rcases eq with ⟨rfl,rfl⟩
    simpa
  rw [eq,card_image_of_injective _ inj,card_filter,wt_sum]
  exact Fintype.sum_equiv finProdFinEquiv _ _ (fun _ => rfl)

def rows (r : ℕ) (G : Finset (Fin d)) := univ.filter (fun a : Fin (d*r) => band a ∈ G)

def view (G : Finset (Fin d)) (v : G → Word (r*(d*r))) : Matrix (d*r) :=
  univ.filter fun z => if h : band z.1 ∈ G then
    v ⟨band z.1,h⟩ (finProdFinEquiv (within z.1,z.2)) else false

theorem view_inj (G : Finset (Fin d)) : Function.Injective (view (r:=r) G) := by
  intro u v e
  funext i a
  obtain ⟨⟨j,b⟩,rfl⟩ := finProdFinEquiv.surjective a
  have h : (bandRow i.val j,b) ∈ view G u ↔ (bandRow i.val j,b) ∈ view G v := by rw [e]
  apply Bool.eq_iff_iff.mpr
  simpa [view] using h

theorem display_view (G : Finset (Fin d)) (v : Fin d → Word (r*(d*r))) :
    (display v).filter (fun z => z.1 ∈ rows r G) = view G (fun i => v i) := by
  ext ⟨a,b⟩
  by_cases h : band a ∈ G <;> simp [display,view,rows,h]

theorem display_slice (i : Fin d) (v : Fin d → Word (r*(d*r))) :
    (display v).filter (fun z => band z.1 = i) = slice i (v i) := by
  ext ⟨a,b⟩
  by_cases h : band a = i <;> simp [display,slice,h]

theorem omitted_card (G : Finset (Fin d)) (v : Fin d → Word (r*(d*r))) :
    ((display v).filter (fun z => z.1 ∉ rows r G)).card = Lane.omitted G v := by
  rw [card_eq_sum_card_fiberwise (f:=fun z => band z.1) (t:=univ \ G)
    (by intro z hz; simpa [rows] using (mem_filter.mp hz).2)]
  apply sum_congr rfl
  intro i hi
  have eq : ((display v).filter (fun z => z.1 ∉ rows r G)).filter (fun z => band z.1 = i) =
      (display v).filter (fun z => band z.1 = i) := by
    ext ⟨a,b⟩
    by_cases h : band a = i <;> simp [rows,h,(mem_sdiff.mp hi).2]
  rw [eq,display_slice,slice_card]

end
end Crease.Law.Relay
