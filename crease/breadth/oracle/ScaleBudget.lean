import GateCompiler
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
Explicit detector, table and boundary costs. With S+3k=L and n+k=L
the full mask bank costs exactly twice the row count. Every address
and every mask is billed, including all unused labels.
-/

namespace Crease.Law.Gate.OracleScale

variable {n k S L : ℕ}

theorem mask_price (hn : n+k=L) (hs : S+3*k=L) :
    (2^k * (2^(S+1)-1) + 2^k)*2^k = 2*2^n := by
  have pos : 1 ≤ 2^(S+1) := Nat.one_le_two_pow
  rw [← Nat.mul_succ, Nat.succ_eq_add_one, Nat.sub_add_cancel pos,← Nat.pow_add,← Nat.pow_add,
    show k + (S+1) + k = 1+n by omega,Nat.pow_add 2 1]

theorem setup (K : ℕ) (hn : n+k=L) (hs : S+3*k=L) :
    2*budget n k (2^k * (2^(S+1)-1) + 2^k) + 2^n + 2^n*(2*K) ≤
      2^n*(8*L + 9 + 2*K) := by
  have kn : k ≤ n := by omega
  have a := Nat.mul_le_mul_left (2^n) (show 2*n+1 ≤ 2*L+1 by omega)
  have b := Nat.mul_le_mul (Nat.pow_le_pow_right (by decide : 0<2) kn)
    (show 2*k+1 ≤ 2*L+1 by omega)
  rw [budget,mask_price hn hs]
  calc
    _ ≤ 2*(2^n*(2*L+1)+2^n*(2*L+1)+2*2^n) + 2^n + 2^n*(2*K) := by omega
    _ = _ := by ring

theorem cubic (L δ : ℕ) : L^3 ≤ 2^(3*(L.log2+1)+δ) := by
  calc
    _ ≤ (2^(L.log2+1))^3 := Nat.pow_le_pow_left Nat.lt_log2_self.le _
    _ ≤ _ := by
      rw [← Nat.pow_mul]
      apply Nat.pow_le_pow_right (by decide)
      rw [Nat.mul_comm (L.log2+1)]
      omega

end Crease.Law.Gate.OracleScale
