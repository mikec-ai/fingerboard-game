import IncreasingGaps
import TipContact

/-!
# From increasing gaps to contact-free periodic addresses

A batch starts at B+d. Each following gap is a multiple of p, the
motif period. The mandatory addresses are B+d+jP with P=pU, 0≤j<Q.
The surrounding cell has width QP. The small binary case uses just
one gap P and needs no lower bound on U except positivity.
-/
namespace Crease.Transfer
open Reset Lattice

def mark (h : Int) (v : Bool) : Turn := ⟨h,true,v⟩
def scale (p : Int) (g : Nat) := p*(g:Int)
def advance (p : Int) (v : Bool) (x : Int) : List Nat → List Turn
  | [] => []
  | g::gs => mark (x+scale p g) v :: advance p v (x+scale p g) gs
def stops (p : Int) (v : Bool) (x : Int) (gs : List Nat) :=
  mark x v :: advance p v x gs

def batch (B d p : Int) (v : Bool) (U Q : Nat) :=
  stops p v (B+d) (if Q=2 then [U] else gaps U Q)

variable {U Q : Nat} {x p d B bound : Int} {gs : List Nat}

private theorem scale_add (p : Int) (a b : Nat) :
    scale p (a+b) = scale p a + scale p b := by
  simp [scale, Int.mul_add]

private theorem scale_lt (pos : 0 < p) {i j : Nat} (lt : i < j) :
    scale p i < scale p j :=
  Int.mul_lt_mul_of_pos_left (by omega) pos

private theorem scale_ge (pos : 0 < p) {i : Nat} (gt : 0 < i) : p ≤ scale p i := by
  have h := Int.mul_le_mul_of_nonneg_left (show (1:Int) ≤ i by omega) (show 0 ≤ p by omega)
  simpa [scale] using h

private theorem advance_strict (v : Bool) (pos : 0 < p) (prev : 0 ≤ d)
    (lower : ∀ g ∈ gs, d < scale p g) (strict : gs.Pairwise (· < ·))
    (endAt : x+scale p gs.sum < bound) :
    Sweep x d bound (advance p v x gs) ∧ Increasing x d (advance p v x gs) := by
  induction gs generalizing x d with
  | nil => exact ⟨trivial,trivial⟩
  | cons g gs ih =>
    obtain ⟨sm,tail⟩ := List.pairwise_cons.mp strict
    have lg := lower g (by simp)
    rw [List.sum_cons, scale_add] at endAt
    have rest : 0 ≤ scale p gs.sum := Int.mul_nonneg (by omega) (by omega)
    have inner : x+scale p g < bound := by omega
    have more := ih (x:=x+scale p g) (d:=scale p g) (by omega)
      (fun j m => scale_lt pos (sm j m)) tail (by omega)
    simp only [advance, Sweep, Increasing, mark, show x+scale p g-x=scale p g by omega]
    exact ⟨⟨trivial,by omega,inner,by omega,more.1⟩,by omega,more.2⟩

private theorem same_residue (v : Bool) (t : Turn) (mem : t ∈ stops p v x gs) :
    Grid x p t.h ∧ t.sense = v := by
  induction gs generalizing x with
  | nil =>
    simp [stops, advance] at mem
    subst t; exact ⟨⟨0,by simp [mark]⟩,rfl⟩
  | cons g gs ih =>
    change t ∈ mark x v :: stops p v (x+scale p g) gs at mem
    rcases List.mem_cons.mp mem with rfl|mem
    · exact ⟨⟨0,by simp [mark]⟩,rfl⟩
    · obtain ⟨⟨z,eq⟩,sense⟩ := ih mem
      exact ⟨⟨(g:Int)+z, by rw [Int.mul_add]; unfold scale at eq; omega⟩,sense⟩

private theorem stops_append {t : Turn} (front : List Nat)
    (mem : t ∈ stops p v (x+scale p front.sum) gs) :
    t ∈ stops p v x (front++gs) := by
  induction front generalizing x with
  | nil => simpa [scale] using mem
  | cons g front ih =>
    rw [List.sum_cons, scale_add, ← Int.add_assoc] at mem
    exact List.mem_cons_of_mem (mark x v) (ih mem)

theorem mandatory (v : Bool) (size : 2*Q^3 ≤ U) (j : Nat) (lt : j < Q) :
    mark (x+scale p (U*j)) v ∈ stops p v x (gaps U Q) := by
  induction Q generalizing x j with
  | zero => omega
  | succ k ih =>
    cases j with
    | zero => simp [scale, stops]
    | succ j =>
      have nz : k ≠ 0 := by omega
      have large : k+1 ≤ U/(k+1) := by
        apply (Nat.le_div_iff_mul_le (by omega : 0 < k+1)).mpr
        have enough : (k+1)*(k+1) ≤ 2*(k+1)^3 := by
          have := Nat.le_mul_of_pos_right ((k+1)*(k+1)) (show 0 < k+1 by omega)
          simp only [Nat.pow_succ, Nat.pow_zero, Nat.one_mul]
          omega
        omega
      rw [gaps, if_neg nz]
      apply stops_append
      rw [section_sum (by omega) large, Nat.mul_succ, Nat.add_comm (U*j) U, scale_add,
        ← Int.add_assoc]
      exact ih (Nat.le_trans (Nat.mul_le_mul_left 2 (Nat.pow_le_pow_left (Nat.le_succ k) 3)) size)
        _ (by omega)

