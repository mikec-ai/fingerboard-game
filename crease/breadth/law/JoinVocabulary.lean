import JoinCount
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
No free dictionary is assumed. Enumerate phrase values by affordable
prefixes and charge for literal construction of the resulting distinct
words. Kraft is expressed in integers using W bits of precision.
-/
namespace Crease.Law.Join
noncomputable section

def fee (price : Word → Nat) (z : Pool) := (z.map price).sum

@[simp] theorem fee_nil (price : Word → Nat) : fee price [] = 0 := rfl

@[simp] theorem fee_cons (price : Word → Nat) (w : Word) (t : Pool) :
    fee price (w::t) = price w + fee price t := by simp [fee]

def vocab (A : Finset Word) (price : Word → Nat) : Nat → Nat → Finset Word
  | 0, _ => {[]}
  | f+1, L =>
    insert [] (A.biUnion (fun w =>
       if price w ≤ L then
         (vocab A price f (L-price w)).image (fun v => w ++ v)
       else ∅))

variable {A : Finset Word} {price : Word → Nat}
variable {B W L k n : Nat} {p z : Pool} {x : Word}

theorem affordable (valid : ∀ w ∈ z, w ∈ A)
    (amount : z.length ≤ n) (cost : fee price z ≤ L) :
    z.flatten ∈ vocab A price n L := by
  induction z generalizing L n with
  | nil =>
    cases n <;> simp [vocab]
  | cons a r ih =>
    cases n with
    | zero => simp at amount
    | succ n =>
      rw [List.length_cons] at amount
      rw [fee_cons] at cost
      rw [List.flatten_cons,vocab]
      apply Finset.mem_insert_of_mem
      apply Finset.mem_biUnion.mpr
      refine ⟨a,valid a (by simp),?_⟩
      rw [if_pos (show price a ≤ L by omega)]
      exact Finset.mem_image.mpr ⟨r.flatten,
        ih (fun w h => valid w (List.mem_cons_of_mem _ h)) (by omega) (by omega),rfl⟩

theorem vocabulary_size (bounded : ∀ w ∈ A, price w ≤ W)
    (kraft : ∑ w ∈ A, 2^(W-price w) ≤ 2^W) (fuel L : Nat) :
    (vocab A price fuel L).card ≤ (fuel+1)*2^L := by
  induction fuel generalizing L with
  | zero =>
    simpa [vocab] using (Nat.one_le_pow L 2 (by decide))
  | succ f ih =>
    let branch (w : Word) : Finset Word :=
      if price w ≤ L then
        (vocab A price f (L-price w)).image (fun v => w ++ v)
      else ∅
    have estimate : ∀ w ∈ A, (branch w).card * 2^W ≤ (f+1)*2^L*2^(W-price w) := by
      intro w hw
      unfold branch
      split
      next ok =>
        have eq : 2^(L-price w)*2^W = 2^L*2^(W-price w) := by
          rw [← Nat.pow_add, ← Nat.pow_add]
          congr 1
          have := bounded w hw
          omega
        exact (Nat.mul_le_mul_right _ (Finset.card_image_le.trans (ih _))).trans
          (by rw [Nat.mul_assoc,eq,Nat.mul_assoc])
      next => simp
    have total : ∑ w ∈ A, (branch w).card ≤ (f+1)*2^L := by
      apply Nat.le_of_mul_le_mul_right _ (show 0 < 2^W by exact Nat.pow_pos (by decide))
      rw [Finset.sum_mul]
      refine (Finset.sum_le_sum estimate).trans ?_
      rw [← Finset.mul_sum]
      exact Nat.mul_le_mul_left _ kraft
    rw [vocab]
    refine (Finset.card_insert_le [] _).trans
      ((Nat.add_le_add_right (Finset.card_biUnion_le.trans total) 1).trans ?_)
    rw [Nat.succ_mul (f+1)]
    exact Nat.add_le_add_left (Nat.one_le_pow L 2 (by decide)) _

