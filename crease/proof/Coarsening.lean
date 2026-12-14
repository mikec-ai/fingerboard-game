import Std

/-!
A mark observes one independently chosen root bit, possibly inverted.
Inclusion of all observable sign words is equivalent to signed refinement.
No geometry or finiteness of the mark type is needed for the equivalence.
-/
namespace Crease.Block

abbrev Partition (α : Type) := α → Nat × Bool

variable {α : Type} {A B : Partition α}

def observe (A : Partition α) (u : Nat → Bool) (i : α) : Bool :=
  u (A i).1 ^^ (A i).2

def Included (A B : Partition α) : Prop :=
  ∀ u, ∃ v, ∀ i, observe A u i = observe B v i

def Coarser (A B : Partition α) : Prop :=
  ∀ i j, (B i).1 = (B j).1 →
    (A i).1 = (A j).1 ∧ ((A i).2 ^^ (A j).2) = ((B i).2 ^^ (B j).2)

private theorem cancel (x y z : Bool) : ((x ^^ y) ^^ (x ^^ z)) = (y ^^ z) := by
  cases x <;> cases y <;> cases z <;> rfl

-- The constant observation fixes the relative polarity. Flipping only
-- the root at i then separates the marks if their roots were distinct.
theorem coarsening (inc : Included A B) : Coarser A B := by
  intro i j same
  have fixed (u : Nat → Bool) :
      (observe A u i ^^ observe A u j) = ((B i).2 ^^ (B j).2) := by
    obtain ⟨v, eq⟩ := inc u
    rw [eq i, eq j]
    unfold observe
    rw [same, cancel]
  have phase := fixed (fun _ => false)
  simp only [observe, Bool.false_xor] at phase
  refine ⟨?_, phase⟩
  apply Decidable.byContradiction
  intro diff
  have flip := fixed (fun r => decide ((A i).1 = r))
  rw [← phase] at flip
  simp [observe, diff] at flip

-- On a B block, a compatible word prescribes the same bit at every
-- occurrence. Unused root numbers can be filled arbitrarily.
theorem included_iff : Included A B ↔ Coarser A B := by
  refine ⟨coarsening, ?_⟩
  intro refines u
  classical
  have pick (r : Nat) :
      ∃ b, ∀ i, (B i).1 = r → observe A u i = (b ^^ (B i).2) := by
    by_cases used : ∃ j, (B j).1 = r
    · obtain ⟨j, hj⟩ := used
      refine ⟨observe A u j ^^ (B j).2, ?_⟩
      intro i hi
      obtain ⟨root, phase⟩ := refines j i (hj.trans hi.symm)
      unfold observe
      rw [root]
      have flip (x y z a b : Bool) (e : (y ^^ z) = (a ^^ b)) :
          (x ^^ z) = (x ^^ y ^^ a ^^ b) := by
        rw [Bool.xor_assoc (x ^^ y) a b, ← e, ← Bool.xor_assoc, Bool.xor_assoc x y y, Bool.xor_self, Bool.xor_false]
      exact flip _ _ _ _ _ phase
    · exact ⟨false, fun i hi => False.elim (used ⟨i,hi⟩)⟩
  exact ⟨fun r => (pick r).choose, fun i => (pick (B i).1).choose_spec i rfl⟩

-- Select whole blocks by naming representative marks. Each mark's weight
-- is counted once even if several representatives select the same block.
def covered (A : Partition α) (weight : α → Nat) (picks : List α) : List α → Nat
  | [] => 0
  | j :: js =>
    let hit := picks.any (fun i => (A j).1 == (A i).1)
    (if hit then weight j else 0) + covered A weight picks js

theorem covered_le (inc : Included A B) (weight : α → Nat) (picks marks : List α) :
    covered B weight picks marks ≤ covered A weight picks marks := by
  induction marks with
  | nil => exact Nat.le_refl _
  | cons j js ih =>
    simp only [covered, List.any_eq_true, beq_iff_eq]
    apply Nat.add_le_add _ ih
    split
    · rename_i hit
      obtain ⟨i, mem, eq⟩ := hit
      rw [if_pos ⟨i, mem, (coarsening inc j i eq).1⟩]
      exact Nat.le_refl _
    · exact Nat.zero_le _

def peak (A : Partition α) (weight : α → Nat) (marks : List α) : Nat :=
  marks.foldr (fun i p => max (covered A weight [i] marks) p) 0

theorem peak_le (inc : Included A B) (weight : α → Nat) (marks : List α) :
    peak B weight marks ≤ peak A weight marks := by
  unfold peak
  suffices ∀ is : List α, is.foldr (fun i p => max (covered B weight [i] marks) p) 0 ≤
      is.foldr (fun i p => max (covered A weight [i] marks) p) 0 from this marks
  intro is
  induction is with
  | nil => exact Nat.le_refl _
  | cons i is ih =>
    simp only [List.foldr_cons]
    have := covered_le inc weight [i] marks
    omega

#print axioms included_iff
#print axioms peak_le
end Crease.Block
