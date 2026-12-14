import Side
import ScriptOps
import Margins

/-! Choose a minority without a density assumption, then close the optional
lane endpoint that lacked four units of room for a mirror. -/
namespace Crease.Credits
open Crease.Reset

theorem choose_sign (N : Nat) (g : Nat → Bool) :
    ∃ b : Bool, 2*(Colors.pending (fun i => g i == b) N).length ≤ N := by
  have split (xs : List Nat) :
      (xs.filter (fun i => g i == false)).length +
      (xs.filter (fun i => g i == true)).length = xs.length := by
    induction xs with
    | nil => rfl
    | cons i xs ih =>
      cases h : g i <;> simp only [List.filter_cons,List.length_cons,h] <;> simp at ih ⊢ <;> omega
  have sum := split (List.range N)
  rw [List.length_range] at sum
  by_cases h : 2*(Colors.pending (fun i => g i == false) N).length ≤ N
  · exact ⟨false,h⟩
  · refine ⟨true,?_⟩
    unfold Colors.pending at h ⊢
    omega

/-- The full lane writes exactly those target positions having residue a
modulo six. A missing clipped site contributes no singleton and no charge. -/
theorem side_finish {P J s L n N : Nat} {a : Int} {target : Int → Bool}
    {x : Price.Lane P J s L} {p : Program}
    (ha : a=2 ∨ a=5) (hn : N = if a=2 then n/6 else (n-3)/6)
    (size : x.N=N) (clip : x.clip=0) (ok : Certified n p) (fee : cost p = x.cost)
    (paint : ∀ (u : Memory) (z : Int), z%3=2 →
      ((∀ i : Nat, i < N → z = a+6*i → play p u z = some (target z)) ∧
      ((¬ ∃ i : Nat, i < N ∧ z = a+6*i) → play p u z = u z))) :
    Side P J s L n N a target := by
  let ys := if a+6*N ≤ (n:Int) then [N] else []
  have mem (i : Nat) : i ∈ ys ↔ i = N ∧ a+6*N ≤ (n:Int) := by
    unfold ys
    by_cases h : a+6*N ≤ (n:Int) <;> simp [h]
  have len : ys.length ≤ 1 := by unfold ys; split <;> simp
  have bounds : ∀ y ∈ ys, 1 ≤ a+6*y ∧ a+6*y ≤ n := by
    intro y hy
    have := (mem y).mp hy
    omega
  obtain ⟨q,qok,qfee,qpaint⟩ := singletons n a ys (target (a+6*N)) bounds
  let y := { x with clip := ys.length, endpoint := len }
  refine ⟨y,p++q,size,ok.append qok,?_,?_⟩
  · rw [cost_append,fee,qfee]
    simp only [y, Price.Lane.cost,Price.Lane.other,clip]
    omega
  intro u z lo hi hz
  rw [play_append]
  obtain ⟨pa,keep⟩ := paint u z hz
  obtain ⟨write,rest⟩ := qpaint (play p u) z hz
  constructor
  · intro here
    by_cases edge : z = a+6*N
    · rw [write ⟨N,(mem N).mpr ⟨rfl,by omega⟩,edge⟩,edge]
    have absent : ¬∃ i ∈ ys, z = a+6*i := by
      rintro ⟨i,h,eq⟩
      have := (mem i).mp h
      omega
    rw [rest absent]
    apply pa (z/6).toNat
    · rcases ha with rfl | rfl <;> simp at hn <;> omega
    · omega
  · intro away
    have miss (i : Nat) : z ≠ a + 6*i := by
      intro e
      exact away (by rw [e]; rcases ha with rfl | rfl <;> omega)
    rw [rest (by rintro ⟨i,_,eq⟩; exact miss i eq)]
    exact keep (by rintro ⟨i,_,eq⟩; exact miss i eq)

#print axioms choose_sign
#print axioms side_finish
end Crease.Credits