private theorem stop_count (x p : Int) (v : Bool) (gs : List Nat) :
    (stops p v x gs).length = gs.length + 1 := by
  suffices ∀ y, (advance p v y gs).length = gs.length from by simp [stops, this]
  induction gs with
  | nil => simp [advance]
  | cons g gs ih => simp [advance,ih]

structure Batch (B d p : Int) (v : Bool) (U Q : Nat) (ts : List Turn) : Prop where
  ordered : Sweep B 0 (B+scale p (U*Q)) ts
  strict : Increasing B 0 ts
  residue : ∀ t ∈ ts, Grid (B+d) p t.h ∧ t.sense = v
  hits : ∀ j : Nat, j < Q → mark (B+d+scale p (U*j)) v ∈ ts
  turns : 2*ts.length ≤ Q*(Q+1)

private theorem certify (lo : 0 < d) (hi : d < p) (u : 0 < U) (q : 0 < Q)
    (v : Bool) (strict : gs.Pairwise (· < ·)) (positive : ∀ g ∈ gs, 0 < g)
    (travel : gs.sum = U*(Q-1))
    (hit : ∀ j : Nat, j < Q → mark (B+d+scale p (U*j)) v ∈ stops p v (B+d) gs)
    (len : 2*(gs.length+1) ≤ Q*(Q+1)) :
    Batch B d p v U Q (stops p v (B+d) gs) := by
  have pos : 0 < p := by omega
  have last : B+d+scale p gs.sum < B+scale p (U*Q) := by
    have bound := scale_ge pos u
    have eq : U*Q = U*(Q-1)+U := by rw [← Nat.mul_succ, show (Q-1).succ=Q by omega]
    rw [travel, eq, scale_add]
    omega
  have sup : 0 ≤ scale p gs.sum := Int.mul_nonneg (by omega) (by omega)
  have more := advance_strict v pos (by omega : 0 ≤ d)
    (fun g mem => Int.lt_of_lt_of_le hi (scale_ge pos (positive g mem))) strict last
  refine ⟨?_,?_,fun t mem => same_residue v t mem,hit,?_⟩
  · simp only [stops, Sweep, mark, show B+d-B=d by omega]
    exact ⟨trivial,by omega,by omega,by omega,more.1⟩
  · simp only [stops, Increasing, mark, show B+d-B=d by omega]
    exact ⟨lo,more.2⟩
  · rwa [stop_count]

theorem batch_correct (lo : 0 < d) (hi : d < p) (u : 0 < U) (q : 0 < Q)
    (room : Q = 2 ∨ 2*Q^3 ≤ U) (B : Int) (v : Bool) :
    Batch B d p v U Q (batch B d p v U Q) := by
  by_cases small : Q=2
  · subst Q
    rw [batch, if_pos rfl]
    apply certify lo hi u (by decide) v (by simp) (by simpa) (by simp) _ (by simp)
    intro j lt
    have : j=0 ∨ j=1 := by omega
    rcases this with rfl|rfl <;> simp [stops, advance, scale]
  · have size := room.resolve_left small
    rw [batch, if_neg small]
    obtain ⟨strict,positive⟩ := gaps_strict size
    exact certify lo hi u q v strict positive (gaps_sum size)
      (mandatory v size) (Nat.le_of_eq (gaps_count q U))

/-- Every positive dyadic number of centers admits this batch without
meeting any earlier tip on the infinite strip. -/
theorem batch_clear (lo : 0 < d) (hi : d < p) (u : 0 < U) (q : 0 < Q)
    (room : Q = 2 ∨ 2*Q^3 ≤ U) (x : Int) (v : Bool) (k : Nat) :
    let W := scale p (U*Q)
    let B := x+width W k-W
    Clear flat (swept x W 0 k (batch B d p v U Q)) := by
  let W := scale p (U*Q)
  let B := x+width W k-W
  have pos : 0 < W := Int.mul_pos (by omega)
    (by have := Nat.mul_pos u q; omega)
  have result := batch_correct lo hi u q room B v
  have good := result.ordered
  rw [show B+scale p (U*Q)=x+width W k by change B+W=_; unfold B; omega] at good
  exact (dyadic_sweep_iff pos good).mpr result.strict

#print axioms mandatory
#print axioms batch_correct
#print axioms batch_clear

end Crease.Transfer
