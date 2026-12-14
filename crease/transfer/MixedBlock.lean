import FillerSweep

/-!
# Signed contract for a periodic batch

The two opposite residues of a motif give the signs on the two arms.
All auxiliary addresses are harmless because they stay in the same
residues. The only possible wrong writes belong to the center grid,
which is passed on to the next round.
-/
namespace Crease.Transfer
open Reset Lattice

variable {B d p x : Int} {U Q k n : Nat} {v : Bool} {ts : List Turn}

def Periodic (p : Int) (goal : Int → Bool) :=
  ∀ i z : Int, goal (i+p*z) = goal i

theorem Periodic.agree {goal : Int → Bool} (rep : Periodic p goal)
    {i j : Int} (grid : Grid i p j) : goal j = goal i := by
  obtain ⟨z,rfl⟩ := grid
  exact rep _ _

private theorem residue_arms {i : Int} {t : Turn} (ok : Grid (B+d) p t.h) (m : Nat) :
    (Class B (scale p m) (t.h-B) i → Grid (B+d) p i) ∧
    (Class B (scale p m) (-(t.h-B)) i → Grid (B-d) p i) := by
  obtain ⟨a,ea⟩ := ok
  constructor
  · rintro ⟨z,ez⟩
    refine ⟨a+(m:Int)*z+(m:Int)*z, ?_⟩
    unfold scale at ez
    rw [Int.mul_assoc] at ez
    simp only [Int.mul_add]
    omega
  · rintro ⟨z,ez⟩
    refine ⟨(m:Int)*z+(m:Int)*z-a, ?_⟩
    unfold scale at ez
    rw [Int.mul_assoc] at ez
    simp only [Int.mul_sub, Int.mul_add]
    omega

structure MixedBlock (n : Nat) (x d p : Int) (U Q k : Nat)
    (goal : Int → Bool) (ts : List Turn) : Prop where
  legal : Allowed n ts
  clear : Clear flat ts
  cost : 2*ts.length ≤ 2*(k+1) + Q*(Q+1)
  safe : ∀ i s, (phase ts).ink i = some s →
    Grid (x+width (scale p (U*Q)) k-scale p (U*Q)) (scale p (U*Q)) i ∨ s = goal i
  covered : ∀ (j : Nat), j < Q → ∀ i : Int,
    x-width (scale p (U*Q)) k ≤ i → i ≤ x+width (scale p (U*Q)) k →
    Class (x+width (scale p (U*Q)) k-scale p (U*Q)) (scale p (U*Q))
      (d+scale p (U*j)) i → (phase ts).ink i = some (goal i)

theorem Batch.certify {goal : Int → Bool} (h : Batch B d p v U Q ts)
    (axis : B = x+width (scale p (U*Q)) k-scale p (U*Q))
    (pos : 0 < scale p (U*Q))
    (left : width (scale p (U*Q)) k ≤ x)
    (right : x+width (scale p (U*Q)) k ≤ (n:Int)+1)
    (rep : Periodic p goal) (plus : goal (B+d) = v) (minus : goal (B-d) = !v) :
    MixedBlock n x d p U Q k goal (swept x (scale p (U*Q)) 0 k ts) := by
  let W := scale p (U*Q)
  have baseEq : base x W 0 k = B := by simp [base, radius, W, axis]
  have good : Admissible x W 0 k ts := by rw [Admissible,baseEq]; exact h.ordered
  have rad : radius W 0 k = width W k := by simp [radius]
  have nonneg : (0:Int) ≤ 2^k := by
    have l := width_pos 1 k (by decide)
    simp [width] at l
    omega
  constructor
  · exact sweep_allowed good pos (by decide) (by rwa [rad]) (by rwa [rad])
  · have ok := h.ordered
    rw [axis, Int.sub_add_cancel] at ok
    exact (dyadic_sweep_iff pos ok).mpr (axis ▸ h.strict)
  · have len := h.turns
    rw [sweep_length, if_pos rfl]
    omega
  · intro i s ink
    rw [← axis]
    have result := sweep_support (i:=i) good (by rw [ink]; simp)
    rw [baseEq, ink] at result
    rcases result with grid|⟨t,mem,classes⟩
    · exact .inl grid
    have r := h.residue t mem
    have arms := residue_arms (i:=i) r.1 (U*Q)
    right
    rcases classes with ⟨cls,eq⟩|⟨cls,eq⟩
    · rw [rep.agree (arms.1 cls),plus,← r.2]
      exact Option.some.inj eq
    · rw [rep.agree (arms.2 cls),minus,← r.2]
      exact Option.some.inj eq
  · intro j lt i l r cls
    rw [← axis] at cls
    have mem := h.hits j lt
    have inside : x-radius W 0 k ≤ i ∧ i ≤ x+radius W 0 k := by rw [rad]; exact ⟨l,r⟩
    have hit := (sweep_covers good (by decide) nonneg inside mem).1
    have offset : (mark (B+d+scale p (U*j)) v).h-B = d+scale p (U*j) := by
      simp only [mark]; omega
    have arms := (residue_arms (i:=i) (h.residue _ mem).1 (U*Q)).1
    rw [baseEq,offset] at hit
    rw [offset] at arms
    rw [rep.agree (arms cls),plus]
    exact hit cls

