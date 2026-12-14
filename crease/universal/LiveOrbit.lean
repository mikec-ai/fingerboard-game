import MixedBatch

/-!
# From a live class to a complete strict program

A live class x mod pU is advanced to a center c mod pUQ. Solve it
recursively. At the end the stride is at least n, so one last
singleton suffices. Completed orbits may overlap in space. They are
clean, so the compiler may process initial residues independently.
-/
namespace Crease.Universal
open Reset Lattice Transfer

theorem stride_product (p : Int) (U Q : Nat) :
    scale p (U*Q) = scale p U * (Q:Int) := by
  simp [scale,Int.natCast_mul,Int.mul_assoc]

theorem Round.Ready.hit {r : Round} (ok : r.Ready) {i : Int}
    (lo : 1 ≤ i) (hi : i ≤ (r.n:Int)) (wanted : Grid (r.c+r.d) r.P i) :
    Hit r.plan i := by
  obtain ⟨z,eq⟩ := wanted
  have pos : (0:Int) < r.Q := by have := ok.q; omega
  let j := (z % r.Q).toNat
  have ej : (j:Int) = z % r.Q :=
    Int.toNat_of_nonneg (Int.emod_nonneg _ (by omega))
  have lt : j < r.Q := by have := Int.emod_lt_of_pos z pos; omega
  have e : i = r.armSite (z/r.Q) j := by
    have mul := congrArg (fun x => r.P*x) (Int.ediv_add_emod z r.Q)
    dsimp only at mul
    rw [Int.mul_add, ← Int.mul_assoc] at mul
    rw [Round.armSite, Round.W, stride_product, stride_product, ej]
    unfold Round.P at *
    omega
  rw [e] at lo hi ⊢
  exact ok.positiveArm lt lo hi

structure Engine where
  p : Int
  goal : Goal
  pick : Int → Int

namespace Engine

variable (E : Engine)

structure Good : Prop where
  per : Periodic E.p E.goal
  away : ∀ x, 0 < E.pick x ∧ E.pick x < E.p
  diff : ∀ x, E.goal (x-2*E.pick x) = !E.goal x

def step (n U Q : Nat) (x : Int) : Round :=
  ⟨n,E.p,U,Q,(x-E.pick x)%scale E.p (U*Q),E.pick x,E.goal⟩

def orbit (E : Engine) (n : Nat) (U : Nat) (x : Int) : List Nat → Program
  | [] => single n E.goal ((x-1)%scale E.p U+1)
  | Q::qs =>
    let r := E.step n U Q x
    r.plan ++ orbit E n (U*Q) r.c qs

def compile (n : Nat) (qs : List Nat) :=
  (List.range E.p.toNat).flatMap (fun (r : Nat) => E.orbit n 1 (r:Int) qs)

variable {E} {n U Q : Nat} {x i : Int} {qs : List Nat}

theorem Good.positive (ok : E.Good) : 0 < E.p := by
  have := ok.away 0
  omega

theorem Good.step_ready (ok : E.Good) (n : Nat) (u : 0 < U) (q : 0 < Q)
    (room : Q = 2 ∨ 2*Q^3 ≤ U) (x : Int) :
    (E.step n U Q x).Ready := by
  let W := scale E.p (U*Q)
  let d := E.pick x
  let c := (x-d)%W
  have pos : 0 < W := Int.mul_pos ok.positive (by have := Nat.mul_pos u q; omega)
  refine ⟨(ok.away x).1,(ok.away x).2,u,q,room,Int.emod_nonneg _ (by omega),
    Int.emod_lt_of_pos _ pos,ok.per,?_⟩
  have e : c = x-d-W*((x-d)/W) := by
    have := Int.emod_add_ediv (x-d) W
    unfold c
    omega
  have G1 : Grid (x-2*d) E.p (c-d) := by
    refine ⟨-(((U*Q:Nat):Int)*((x-d)/W)),?_⟩
    rw [Int.mul_neg, ← Int.mul_assoc]
    change c-d = x-2*d + -(W*((x-d)/W))
    omega
  have G2 : Grid x E.p (c+d) := by
    refine ⟨-(((U*Q:Nat):Int)*((x-d)/W)),?_⟩
    rw [Int.mul_neg, ← Int.mul_assoc]
    change c+d = x + -(W*((x-d)/W))
    omega
  change E.goal (c-d) = !E.goal (c+d)
  rw [ok.per.agree G1, ok.per.agree G2]
  exact ok.diff _

