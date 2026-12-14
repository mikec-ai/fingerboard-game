import FastWindow

/-!
# Charge dirty writes to errors after a phase

Use bad sites as cut points solely in the counting argument. The actual
motions and resets stay unchanged. The resulting inequalities do not
require each phase to reduce errors, or any assumption about exterior
writes or old tips.
-/
namespace Crease.Universal.Window
open Reset Transfer

variable {a b : Int} {goal : Goal} {r : Nat} {xs : List Int} {ts : List Turn}

def total (goal : Goal) : Memory := fun i => some (goal i)

/-- Cut recursively at bad sites. The root of each cut is bad, so the
number of clean leaves is bounded by the number of bad sites plus one. -/
theorem dirty_window (nd : xs.Nodup) (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (all : ∀ i, a<i → i<b → i∈xs) (ts : List Turn) :
    count xs a b (marked (phase ts).ink) + 1 ≤
    (count xs a b (bad (total goal) (phase ts).ink) + 1) * bins ts.length r := by
  let p := bad (total goal) (phase ts).ink
  let q := marked (phase ts).ink
  let d := bins ts.length r
  suffices ∀ k, count xs a b p = k → count xs a b q + 1 ≤ (k+1)*d from this _ rfl
  intro k
  induction k using Nat.strongRecOn generalizing a b with
  | ind k ih =>
    intro eq
    by_cases pos : 0<k
    · have someBad : 0 < xs.countP (inside a b p) := by rw [← eq] at pos; exact pos
      obtain ⟨x,hx,e⟩ := List.countP_pos_iff.mp someBad
      simp only [inside,Bool.and_eq_true,decide_eq_true_eq] at e
      obtain ⟨⟨l,h⟩,px⟩ := e
      have one : 0 < xs.countP (center p x) :=
        List.countP_pos_iff.mpr ⟨x,hx,by simp [center,px]⟩
      rw [divide xs p l h] at eq
      have A := ih (count xs a x p) (by omega) (a:=a) (b:=x)
        (fun i u v => all i u (by omega)) rfl
      have B := ih (count xs x b p) (by omega) (a:=x) (b:=b)
        (fun i u v => all i (by omega) v) rfl
      have sum := Nat.mul_le_mul_right d
        (show count xs a x p + 1 + (count xs x b p + 1) ≤ k+1 by omega)
      rw [Nat.add_mul] at sum
      have := divide_le nd q l h
      omega
    · have zero : xs.countP (inside a b p) = 0 := eq.trans (by omega)
      have ok : clean goal (phase ts).ink a b := by
        intro i u v s mark
        have hi := List.countP_eq_zero.mp zero i (all i u v)
        simp [inside,p,bad,total,u,v,mark] at hi
        exact hi.symm
      rw [show k=0 by omega,Nat.one_mul]
      exact clean_window nd rep hr ok

private theorem entire (n : Nat) (p : Int → Bool) :
    count (sites n) 0 ((n:Int)+1) p = (sites n).countP p := by
  apply List.countP_congr
  intro i m
  have := mem_sites.mp m
  simp [inside,show 0<i by omega,show i<(n:Int)+1 by omega]

theorem phase_score (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (n : Nat) (ts : List Turn) :
    (sites n).countP (good (total goal) (phase ts).ink) +
      (sites n).countP (bad (total goal) (phase ts).ink) + 1 ≤
    ((sites n).countP (bad (total goal) (phase ts).ink) + 1) * bins ts.length r := by
  have bound := dirty_window (a:=0) (b:=(n:Int)+1) (sites_unique n) rep hr
    (fun i l h => mem_sites.mpr (by omega)) ts
  rw [entire,entire] at bound
  rw [split_score]
  simpa [marked,total] using bound

theorem phase_bounds (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (n : Nat) (ts : List Turn) (old : Memory) :
    let L := errors n (total goal) old
    let M := errors n (total goal) (overlay (phase ts).ink old)
    L + 1 ≤ (M+1) * (ts.length+1)^r ∧ L - M < 2^ts.length := by
  let G := total goal
  let u := (phase ts).ink
  let A := (sites n).countP (good G u)
  let B := (sites n).countP (bad G u)
  let M := errors n G (overlay u old)
  let K := (ts.length+1)^r
  obtain ⟨gain,loss⟩ := changes n G u old
  have score : A+B+1 ≤ (B+1)*K :=
    Nat.le_trans (phase_score rep hr n ts) (Nat.mul_le_mul_left _ (bins_le _ _))
  constructor
  · have eq : (M+1)*K = (B+1)*K + (M-B)*K := by
      rw [← Nat.add_mul, show B+1+(M-B)=M+1 by unfold B M; omega]
    have le := Nat.le_mul_of_pos_right (M-B) (show 0<K from Nat.pow_pos (by omega))
    change errors n G old + 1 ≤ (M+1)*K
    rw [eq]
    unfold A B M at *
    omega
  · have cap := capacity (sites_unique n) ts
    have split := split_score (sites n) G u
    simp only [G,u,total,Option.isSome_some,Bool.true_and] at split
    change errors n G old - errors n G (overlay u old) < 2^ts.length
    change (sites n).countP (good G u) + (sites n).countP (bad G u) = _ at split
    omega

#print axioms dirty_window
#print axioms phase_score
#print axioms phase_bounds

end Crease.Universal.Window
