import Carried20
import Run

/-!
Give each block value two disjoint classes of addresses. That keeps even
the most frequent value below the minority cap in each selection. There
is no need to assign a default value or optimize the order of the values.
Repainting within a class is safe. Other classes are left alone.
-/
namespace Crease.Entropy
open Credits Credits.Colors

variable {k : Nat}

private def mask (N C : Nat) (w : Nat → Word k) (b : Word k) (half : Bool)
    (i : Nat) : Option Bool :=
  if margin N C ≤ i ∧ i + margin N C < N ∧ List.ofFn (w i) = List.ofFn b ∧
      decide (N/2 ≤ i) = half then some true else none

private def pairClasses (N C : Nat) (w : Nat → Word k) (b : Word k) :=
  [(b,mask N C w b false), (b,mask N C w b true)]

private theorem mask_spec (N C : Nat) (w : Nat → Word k) (b : Word k) (half : Bool) :
    let f := mask N C w b half
    Interior f N C ∧ count f N false = 0 ∧ count f N true ≤ N - count f N true ∧
    (∀ i, i < N → (f i).isSome → w i = b) := by
  intro f
  have info (i : Nat) (h : (f i).isSome) :
      margin N C ≤ i ∧ i+margin N C < N ∧ w i = b ∧ decide (N/2 ≤ i) = half := by
    unfold f mask at h
    split at h
    · rename_i ok
      exact ⟨ok.1,ok.2.1,ofFn_injective ok.2.2.1,ok.2.2.2⟩
    · contradiction
  refine ⟨fun i _ h => ⟨(info i h).1,(info i h).2.1⟩,?_,?_,fun i _ h => (info i h).2.2.1⟩
  · unfold count
    rw [List.filter_eq_nil_iff.mpr]
    · rfl
    · intro i _
      unfold f mask
      split <;> simp
  · let ys := (List.range N).filter fun i => f i == some true
    let d := if half then N/2 else 0
    have sub (i : Nat) (h : i ∈ ys) : i ∈ List.range' d (N/2) := by
      have hit : f i = some true := eq_of_beq (List.mem_filter.mp h).2
      obtain ⟨_,inside,_,equal⟩ := info i (by simp [hit])
      have wide : 0 < margin N C := by unfold margin; omega
      apply List.mem_range'_1.mpr
      unfold d
      cases half <;> simp at equal ⊢ <;> omega
    have nd : ys.Nodup := List.nodup_range.sublist List.filter_sublist
    have bound := card_le nd sub
    rw [List.length_range'] at bound
    change ys.length ≤ N - ys.length
    omega

private theorem absent (N C : Nat) (w : Nat → Word k) (ℓ : Word k → Nat)
    (i : Nat) (ls : List (Word k)) (h : w i ∉ ls) :
    total (ls.flatMap (pairClasses N C w))
      (fun v => if v.2 i == some true then ℓ v.1 + 1 else 0) = 0 := by
  induction ls with
  | nil => simp
  | cons b ls ih =>
    have no : List.ofFn (w i) ≠ List.ofFn b := fun e => h (by simp [ofFn_injective e])
    simp only [List.flatMap_cons, pairClasses, List.cons_append, List.nil_append, tc]
    rw [ih (fun h' => h (List.mem_cons_of_mem _ h'))]
    simp [mask,no]

private theorem once (N C : Nat) (w : Nat → Word k) (ℓ : Word k → Nat)
    (i : Nat) (ls : List (Word k)) (distinct : ls.Nodup) :
    total (ls.flatMap (pairClasses N C w))
      (fun v => if v.2 i == some true then ℓ v.1 + 1 else 0) ≤ ℓ (w i) + 1 := by
  induction ls with
  | nil => simp
  | cons b ls ih =>
    obtain ⟨out,nd⟩ := List.nodup_cons.mp distinct
    simp only [List.flatMap_cons, pairClasses, List.cons_append, List.nil_append, tc]
    by_cases eq : w i = b
    · subst b
      rw [absent N C w ℓ i ls out]
      by_cases low : N/2 ≤ i <;> simp [mask,low] <;> split <;> omega
    · have no : List.ofFn (w i) ≠ List.ofFn b := fun e => eq (ofFn_injective e)
      simpa [mask,no] using ih nd

