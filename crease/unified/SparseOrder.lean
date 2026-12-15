import Sparse

/-! Minimal conjunctions and the exact matrix criterion. Each cell is indexed
by its failed tests. Removing a coordinate forces neighboring sums to cancel. -/
namespace Crease.Transfer
open Finset
noncomputable section
open scoped Classical

variable {I R : Type*} [Fintype I]

/-- A partition of the columns into blocks indexed by all subsets of t,
with common nonzero vector sum up to the parity sign. -/
def AlternatingBlocks (A : R → I → ℝ) (t : Finset ℕ) : Prop :=
  ∃ b : I → Finset ℕ, (∀ i, b i ⊆ t) ∧ ∃ v : R → ℝ, v ≠ 0 ∧
    ∀ p ⊆ t, ∀ r, (∑ i with b i = p, A r i) = (-1:ℝ)^p.card * v r

private noncomputable def missed (P : I → ℕ → Prop) (s : Finset ℕ) (i : I) :=
  s.filter fun j => ¬P i j

private theorem split_missed (P : I → ℕ → Prop) (c : I → ℝ)
    (s p : Finset ℕ) (j : ℕ) (hj : j ∉ p) :
    (∑ i with missed P s i = insert j p, c i) + (∑ i with missed P s i = p, c i) =
    (∑ i with missed P (s.erase j) i = p, c i) := by
  classical
  have erase (i : I) : missed P (s.erase j) i = (missed P s i).erase j := by
    ext k
    simp [missed, and_assoc]
  have split := sum_filter_add_sum_filter_not
    (univ.filter fun i => missed P (s.erase j) i = p) (fun i => j ∈ missed P s i) c
  rw [filter_filter, filter_filter] at split
  refine Eq.trans (congrArg₂ (· + ·) (sum_congr (filter_congr ?_) fun _ _ => rfl)
    (sum_congr (filter_congr ?_) fun _ _ => rfl)) split
  · intro i _
    rw [erase]
    constructor
    · intro h
      rw [h]
      exact ⟨erase_insert hj, mem_insert_self ..⟩
    · rintro ⟨h,m⟩
      rw [← h, insert_erase m]
  · intro i _
    rw [erase]
    constructor
    · intro h
      rw [h]
      exact ⟨erase_eq_of_not_mem hj,hj⟩
    · rintro ⟨h,m⟩
      rwa [erase_eq_of_not_mem m] at h

/-- Minimality of a nonzero conjunction in any row forces the alternating
identity in every row, with the same partition and sign pattern. -/
theorem minimal_blocks (A : R → I → ℝ) (P : I → ℕ → Prop) (t : Finset ℕ)
    (nz : ∃ r, (∑ i with ∀ j ∈ t, P i j, A r i) ≠ 0)
    (small : ∀ s : Finset ℕ, s ⊂ t → ∀ r, (∑ i with ∀ j ∈ s, P i j, A r i) = 0) :
    AlternatingBlocks A t := by
  classical
  let v := fun r => ∑ i with ∀ j ∈ t, P i j, A r i
  obtain ⟨r,hr⟩ := nz
  refine ⟨missed P t,fun i => filter_subset _ _,v,fun h => hr (congrFun h r),?_⟩
  have cells (p s : Finset ℕ) (sub : p ⊆ s) (st : s ⊆ t) (r : R) :
      (∑ i with missed P s i = p, A r i) =
        (-1:ℝ)^p.card * (∑ i with ∀ j ∈ s, P i j, A r i) := by
    induction p using Finset.induction_on generalizing s with
    | empty =>
      simp only [card_empty, pow_zero, one_mul]
      refine sum_congr (filter_congr ?_) fun _ _ => rfl
      intro i _
      simp [missed, filter_eq_empty_iff]
    | @insert j p hj ih =>
      obtain ⟨js,ps⟩ := insert_subset_iff.mp sub
      have left := ih s ps st
      have right := ih (s.erase j) (subset_erase.mpr ⟨ps,hj⟩) ((erase_subset j s).trans st)
      have drop : s.erase j ⊂ t := by
        refine (ssubset_iff_of_subset ((erase_subset j s).trans st)).mpr ?_
        exact ⟨j,st js, not_mem_erase j s⟩
      rw [small _ drop r, mul_zero] at right
      have edge := split_missed P (A r) s p j hj
      rw [right,left] at edge
      rw [card_insert_of_not_mem hj, pow_succ]
      linarith
  exact fun p h r => cells p t h (Subset.refl t) r

