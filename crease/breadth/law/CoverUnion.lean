import CoverNearby

/-!
Combine all nearby input compositions into one binary dictionary. Profile
indexing costs a polynomial in M and works even when no word is nearby.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real
open scoped Classical
noncomputable section

variable {M k m : ℕ} {P : Pool.Source k}

private def profile {A : Type} (x : Fin M → A) (a : A) : Fin (M+1) :=
  ⟨freq x a, Nat.lt_succ_of_le ((card_subtype_le _).trans (card_fin M).le)⟩

private theorem combine {A V : Type} [Fintype A] [Fintype V]
    (R : (Fin M → A) → Prop) (valid : V → Prop) (serves : (Fin M → A) → V → Prop)
    (one : ∀ x, R x → ∃ C : Finset V, C.card ≤ 2^m ∧ (∀ v ∈ C, valid v) ∧
       ∀ u : Words x, ∃ v ∈ C, serves u.val v) :
    ∃ C : Finset V, C.card ≤ (M+1)^card A * 2^m ∧ (∀ v ∈ C, valid v) ∧
      ∀ x, R x → ∃ v ∈ C, serves x v := by
  have group (p : A → Fin (M+1)) :
      ∃ C : Finset V, C.card ≤ 2^m ∧ (∀ v ∈ C, valid v) ∧
        ∀ x, R x → profile x = p → ∃ v ∈ C, serves x v := by
    by_cases h : ∃ x, R x ∧ profile x = p
    · obtain ⟨x,hx,eq⟩ := h
      obtain ⟨C,num,val,all⟩ := one x hx
      refine ⟨C,num,val,fun u _ same => all ⟨u,fun a => ?_⟩⟩
      exact congrArg Fin.val (congrFun (same.trans eq.symm) a)
    · exact ⟨∅,by simp,by simp,fun x hx eq => (h ⟨x,hx,eq⟩).elim⟩
  choose C hC using group
  refine ⟨Finset.univ.biUnion C,?_,?_,?_⟩
  · apply Finset.card_biUnion_le.trans
    apply (Finset.sum_le_sum (fun i _ => (hC i).1)).trans
    rw [Finset.sum_const,Finset.card_univ,card_fun,card_fin,Nat.nsmul_eq_mul]
  · intro v hv
    obtain ⟨p,_,hp⟩ := Finset.mem_biUnion.mp hv
    exact (hC p).2.1 v hp
  · intro x hx
    obtain ⟨v,hv,ok⟩ := (hC (profile x)).2.2 x hx rfl
    exact ⟨v,Finset.mem_biUnion.mpr ⟨_,Finset.mem_univ _,hv⟩,ok⟩

theorem union_codebook {J : Pool.Joint P} {ε δ c D : ℝ} (stable : Stable J ε δ)
    (hm : 0 < M) (big : (card (Pool.Word k) : ℝ) / M ≤ δ/2)
    (budget : M * ((Pool.info J + ε) * log 2) +
      listOverhead (Fin M) (Pool.Word k) (Pool.Word k) k ≤ m * log 2)
    (load : M * (Pool.load J.out + ε) ≤ c * m)
    (error : Pool.distortion J + ε ≤ D * k) :
    ∃ C : Finset (Pool.Word (M*k)), C.card ≤ (M+1)^card (Pool.Word k) * 2^m ∧
      (∀ v ∈ C, Pool.weight v ≤ c*m) ∧
      ∀ x : Fin M → Pool.Word k, Near P (δ/2) x →
        ∃ v ∈ C, Pool.hamming (flatten x) v ≤ D*(M*k : ℕ) :=
  combine (Near P (δ/2)) (fun v => Pool.weight v ≤ c*m)
    (fun x v => Pool.hamming (flatten x) v ≤ D*(M*k : ℕ))
    (nearby_codebook stable hm big budget load error)

end
end Crease.Entropy.Breadth.Cover
