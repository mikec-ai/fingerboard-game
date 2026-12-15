import RelayCode

/-! Form one relay per occupied dictionary entry. Multiple clients sharing
    an entry cost one additional pin each. This proof counts input pins
    on empty slots as well, so the dictionary is fully charged. -/
namespace Crease.Law.Relay
open Finset
noncomputable section

variable {α : Type} {m B : ℕ}

theorem realize (D : Finset α) (rr : α → Box m) (ok : ∀ j ∈ D, (rr j).2.card ≤ B) :
    ∃ p : Plan m, legal B p ∧
      output p = D.biUnion (fun j => (rr j).1 ×ˢ (rr j).2) ∧
      price p = ∑ j ∈ D, ((rr j).1.card + (rr j).2.card) ∧
      area p = ∑ j ∈ D, (rr j).1.card * (rr j).2.card := by
  classical
  induction D using Finset.induction_on with
  | empty => exact ⟨[],by simp [legal],by simp [output],by simp [price],by simp [area]⟩
  | @insert j D h ih =>
    obtain ⟨p,hp,op,pp,ap⟩ := ih (fun _ hj => ok _ (mem_insert_of_mem hj))
    exact ⟨rr j::p, List.forall_mem_cons.mpr ⟨ok _ (mem_insert_self ..),hp⟩,
      by simp [output,op],by simp [price,h,pp],by simp [area,h,ap]⟩

private theorem transpose [DecidableEq α] (D : Finset α) (rows : Fin m → Finset α)
    (w : α → ℕ) (h : ∀ i, rows i ⊆ D) :
    (∑ j ∈ D, (univ.filter (fun i => j ∈ rows i)).card * w j) =
      ∑ i, ∑ j ∈ rows i, w j := by
  classical
  calc
    _ = ∑ j ∈ D, ∑ i, if j ∈ rows i then w j else 0 := by
      apply sum_congr rfl
      intro j _
      rw [← sum_filter, sum_const,nsmul_eq_mul,Nat.cast_id]
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl
      intro i _
      rw [← sum_filter,show D.filter (fun j => j ∈ rows i) = rows i by
        ext j; exact mem_filter.trans ⟨And.right,fun hj => ⟨h _ hj,hj⟩⟩]

/-- Group literal output masks by start column and phrase (or by
any other common key). Every nonzero entry is delivered at least once.
The exact area allows certifying uniqueness by a cardinality test. -/
theorem slots [DecidableEq α] (D : Finset α) (cols : α → Finset (Fin m))
    (rows : Fin m → Finset α) (h : ∀ i, rows i ⊆ D)
    (ok : ∀ j ∈ D, (cols j).card ≤ B) :
    ∃ p : Plan m, legal B p ∧
      (∀ i a, (i,a) ∈ output p ↔ a ∈ (rows i).biUnion cols) ∧
      price p = (∑ i, (rows i).card) + ∑ j ∈ D, (cols j).card ∧
      area p = ∑ i, ∑ j ∈ rows i, (cols j).card := by
  let group := fun j => ((univ.filter (fun i => j ∈ rows i)),cols j)
  obtain ⟨p,hp,op,pp,ap⟩ := realize D group ok
  refine ⟨p,hp,?_,?_,ap.trans (transpose D rows _ h)⟩
  · intro i a
    rw [op,mem_biUnion,mem_biUnion]
    simp only [group,mem_product,mem_filter, mem_univ, true_and]
    exact ⟨fun ⟨j,_,hj⟩ => ⟨j,hj⟩, fun ⟨j,hj⟩ => ⟨j,h i hj.1,hj⟩⟩
  · rw [pp, sum_add_distrib]
    have z := transpose D rows (fun _ => 1) h
    simp only [mul_one,sum_const,nsmul_eq_mul,Nat.cast_id] at z
    exact congrArg (· + ∑ j ∈ D, (cols j).card) z

end
end Crease.Law.Relay