variable {F : ℕ → Type*}

/-- For fixed A, exclude precisely the larger alternating partitions rather
than requiring the universal bound on the number of columns. -/
theorem order_balance (A : R → I → ℝ) (x : I → (i : ℕ) → F i) (d : ℕ)
    (limit : ∀ t : Finset ℕ, AlternatingBlocks A t → t.card ≤ d)
    (h : ∀ r, TestsVanish x (A r) univ d) : Balanced A x := by
  classical
  let detects := fun n : ℕ => ∃ (t : Finset ℕ) (a : (i : ℕ) → F i) (r : R),
    t.card = n ∧ (∑ i with ∀ j ∈ t, x i j = a j, A r i) ≠ 0
  by_contra bad
  have existsTest : ∃ n, detects n := by
    by_contra none
    apply bad
    apply sparse_balance A x (Fintype.card I) (Nat.lt_two_pow_self.trans_le
      (Nat.pow_le_pow_right (by decide) (Nat.le_succ _)))
    intro r t _ a
    by_contra ne
    exact none ⟨t.card,t,a,r,rfl,ne⟩
  obtain ⟨t,a,r,size,nz⟩ := Nat.find_spec existsTest
  have blocks : AlternatingBlocks A t := by
    apply minimal_blocks A (fun i j => x i j = a j) t ⟨r,nz⟩
    intro s sub r'
    by_contra ne
    exact Nat.find_min existsTest ((card_lt_card sub).trans_eq size) ⟨s,a,r',rfl,ne⟩
  exact nz (h r t (limit t blocks) a)

/-- Parity cancellation on a subcube that leaves coordinate j unobserved. -/
private theorem parity_sum (s t : Finset ℕ) (a : ℕ → Bool) (j : ℕ)
    (hj : j ∈ t) (hs : j ∉ s) (v : ℝ) :
    (∑ p ∈ t.powerset with ∀ k ∈ s, decide (k ∈ p) = a k, (-1:ℝ)^p.card * v) = 0 := by
  classical
  let flip := fun p : Finset ℕ => if j ∈ p then p.erase j else insert j p
  have same (p : Finset ℕ) (k : ℕ) (hk : k ∈ s) : k ∈ flip p ↔ k ∈ p := by
    have ne : k ≠ j := fun e => hs (e ▸ hk)
    by_cases jp : j ∈ p <;> simp [flip,jp,ne]
  refine sum_involution (fun p _ => flip p) ?_ ?_ ?_ ?_
  · intro p _
    change (-1:ℝ)^p.card * v + (-1:ℝ)^(flip p).card * v = 0
    by_cases jp : j ∈ p
    · have card : p.card = (p.erase j).card + 1 := by
        rw [← card_insert_of_not_mem (not_mem_erase j p), insert_erase jp]
      rw [show flip p = p.erase j from if_pos jp,card,pow_succ]
      ring
    · rw [show flip p = insert j p from if_neg jp, card_insert_of_not_mem jp,pow_succ]
      ring
  · intro p _ _ eq
    have mem := congrArg (fun u : Finset ℕ => j ∈ u) eq
    by_cases jp : j ∈ p <;> simp [flip,jp] at mem
  · intro p hp
    obtain ⟨pt,h⟩ := mem_filter.mp hp
    refine mem_filter.mpr ⟨mem_powerset.mpr ?_,?_⟩
    · change flip p ⊆ t
      by_cases jp : j ∈ p
      · rw [show flip p = p.erase j from if_pos jp]
        exact (erase_subset j p).trans (mem_powerset.mp pt)
      · rw [show flip p = insert j p from if_neg jp]
        exact insert_subset_iff.mpr ⟨hj,mem_powerset.mp pt⟩
    · intro k hk
      simpa [same p k hk] using h k hk
  · intro p _
    by_cases jp : j ∈ p <;> simp [flip,jp,insert_erase]

