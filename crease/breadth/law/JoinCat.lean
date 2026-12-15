import JoinMachine
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Fin

/-!
Independent plans may reuse the same larger allowance. Promoting a
previously single-use part to reusable status needs no extra joins.
-/
namespace Crease.Law.Join
noncomputable section
variable {b B i j : ℕ} {p q : Pool} {x y : Word}

theorem Library.inc (l : Library b i p) (hi : b ≤ B) : Library B i p := by
  induction l with
  | start => exact .start
  | step _ a c d ih => exact .step ih a c (d.trans hi)

private theorem Library.merge (l : Library B i p) (r : Library B j q) :
    ∃ s, Library B (i+j) s ∧ p ⊆ s ∧ q ⊆ s := by
  induction r with
  | start =>
    refine ⟨_,l,List.Subset.refl _,?_⟩
    intro w m
    simp [letters] at m
    rcases m with rfl|rfl <;> exact l.lit _
  | step _ a c d ih =>
    obtain ⟨s,g,t,u⟩ := ih
    exact ⟨_,.step g (u a) (u c) d, List.subset_cons_of_subset _ t, List.cons_subset_cons _ u⟩

theorem Prints.inc (h : Prints b i x) (hi : b ≤ B) : Prints B i x := by
  obtain ⟨u,r,z,l,s,ne,rfl,k⟩ := normal h
  exact compile (l.inc hi) z s ne k

theorem Prints.weaken (h : Prints B i x) (hi : i ≤ j) : Prints B j x := by
  obtain ⟨n,p,u,l,le,m⟩ := h
  exact ⟨n,p,u,l,le.trans hi,m⟩

theorem Prints.cat (a : Prints B i x) (c : Prints B j y) : Prints B (i+j+1) (x++y) := by
  obtain ⟨u,r,z,l,s,ne,rfl,k⟩ := normal a
  obtain ⟨v,t,w,m,h,_,rfl,g⟩ := normal c
  obtain ⟨p,lib,sr,st⟩ := l.merge m
  rw [← List.flatten_append]
  apply compile lib
  · exact List.append_subset.mpr ⟨s.trans sr,h.trans st⟩
  · simp [ne]
  · rw [List.length_append]
    omega

theorem Prints.all {d : ℕ} (hd : 0 < d) (v : Fin d → Word) (f : Fin d → ℕ)
    (h : ∀ j, Prints B (f j) (v j)) :
    Prints B ((∑ j, f j) + (d-1)) (List.ofFn v).flatten := by
  induction d with
  | zero => omega
  | succ d ih =>
    rw [List.ofFn_succ,List.flatten_cons,Fin.sum_univ_succ]
    cases d with
    | zero => simpa using h 0
    | succ d =>
      have tail := ih (by omega) (fun i => v i.succ) (fun i => f i.succ) (fun i => h i.succ)
      exact ((h 0).cat tail).weaken (by simp only [Nat.succ_sub_one]; omega)

#print axioms Prints.all

end
end Crease.Law.Join
