import GateWidth
import GateScale

/-! Sharp leading coefficient for unrestricted ancillary width in the
three-stage model, with a finite converse for source families. No
assumptions on the number of readout errors are needed. -/
namespace Crease.Law.Gate.Version
open Finset
noncomputable section
open scoped Classical

/-- Boolean tables in L address bits computed at cost at most T. -/
def cheap (L T : ℕ) := allTables (id : Bits L → Bits L) T

theorem mem_cheap {L T : ℕ} {f : Bits L → Bool} (h : Implemented (id : Bits L → Bits L) T f) :
    f ∈ cheap L T := by
  apply mem_filter.mpr
  exact ⟨by simp,h⟩

theorem bits_bound (L T : ℕ) (small : T ≤ 2^L) :
    (cheap L T).card ≤ 2^(L*T + 10*T + 4*L + 5) := by
  let w := L + (3*T+1)
  have base : (cheap L T).card ≤ bound w T := by
    simpa only [Fintype.card_fin] using unrestricted (id : Bits L → Bits L) T
  have l : L < 2^L := Nat.lt_two_pow_self
  have u : T+1 ≤ 2^(L+1) := by rw [pow_succ]; omega
  have v : w+T+1 ≤ 2^(L+3) := by rw [pow_add]; unfold w; omega
  refine base.trans ?_
  unfold bound
  calc
    _ ≤ (2^(L+1))^2 * (2^(T+2*w+1) * (2^(L+3))^T) :=
      Nat.mul_le_mul (Nat.pow_le_pow_left u _) (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left v _))
    _ = _ := by
      rw [← pow_mul,← pow_mul,← pow_add,← pow_add]
      congr 1
      unfold w
      ring

/-- Any source family of 2^K or more tables has at most a 2^(-b)
fraction soluble below the given threshold. The family need not be
chosen independently of the machine. -/
theorem family (L T K b : ℕ) (small : T ≤ 2^L)
    (gap : L*T + 10*T + 4*L + 5 + b ≤ K)
    (s : Finset (Bits L → Bool)) (many : 2^K ≤ s.card) :
    (s ∩ cheap L T).card * 2^b ≤ s.card := by
  have sub : s ∩ cheap L T ⊆ cheap L T := inter_subset_right
  refine (Nat.mul_le_mul_right _ ((card_le_card sub).trans (bits_bound L T small))).trans ?_
  rw [← pow_add]
  exact (Nat.pow_le_pow_right (by decide) gap).trans many

/-- Uniform finite source cut. A cost shortfall N/(aL) below N/L
excludes all but at most a 2^(-floor(N/(2a))) fraction of truth tables. -/
theorem fair (a L T : ℕ) (pos : 1 ≤ a) (large : 64*a ≤ L)
    (short : a*(L*T) + 2^L ≤ a*2^L) :
    (cheap L T).card * 2^(2^L/(2*a)) ≤ Fintype.card (Bits L → Bool) := by
  let N := 2^L
  have pr : 0 < a := pos
  have lt : L*T ≤ N := Nat.le_of_mul_le_mul_left ((Nat.le_add_right _ _).trans short) pr
  have small : T ≤ N := (Nat.le_mul_of_pos_left T (show 0 < L by omega)).trans lt
  have sq : L*L ≤ N := by rw [← pow_two]; exact Scale.power_square L (by omega)
  have st : 64*(a*T) ≤ N := by rw [← Nat.mul_assoc]; exact (Nat.mul_le_mul_right _ large).trans lt
  have sl : 64*(a*L) ≤ N := by rw [← Nat.mul_assoc]; exact (Nat.mul_le_mul_right _ large).trans sq
  have la : a ≤ a*L := Nat.le_mul_of_pos_right _ (by omega)
  have save : 2*a * (10*T + 4*L + 5) ≤ N := by
    rw [show 2*a*(10*T+4*L+5) = 20*(a*T)+8*(a*L)+10*a by ring]
    omega
  have rem : 2*a * (N/(2*a)) ≤ N := Nat.mul_div_le _ _
  have e : 2*a * (L*T) + 2*N ≤ 2*a * N := by
    rw [Nat.mul_assoc 2,Nat.mul_assoc 2]; unfold N; omega
  have gap : L*T + 10*T + 4*L + 5 + N/(2*a) ≤ N := by
    apply Nat.le_of_mul_le_mul_left _ (show 0 < 2*a by omega)
    rw [show L*T + 10*T + 4*L + 5 + N/(2*a) = L*T + (10*T + 4*L + 5) + N/(2*a)
          by omega, Nat.mul_add,Nat.mul_add]
    omega
  have many : (2:ℕ)^N ≤ (univ : Finset (Bits L → Bool)).card := by
    simp [N,Bits,Fintype.card_fun]
  simpa [N] using family L T N (N/(2*a)) small gap univ many

#print axioms bits_bound
#print axioms family
#print axioms fair

end
end Crease.Law.Gate.Version