/-- A larger alternating partition realizes a counterexample on Boolean paths.
This is the converse for coordinate projections, without a coding assumption. -/
theorem order_obstruction (A : R → I → ℝ) (t : Finset ℕ) (d : ℕ) (lt : d < t.card)
    (blocks : AlternatingBlocks A t) :
    ∃ x : I → ℕ → Bool, (∀ r, TestsVanish (F := fun _ => Bool) x (A r) univ d) ∧
      ¬Balanced A x := by
  classical
  obtain ⟨b,inT,v,nz,mass⟩ := blocks
  let x := fun (i : I) (k : ℕ) => decide (k ∈ b i)
  refine ⟨x,?_,?_⟩
  · intro r s small a
    obtain ⟨j,hj,hs⟩ := exists_mem_not_mem_of_card_lt_card (small.trans_lt lt)
    let S := univ.filter fun i => ∀ k ∈ s, x i k = a k
    let T := t.powerset.filter fun p => ∀ k ∈ s, decide (k ∈ p) = a k
    have maps : ∀ i ∈ S, b i ∈ T :=
      fun i hi => mem_filter.mpr ⟨mem_powerset.mpr (inT i),(mem_filter.mp hi).2⟩
    refine Eq.trans (b := ∑ i ∈ S, A r i) (congrArg (fun W : Finset I => ∑ i ∈ W, A r i) ?_) ?_
    · ext i
      simp [S]
    rw [← sum_fiberwise_of_maps_to maps]
    refine Eq.trans (sum_congr rfl ?_) (parity_sum s t a j hj hs (v r))
    intro p hp
    have same : (S.filter fun i => b i = p) = univ.filter fun i => b i = p := by
      unfold S
      rw [filter_filter]
      refine filter_congr fun i _ => and_iff_right_of_imp ?_
      intro e
      unfold x
      rw [e]
      exact (mem_filter.mp hp).2
    rw [same]
    exact mass p (mem_powerset.mp (mem_filter.mp hp).1) r
  · intro bal
    apply nz
    funext r
    have eq := bal r (fun _ => false)
    have same : (univ.filter fun i => x i = fun _ => false) =
        (univ.filter fun i => b i = ∅) := by
      refine filter_congr fun i _ => ?_
      constructor
      · intro he
        apply eq_empty_iff_forall_not_mem.mpr
        intro k
        simpa [x] using congrFun he k
      · intro he
        funext k
        simp [x,he]
    rw [same, mass ∅ (empty_subset _) r] at eq
    simpa using eq

/-- Exact matrix-specific cutoff for detecting imbalance by projections.
Testing only Boolean paths already gives the necessary condition. -/
theorem order_iff (A : R → I → ℝ) (d : ℕ) :
    (∀ t : Finset ℕ, AlternatingBlocks A t → t.card ≤ d) ↔
    ∀ x : I → ℕ → Bool, (∀ r, TestsVanish (F := fun _ => Bool) x (A r) univ d) →
      Balanced A x := by
  constructor
  · intro limit x h
    exact order_balance (F := fun _ => Bool) A x d limit h
  · intro h t blocks
    by_contra! lt
    obtain ⟨x,vanish,bad⟩ := order_obstruction A t d lt blocks
    exact bad (h x vanish)

/-- The signed nonzero vector ensures no cell is empty. -/
theorem AlternatingBlocks.size {A : R → I → ℝ} {t : Finset ℕ}
    (blocks : AlternatingBlocks A t) : 2^t.card ≤ Fintype.card I := by
  classical
  obtain ⟨b,_,v,nz,mass⟩ := blocks
  have exists_row : ∃ r, v r ≠ 0 := by
    by_contra! all
    exact nz (funext all)
  obtain ⟨r,hr⟩ := exists_row
  have sub : t.powerset ⊆ univ.image b := by
    intro p hp
    have ne : (∑ i with b i = p, A r i) ≠ 0 := by
      rw [mass _ (mem_powerset.mp hp) r]
      exact mul_ne_zero (pow_ne_zero _ (by norm_num)) hr
    obtain ⟨i,hi,_⟩ := exists_ne_zero_of_sum_ne_zero ne
    exact mem_image.mpr ⟨i,mem_univ _,(mem_filter.mp hi).2⟩
  simpa using (card_le_card sub).trans card_image_le

#print axioms minimal_blocks
#print axioms order_balance
#print axioms order_obstruction
#print axioms order_iff
#print axioms AlternatingBlocks.size
end
end Crease.Transfer
