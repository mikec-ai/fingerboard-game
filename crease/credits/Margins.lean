import AvgColors

/-!
Mask both lane margins before the first batch. The statement also covers
intersecting margins and margins wider than the whole lane.
-/
namespace Crease.Credits.Colors

def initial (f : Nat → Bool) (N margin i : Nat) : Option Bool :=
  if margin ≤ i ∧ i+margin < N ∧ f i = true then some true else none

def pending (f : Nat → Bool) (N : Nat) : List Nat := (List.range N).filter f

def dropped (f : Nat → Bool) (N margin : Nat) : List Nat :=
  (pending f N).filter fun i => decide (i < margin ∨ N ≤ i+margin)

theorem initial_mem (f : Nat → Bool) (N margin i : Nat) :
    initial f N margin i = some true ↔ margin ≤ i ∧ i+margin < N ∧ f i = true := by
  simp [initial]

theorem dropped_mem (f : Nat → Bool) (N margin i : Nat) :
    i ∈ dropped f N margin ↔ i < N ∧ f i = true ∧ (i < margin ∨ N ≤ i+margin) := by
  simp [dropped, pending, and_assoc, and_comm, and_left_comm]

theorem margins (f : Nat → Bool) (N margin : Nat) :
    count (initial f N margin) N true + (dropped f N margin).length = (pending f N).length ∧
    count (initial f N margin) N true ≤ (pending f N).length ∧
    count (initial f N margin) N false = 0 ∧
    (dropped f N margin).length ≤ 2*margin ∧
    (dropped f N margin).Nodup ∧
    ∀ i, i < N → (f i = true ↔ initial f N margin i = some true ∨ i ∈ dropped f N margin) := by
  have sum : count (initial f N margin) N true + (dropped f N margin).length =
      (pending f N).length := by
    have len (p : Nat → Bool) : ((List.range N).filter p).length =
        total (List.range N) (fun x => if p x then 1 else 0) := by
      rw [← Nat.mul_one ((List.range N).filter p).length, ← tconst, tfilt]
    simp only [count, dropped, pending, List.filter_filter, len, ← tplus]
    apply tcongr
    intro i _
    by_cases inside : margin ≤ i ∧ i+margin < N
    · have neg : ¬ (i < margin ∨ N ≤ i+margin) := by omega
      cases h : f i <;> simp [initial,h,inside.1,inside.2,neg]
    have out : i < margin ∨ N ≤ i+margin := by omega
    have absent : initial f N margin i = none := if_neg (by omega)
    simp [absent,out]
  have nd : (dropped f N margin).Nodup :=
    keepDistinct (keepDistinct List.nodup_range _) _
  refine ⟨sum, by omega, ?_, ?_, nd, ?_⟩
  · unfold count
    rw [List.filter_eq_nil_iff.mpr ?_]
    · rfl
    intro i _
    unfold initial
    split <;> decide
  · let border := List.range margin ++ List.range' (N-margin) margin
    have size : border.length = 2*margin := by
      simp [border, Nat.two_mul]
    rw [← size]
    apply card_le nd
    intro i hi
    obtain ⟨lt,_,lo|hi⟩ := (dropped_mem ..).mp hi
    · exact List.mem_append_left _ (List.mem_range.mpr lo)
    exact List.mem_append_right _ (List.mem_range'.mpr
      ⟨i-(N-margin),by omega,by rw [Nat.one_mul]; omega⟩)
  intro i hi
  rw [initial_mem,dropped_mem]
  by_cases inside : margin ≤ i ∧ i+margin < N
  · cases h : f i <;> simp [hi,inside.1,inside.2]
  have out : i < margin ∨ N ≤ i+margin := by omega
  cases h : f i <;> simp [hi,out]

#print axioms initial_mem
#print axioms dropped_mem
#print axioms margins

end Crease.Credits.Colors