/-- All required positive arms of a legal block are correct even at the
extreme centers. Here z counts centers right to left from the last one. -/
theorem MixedBlock.arm {goal : Int → Bool} (h : MixedBlock n x d p U Q k goal ts)
    (lo : 0 < d) (hi : d < p) (u : 0 < U)
    (j : Nat) (lt : j < Q) (z : Int) (zl : 0 ≤ z) (zh : z < 2^k) :
    let W := scale p (U*Q)
    let B := x+width W k-W
    let i := B-2*(W*z)+d+scale p (U*j)
    (phase ts).ink i = some (goal i) := by
  let W := scale p (U*Q)
  have pos : 0 < W := Int.mul_pos (by omega) (by have := Nat.mul_pos u (show 0 < Q by omega); omega)
  have d0 : 0 ≤ scale p (U*j) := Int.mul_nonneg (by omega) (by omega)
  have dh : d + scale p (U*j) < W := by
    have le : U*j+1 ≤ U*Q := Nat.mul_lt_mul_of_pos_left lt u
    have up := Int.mul_le_mul_of_nonneg_left
      (show ((U*j:Nat):Int)+1 ≤ ((U*Q:Nat):Int) by omega) (show 0 ≤ p by omega)
    rw [Int.mul_add, Int.mul_one] at up
    unfold W scale
    omega
  have step := Int.mul_nonneg (show 0 ≤ W by omega) zl
  have bound := Int.mul_le_mul_of_nonneg_left
    (show z ≤ (2:Int)^k-1 by omega) (show 0 ≤ W by omega)
  rw [Int.mul_sub,Int.mul_one] at bound
  dsimp only
  apply h.covered j lt
  · unfold width
    unfold W at *
    omega
  · unfold W at *
    omega
  · exact ⟨-z, by rw [Int.mul_neg]; omega⟩

/-- Generate the sweep and obtain exterior legality, contact freedom,
the turn bound, exact signed coverage, and confinement of every
possible error to one residue modulo the new width. -/
theorem mixed_block {goal : Int → Bool} (lo : 0 < d) (hi : d < p) (u : 0 < U)
    (q : 0 < Q) (room : Q = 2 ∨ 2*Q^3 ≤ U)
    (axis : B = x+width (scale p (U*Q)) k-scale p (U*Q))
    (left : width (scale p (U*Q)) k ≤ x)
    (right : x+width (scale p (U*Q)) k ≤ (n:Int)+1)
    (rep : Periodic p goal) (opposite : goal (B-d) = !goal (B+d)) :
    MixedBlock n x d p U Q k goal
      (swept x (scale p (U*Q)) 0 k (batch B d p (goal (B+d)) U Q)) := by
  have pos : 0 < scale p (U*Q) :=
    Int.mul_pos (by omega) (by have := Nat.mul_pos u q; omega)
  exact (batch_correct lo hi u q room B _).certify axis pos left right rep rfl opposite

#print axioms Batch.certify
#print axioms MixedBlock.arm
#print axioms mixed_block

end Crease.Transfer