private theorem tag_price (N C : Nat) (w : Nat → Word k) (ℓ : Word k → Nat)
    (labels : List (Word k)) (distinct : labels.Nodup) :
    total (labels.flatMap (pairClasses N C w)) (fun v => count v.2 N true * (ℓ v.1 + 1)) ≤
      total (List.range N) (fun i => ℓ (w i)) + N := by
  let xs := labels.flatMap (pairClasses N C w)
  let F := fun (v : Word k × (Nat → Option Bool)) (i : Nat) =>
    if v.2 i == some true then ℓ v.1 + 1 else 0
  calc
    _ = total xs (fun v => total (List.range N) (F v)) := by
      apply tcongr
      intro v _
      exact ((tfilt (List.range N) (fun i => v.2 i == some true)
        (fun _ => ℓ v.1+1)).symm.trans (tconst _ _)).symm
    _ = total (List.range N) (fun i => total xs (fun v => F v i)) := tswap _ _ F
    _ ≤ total (List.range N) (fun i => ℓ (w i) + 1) :=
      tmono (fun i _ => once N C w ℓ i labels distinct)
    _ = _ := by rw [tplus _ _ (fun _ => 1), tconst, List.length_range, Nat.mul_one]

private theorem pair_sum (N C : Nat) (w : Nat → Word k) (f : Word k → Nat)
    (labels : List (Word k)) :
    total (labels.flatMap (pairClasses N C w)) (fun v => f v.1) = 2*total labels f := by
  induction labels with
  | nil => simp
  | cons b ls ih =>
    simp only [List.flatMap_cons, pairClasses, List.cons_append, List.nil_append, tc]
    rw [ih]
    omega

/-- Split each block value into two parts. An interior label is covered
once. It pays its code length plus a bit, and the two Kraft sums cost at
most two further bits per label. The guard labels can be omitted. -/
theorem classes (N C W : Nat) (w : Nat → Word k) (ℓ : Word k → Nat)
    (labels : List (Word k)) (distinct : labels.Nodup) (covers : ∀ b, b ∈ labels)
    (kraft : total labels (fun b => 2^(W-ℓ b)) ≤ 2^W) :
    ∃ xs : List (Word k × (Nat → Option Bool)),
      xs.length ≤ 2*labels.length ∧
      (∀ b f, (b,f) ∈ xs → Interior f N C ∧ count f N false = 0 ∧
        count f N true ≤ N - count f N true ∧
        (∀ i, i < N → (f i).isSome → w i = b)) ∧
      (∀ i, margin N C ≤ i → i + margin N C < N → ∃ b f, (b,f) ∈ xs ∧ f i = some true) ∧
      total xs (fun v => count v.2 N true * (ℓ v.1 + 1) * 2^W + N*2^(W-ℓ v.1)) ≤
        (total (List.range N) (fun i => ℓ (w i)) + 3*N)*2^W := by
  let xs := labels.flatMap (pairClasses N C w)
  refine ⟨xs,?_,?_,?_,?_⟩
  · simp [xs,List.length_flatMap,pairClasses,List.map_const',List.sum_replicate_nat,Nat.mul_comm]
  · intro b f hf
    obtain ⟨c,_,mem⟩ := List.mem_flatMap.mp hf
    simp only [pairClasses,List.mem_cons,List.not_mem_nil,or_false] at mem
    rcases mem with h|h <;> cases h
    · exact mask_spec N C w b false
    · exact mask_spec N C w b true
  · intro i lo hi
    refine ⟨w i,mask N C w (w i) (decide (N/2 ≤ i)),?_,by simp [mask,lo,hi]⟩
    apply List.mem_flatMap.mpr
    refine ⟨w i,covers _,?_⟩
    cases h : decide (N/2 ≤ i) <;> simp [pairClasses]
  · rw [tplus]
    have tagged := tag_price N C w ℓ labels distinct
    have pairs : total xs (fun v => 2^(W-ℓ v.1)) ≤ 2*2^W := by
      rw [pair_sum N C w (fun b => 2^(W-ℓ b))]
      exact Nat.mul_le_mul_left _ kraft
    calc
      _ = 2^W * total xs (fun v => count v.2 N true * (ℓ v.1 + 1)) +
              N * total xs (fun v => 2^(W-ℓ v.1)) := by
        rw [←tmul,←tmul]
        exact congrArg (· + _) (tcongr (fun v _ => Nat.mul_comm _ _))
      _ ≤ 2^W * (total (List.range N) (fun i => ℓ (w i)) + N) + N * (2*2^W) :=
        Nat.add_le_add (Nat.mul_le_mul_left _ tagged) (Nat.mul_le_mul_left _ pairs)
      _ = _ := by
        rw [Nat.mul_comm (2^W), ← Nat.mul_assoc N, ← Nat.add_mul]
        congr 1
        omega

#print axioms classes
end Crease.Entropy
