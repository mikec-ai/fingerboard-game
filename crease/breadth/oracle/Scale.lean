import ScaleBudget
import SourceCost

/-!
For all sufficiently large address lengths, a deterministic low-address
width works. Three times the bit length of L supplies a cubic number of
columns per lane. Sacrificing 3k bits from the dictionary keeps its setup
cheap and accommodates the floor in the support cap.
-/

namespace Crease.Law.Gate
open Real Filter
noncomputable section

namespace OracleScale

def columns (L δ : ℕ) := 3*(L.log2+1)+δ

private theorem sublinear (δ W : ℕ) {ε : ℝ} (pos : 0 < ε) :
    ∀ᶠ L : ℕ in atTop, 3*(columns L δ:ℝ)+W < ε*L := by
  have p := log_pos (by norm_num : (1:ℝ)<2)
  have big := Tendsto.const_mul_atTop (half_pos pos) (tendsto_natCast_atTop_atTop (R:=ℝ))
  filter_upwards [Crease.Entropy.Breadth.log_linear_cap (c:=9/log 2) (half_pos pos),
    big.eventually_ge_atTop (9+3*δ+W),eventually_gt_atTop 0] with L small tail hl
  have e : (2:ℝ)^L.log2 ≤ L := by exact_mod_cast Nat.log2_self_le hl.ne'
  have bound := log_le_log (by positivity) e
  rw [log_pow] at bound
  rw [div_mul_eq_mul_div,div_lt_iff₀ p] at small
  have head : 9*(L.log2:ℝ) < ε/2*L := by
    apply lt_of_mul_lt_mul_right _ p.le
    linarith
  unfold columns
  push_cast
  linarith

