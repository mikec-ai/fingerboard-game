import Progressions
import FiniteParity

/-!
# Periodic targets from a uniform constructor

A word of period 2b uses b independent local strips. The odd and
even sites on strip r request motif entries r and r+b respectively.
The implementation scales each local plan by b after recoloring it,
which matters when b is even. Every residue is measured from site 1.
-/
namespace Crease.Transfer
open Reset Finite

theorem convert_clear (odd even : Bool) (ts : List Turn) :
    Clear flat (ts.map (changeSense odd even)) ↔ Clear flat ts := by
  suffices ∀ xs, Clear (phase (xs.map (changeSense odd even))) (ts.map (changeSense odd even)) ↔
      Clear (phase xs) ts from this []
  induction ts with
  | nil => simp [Clear]
  | cons t ts ih =>
    intro xs
    have next := ih (xs ++ [t])
    simp only [List.map_append, List.map_singleton, phase, List.foldl_append,
      List.foldl_cons, List.foldl_nil] at next
    rw [List.map_cons, Clear, Clear]
    apply and_congr _ next
    rw [sense_phase]
    simp [repaint, recolor, changeSense]

theorem convert_contact (odd even : Bool) (plan : Program) :
    ContactFree (convert odd even plan) ↔ ContactFree plan := by
  simp [ContactFree, convert, convert_clear]

structure UniformPlan (n : Nat) (plan : Program) : Prop where
  legal : Legal n plan
  clear : ContactFree plan
  done : Matches n (target (some true) (some true)) (play plan blank)

def motif (b : Nat) (w : Int → Bool) (i : Int) := w ((i-1) % (2*(b:Int)))

def count (N b r : Nat) : Nat := (((N:Int)-1-r)/b + 1).toNat

def localStrip (N b : Nat) (w : Int → Bool) (make : Nat → Program) (r : Nat) : Progression :=
  ⟨(r:Int)+1-b, b, count N b r,
    convert (w r) (w ((r:Int)+b)) (make (count N b r))⟩

def strips (N b : Nat) (w : Int → Bool) (make : Nat → Program) :=
  (List.range (min N b)).map (localStrip N b w make)

variable {N b r : Nat} {w : Int → Bool} {make : Nat → Program}

private theorem index_eq (N b r : Nat) (w : Int → Bool) (make : Nat → Program) (j : Int) :
    (localStrip N b w make r).index j = (r:Int)+1+b*(j-1) := by
  simp only [Progression.index, embed, localStrip, Int.mul_sub, Int.mul_one]
  omega

private theorem local_goal (lt : r < b) (j : Int) :
    motif b w ((r:Int)+1+b*(j-1)) = tint (w r) (w ((r:Int)+b)) j := by
  have E := Int.ediv_add_emod (j-1) 2
  unfold motif tint
  split
  · have even : j-1 = 2*((j-1)/2) := by omega
    have eq : (r:Int)+1+b*(j-1)-1 = (r:Int)+(2*(b:Int))*((j-1)/2) := by
      have h := congrArg (fun t : Int => (b:Int)*t) even
      dsimp at h
      rw [Int.mul_left_comm (b:Int) 2] at h
      rw [Int.mul_assoc]
      omega
    rw [eq, Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by omega) (by omega)]
  · have odd : j-1 = 2*((j-1)/2)+1 := by omega
    have eq : (r:Int)+1+b*(j-1)-1 = ((r:Int)+b)+(2*(b:Int))*((j-1)/2) := by
      have h := congrArg (fun t : Int => (b:Int)*t) odd
      dsimp at h
      rw [Int.mul_add, Int.mul_one, Int.mul_left_comm (b:Int) 2] at h
      rw [Int.mul_assoc]
      omega
    rw [eq, Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by omega) (by omega)]

private theorem count_eq (lt : r < min N b) :
    (count N b r : Int) = ((N:Int)-1-r)/b+1 := by
  have := Int.ediv_nonneg (show 0 ≤ (N:Int)-1-r by omega) (show 0 ≤ (b:Int) by omega)
  exact Int.toNat_of_nonneg (by omega)