theorem parts_bound (valid : ∀ w ∈ z, w ∈ A)
    (rate : ∀ w ∈ A, 1 ≤ price w ∧ 0 < w.length ∧ w.length ≤ k ∧ L*wt w ≤ price w*B) :
    z.length ≤ fee price z ∧ z.length ≤ z.flatten.length ∧
    z.flatten.length ≤ z.length*k ∧ L*wt z.flatten ≤ fee price z*B := by
  induction z with
  | nil => simp [wt]
  | cons w r ih =>
    obtain ⟨a,b,c,d⟩ := ih (fun u h => valid u (List.mem_cons_of_mem _ h))
    obtain ⟨e,f,g,h⟩ := rate _ (valid w (by simp))
    rw [List.length_cons,List.flatten_cons,List.length_append,fee_cons,Nat.succ_mul,
        wt_append,Nat.mul_add,Nat.add_mul]
    omega

theorem Library.push (l : Library B n p) (live : x ≠ []) (small : wt x ≤ B) :
    ∃ m q, Library B m q ∧ p ⊆ q ∧ x ∈ q ∧ m ≤ n + x.length := by
  induction x with
  | nil => contradiction
  | cons w t ih =>
    by_cases ht : t = []
    · subst t
      exact ⟨_,_,l,List.Subset.refl _,l.lit w,by omega⟩
    have s : wt t ≤ B := by
      change wt ([w] ++ t) ≤ B at small
      rw [wt_append] at small
      omega
    obtain ⟨m,q,lq,sub,mem,size⟩ := ih ht s
    exact ⟨_,_,.step lq (lq.lit w) mem small,List.subset_cons_of_subset _ sub,
      List.mem_cons_self,by rw [List.length_cons]; omega⟩

theorem build_all (use : ∀ w ∈ z, w ≠ [] ∧ w.length ≤ k ∧ wt w ≤ B) :
    ∃ m p, Library B m p ∧ z ⊆ p ∧ m ≤ z.length*k := by
  induction z with
  | nil => exact ⟨0,_,.start,by simp,Nat.zero_le _⟩
  | cons w t ih =>
    obtain ⟨m,p,l,s,c⟩ := ih (fun u h => use u (List.mem_cons_of_mem _ h))
    obtain ⟨ne,b,small⟩ := use w (by simp)
    obtain ⟨n,q,u,v,o,a⟩ := l.push ne small
    refine ⟨n,q,u,?_,by rw [List.length_cons,Nat.succ_mul]; omega⟩
    intro y h
    rcases List.mem_cons.mp h with rfl|j
    · exact o
    · exact v (s j)

theorem book (bounded : ∀ w ∈ A, price w ≤ W)
    (kraft : ∑ w ∈ A, 2^(W-price w) ≤ 2^W)
    (rate : ∀ w ∈ A, 1 ≤ price w ∧ 0 < w.length ∧ w.length ≤ k ∧ L*wt w ≤ price w*B)
    (pos : 0 < L) :
    ∃ n p, Library B n p ∧ n ≤ (L+1)*2^L*(L*k) ∧
      ∀ z : Pool, z ≠ [] → (∀ w ∈ z, w ∈ A) → fee price z ≤ L → z.flatten ∈ p := by
  let V := vocab A price L L
  let Q := V.filter (fun w => w ≠ [] ∧ w.length ≤ L*k ∧ wt w ≤ B)
  obtain ⟨m,p,lib,sub,c⟩ :=
    build_all (k:=L*k) (B:=B) (z:=Q.toList)
      (fun w h => (Finset.mem_filter.mp (Finset.mem_toList.mp h)).2)
  rw [Finset.length_toList] at c
  have card : Q.card ≤ (L+1)*2^L :=
    (Finset.card_filter_le _ _).trans (vocabulary_size bounded kraft L L)
  refine ⟨m,p,lib,c.trans (Nat.mul_le_mul_right _ card),?_⟩
  intro z ne valid cost
  obtain ⟨a,b,d,e⟩ := parts_bound valid rate
  have len : z.length ≤ L := a.trans cost
  apply sub
  apply Finset.mem_toList.mpr
  refine Finset.mem_filter.mpr ⟨affordable valid len cost, ?_, d.trans (Nat.mul_le_mul_right k len), ?_⟩
  · have := List.length_pos_of_ne_nil ne
    exact List.ne_nil_of_length_pos (by omega)
  · exact Nat.le_of_mul_le_mul_left (e.trans (Nat.mul_le_mul_right _ cost)) pos

end
end Crease.Law.Join