private theorem step_grid (E : Engine) (n U Q : Nat) (x i : Int)
    (wanted : Grid x (scale E.p U) i) :
    Grid ((E.step n U Q x).c+(E.step n U Q x).d) (E.step n U Q x).P i := by
  obtain ⟨z,hi⟩ := wanted
  let W := scale E.p (U*Q)
  let f := x-E.pick x
  refine ⟨z+(Q:Int)*(f/W),?_⟩
  have e := Int.emod_add_ediv f W
  change i = f%W+E.pick x+scale E.p U*(z+(Q:Int)*(f/W))
  rw [Int.mul_add, ← Int.mul_assoc, ← stride_product]
  unfold W f at *
  omega

/-- Any list of radices may be used once its address gaps have room. -/
def Feasible : Nat → List Nat → Prop
  | _, [] => True
  | U, Q::qs => 0 < Q ∧ (Q = 2 ∨ 2*Q^3 ≤ U) ∧ Feasible (U*Q) qs

def product : List Nat → Nat
  | [] => 1
  | Q::qs => Q*product qs

def budget (n : Nat) : List Nat → Nat
  | [] => 1
  | Q::qs => Round.allowance n Q + budget n qs

structure Solves (n : Nat) (goal : Goal) (S : Region) (k : Nat) (plan : Program) : Prop where
  ok : Pass n goal clean plan
  hit : ∀ i : Int, 1 ≤ i → i ≤ (n:Int) → S i → Hit plan i
  cost : Reset.cost plan ≤ k

private theorem final_address (lo : 1 ≤ i) (hi : i ≤ (n:Int))
    {P : Int} (stop : (n:Int) ≤ P) (wanted : Grid x P i) :
    (x-1)%P+1 = i := by
  obtain ⟨z,e⟩ := wanted
  rw [show x-1 = (i-1)+P*(-z) by rw [Int.mul_neg]; omega,
      Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by omega) (by omega)]
  omega

theorem Good.orbit_solves (ok : E.Good) (u : 0 < U) (fits : Feasible U qs)
    (stop : (n:Int) ≤ scale E.p (U*(product qs))) (x : Int) :
    Solves n E.goal (Grid x (scale E.p U)) (budget n qs) (E.orbit n U x qs) := by
  induction qs generalizing U x with
  | nil =>
    rw [product, Nat.mul_one] at stop
    rw [orbit]
    refine ⟨single_pass _ _ _ _,?_,single_cost _ _ _⟩
    intro i l h wanted
    rw [final_address l h stop wanted]
    exact single_hit l h
  | cons Q qs ih =>
    obtain ⟨q,room,more⟩ := fits
    let r := E.step n U Q x
    rw [product,← Nat.mul_assoc] at stop
    have rest := ih (Nat.mul_pos u q) more stop r.c
    have one : r.Ready := ok.step_ready _ u q room _
    rw [orbit]
    refine ⟨one.safe.append rest.ok (fun i l h g => .inr (rest.hit i l h g)),?_,?_⟩
    · intro i l h wanted
      exact hit_append.mpr (.inl (one.hit l h (step_grid _ _ _ _ _ _ wanted)))
    · rw [joined_cost,budget]
      exact Nat.add_le_add one.cost_bound rest.cost

/-- Every initial residue has a clean orbit, so any order works. -/
theorem Good.complete (ok : E.Good) (fits : Feasible 1 qs)
    (stop : (n:Int) ≤ scale E.p (product qs)) :
    Legal n (E.compile n qs) ∧ ContactFree (E.compile n qs) ∧
    cost (E.compile n qs) ≤ E.p.toNat * budget n qs ∧
    ∀ u i, 1 ≤ i → i ≤ (n:Int) → play (E.compile n qs) u i = some (E.goal i) := by
  have each := ok.orbit_solves (U:=1) (qs:=qs) (n:=n) (by decide) fits
    (by rw [Nat.one_mul]; exact stop)
  have pass : Pass n E.goal clean (E.compile n qs) :=
    Pass.collect (fun (x : Nat) _ => (each x).ok)
  refine ⟨pass.legal,pass.clear,?_,?_⟩
  · have h : cost (E.compile n qs) ≤ (List.range E.p.toNat).length * budget n qs :=
      collect_cost (fun (x : Nat) _ => (each x).cost)
    simpa using h
  · intro u i l h
    apply pass.result _ u
    have pos := ok.positive
    have rem := Int.emod_nonneg i (show E.p ≠ 0 by omega)
    have small := Int.emod_lt_of_pos i pos
    let j := (i%E.p).toNat
    have mem : j ∈ List.range E.p.toNat := List.mem_range.mpr (by unfold j; omega)
    apply hit_collect mem
    apply (each j).hit i l h
    refine ⟨i/E.p,?_⟩
    simp only [scale,Int.natCast_one,Int.mul_one]
    rw [show (j:Int)=i%E.p from Int.toNat_of_nonneg rem]
    exact (Int.emod_add_ediv _ _).symm

#print axioms Round.Ready.hit
#print axioms Good.step_ready
#print axioms Good.orbit_solves
#print axioms Good.complete

end Engine
end Crease.Universal
