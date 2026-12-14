import FiniteGain

/-!
# Clipping a whole residue class

For canonical centers c in [0,W), the full cells with both guards
untouched have indices 1 through H. Two dyadic blocks per parity
cover all of them. Every missing right arm has one of three indices,
including when H is nonpositive.
-/
namespace Crease.Universal
open Reset Lattice

variable {a H i c W : Int} {b : Block} {n : Nat}

def lastIndex (n : Nat) (c W : Int) := ((n:Int)+1-W-c)/W

private theorem largest (le : a ≤ H) :
    (2:Int)^runPower a H ≤ runSize a H ∧ runSize a H ≤ 2*2^runPower a H := by
  have pos : 0 < runSize a H := by unfold runSize; omega
  have lo := Nat.log2_self_le (n:=(runSize a H).toNat) (by omega)
  have hi := Nat.lt_log2_self (n:=(runSize a H).toNat)
  rw [Nat.pow_succ] at hi
  have cast : (2:Int)^runPower a H = ((2^(runSize a H).toNat.log2 : Nat) : Int) := by
    rw [Int.natCast_pow]; rfl
  rw [cast]; omega

private theorem withinParity (mem : b ∈ parityBlocks a H) :
    a ≤ b.1 ∧ b.1+2*(2^b.2-1) ≤ H := by
  unfold parityBlocks at mem
  split at mem
  · rename_i le
    have bound := (largest le).1
    let k := runPower a H
    have h : b = (a,k) ∨ b = (a+2*(runSize a H-2^k),k) := by
      unfold bookends at mem
      split at mem
      · exact Or.inl (List.mem_singleton.mp mem)
      · simpa [k] using mem
    unfold runSize at bound
    rcases h with rfl|rfl <;> simp only [k, runSize] <;> omega
  · simp at mem

theorem cells_within (mem : b ∈ gainBlocks 1 H) :
    1 ≤ b.1 ∧ b.1+2*(2^b.2-1) ≤ H := by
  rcases List.mem_append.mp mem with h|h
  · exact withinParity h
  · have := withinParity h
    omega

private theorem coverParity (lo : a ≤ i) (hi : i ≤ H) (par : (i-a)%2 = 0) :
    ∃ b ∈ parityBlocks a H, ∃ z : Int, 0 ≤ z ∧ z < 2^b.2 ∧
      i = b.1+2*(2^b.2-1)-2*z := by
  have le : a ≤ H := by omega
  obtain ⟨B,mem,j,l,r,e⟩ := bookends_cover (largest le).2 0 0 1 a ((i-a)/2)
    (by omega) (by unfold runSize; omega)
  simp only [Int.one_mul, Int.mul_zero, Int.sub_zero, Int.zero_add] at e
  rw [parityBlocks,if_pos le]
  exact ⟨B,mem,2^B.2-1-j,by omega,by omega,by omega⟩

theorem cells_cover (lo : 1 ≤ i) (hi : i ≤ H) :
    ∃ b ∈ gainBlocks 1 H, ∃ z : Int, 0 ≤ z ∧ z < 2^b.2 ∧
      i = b.1+2*(2^b.2-1)-2*z := by
  by_cases odd : (i-1)%2 = 0
  · obtain ⟨B,mem,ok⟩ := coverParity lo hi odd
    exact ⟨B, List.mem_append.mpr (.inl mem),ok⟩
  · obtain ⟨B,mem,ok⟩ := coverParity (a:=1+1) (by omega) hi (by omega)
    exact ⟨B, List.mem_append.mpr (.inr mem),ok⟩

theorem cells_fit (pos : 0 < W) (start : 0 ≤ c)
    (mem : b ∈ gainBlocks 1 (lastIndex n c W)) :
    width W b.2 ≤ middle c W b.1 b.2 ∧
    middle c W b.1 b.2+width W b.2 ≤ (n:Int)+1 ∧ b.2 ≤ n.log2 := by
  obtain ⟨l,h⟩ := cells_within mem
  have low := Int.mul_le_mul_of_nonneg_left l (show 0 ≤ W by omega)
  rw [Int.mul_one] at low
  have up := (Int.le_ediv_iff_mul_le pos).mp h
  rw [Int.mul_comm _ W, Int.mul_add, Int.mul_left_comm W 2, Int.mul_sub, Int.mul_one] at up
  have big : (1:Int) ≤ 2^b.2 := by
    have hp := Nat.two_pow_pos b.2
    have cast : ((2^b.2 : Nat) : Int) = 2^b.2 := by rw [Int.natCast_pow]; rfl
    omega
  have size := Int.mul_le_mul_of_nonneg_right (show 1 ≤ W by omega) (show (0:Int) ≤ 2^b.2 by omega)
  rw [Int.one_mul] at size
  unfold middle width
  refine ⟨by omega,by omega,?_⟩
  have cast : ((2^b.2 : Nat) : Int) = 2^b.2 := by rw [Int.natCast_pow]; rfl
  exact (Nat.le_log2 (by omega)).mpr (by omega)

theorem clipped_indices {d : Int}
    (start : 0 ≤ c) (stop : c < W) (l : 0 < d) (r : d < W)
    (lo : 1 ≤ c+W*i+d) (hi : c+W*i+d ≤ (n:Int)) :
    i = -1 ∨ i = 0 ∨ (1 ≤ i ∧ i ≤ lastIndex n c W) ∨ i = lastIndex n c W + 1 := by
  have pos : 0 < W := by omega
  have gt : -2 < i := by
    apply Int.lt_of_mul_lt_mul_left _ (show 0 ≤ W by omega)
    rw [Int.mul_neg]; omega
  have le : i-1 ≤ lastIndex n c W := by
    apply (Int.le_ediv_iff_mul_le pos).mpr
    rw [Int.mul_comm _ W, Int.mul_sub, Int.mul_one]; omega
  omega

#print axioms cells_within
#print axioms cells_cover
#print axioms cells_fit
#print axioms clipped_indices

end Crease.Universal
