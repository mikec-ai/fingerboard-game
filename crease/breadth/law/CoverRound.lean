import CoverPool

/-!
Integerize a finite channel on the rows of an actual input word. The
last symbol takes any rounding residual. The total in each row is exact,
including null rows. The error per joint probability is bounded uniformly.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real
open scoped Classical
noncomputable section

private theorem round_row {A : Type} [Fintype A] (n : ℕ) (anchor : A)
    (p : A → ℝ) (nn : ∀ b, 0 ≤ p b) (total : ∑ b, p b = 1) :
    ∃ q : A → ℕ, ∑ b, q b = n ∧ ∀ b, |(q b : ℝ) - n * p b| ≤ card A := by
  let f (b : A) := ⌊n * p b⌋₊
  let S := ∑ b, f b
  have le (b : A) : (f b : ℝ) ≤ n * p b :=
    Nat.floor_le (mul_nonneg (Nat.cast_nonneg _) (nn b))
  have lt (b : A) : n * p b < (f b : ℝ) + 1 := Nat.lt_floor_add_one _
  have up := Finset.sum_le_sum (s:=Finset.univ) fun b _ => le b
  have lo := Finset.sum_le_sum (s:=Finset.univ) fun b _ => (lt b).le
  rw [← Finset.mul_sum,total,mul_one,← Nat.cast_sum] at up
  rw [← Finset.mul_sum,total,mul_one,Finset.sum_add_distrib,← Nat.cast_sum,
      Finset.sum_const,Finset.card_univ,nsmul_eq_mul,mul_one] at lo
  have hs : S ≤ n := Nat.cast_le.mp up
  have ht : (n:ℝ) ≤ S + (card A : ℝ) := lo
  have hcard : (1:ℝ) ≤ card A := by
    exact_mod_cast Nat.one_le_iff_ne_zero.mpr (card_pos_iff.mpr ⟨anchor⟩).ne'
  refine ⟨fun b => f b + if b = anchor then n-S else 0,?_,fun b => ?_⟩
  · rw [Finset.sum_add_distrib,Fintype.sum_ite_eq']
    exact Nat.add_sub_of_le hs
  · dsimp only
    split
    · rw [Nat.cast_add,Nat.cast_sub hs]
      apply abs_le.mpr
      constructor <;> linarith [le b,lt b,(show (S:ℝ) ≤ n from Nat.cast_le.mpr hs)]
    · rw [Nat.add_zero]
      apply abs_le.mpr
      constructor <;> linarith [le b,lt b]

variable {I : Type} [Fintype I]

private theorem realize_rows {A B : Type} [DecidableEq A] [DecidableEq B] [Fintype B]
    (x : I → A) (q : A → B → ℕ)
    (h : ∀ a, ∑ b, q a b = card {i // x i = a}) :
    ∃ y : I → B, ∀ a b, Pool.Count.count (Pool.Count.both x y) (a,b) = q a b := by
  let e (a : A) : {i // x i = a} ≃ Σ b, Fin (q a b) :=
    equivOfCardEq (by rw [card_sigma]; simp only [card_fin,h])
  let y (i : I) := (e (x i) ⟨i,rfl⟩).1
  have he (a : A) (i : {i // x i = a}) : y i.val = (e a i).1 := by
    rcases i with ⟨i,rfl⟩
    rfl
  refine ⟨y,fun a b => ?_⟩
  have hc : (Finset.univ.filter (fun i => x i = a ∧ y i = b)).card = q a b := by
    have h₀ : (Finset.univ.filter (fun i => x i = a ∧ y i = b)).card =
        ∑ i : {i // x i = a}, if y i.val = b then 1 else 0 := by
      rw [← Finset.filter_filter,Finset.card_filter]
      exact Finset.sum_subtype _ (fun _ => by simp) _
    rw [h₀]
    simp only [he]
    have s := Equiv.sum_comp (e a)
      (fun j => if j.1 = b then (1 : ℕ) else 0)
    rw [s,Fintype.sum_sigma]
    rw [← Fintype.sum_ite_eq' b (q a)]
    apply Finset.sum_congr rfl
    intro j _
    by_cases hj : j = b <;> simp [hj]
  simpa only [Pool.Count.count,Pool.Count.both,Prod.mk.injEq] using congrArg Nat.cast hc

variable {k : ℕ} {P : Pool.Source k}

/-- Output word for a desired channel. Each joint cell loses at most
|B|/M plus the observed error of its own source marginal. -/
theorem round_channel (J : Pool.Joint P) (x : I → Pool.Word k) (hm : 0 < card I) :
    ∃ y : I → Pool.Word k, ∀ a b,
      |Pool.Count.count (Pool.Count.both x y) (a,b) / card I - J.p a b| ≤
        (card (Pool.Word k) : ℝ) / card I + |Pool.Count.count x a / card I - P.p a| := by
  have hm' : (0:ℝ) < card I := Nat.cast_pos.mpr hm
  let n (a : Pool.Word k) := card {i // x i = a}
  choose q total bounded using fun a =>
    round_row (n a) a (J.kernel a) (J.kernel_nn a) (J.kernel_total a)
  obtain ⟨y,hy⟩ := realize_rows x q total
  refine ⟨y,fun a b => ?_⟩
  have raw : Pool.Count.count x a = (n a : ℝ) := by
    unfold n
    rw [card_subtype]
    rfl
  rw [hy,raw,← J.recover a b]
  have h₁ : |(q a b : ℝ) / card I - (n a : ℝ) / card I * J.kernel a b| ≤
      (card (Pool.Word k) : ℝ) / card I := by
    rw [div_mul_eq_mul_div,← sub_div,abs_div,abs_of_pos hm']
    exact div_le_div_of_nonneg_right (bounded a b) hm'.le
  have h₂ : J.kernel a b ≤ 1 := by
    rw [← J.kernel_total a]
    exact Finset.single_le_sum (fun i _ => J.kernel_nn a i) (Finset.mem_univ b)
  apply (abs_sub_le _ ((n a : ℝ) / card I * J.kernel a b) _).trans
  apply add_le_add h₁
  rw [← sub_mul,abs_mul,abs_of_nonneg (J.kernel_nn a b)]
  exact mul_le_of_le_one_right (abs_nonneg _) h₂

end
end Crease.Entropy.Breadth.Cover
