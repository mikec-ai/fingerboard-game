import Potential

/-!
# Arithmetic for successive blocks

This file is conditional. It proves no claim that a particular physical
stack, choice of layers, or unfolding operation satisfies its hypotheses.

A run may lose one unit of balance *per turn*, instead of per phase.
Pad every error count by the same P = 2^q - 1. Each phase with at most
2^q turns now satisfies both hypotheses of the old potential argument.
To remove P at the end, append a sharp abstract run from Potential.lean.
No geometric claim about this appended run is needed.
-/

namespace Crease.Blocks

/-- After i turns there have been A good writes and B bad writes.
Turn i+1 writes at most 2^i times and has at most one excess good write. -/
inductive Writes : Nat → Nat → Nat → Prop where
  | zero : Writes 0 0 0
  | step {i A B a b : Nat} (prev : Writes i A B)
      (capacity : a+b ≤ 2^i) (balance : a ≤ b+1) :
      Writes (i+1) (A+a) (B+b)

variable {k L M R A B c m q : Nat}

/-- The first turn can score once. Every subsequent turn scores
at most half the available power of two, rounded up. -/
theorem scores (w : Writes k A B) :
    A ≤ 2^(k-1) ∧ A ≤ B+k ∧ (k = 0 → A = 0) := by
  induction w with
  | zero => simp
  | @step i A B a b _ capacity balance ih =>
    cases i with
    | zero => simp at *; omega
    | succ i =>
      simp only [Nat.add_sub_cancel, Nat.pow_succ] at *
      omega

/-- At least one turn, limited progress per phase, and one possible
uncompensated gain per turn. Errors include unassigned marks. -/
structure Phase (L M k : Nat) : Prop where
  paid : 0 < k
  capacity : L-M ≤ 2^(k-1)
  covered : L-M ≤ M+k

/-- A new good write is needed for each corrected error. Every bad
write must survive to the end of the phase at a different site. -/
theorem of_writes (w : Writes k A B) (paid : 0 < k)
    (corrected : L-M ≤ A) (survive : B ≤ M) : Phase L M k := by
  obtain ⟨limit, balance, _⟩ := scores w
  exact ⟨paid, Nat.le_trans corrected limit, by omega⟩

inductive Run : Nat → Nat → Nat → Prop where
  | empty {L} : Run L L 0
  | next {L M R k c} (phase : Phase L M k) (tail : Run M R c) : Run L R (k+c)

theorem pad_phase (phase : Phase L M k) {p : Nat} (room : k ≤ p+1) :
    Potential.Phase (L+p) (M+p) k := by
  obtain ⟨paid, capacity, covered⟩ := phase
  exact ⟨paid, by omega, by omega⟩

/-- A single padding works along the whole run, including phases
that make the error count worse. The tail need only be abstract. -/
theorem pad_run (run : Run L R c) {p r t : Nat} (room : c ≤ p+1)
    (tail : Potential.Run (R+p) r t) : Potential.Run (L+p) r (c+t) := by
  induction run with
  | empty => simpa using tail
  | next phase _ ih =>
    rw [Nat.add_assoc]
    exact .next (pad_phase phase (by omega)) (ih (by omega) tail)

theorem lower (run : Run L 0 c) (start : 2^m-1 ≤ L) (budget : c ≤ 2^q) :
    m*(m+1)/2 ≤ c + q*(q+1)/2 := by
  have suffix := Potential.sharp q
  have aux : Potential.Run (0 + (2^q-1)) 0 (q*(q+1)/2) := by simpa using suffix
  have whole := pad_run run (by omega) aux
  exact Potential.at_least (by omega) whole

/-- The correction term can be chosen from the input alone. For
instance, choose q as the smallest exponent with 2^q ≥ m(m+1)/2. -/
theorem from_size (run : Run L 0 c) (start : 2^m-1 ≤ L) (sized : m*(m+1)/2 ≤ 2^q) :
    m*(m+1)/2 ≤ c + q*(q+1)/2 := by
  by_cases budget : c ≤ 2^q
  · exact lower run start budget
  · omega

-- The relaxed phase interface admits a nine-turn run from 15.
-- It would be rejected by the full-reset pairing inequality already
-- on its first phase (10 > 5+1). It is not a geometric witness.
example : Run 15 0 9 :=
  .next (M := 5) (k := 5) (c := 4) ⟨by decide, by decide, by decide⟩
    (.next (M := 1) (k := 3) (c := 1) ⟨by decide, by decide, by decide⟩
      (.next (M := 0) (k := 1) (c := 0) ⟨by decide, by decide, by decide⟩ .empty))

-- Example of the input-only guarantee with m = 32, q = 10.
example (run : Run (2^32-1) 0 c) : 473 ≤ c := by
  have bound := from_size (m := 32) (q := 10) run (Nat.le_refl _) (by decide)
  omega

#print axioms scores
#print axioms of_writes
#print axioms pad_phase
#print axioms pad_run
#print axioms lower
#print axioms from_size

end Crease.Blocks
