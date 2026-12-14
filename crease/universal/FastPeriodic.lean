import FastPrice

/-!
# Checked compiler for the fast branch of the periodic classification

Input is a *finite* motif starting at material site one. A decidable
test recognizes exactly the nonempty motifs for which each material
parity sees both signs in the infinite repetition. No partner,
block, schedule, terminal or correctness oracle is supplied by callers.
-/
namespace Crease.Universal.Fast
open Reset Transfer Engine

/-- An infinite periodic word is mixed if every position has an
opposite request on the same parity. -/
def Mixed (goal : Goal) := ∀ x : Int, ∃ y : Int, y%2=x%2 ∧ goal y ≠ goal x

def request (w : List Bool) (i : Int) :=
  (w[((i-1)%w.length).toNat]?).getD false

def opposite (w : List Bool) (x : Int) (d : Nat) :=
  decide (request w (x-2*(d:Int)) ≠ request w x)

def findGap (w : List Bool) (x : Int) :=
  (List.range w.length).find? (opposite w x)

def accepts (w : List Bool) :=
  !w.isEmpty && (List.range w.length).all (fun x => (findGap w x).isSome)

def engine (w : List Bool) : Engine :=
  ⟨w.length,request w,fun x => ((findGap w x).getD 0 : Nat)⟩

def compile (w : List Bool) (n : Nat) := (engine w).compile n (schedule n)

variable {w : List Bool}

theorem periodic (w : List Bool) : Periodic w.length (request w) := by
  intro i z
  unfold request
  rw [show i+w.length*z-1 = (i-1)+w.length*z by omega,Int.add_mul_emod_self_left]

private theorem gap_of_mixed (pos : 0 < w.length) (mixed : Mixed (request w)) (x : Int) :
    (findGap w x).isSome := by
  obtain ⟨y,par,diff⟩ := mixed x
  let a := (x-y)/2
  let p := (w.length:Int)
  let d := (a%p).toNat
  have pp : 0 < p := by unfold p; omega
  have r := Int.emod_lt_of_pos a pp
  have rem : (d:Int) = a%p := Int.toNat_of_nonneg (Int.emod_nonneg _ (by omega))
  have mem : d ∈ List.range w.length := List.mem_range.mpr (by unfold p at *; omega)
  have e : x-2*(d:Int) = y+p*(2*(a/p)) := by
    have e := Int.ediv_add_emod a p
    have t : x-y = 2*a := by unfold a; omega
    rw [Int.mul_left_comm p 2]; omega
  have ok : opposite w x d := by
    unfold opposite
    rw [e, periodic w y (2*(a/p))]
    exact decide_eq_true diff
  unfold findGap
  cases h : (List.range w.length).find? (opposite w x) with
  | none => exact ((List.find?_eq_none.mp h d mem) ok).elim
  | some _ => rfl

theorem accepts_iff : accepts w = true ↔ 0 < w.length ∧ Mixed (request w) := by
  have ne : (!w.isEmpty) = true ↔ 0 < w.length := by cases w <;> simp
  rw [accepts,Bool.and_eq_true,ne,List.all_eq_true]
  constructor
  · rintro ⟨pos,all⟩
    refine ⟨pos,?_⟩
    intro i
    let p := (w.length:Int)
    have pp : 0 < p := by unfold p; omega
    let x := (i%p).toNat
    have e : (x:Int) = i%p := Int.toNat_of_nonneg (Int.emod_nonneg _ (by omega))
    have bound := Int.emod_lt_of_pos i pp
    have someGap := all x (List.mem_range.mpr (by unfold p at *; omega))
    unfold findGap at someGap
    cases eq : (List.range w.length).find? (opposite w x) with
    | none => simp [eq] at someGap
    | some d =>
      have different := List.find?_some eq
      unfold opposite at different
      have h := of_decide_eq_true different
      refine ⟨i-2*d,by omega,?_⟩
      have form : i = (x:Int)+p*(i/p) := by rw [e,Int.emod_add_ediv]
      have form' : i-2*d = ((x:Int)-2*d)+p*(i/p) := by omega
      rw [form',periodic w,form,periodic w]
      exact h
  · rintro ⟨pos,mixed⟩
    exact ⟨pos,fun x _ => gap_of_mixed pos mixed x⟩

theorem good (yes : accepts w) : (engine w).Good := by
  obtain ⟨pos,mixed⟩ := accepts_iff.mp yes
  have both (x : Int) : 0 < (engine w).pick x ∧ (engine w).pick x < w.length ∧
      request w (x-2*(engine w).pick x) ≠ request w x := by
    have nonempty := gap_of_mixed pos mixed x
    simp only [engine,findGap] at nonempty ⊢
    cases eq : (List.range w.length).find? (opposite w x) with
    | none => simp [eq] at nonempty
    | some d =>
      have num := List.mem_range.mp (List.mem_of_find?_eq_some eq)
      have diff := List.find?_some eq
      unfold opposite at diff
      have hit := of_decide_eq_true diff
      have nz : d ≠ 0 := by intro e; simp [e] at hit
      simp only [Option.getD_some]
      exact ⟨by omega,by omega,hit⟩
  exact ⟨periodic w,fun x => ⟨(both x).1,(both x).2.1⟩,
    fun x => Bool.eq_not_of_ne (both x).2.2⟩

/-- End-to-end. The executable finite input test is the only premise.
The target signs hold even if the initial ink is arbitrary. -/
theorem compiler (yes : accepts w) (n : Nat) :
    Legal n (compile w n) ∧ ContactFree (compile w n) ∧
    cost (compile w n) * (size n).log2 ≤ w.length * (64 * (size n * size n)) ∧
    ∀ u i, 1 ≤ i → i ≤ (n:Int) → play (compile w n) u i = some (request w i) := by
  have pos := (accepts_iff.mp yes).1
  have stop : (n:Int) ≤ scale (engine w).p (product (schedule n)) := by
    have big := Nat.le_trans (Nat.le_of_lt (stride_large n))
      (Nat.le_mul_of_pos_left _ pos)
    have h := Int.ofNat_le.mpr big
    rw [Int.natCast_mul] at h
    exact h
  obtain ⟨ok,clear,price,right⟩ := (good yes).complete (feasible n) stop
  refine ⟨ok,clear,?_,right⟩
  simp [engine] at price
  apply Nat.le_trans (Nat.mul_le_mul_right _ price)
  rw [Nat.mul_assoc]
  exact Nat.mul_le_mul_left _ (cost_bound _)

example : accepts [true,true,false,false] = true := by decide
example : accepts [true,true,false] = true := by decide
example : accepts [true,true,true,false] = false := by decide
example : accepts [true,false] = false := by decide
example : accepts [] = false := by decide

#print axioms periodic
#print axioms accepts_iff
#print axioms good
#print axioms compiler

end Crease.Universal.Fast
