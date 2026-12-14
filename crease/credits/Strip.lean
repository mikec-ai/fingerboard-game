import Palette
import SideFinish
import Whole
import Growth
import ScheduleLimits
import Limits
import Ratio

/-!
Whole strips, including both residue-two lanes at every nonterminal
node. Scheduling is derived from the original strip length. No tree,
choice of folds, density estimate or fit condition is assumed.
-/
namespace Crease.Credits
open Crease.Reset

variable {P J s L t T n cutoff : Nat}

private theorem node
    (supply : ∀ N, cutoff ≤ N → Schedule P J s L N t (L^4) T)
    (limit : n < 2^(L+1)) (m : Nat) (large : 6*cutoff+3 ≤ m) (small : m ≤ n)
    (target : Int → Bool) :
    ∃ (l r : Price.Lane P J s L) (p : Program),
      l.N = m/6 ∧ r.N = (m-3)/6 ∧ Certified m p ∧ cost p = l.cost+r.cost ∧
      ∀ u : Memory, ∀ z : Int, 1 ≤ z → z ≤ (m:Int) → z%3=2 →
        play p u z = some (target z) := by
  have side (a : Int) (ha : a=2 ∨ a=5) :
      Side P J s L m (if a=2 then m/6 else (m-3)/6) a target := by
    let N := if a=2 then m/6 else (m-3)/6
    have spec : cutoff ≤ N ∧ N < 2^(L+1) ∧ a+6*((N:Int)-1)+4 ≤ (m:Int) := by
      unfold N
      split <;> omega
    obtain ⟨b,few⟩ := choose_sign N (fun i => target (a+6*i))
    obtain ⟨x,p,size,clip,ok,fee,paint⟩ :=
      slots (supply N spec.1) spec.2.1 (by omega) (by omega) spec.2.2 target b few
    exact side_finish ha rfl size clip ok fee paint
  obtain ⟨l,p,left,ok,fee,write⟩ := side 2 (.inl rfl)
  obtain ⟨r,q,right,oq,qfee,apply⟩ := side 5 (.inr rfl)
  refine ⟨l,r,_,left,right,ok.append oq,by rw [cost_append,fee,qfee],?_⟩
  intro u z lo hi zc
  rw [play_append]
  by_cases hz : z%6=5
  · exact (apply _ z lo hi zc).1 hz
  · rw [(apply _ z lo hi zc).2 hz]
    exact (write u z lo hi zc).1 (by omega)

def threshold (e J : Nat) := 100*(e+1) + (1+8*J^2) + 2*(J^7)^(2*J^7+1)

/-- An explicit sufficient threshold. The argument uses a fixed J for
    the requested accuracy, and only then grows the input size. -/
theorem upper {e B D : Nat} (he : 2 ≤ e) (hj : 257 ≤ J)
    (lb : 256*J^6 ≤ 2^B) (ld : 16*J ≤ 2^D) (price : e*(2*B+17+2*D) ≤ J)
    (large : 2^(2^threshold e J) ≤ n) (target : Int → Bool) :
    ∃ p, Certified n p ∧ Complete n p target ∧ e*n.log2*cost p ≤ (e+7)*n := by
  obtain ⟨scale,low,high,size,limit⟩ := Limits.logs large
  let s := n.log2.log2+1
  have hs : 10 ≤ s := by unfold threshold at scale; unfold s; omega
  have es : e ≤ s := by unfold threshold at scale; unfold s; omega
  have small : 2^(s-1) ≤ n.log2 := low
  have big := Nat.le_of_lt high
  obtain ⟨slack,setup,bits,tail,supply⟩ :=
    schedules he hj hs small big (Limits.scale hs small) scale
  obtain ⟨depth,cut,fixed⟩ := growth hs es big size slack
  obtain ⟨p,turns,rest,ok,done,fee,tree⟩ := whole (node supply limit) depth target
  refine ⟨p,ok,done,?_⟩
  rw [fee]
  exact Ratio.tree he setup price bits tail fixed lb ld cut tree

#print axioms upper
end Crease.Credits
