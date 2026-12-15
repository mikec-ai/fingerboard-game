import RowPhrase

/-! Literal singletons cover the two partial margins of each row. -/
namespace Crease.Law.Oracle
open Finset Relay
noncomputable section
variable {m k S W : ℕ}

def edges (k : ℕ) (y : Pool.Word m) (j : Fin m) : Tile m :=
  univ.filter (fun a => y a ∧ (a.val < j.val ∨ finish k j ≤ a.val))

theorem edges_size (y : Pool.Word m) (j : Fin m) (hk : 0 < k) (hj : j.val < k) :
    (edges k y j).card ≤ 2*k := by
  let X := rowMatrix y
  let off := fun _ : Fin m => j
  have eq : (margin k off X).card = m * (edges k y j).card := by
    rw [row_count _ (fun _ => edges k y j) (by unfold margin X rowMatrix; simp [off,edges])]
    simp
  have h := margin_bound X off hk (fun _ => hj)
  rw [eq] at h
  exact (Nat.le_of_mul_le_mul_left h (by omega)).trans (by omega)

private theorem singletons (a : Fin m) (l : List (Fin m)) (h : l.Nodup) :
    hits a (l.map (fun b => {b})) = if a ∈ l then 1 else 0 := by
  induction l with
  | nil => simp [hits]
  | cons b l ih =>
    obtain ⟨nb,nd⟩ := List.nodup_cons.mp h
    specialize ih nd
    by_cases eq : a = b
    · subst b
      simpa [hits,nb] using ih
    simpa [hits,eq] using ih

theorem one_row (D : Finset (List (Tile k))) (y : Pool.Word m) (j : Fin m)
    (hk : 0 < k) (hj : j.val < k) (f : Pool.Word k → ℕ) (bound : ∀ x, f x ≤ W)
    (ws : W ≤ S) (dict : ∀ p, mass (f ∘ word) p ≤ S → p ∈ D) :
    ∃ l : List (Tile m), (∀ u ∈ l, u ∈ masks D) ∧
      l.length ≤ cost f y j / (S-W+1) + 1 + 2*k ∧
      ∀ a, hits a l = if y a then 1 else 0 := by
  let body := aligned k (rowMatrix y) (fun _ => j) j
  have exactness : (lights (step k) pattern j body).card = mass card body ∧
      ∀ a, a ∈ lights (step k) pattern j body ↔
        (j,a) ∈ rowMatrix y ∧ j.val ≤ a.val ∧ a.val < finish k j :=
    aligned_run _ _ _ _ hk (by dsimp only; have := Nat.div_add_mod (m-j.val) k; omega)
  obtain ⟨chunks,flat,fees,few⟩ := pack (fun x => bound (word x)) ws body
  obtain ⟨v,all,num,lit⟩ := phrases D j chunks
    (fun x hx => dict x (fees x hx)) (by rw [flat]; exact exactness.1)
  let es := (edges k y j).toList.map (fun b => ({b} : Tile m))
  refine ⟨v++es,List.forall_mem_append.mpr ⟨all,?_⟩,?_,?_⟩
  · intro u hu
    obtain ⟨a,_,rfl⟩ := List.mem_map.mp hu
    exact mem_union_right _ (mem_image.mpr ⟨a,mem_univ _,rfl⟩)
  · rw [List.length_append,num]
    apply Nat.add_le_add _ (by simpa [es] using edges_size y j hk hj)
    have h : chunks.length - 1 ≤ cost f y j / (S-W+1) :=
      (Nat.le_div_iff_mul_le (by omega)).mpr few
    omega
  intro a
  have eh : hits a es = if a ∈ edges k y j then 1 else 0 := by
    simpa [es] using singletons a _ (nodup_toList (edges k y j))
  have hv := lit a
  rw [flat,if_congr (exactness.2 a) rfl rfl] at hv
  change ((v++es).filter _).length = _
  rw [List.filter_append,List.length_append]
  change hits a v + hits a es = _
  rw [hv,eh]
  unfold rowMatrix
  simp only [edges,mem_filter,mem_univ,true_and]
  by_cases h : y a <;> simp [h]
  split_ifs <;> omega

end
end Crease.Law.Oracle
