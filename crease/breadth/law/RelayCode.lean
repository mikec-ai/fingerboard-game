import Relay
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! The integer Kraft inequality controls *all* admissible phrases.
There is no fixed-length-word simplification here. -/
namespace Crease.Law.Relay
open Finset
noncomputable section

variable {α : Type} {f : α → ℕ} {W S : ℕ}

def mass (f : α → ℕ) (l : List α) := (l.map f).sum

theorem mass_cons (x : α) (xs : List α) :
    mass f (x :: xs) = f x + mass f xs := by simp [mass]

theorem mass_append (l u : List α) : mass f (l ++ u) = mass f l + mass f u := by
  simp [mass]

/-- The head may have any price, but every remaining chunk pays
at least S-W+1 units, since another symbol could not fit. -/
theorem pack (hf : ∀ x, f x ≤ W) (hw : W ≤ S) (l : List α) :
    ∃ ps : List (List α), ps.flatten = l ∧ (∀ p ∈ ps, mass f p ≤ S) ∧
      (ps.length - 1) * (S-W+1) ≤ mass f l := by
  suffices ∃ p : List α, ∃ rest : List (List α),
      (p::rest).flatten = l ∧ (∀ u ∈ p::rest, mass f u ≤ S) ∧
      mass f p + rest.length * (S-W+1) ≤ mass f l by
    obtain ⟨p,r,h,t,b⟩ := this
    exact ⟨p::r,h,t,by simpa using (Nat.le_add_left _ _).trans b⟩
  induction l with
  | nil => exact ⟨[],[],rfl,by simp [mass],by simp [mass]⟩
  | cons a l ih =>
    obtain ⟨p,r,h,t,b⟩ := ih
    rw [mass_cons]
    by_cases ok : f a + mass f p ≤ S
    · refine ⟨a::p,r,?_,List.forall_mem_cons.mpr ⟨(mass_cons a p).trans_le ok,
        (List.forall_mem_cons.mp t).2⟩,?_⟩
      · simpa using congrArg (List.cons a) h
      rw [mass_cons]; omega
    · have price := hf a
      refine ⟨[a],p::r,by simp [h],List.forall_mem_cons.mpr
        ⟨by simpa [mass] using price.trans hw,t⟩,?_⟩
      rw [List.length_cons,Nat.add_mul,Nat.one_mul]
      have : mass f [a] = f a := by simp [mass]
      omega

private theorem exact_dict [Fintype α]
    (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : (∑ x, 2^(W - f x)) ≤ (2:ℕ)^W) (n : ℕ) :
    ∃ D : Finset (List α), D.card ≤ 2^n ∧ ∀ p, mass f p = n → p ∈ D := by
  classical
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hz : n = 0
    · refine ⟨{[]},by simp [hz],?_⟩
      rintro (_|⟨x,xs⟩) he
      · simp
      rw [mass_cons] at he
      have := hf x
      omega
    have ex := fun x => ih (n-f x) (by have := hf x; omega)
    choose D size all using ex
    let A := univ.filter (fun x => f x ≤ n)
    refine ⟨A.biUnion (fun x => (D x).image (List.cons x)),?_,?_⟩
    · apply Nat.le_of_mul_le_mul_right _ (Nat.two_pow_pos W)
      apply le_trans (Nat.mul_le_mul_right _ card_biUnion_le)
      rw [Finset.sum_mul]
      refine le_trans ?_ (Nat.mul_le_mul_left (2^n) kraft)
      rw [Finset.mul_sum]
      refine le_trans (b := ∑ x ∈ A, 2^n * 2^(W-f x)) ?_ (sum_le_sum_of_subset (subset_univ A))
      apply sum_le_sum
      intro x hx
      have hn := (mem_filter.mp hx).2
      have hw := bound x
      exact le_trans (Nat.mul_le_mul_right _ (card_image_le.trans (size x)))
        (by rw [← pow_add, ← pow_add, show n-f x+W = n+(W-f x) by omega])
    · intro p h
      cases p with
      | nil => exact (hz h.symm).elim
      | cons x xs =>
        rw [mass_cons] at h
        exact mem_biUnion.mpr ⟨x, mem_filter.mpr ⟨mem_univ _,by omega⟩,
            mem_image.mpr ⟨xs,all x _ (by omega),rfl⟩⟩

/-- A finite dictionary for every possible row independent of the data. -/
theorem dictionary [Fintype α]
    (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : (∑ x, 2^(W - f x)) ≤ (2:ℕ)^W) (S : ℕ) :
    ∃ D : Finset (List α), D.card + 1 ≤ 2^(S+1) ∧ ∀ p, mass f p ≤ S → p ∈ D := by
  classical
  induction S with
  | zero =>
    obtain ⟨D,h,p⟩ := exact_dict hf bound kraft 0
    exact ⟨D,by simp at h; simp; omega,fun a ha => p a (by omega)⟩
  | succ S ih =>
    obtain ⟨D,h,p⟩ := ih
    obtain ⟨E,g,c⟩ := exact_dict hf bound kraft (S+1)
    refine ⟨D ∪ E,?_,fun a ha => mem_union.mpr ?_⟩
    · rw [pow_succ]; have := card_union_le D E; omega
    · exact (Nat.eq_or_lt_of_le ha).elim (fun e => Or.inr (c _ e))
        (fun e => Or.inl (p _ (Nat.le_of_lt_succ e)))

end
end Crease.Law.Relay
