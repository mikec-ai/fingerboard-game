import BlockStep20
import PriceSum20
import Sweep20
import Translate20

/-!
Finite individual sequence theorem. For fixed block width, code and
relative tolerance, the same threshold works for every infinite bit
sequence. The sliding sum may inspect k−1 bits beyond the requested
prefix. The program itself writes only within the prefix.
-/
namespace Crease.Entropy
open Crease.Credits Crease.Reset

variable {k W e : Nat} {labels : List (Word k)} {ℓ : Word k → Nat}

private theorem final_offer {n L N C o : Nat}
    (bs : BatchScale e W k L N C) (code : Code k W labels ℓ) (x : Ω)
    (hk : 0 < k) (ho : o < k) (size : N = n/(6*(k*L^2))-1)
    (best : k * laneTotal n k L o (fun i => ℓ (window k x i)) ≤
      total (List.range n) (fun i => ℓ (window k x i)))
    (large : k*(2*labels.length+30) ≤ L) :
    e*L*k*turns n (pref n x) ≤
      (e+5)*(total (List.range n) (fun i => ℓ (window k x i)) + 4*n) := by
  subst N
  have make := fun {a : Int} (room : Room n a (↑(k*L^2:Nat)) k (n/(6*(k*L^2))-1)) =>
    slice (target:=targetOf x) bs hk room
  obtain ⟨p,ok,live,pay,through⟩ := sweep (fun c lo hi =>
    one_column bs code make hk ho rfl (c:=c) lo hi) (Nat.le_refl _)
  obtain ⟨xs,tail,valid,all⟩ := cover n k L (margin _ C) o hk bs.width ho bs.margin_fit
  let q := direct xs (targetOf x)
  have finish := direct_certified n xs (targetOf x) valid
  have writes : turns n (pref n x) ≤ cost (p++q) := by
    apply turns_of_writes
    · exact fun ts h => (List.mem_append.mp h).elim (ok ts) (finish.1 ts)
    · exact fun ts h => (List.mem_append.mp h).elim (live ts) (Lower.productive finish ts)
    intro i hi
    rw [play_append,direct_play]
    have eq : targetOf x (i+1) = x i := by simp [targetOf]
    rw [← eq]
    split
    · rfl
    rename_i miss
    obtain ⟨c,u,row,j,lo,hi,hu,gl,gr,hj,bj,pos⟩ :=
      all (i+1) (by omega) (by omega) miss
    apply through _ _ _ lo hi _ (.inl hi)
    refine ⟨u,hu,row,⟨gl,gr⟩,j,hj,bj,?_⟩
    simpa only [start,Int.natCast_add,Int.natCast_mul,show ((6:Nat):Int) = 6 by decide] using pos
  rw [cost_append,direct_cost] at writes
  exact Nat.le_trans (Nat.mul_le_mul_left _ writes)
    (sum_fees n k L e W labels.length o _ _ _ hk bs.width large best tail pay)

/-- Carried whole-side synthesis at any fixed dyadic code lengths. -/
theorem sliding (hk : 0 < k) (he : 2 ≤ e) (code : Code k W labels ℓ) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n → ∀ x : Ω,
      e*n.log2*k*turns n (pref n x) ≤
        (e+5)*(total (List.range n) (fun i => ℓ (window k x i)) + 4*n) := by
  obtain ⟨n₀,gates⟩ := eventually_scale e W k he hk
  let h := k*(2*labels.length+30)
  refine ⟨n₀+2^h,?_⟩
  intro n hn x
  have large : h ≤ n.log2 := by
    have lower : 2^h ≤ n := by omega
    have pos := Nat.lt_of_lt_of_le (Nat.two_pow_pos _) lower
    exact Nat.le_of_not_lt (fun lt => Nat.not_lt_of_le lower
      ((Nat.log2_lt (Nat.ne_of_gt pos)).mp lt))
  obtain ⟨s,J,B,D,C,t,T,P,gate,supply,extra,hl,hN,edge⟩ := gates n (Nat.le_trans (Nat.le_add_right n₀ _) hn)
  have bs : BatchScale e W k n.log2 (n/(6*(k*n.log2^2))-1) C :=
    ⟨⟨s,J,B,D,t,T,P,gate,supply,extra⟩,hl,hN,edge⟩
  obtain ⟨o,ho,best⟩ := best_offset n k n.log2 (fun i => ℓ (window k x i)) hk hl
  exact final_offer bs code x hk ho rfl best large

theorem prepend_le (n : Nat) (x : Ω) :
    turns (n+1) (pref (n+1) x) ≤ turns n (pref n (shift x)) + 1 := by
  rw [turns_le_iff,pref_cons]
  exact prepend (turns_spec _ _).1 (x 0)

#print axioms sliding
#print axioms prepend_le
end Crease.Entropy
