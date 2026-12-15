import SourceGate
import Mathlib.Logic.Equiv.Fin.Basic

/-! Ordinary binary inputs, bit zero least significant. Lane i uses
the contiguous addresses [i*t, (i+1)*t). Within a row the compiler
instead needs the lane bits at the low end of the column number.
Only a fixed permutation of input wires is needed to do this. -/
namespace Crease.Law.Oracle
open Crease.Law.Gate
noncomputable section

private def digits (L : ℕ) (x : Fin (2^L)) : Bits L :=
  fun i => x.val.testBit i.val

private theorem digits_bijective (L : ℕ) : Function.Bijective (digits L) := by
  rw [Fintype.bijective_iff_injective_and_card]
  refine ⟨?_,by simp [Bits,Fintype.card_fun]⟩
  intro x y h
  apply Fin.ext
  apply Nat.eq_of_testBit_eq
  intro i
  by_cases small : i < L
  · exact congrFun h ⟨i,small⟩
  · have high : 2^L ≤ (2:ℕ)^i := Nat.pow_le_pow_right (by decide) (le_of_not_gt small)
    rw [Nat.testBit_lt_two_pow (x.isLt.trans_le high),
      Nat.testBit_lt_two_pow (y.isLt.trans_le high)]

def binary (L : ℕ) : Bits L ≃ Fin (2^L) :=
  (Equiv.ofBijective (digits L) (digits_bijective L)).symm

theorem binary_bit {L : ℕ} (x : Bits L) (j : Fin L) :
    (binary L x).val.testBit j.val = x j :=
  congrFun ((binary L).symm_apply_apply x) j

/-- The external order is independent of the cut into rows. -/
def order (d : ℕ) : LaneOrder d := fun L _ e =>
  ((binary L).trans (finCongr e)).trans finProdFinEquiv.symm

variable {n u δ L : ℕ}

theorem lane_number {t : ℕ} (e : 2^L = 2^δ*t) (i : Fin (2^δ)) (j : Fin t) :
    (binary L ((order (2^δ) L t e).symm (i,j))).val = j.val + t*i.val := by
  simp only [order,Equiv.symm_trans_apply,Equiv.symm_symm,
    Equiv.apply_symm_apply]
  rfl

namespace Address

def col (u δ : ℕ) : Bits (u+δ) ≃ Fin (2^u*2^δ) :=
  (binary (u+δ)).trans (finCongr (pow_add _ _ _))

def column (u δ : ℕ) : Bits (u+δ) ≃ Fin (2^u) × Fin (2^δ) :=
  (col u δ).trans finProdFinEquiv.symm

theorem low_number (x : Bits (u+δ)) :
    (binary (u+δ) x).val = (column u δ x).2.val + 2^δ*(column u δ x).1.val := by
  change (col u δ x).val = (finProdFinEquiv (column u δ x)).val
  rw [column,Equiv.trans_apply,Equiv.apply_symm_apply]

/-- Convert virtual row and column bits to the physical external address. -/
def join (e : 2^L = 2^δ*(2^n*2^u)) (z : Addr n (u+δ)) : Bits L :=
  let p := column u δ z.2
  (order (2^δ) L _ e).symm (p.2,finProdFinEquiv (binary n z.1,p.1))

theorem join_number (e : 2^L = 2^δ*(2^n*2^u)) (z : Addr n (u+δ)) :
    (binary L (join e z)).val =
      2^u * (2^n * (column u δ z.2).2.val + (binary n z.1).val) +
        (column u δ z.2).1.val := by
  unfold join
  rw [lane_number]
  change (column u δ z.2).1.val + 2^u * (binary n z.1).val +
    2^n * 2^u * (column u δ z.2).2.val = _
  ring

/-- Place row bits in [u,u+n), low column bits (lane) above them,
and the remaining column bits (time offset) below them. -/
def route (h : L = n+(u+δ)) : Fin n ⊕ Fin (u+δ) → Fin L
  | .inl i => ⟨i.val + u,by omega⟩
  | .inr j =>
    if lo : j.val < δ then ⟨j.val + n + u,by omega⟩ else ⟨j.val - δ,by omega⟩

theorem route_inj (h : L = n+(u+δ)) : Function.Injective (route h) := by
  intro i j eq
  have eq' := congrArg Fin.val eq
  cases i <;> cases j <;> simp only [route] at eq' <;>
    (try split_ifs at eq') <;> (try dsimp only at eq') <;> simp only [Sum.inl.injEq,Sum.inr.injEq,reduceCtorEq,Fin.ext_iff] <;> omega

theorem wire (h : L = n+(u+δ)) (e : 2^L = 2^δ*(2^n*2^u))
    (z : Addr n (u+δ)) (i : Fin n ⊕ Fin (u+δ)) :
    Version.bits z i = join e z (route h i) := by
  rw [← binary_bit (join e z),join_number,
      Nat.testBit_two_pow_mul_add _ (column u δ z.2).1.isLt]
  cases i with
  | inl j =>
    simp only [route,Version.bits]
    rw [if_neg (by omega),Nat.add_sub_cancel,
      Nat.testBit_two_pow_mul_add _ (binary n z.1).isLt,if_pos j.isLt,binary_bit]
  | inr j =>
    simp only [route,Version.bits]
    rw [← binary_bit z.2 j,low_number,Nat.add_comm,
      Nat.testBit_two_pow_mul_add _ (column u δ z.2).2.isLt]
    by_cases lo : j.val < δ
    · rw [dif_pos lo,if_pos lo]
      simp only
      rw [if_neg (by omega),Nat.add_sub_cancel,
        Nat.testBit_two_pow_mul_add _ (binary n z.1).isLt,if_neg (by omega),
        Nat.add_sub_cancel]
    · rw [dif_neg lo,if_neg lo,if_pos (by simp only; omega)]

theorem join_bijective (h : L = n+(u+δ)) (e : 2^L = 2^δ*(2^n*2^u)) :
    Function.Bijective (join e) := by
  rw [Fintype.bijective_iff_injective_and_card]
  refine ⟨?_,by simp [Addr,Bits,Fintype.card_fun,h,pow_add]⟩
  intro x y eq
  have same (i : Fin n ⊕ Fin (u+δ)) : Version.bits x i = Version.bits y i := by
    rw [wire h e,wire h e,eq]
  exact Prod.ext (funext (fun j => same (.inl j))) (funext (fun j => same (.inr j)))

#print axioms wire
#print axioms join_bijective
end Address
end
end Crease.Law.Oracle
