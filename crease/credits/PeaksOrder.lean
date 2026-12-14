import Law
import Peaks

/-!
Bridge from the common prefix of scale draws to physical radii. The
separation hypothesis is symmetric, so sorting preserves the certificate.
-/
namespace Crease.Credits.Peaks

variable {R : Int} {rs : List Int}

private theorem after_head (pos : 0 < R) (space : spaced R rs) :
    ∀ z ∈ rs, R < z := by
  induction rs generalizing R with
  | nil => simp
  | cons s ss ih =>
    obtain ⟨_,_,tail⟩ := space
    intro z hz
    rcases List.mem_cons.mp hz with rfl|h
    · omega
    · have := ih (by omega) tail z h
      omega

theorem spaced_nodup (pos : 0 < R) (space : spaced R rs) :
    (R::rs).Nodup := by
  induction rs generalizing R with
  | nil => simp
  | cons s ss ih =>
    apply List.nodup_cons.mpr
    constructor
    · intro h
      have := after_head pos space R h
      omega
    · obtain ⟨_,_,tail⟩ := space
      exact ih (by omega) tail

private theorem sorted_space (six : ∀ x ∈ R::rs, x%6 = 0)
    (gap : (R::rs).Pairwise fun x y => 8*x ≤ y) : spaced R rs := by
  induction rs generalizing R with
  | nil => trivial
  | cons s ss ih =>
    obtain ⟨head,tail⟩ := List.pairwise_cons.mp gap
    exact ⟨head s (by simp),six s (by simp),ih (fun x h => six x (List.mem_cons_of_mem _ h)) tail⟩

theorem order {ds : List Law.Draw} {t : Nat} (live : ds ≠ []) (eight : 8 ≤ t)
    (sep : ds.Pairwise (fun x y => t*x.2 < y.2 ∨ t*y.2 < x.2))
    (pos : ∀ x ∈ ds, 0 < x.2) :
    ∃ (R : Int) (rs : List Int), (R::rs).Perm (ds.map fun x => (6:Int)*x.2) ∧
      R % 6 = 0 ∧ spaced R rs ∧ (R::rs).Nodup := by
  let xs := ds.map fun x => (6:Int)*x.2
  have far : xs.Pairwise (fun x y => 8*x < y ∨ 8*y < x) := by
    apply List.pairwise_map.mpr
    apply List.Pairwise.imp _ sep
    intro x y h
    have := Nat.mul_le_mul_right x.2 eight
    have := Nat.mul_le_mul_right y.2 eight
    omega
  let cmp := fun x y : Int => decide (x ≤ y)
  have perm := List.mergeSort_perm xs cmp
  have sorted := List.sorted_mergeSort (le:=cmp)
    (by simp only [cmp,decide_eq_true_eq]; intros; omega)
    (by simp only [cmp,Bool.or_eq_true,decide_eq_true_eq]; intros; omega) xs
  cases e : xs.mergeSort cmp with
  | nil =>
    have eq := perm.length_eq
    rw [e] at eq
    simp [xs] at eq
    exact absurd (List.length_eq_zero_iff.mp eq.symm) live
  | cons R rs =>
    rw [e] at perm sorted
    have far' := (List.Perm.pairwise_iff (R:=fun x y => 8*x < y ∨ 8*y < x)
      (fun h => h.symm) perm).mpr far
    have good (x) (h : x ∈ R::rs) : 0 < x ∧ x%6=0 := by
      obtain ⟨d,mem,rfl⟩ := List.mem_map.mp (perm.mem_iff.mp h)
      have := pos d mem
      omega
    have gap : (R::rs).Pairwise (fun x y => 8*x ≤ y) := by
      apply List.Pairwise.imp_of_mem _ (sorted.and far')
      intro x y hx _ h
      have := (good x hx).1
      simp only [cmp,decide_eq_true_eq] at h
      omega
    obtain ⟨p,d⟩ := good R (by simp)
    have space := sorted_space (fun x hx => (good x hx).2) gap
    exact ⟨R,rs,perm,d,space,spaced_nodup p space⟩

#print axioms spaced_nodup
#print axioms order
end Crease.Credits.Peaks
