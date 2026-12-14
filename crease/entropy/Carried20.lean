import PriceHard
import ScriptOps

/-!
The source reads from index 0. The physical sites begin at 1.
A turn must actually write a straight crossing. A coincident tip may
ride along without being written. The minimum is taken over programs,
not over code lengths or over a particular planner.
-/
namespace Crease.Entropy
open Crease.Reset Crease.Credits Crease.Credits.Lower

abbrev Ω := Nat → Bool
abbrev Word (n : Nat) := Fin n → Bool

def shift (x : Ω) (i : Nat) := x (i+1)
def pref (n : Nat) (x : Ω) : Word n := fun i => x i.val

theorem pref_cons (n : Nat) (x : Ω) :
    List.ofFn (pref (n+1) x) = x 0 :: List.ofFn (pref n (shift x)) :=
  List.ofFn_succ

private theorem minimum {p : Nat → Prop} {n : Nat} (h : p n) :
    ∃ k, p k ∧ ∀ j, p j → k ≤ j := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases smaller : ∃ j, j < n ∧ p j
    · obtain ⟨j,lt,hj⟩ := smaller
      exact ih j lt hj
    exact ⟨n,h,fun j hj => Nat.le_of_not_lt (fun lt => smaller ⟨j,lt,hj⟩)⟩

theorem fallback (n : Nat) (w : Word n) : Printed n n (List.ofFn w) := by
  obtain ⟨p,ok,fee,done⟩ := terminal n (decode (List.ofFn w))
  exact printed_of_complete (by simp) ok done (Nat.le_of_eq fee)

noncomputable def turns (n : Nat) (w : Word n) :=
  Classical.choose (minimum (p := fun j => Printed n j (List.ofFn w)) (fallback n w))

theorem turns_spec (n : Nat) (w : Word n) :
    Printed n (turns n w) (List.ofFn w) ∧
      ∀ j, Printed n j (List.ofFn w) → turns n w ≤ j :=
  Classical.choose_spec (minimum (p := fun j => Printed n j (List.ofFn w)) (fallback n w))

theorem turns_le_iff {n j : Nat} (w : Word n) :
    turns n w ≤ j ↔ Printed n j (List.ofFn w) := by
  refine ⟨fun h => ?_, (turns_spec n w).2 _⟩
  obtain ⟨p,ok,live,price,done⟩ := (turns_spec n w).1
  exact ⟨p,ok,live,Nat.le_trans price h,done⟩

theorem turns_attained (n : Nat) (w : Word n) :
    ∃ p : Program, Legal n p ∧ (∀ ts ∈ p, Productive ts) ∧
      cost p = turns n w ∧ (sites n).map (play p blank) = (List.ofFn w).map some := by
  obtain ⟨p,ok,live,price,done⟩ := (turns_spec n w).1
  exact ⟨p,ok,live,Nat.le_antisymm price ((turns_spec n w).2 _
    ⟨p,ok,live,Nat.le_refl _,done⟩),done⟩

theorem turns_le_length (n : Nat) (w : Word n) : turns n w ≤ n :=
  (turns_le_iff w).mpr (fallback n w)

theorem turns_of_writes {n : Nat} {p : Program} {x : Ω}
    (ok : Legal n p) (live : ∀ ts ∈ p, Productive ts)
    (writes : ∀ i : Nat, i < n → play p blank ((i : Int)+1) = some (x i)) :
    turns n (pref n x) ≤ cost p := by
  apply (turns_le_iff _).mpr
  refine ⟨p,ok,live,Nat.le_refl _,?_⟩
  apply List.ext_getElem
  · simp [sites]
  intro i hi _
  simp only [sites,List.length_map,List.length_range] at hi
  simpa [sites,pref] using writes i hi

theorem ofFn_injective {n : Nat} {u v : Word n} (eq : List.ofFn u = List.ofFn v) :
    u = v := by
  funext i
  have h := congrArg (fun w : List Bool => w[i.val]?) eq
  simpa [List.getElem?_eq_getElem, i.isLt] using h

/-- Counts every affordable word, including solutions touching old tips. -/
theorem count_cheap {n k : Nat} (hn : 0 < n) (ws : List (Word n))
    (distinct : ws.Nodup) (cheap : ∀ w ∈ ws, turns n w ≤ k) :
    ws.length + 1 ≤ 2*(8*n)^k := by
  have nd : (ws.map List.ofFn).Nodup := by
    unfold List.Nodup at *
    rw [List.pairwise_map]
    exact distinct.imp (fun ne eq => ne (ofFn_injective eq))
  have c := exact_count (n:=n) (k:=k) nd (by
    intro u hu
    obtain ⟨w,hw,rfl⟩ := List.mem_map.mp hu
    exact (turns_le_iff w).mp (cheap w hw))
  rw [List.length_map] at c
  exact Nat.le_trans (Nat.succ_le_succ c) (sum_bound hn)

#print axioms turns_attained
#print axioms turns_of_writes
#print axioms count_cheap

end Crease.Entropy
