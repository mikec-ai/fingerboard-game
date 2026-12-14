import Price
import ScriptOps
import Lift

/-!
Ternary recursion with a cost tree for the very same program.
At a node, write residue two first. The child programs for 3i and
3i−2 overwrite exactly their respective coordinates after lifting.
Each recursive certificate remains valid for arbitrary incoming ink.
-/
namespace Crease.Credits
open Crease.Reset

variable {P J s L cutoff n b : Nat}

theorem whole
    (nodes : ∀ m : Nat, cutoff ≤ m → m ≤ n → ∀ target : Int → Bool,
      ∃ (l r : Price.Lane P J s L) (p : Program),
        l.N = m/6 ∧ r.N = (m-3)/6 ∧ Certified m p ∧ cost p = l.cost+r.cost ∧
        ∀ u : Memory, ∀ z : Int, 1 ≤ z → z ≤ (m:Int) → z%3=2 →
          play p u z = some (target z))
    (large : 3^b*cutoff ≤ n) (target : Int → Bool) :
    ∃ p T r, Certified n p ∧ Complete n p target ∧ cost p = T+r ∧
      Price.Tree P J s L b n T r := by
  induction b generalizing n target with
  | zero =>
    obtain ⟨p,ok,fee,done⟩ := terminal n target
    exact ⟨p,0,n,ok,done,by simpa using fee,.bottom n⟩
  | succ b ih =>
    have lo := Nat.le_mul_of_pos_left cutoff (Nat.pow_pos (a:=3) (n:=b+1) (by decide))
    obtain ⟨l,r,p,ln,rn,ok,fee,paints⟩ := nodes n (by omega) (Nat.le_refl n) target
    rw [Nat.pow_succ', Nat.mul_assoc] at large
    obtain ⟨p₀,t₀,r₀,ok₀,done₀,cost₀,tree₀⟩ := ih (n:=n/3)
      (fun m a h => nodes m a (by omega)) (by omega) (fun z => target (3*z+0))
    obtain ⟨p₁,t₁,r₁,ok₁,done₁,cost₁,tree₁⟩ := ih (n:=(n+2)/3)
      (fun m a h => nodes m a (by omega)) (by omega) (fun z => target (3*z+(-2)))
    obtain ⟨q₀,qok₀,charge₀,write₀,keep₀⟩ :=
      lift (n:=n) (target:=target) (a:=0) ok₀ done₀ (by decide) (by omega)
    obtain ⟨q₁,qok₁,charge₁,write₁,keep₁⟩ :=
      lift (n:=n) (target:=target) (a:=-2) ok₁ done₁ (by decide) (by omega)
    obtain ⟨parts,shrink⟩ := Price.split_fits n
    rw [←ln,←rn] at parts
    refine ⟨(p ++ q₀) ++ q₁,_,_,(ok.append qok₀).append qok₁,?_,?_,
      .split l r parts shrink tree₀ tree₁⟩
    · intro u z lo hi
      rw [play_append, play_append]
      by_cases right : ∃ i : Int, 1 ≤ i ∧ i ≤ (((n+2)/3:Nat):Int) ∧ z = 3*i+(-2)
      · obtain ⟨i,a,h,rfl⟩ := right
        exact write₁ _ i a h
      rw [keep₁ _ _ right]
      by_cases left : ∃ i : Int, 1 ≤ i ∧ i ≤ ((n/3:Nat):Int) ∧ z = 3*i+0
      · obtain ⟨i,a,h,rfl⟩ := left
        exact write₀ _ i a h
      rw [keep₀ _ _ left]
      apply paints u z lo hi
      have nz : z%3 ≠ 0 := by
        intro eq
        exact left ⟨z/3,by omega,by omega,by omega⟩
      have no : z%3 ≠ 1 := by
        intro eq
        exact right ⟨(z+2)/3,by omega,by omega,by omega⟩
      omega
    · rw [cost_append,cost_append,fee,charge₀,charge₁,cost₀,cost₁]
      omega

#print axioms whole

end Crease.Credits