private theorem enough (δ : ℕ) {c : ℝ} (hc : 0 < c) :
    ∀ᶠ L : ℕ in atTop, 1 ≤ 3*(columns L δ:ℝ)*c := by
  obtain ⟨m,h⟩ := exists_nat_gt (1/c)
  filter_upwards [eventually_ge_atTop (2^m)] with L high
  have pos := lt_of_lt_of_le (by positivity : 0 < (2:ℕ)^m) high
  have ml := (Nat.le_log2 pos.ne').mpr high
  have wide : (m:ℝ) ≤ 3*(columns L δ:ℝ) := by
    exact_mod_cast (by unfold columns; omega : m ≤ 3*columns L δ)
  exact (div_le_iff₀ hc).mp (h.le.trans wide)

private theorem setup_small (K : ℕ) {ε : ℝ} (pos : 0 < ε) :
    ∀ᶠ L : ℕ in atTop, ∀ n k S : ℕ, n+k=L → S+3*k=L → L^3 ≤ 2^k →
      (((2*budget n k (2^k*(2^(S+1)-1)+2^k)+2^n+2^n*(2*K) : ℕ):ℝ) * L) <
        ε*2^L := by
  have big := Tendsto.const_mul_atTop pos (tendsto_natCast_atTop_atTop (R:=ℝ))
  filter_upwards [big.eventually_gt_atTop (17+2*K),eventually_ge_atTop 1]
    with L high hl n k S hn hs cube
  have bound := Nat.cast_le (α:=ℝ) |>.mpr (setup K hn hs)
  apply (mul_le_mul_of_nonneg_right bound (Nat.cast_nonneg (α:=ℝ) L)).trans_lt
  push_cast
  have h1 : (1:ℝ) ≤ L := by exact_mod_cast hl
  have row : (L:ℝ)^3 ≤ 2^k := by exact_mod_cast cube
  have inside : (8*L + 9 + 2*(K:ℝ))*L < ε*(2:ℝ)^k := by
    calc
      _ ≤ (17+2*(K:ℝ))*L*L := by
        apply mul_le_mul_of_nonneg_right _ (by positivity)
        linarith [mul_le_mul_of_nonneg_left h1 (by positivity : (0:ℝ) ≤ 2*K)]
      _ < ε*(L:ℝ)^3 := by
        linarith [mul_lt_mul_of_pos_right high (by positivity : 0 < (L:ℝ)^2)]
      _ ≤ _ := mul_le_mul_of_nonneg_left row pos.le
  have bigpow : (2:ℝ)^L = 2^n * 2^k := by rw [← hn,pow_add]
  rw [bigpow]
  linarith [mul_lt_mul_of_pos_left inside (by positivity : 0 < (2:ℝ)^n)]

private theorem paid {L S W charge : ℕ} {b r : ℝ}
    (room : b*L ≤ r*((S-W+1:ℕ):ℝ)) (limit : (charge:ℝ) ≤ (2:ℝ)^L*b) :
    ((charge/(S-W+1):ℕ):ℝ)*L ≤ r*2^L := by
  have pos : (0:ℝ) < ((S-W+1:ℕ):ℝ) := by positivity
  apply (mul_le_mul_of_nonneg_right Nat.cast_div_le (Nat.cast_nonneg (α:=ℝ) L)).trans
  rw [div_mul_eq_mul_div,div_le_iff₀ pos]
  linarith [mul_le_mul_of_nonneg_right limit (Nat.cast_nonneg (α:=ℝ) L),
    mul_le_mul_of_nonneg_left room (by positivity : 0 ≤ (2:ℝ)^L)]

end OracleScale
open OracleScale

/-- All parameters are chosen before seeing the realized charge.
L counts address bits, not truth table entries. The gate count includes
the full clean implementation, all row endings and both tile boundaries. -/
theorem oracle_scale (δ W K : ℕ) {a b c : ℝ} (hb : 0 ≤ b) (ba : b < a) (hc : 0 < c) :
    ∀ᶠ L : ℕ in atTop, ∃ n u k S : ℕ, n+k=L ∧ k=u+δ ∧ K ≤ 2^u ∧ W ≤ S ∧
    0 < S ∧ 1 ≤ ⌊c*L⌋₊ ∧ (S:ℝ)*c ≤ ⌊c*L⌋₊ ∧
    ∀ charge : ℕ, (charge:ℝ) ≤ (2:ℝ)^L*b →
      ((2 * budget n k (2^k*(2^(S+1)-1)+2^k) +
        (charge/(S-W+1)+2^n+2^n*(2*K)) : ℕ):ℝ)*L/(2:ℝ)^L < a := by
  obtain ⟨r,br,ra⟩ := exists_between ba
  have pr := lt_of_le_of_lt hb br
  let ε := (r-b)/r
  have pos : 0 < ε := div_pos (sub_pos.mpr br) pr
  have le : ε ≤ 1 := (div_le_one pr).mpr (by linarith)
  filter_upwards [sublinear δ W pos,enough δ hc,setup_small K (sub_pos.mpr ra),
    eventually_ge_atTop K] with L small high fit big
  let k := columns L δ
  let n := L-k
  let u := 3*(L.log2+1)
  let S := L-3*k
  change 3*(k:ℝ)+W < ε*L at small
  change 1 ≤ 3*(k:ℝ)*c at high
  have minor : 3*k+W < L := by
    have t : ε*L ≤ L := mul_le_of_le_one_left (by positivity) le
    exact_mod_cast lt_of_lt_of_le small t
  have hn : n+k=L := by dsimp [n]; omega
  have hs : S+3*k=L := by dsimp [S]; omega
  have eq : (S:ℝ)+3*k=L := by exact_mod_cast hs
  have Spos : 0 < S := by omega
  have ws : W ≤ S := by omega
  have large : 1 ≤ c*L := by
    linarith [mul_nonneg (Nat.cast_nonneg (α:=ℝ) S) hc.le,
      congrArg (fun x => x*c) eq]
  have floor : (S:ℝ)*c ≤ ⌊c*L⌋₊ := by
    linarith [Nat.lt_floor_add_one (c*L),congrArg (fun x => x*c) eq]
  have ku : K ≤ 2^u := by
    apply big.trans
    exact Nat.lt_log2_self.le.trans (Nat.pow_le_pow_right (by decide) (by unfold u; omega))
  refine ⟨n,u,k,S,hn,rfl,ku,ws,Spos,(Nat.one_le_floor_iff _).mpr large,floor,?_⟩
  have room : b*L ≤ r*((S-W+1:ℕ):ℝ) := by
    rw [Nat.cast_add,Nat.cast_sub ws,Nat.cast_one]
    have slack := mul_lt_mul_of_pos_left small pr
    rw [← mul_assoc,show r*ε=r-b by unfold ε; field_simp] at slack
    linarith [congrArg (fun x => x*r) eq]
  intro charge limit
  have setupCost := fit _ _ _ hn hs (cubic L δ)
  have wordCost := paid room limit
  apply (div_lt_iff₀ (by positivity : 0 < (2:ℝ)^L)).mpr
  simp only [Nat.cast_add] at setupCost ⊢
  linarith

#print axioms oracle_scale

end
end Crease.Law.Gate
