import MatrixBalance
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Ring

/-! A row cannot hide a nonzero path weight from all tests of d coordinates
unless at least 2^(d+1) positions are present. Tests need not be adaptive. -/
namespace Crease.Transfer
open Finset
noncomputable section
variable {I : Type*} {F : ℕ → Type*}
open scoped Classical

private theorem split_weight (s : Finset I) (c : I → ℝ) (x : I → (i : ℕ) → F i)
    (v : (i : ℕ) → F i) (zero : ∑ i ∈ s, c i = 0)
    (nz : (∑ i ∈ s with x i = v, c i) ≠ 0) :
    ∃ w, w ≠ v ∧ (∑ i ∈ s with x i = w, c i) ≠ 0 := by
  classical
  by_contra! only
  have cover : Set.MapsTo x (↑s) (↑(insert v (s.image x))) :=
    fun _ hi => mem_insert_of_mem (mem_image_of_mem x hi)
  rw [← sum_fiberwise_of_maps_to cover, sum_eq_single v] at zero
  · exact nz zero
  · exact fun w _ ne => only w ne
  · simp

/-- A cylinder asks for agreement on a given collection of coordinates.
Only the positions indexed by s enter its signed weight. -/
def TestsVanish (x : I → (i : ℕ) → F i) (c : I → ℝ) (s : Finset I) (d : ℕ) : Prop := by
  classical
  exact ∀ t : Finset ℕ, t.card ≤ d → ∀ a : (i : ℕ) → F i,
    (∑ p ∈ s with ∀ j ∈ t, x p j = a j, c p) = 0

private theorem after_test {x : I → (i : ℕ) → F i} {c : I → ℝ} {s : Finset I} {d : ℕ}
    (h : TestsVanish x c s (d+1)) (i : ℕ) (w : (j : ℕ) → F j) :
    TestsVanish x c (s.filter fun p => x p i = w i) d := by
  classical
  intro t ht a
  by_cases clash : i ∈ t ∧ w i ≠ a i
  · apply sum_eq_zero
    intro p hp
    obtain ⟨hp,agree⟩ := mem_filter.mp hp
    exact (clash.2 ((mem_filter.mp hp).2.symm.trans (agree _ clash.1))).elim
  · let b := Function.update a i (w i)
    have onT (j) (hj : j ∈ t) : b j = a j := by
      by_cases e : j = i
      · subst j
        simpa [b] using (not_not.mp (fun bad => clash ⟨hj,bad⟩) : w i = a i)
      · exact Function.update_of_ne e _ _
    have eq := h (insert i t) ((card_insert_le i t).trans (Nat.add_le_add_right ht 1)) b
    rw [filter_filter]
    refine Eq.trans (sum_congr (filter_congr ?_) fun _ _ => rfl) eq
    intro p _
    simp only [forall_mem_insert]
    rw [show b i = w i from Function.update_self ..]
    exact and_congr_right fun _ =>
      forall_congr' fun j => forall_congr' fun hj => by rw [onT j hj]

theorem support_lower (x : I → (i : ℕ) → F i) (c : I → ℝ) (d : ℕ)
    (s : Finset I) (h : TestsVanish x c s d) (v : (i : ℕ) → F i)
    (nz : (∑ i ∈ s with x i = v, c i) ≠ 0) : 2^(d+1) ≤ s.card := by
  classical
  induction d generalizing s v with
  | zero =>
    have zero : ∑ i ∈ s, c i = 0 := by simpa using h ∅ (by simp) v
    obtain ⟨w,ne,other⟩ := split_weight s c x v zero nz
    obtain ⟨p,hp,_⟩ := exists_ne_zero_of_sum_ne_zero nz
    obtain ⟨q,hq,_⟩ := exists_ne_zero_of_sum_ne_zero other
    obtain ⟨p_in,rfl⟩ := mem_filter.mp hp
    obtain ⟨q_in,rfl⟩ := mem_filter.mp hq
    exact one_lt_card.mpr ⟨q,q_in,p,p_in,fun e => ne (congrArg x e)⟩
  | succ d ih =>
    have zero : ∑ i ∈ s, c i = 0 := by simpa using h ∅ (by simp) v
    obtain ⟨w,ne,other⟩ := split_weight s c x v zero nz
    obtain ⟨i,sep⟩ := not_forall.mp (fun h => ne (funext h))
    let piece := fun a : (j : ℕ) → F j => s.filter fun p => x p i = a i
    have half (a : (j : ℕ) → F j) (ha : (∑ p ∈ s with x p = a, c p) ≠ 0) :
        2^(d+1) ≤ (piece a).card := by
      apply ih (piece a) (after_test h i a) a
      unfold piece
      rw [filter_filter]
      have eq : (s.filter fun p => x p i = a i ∧ x p = a) = (s.filter fun p => x p = a) := by
        exact filter_congr fun _ _ => and_iff_right_of_imp (fun e => congrFun e i)
      rw [eq]
      exact ha
    have disj : Disjoint (piece w) (piece v) :=
      disjoint_left.mpr fun _ hw hv => sep ((mem_filter.mp hw).2.symm.trans (mem_filter.mp hv).2)
    rw [pow_succ, mul_two]
    refine (Nat.add_le_add (half w other) (half v nz)).trans ?_
    rw [← card_union_of_disjoint disj]
    exact card_le_card (union_subset (filter_subset _ _) (filter_subset _ _))

/-- One bit depending on at most d older indices suffices at each
stage, provided the schedule eventually tests each such cylinder. -/
theorem sparse_balance {R : Type*} [Fintype I] (A : R → I → ℝ)
    (x : I → (i : ℕ) → F i) (d : ℕ) (size : Fintype.card I < 2^(d+1))
    (h : ∀ r, TestsVanish x (A r) univ d) : Balanced A x := by
  classical
  intro r v
  by_contra nz
  exact (Nat.not_le.mpr size) (by simpa using support_lower x (A r) d univ (h r) v nz)

#print axioms sparse_balance
end
end Crease.Transfer