theorem local_ready (lt : r < min N b) (ok : UniformPlan (count N b r) (make (count N b r))) :
    Ready N (motif b w) (localStrip N b w make r) := by
  constructor
  · exact (show (0:Int) < b by omega)
  · rw [index_eq]; simp; omega
  · rw [index_eq]
    change (r:Int)+1+b*((count N b r:Int)-1) ≤ N
    rw [count_eq lt, Int.add_sub_cancel]
    have e := Int.ediv_add_emod ((N:Int)-1-r) b
    have e' := Int.emod_nonneg ((N:Int)-1-r) (show (b:Int) ≠ 0 by omega)
    omega
  · exact legal_convert _ _ ok.legal
  · exact (convert_contact _ _ _).mpr ok.clear
  · intro j lo hi
    have done := (infinite_targets (w r) (w ((r:Int)+b)) _ _).mpr ok.done
    apply done j lo hi
    rw [index_eq, local_goal (by omega)]
    unfold target tint
    split <;> rfl

theorem strips_cover (pos : 0 < b) (i : Int) (lo : 1 ≤ i) (hi : i ≤ (N:Int)) :
    Covered (strips N b w make) i := by
  let r := ((i-1)%b).toNat
  let j := (i-1)/b+1
  have bp : (0:Int) < b := by omega
  have rem := Int.emod_nonneg (i-1) (show (b:Int) ≠ 0 by omega)
  have small := Int.emod_lt_of_pos (i-1) bp
  have rr : (r:Int) = (i-1)%b := Int.toNat_of_nonneg rem
  have q := Int.ediv_nonneg (show 0 ≤ i-1 by omega) (show 0 ≤ (b:Int) by omega)
  have prod := Int.mul_nonneg (show 0 ≤ (b:Int) by omega) q
  have sum := Int.ediv_add_emod (i-1) b
  have lt : r < min N b := by omega
  refine ⟨localStrip N b w make r, List.mem_map.mpr ⟨r, List.mem_range.mpr lt,rfl⟩,
    j, by unfold j; omega, ?_, ?_⟩
  · change j ≤ (count N b r : Int)
    rw [count_eq lt]
    have bound : (i-1)/(b:Int) ≤ ((N:Int)-1-r)/b := by
      rw [Int.le_ediv_iff_mul_le bp, Int.mul_comm]
      omega
    unfold j; omega
  · rw [index_eq]
    unfold j; rw [Int.add_sub_cancel]
    omega

def periodic (N b : Nat) (w : Int → Bool) (make : Nat → Program) : Program :=
  combine (strips N b w make)

/-- At most b input programs, one for each occupied residue modulo b.
Odd motif lengths are handled by repeating the motif twice. -/
theorem periodic_correct (pos : 0 < b)
    (ok : ∀ r, r < min N b → UniformPlan (count N b r) (make (count N b r))) :
    Legal N (periodic N b w make) ∧ ContactFree (periodic N b w make) ∧
    cost (periodic N b w make) =
      ((List.range (min N b)).map (fun r => cost (make (count N b r)))).sum ∧
    ∀ u i, 1 ≤ i → i ≤ (N:Int) → play (periodic N b w make) u i = some (motif b w i) := by
  have ready : ∀ s ∈ strips N b w make, Ready N (motif b w) s := by
    intro s mem
    obtain ⟨r,h,rfl⟩ := List.mem_map.mp mem
    exact local_ready (List.mem_range.mp h) (ok r (List.mem_range.mp h))
  obtain ⟨legal,clear,price,done⟩ := assemble ready (strips_cover pos)
  refine ⟨legal,clear,?_,done⟩
  unfold periodic
  rw [price]
  simp [strips, localStrip, Function.comp_def, convert_cost]

#print axioms convert_contact
#print axioms local_ready
#print axioms strips_cover
#print axioms periodic_correct

end Crease.Transfer
