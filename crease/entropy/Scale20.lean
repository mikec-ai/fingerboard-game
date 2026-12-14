import Weight20
import Growth
import ScheduleLimits

/-!
Choose the fixed code budget before the strip length. For sufficiently
large n the lane with stride 6kL², L = floor(log₂ n), has room for every
batch, including the extra k turns per block ending. No sequence of
successful selections is required to obtain these parameters.
-/
namespace Crease.Entropy
open Credits

private theorem enough_lane {L k s n R : Nat} (hk : 1 ≤ k) (ks : k ≤ s) (hl : 2 ≤ L)
    (depth : 3^(4*s)*(6*R+3) ≤ n) (cut : 2^(4*s)*L^2 ≤ 3^(4*s)) :
    R ≤ n/(6*(k*L^2))-1 := by
  have stride : 2*k*L^2 ≤ 3^(4*s) := by
    have small : 2*k < 2^(4*s) := Nat.lt_of_le_of_lt (by omega) Nat.lt_two_pow_self
    exact Nat.le_trans (Nat.mul_le_mul_right _ (Nat.le_of_lt small)) cut
  have needed : R+1 ≤ n/(6*(k*L^2)) := by
    have pos : 0 < 6*(k*L^2) :=
      Nat.mul_pos (by decide) (Nat.mul_pos hk (Nat.pow_pos (by omega)))
    apply (Nat.le_div_iff_mul_le pos).mpr
    calc
      _ = 2*k*L^2*(3*(R+1)) := by rw [show 6=2*3 by decide]; ac_rfl
      _ ≤ 3^(4*s)*(6*R+3) := Nat.mul_le_mul stride (by omega)
      _ ≤ n := depth
  omega

private theorem slim_margin {N L : Nat} (hl : 3 ≤ L) (room : L^4 ≤ N) :
    (margin N (L^4)+1)*L^2 ≤ N := by
  obtain ⟨p,_,upper⟩ := Law.cell_bounds (Nat.pow_pos (by omega)) room
  let w := Law.cellWidth N (L^4)
  have small : margin N (L^4)+1 ≤ 4*w := by unfold margin w; omega
  have sq : 8 ≤ L^2 := Nat.le_trans (by decide : 8 ≤ 3^2) (Nat.pow_le_pow_left hl _)
  apply Nat.le_of_mul_le_mul_left _ (by decide : 0 < 2)
  calc
    _ ≤ 2*(4*w*L^2) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ small)
    _ = 8*L^2*w := by rw [show 8=2*4 by decide]; ac_rfl
    _ ≤ L^2*L^2*w := Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ sq)
    _ = L^4*w := by rw [←Nat.pow_add]
    _ ≤ 2*N := upper

/-- All constants determining the schedule are chosen uniformly for all
possible words and all values of the code of width at most W. -/
theorem eventually_scale (e W k : Nat) (he : 2 ≤ e) (hk : 1 ≤ k) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n →
      let L := n.log2
      let A := k*L^2
      let N := n/(6*A)-1
      ∃ s J B D C t T P : Nat,
        WeightGate e L P J B D W ∧ Schedule P J s L N t C T ∧
        e*(1+8*J^2+s+k) ≤ s^2 ∧ 2 ≤ L ∧ 0 < N ∧ (margin N C+1)*L^2 ≤ N := by
  obtain ⟨J,B,D,hj,gate⟩ := WeightGate.params e W he
  let threshold := 100*(e+1) + (1+8*J^2) + 2*(J^7)^(2*J^7+1) + k
  refine ⟨2^(2^threshold), ?_⟩
  intro n hn L A N
  let s := L.log2+1
  let P := L-40*s^2
  let C := L^4
  let T := 2^(2*s^2)
  obtain ⟨scale,low,high,size,_⟩ := Limits.logs hn
  change threshold ≤ s at scale
  unfold threshold at scale
  have hs : 10 ≤ s := by omega
  have small : 2^(s-1) ≤ L := low
  have big : L ≤ 2^s := Nat.le_of_lt high
  have main : e*(1+8*J^2+s+k) ≤ s^2 := by
    calc
      _ ≤ e*(2*s) := Nat.mul_le_mul_left e (by omega)
      _ = 2*e*s := by ac_rfl
      _ ≤ s*s := Nat.mul_le_mul_right _ (by omega)
      _ = s^2 := (Nat.pow_two _).symm
  obtain ⟨slack,_,bits,tail,supply⟩ :=
    schedules he hj hs small big (Limits.scale hs small) (by omega)
  have hl : 3 ≤ L := by omega
  obtain ⟨depth,cut,_⟩ := growth hs (show e ≤ s by omega) big size slack
  have room : 2*T*C^(s+1)*2^P+C ≤ N := enough_lane hk (by omega) (by omega) depth cut
  have wide : L^4 ≤ N := Nat.le_trans (Nat.le_add_left _ _) room
  exact ⟨s,J,B,D,C,J^7,T,P,gate L P bits,supply N room,main,by omega,
    Nat.lt_of_lt_of_le (Nat.pow_pos (by omega)) wide,slim_margin hl wide⟩

#print axioms eventually_scale
end Crease.Entropy
