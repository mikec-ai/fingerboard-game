import FastLower

/-!
# Deciding a strict asymptotic saving from the motif

For a nonempty word, the finite Boolean test is equivalent to the
existence of programs of cost o((log n)^2), with quantifiers over *all*
sufficiently large n and over actual legal turns. The same test handles
any tip convention accepting the contact-free programs.
-/
namespace Crease.Universal.Fast
open Reset Transfer

variable {w : List Bool} {n m : Nat} {ps : Program}

def Accurate (w : List Bool) (n : Nat) (ps : Program) :=
  ∀ i : Int, 1 ≤ i → i ≤ (n:Int) → play ps blank i = some (request w i)

private theorem even_size (n : Nat) (a : Bool) :
    errors n (target none (some a)) blank = n/2 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    unfold errors sites at *
    rw [List.range_succ, List.map_append, List.countP_append, ih]
    simp only [List.map_singleton, List.countP_cons, List.countP_nil]
    have parity : ((n : Int)+1) % 2 = 1 ∨ ((n : Int)+1) % 2 ≠ 1 := by omega
    rcases parity with eq|ne
    · simp [missing,target,blank,eq]; omega
    · simp [missing,target,blank,ne]; omega

/-- A rejected nonempty word has one material parity with a common
request, so at least a half-strip's triangular price is compulsory. -/
theorem rejected (pos : 0<w.length) (no : ¬ accepts w)
    (large : 2^m-1 ≤ n/2) (legal : Legal n ps) (done : Accurate w n ps) :
    m*(m+1)/2 ≤ cost ps := by
  have fail : ¬ Mixed (request w) := fun h => no (accepts_iff.mpr ⟨pos,h⟩)
  obtain ⟨x,same⟩ := Classical.not_forall.mp fail
  have fixed (i : Int) (a : 1≤i) (b : i≤(n:Int)) (e : i%2=x%2) :
      play ps blank i = some (request w x) := by
    have eq : request w i = request w x := by
      apply Classical.byContradiction; intro neq
      exact same ⟨i,e,neq⟩
    rw [done i a b,eq]
  by_cases odd : x%2=1
  · exact odd_only (a:=request w x) legal (by omega)
      (fun i a b e => fixed i a b (by omega))
  · have goal : Matches n (target none (some (request w x))) (play ps blank) := by
      intro i a b v h
      unfold target at h
      split at h
      · contradiction
      · rename_i k; cases h; exact fixed i a b (by omega)
    have run := finished legal (aligned_target _ _) goal
    rw [even_size] at run
    exact Potential.at_least large run

theorem rejected_price (pos : 0<w.length) (no : ¬ accepts w)
    (large : 8≤n) (legal : Legal n ps) (done : Accurate w n ps) :
    size n * size n < 8 * cost ps := by
  let m := n.log2-1
  have lo : 3≤n.log2 := (Nat.le_log2 (by omega)).mpr large
  have cap := Nat.log2_self_le (n:=n) (by omega)
  rw [show n.log2=m+1 by unfold m; omega,Nat.pow_succ] at cap
  have tri := rejected pos no (m:=m) (by omega) legal done
  have cover : size n ≤ 2*m := by unfold size m; omega
  have bound := Nat.mul_le_mul cover cover
  rw [Nat.mul_assoc 2 m, Nat.mul_left_comm m 2] at bound
  rw [Nat.mul_succ] at tri
  have : 0<m := by unfold m; omega
  omega

def Subsquare (w : List Bool) (guard : Program → Prop) :=
  ∀ d : Nat, ∃ N : Nat, ∀ n : Nat, N ≤ n →
    ∃ ps, Legal n ps ∧ guard ps ∧ Accurate w n ps ∧ cost ps * d ≤ size n * size n

theorem criterion (pos : 0<w.length) {guard : Program → Prop}
    (allow : ∀ ps, ContactFree ps → guard ps) :
    accepts w = true ↔ Subsquare w guard := by
  constructor
  · intro yes d
    refine ⟨2^(2^(d*(w.length*64))),?_⟩
    intro n large
    have nz : 0<n := Nat.lt_of_lt_of_le (Nat.two_pow_pos _) large
    have lower := (Nat.le_log2 (by omega : n≠0)).mpr large
    have bits : d*(w.length*64) ≤ (size n).log2 := by
      apply (Nat.le_log2 (show size n ≠ 0 by unfold size; omega)).mpr
      unfold size
      omega
    obtain ⟨legal,clear,price,done⟩ := compiler yes n
    refine ⟨compile w n,legal,allow _ clear,done blank,?_⟩
    have a := Nat.le_trans (Nat.mul_le_mul_left (cost (compile w n)) bits) price
    rw [← Nat.mul_assoc,← Nat.mul_assoc w.length, Nat.mul_comm (w.length*64)] at a
    exact Nat.le_of_mul_le_mul_right a (Nat.mul_pos pos (by decide))
  · intro faster
    apply Classical.byContradiction; intro no
    obtain ⟨N,all⟩ := faster 8
    obtain ⟨ps,legal,_,done,bound⟩ := all (N+8) (by omega)
    have := rejected_price pos no (by omega) legal done
    omega

theorem strict_criterion (pos : 0<w.length) :
    accepts w = true ↔ Subsquare w ContactFree := criterion pos (fun _ h => h)

theorem loose_criterion (pos : 0<w.length) :
    accepts w = true ↔ Subsquare w (fun _ => True) := criterion pos (fun _ _ => trivial)

#print axioms rejected
#print axioms rejected_price
#print axioms criterion
#print axioms strict_criterion
#print axioms loose_criterion

end Crease.Universal.Fast
