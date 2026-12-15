import Mathlib.Algebra.BigOperators.Field
import CoverRound
import CoverTile

/-!
Finite dictionary valid on one nearby input composition. Rounding acts
on the conditional rows, hence a small *input* error suffices. A modulus
for the three continuous functionals is an explicit hypothesis here.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real
open scoped Classical
noncomputable section
variable {M k m : ℕ} {P : Pool.Source k}

def empirical (x : Fin M → Pool.Word k) (hm : 0 < M) : Pool.Source k where
  p a := Pool.Count.count x a / (M : ℝ)
  nn a := div_nonneg (Pool.Count.count_nn x a) (Nat.cast_nonneg _)
  total := by
    have h := Pool.Count.weighted x (fun _ => 1)
    simp only [mul_one,Finset.sum_const,Finset.card_univ,card_fin,nsmul_eq_mul] at h
    rw [← Finset.sum_div,h,div_self (show (0:ℝ) < M from Nat.cast_pos.mpr hm).ne']

def measured (x y : Fin M → Pool.Word k) (hm : 0 < M) : Pool.Joint (empirical x hm) where
  p a b := Pool.Count.count (Pool.Count.both x y) (a,b) / (M : ℝ)
  nn a b := div_nonneg (Pool.Count.count_nn _ _) (Nat.cast_nonneg _)
  rows a := by rw [← Finset.sum_div,Pool.Count.count_sum]; rfl

theorem measured_realizes (x y : Fin M → Pool.Word k) (hm : 0 < M) :
    Realizes (measured x y hm) x y := by
  intro a b
  simp only [measured,card_fin,mul_div_cancel₀ _ (show (0:ℝ) < M from Nat.cast_pos.mpr hm).ne']

def Near (P : Pool.Source k) (δ : ℝ) (x : Fin M → Pool.Word k) : Prop :=
  ∀ a, |Pool.Count.count x a / M - P.p a| < δ

theorem nearby_output (J : Pool.Joint P) (x : Fin M → Pool.Word k)
    {δ : ℝ} (hm : 0 < M) (big : (card (Pool.Word k) : ℝ) / M ≤ δ/2)
    (hx : Near P (δ/2) x) :
    ∃ y : Fin M → Pool.Word k, ∀ a b, |(measured x y hm).p a b - J.p a b| < δ := by
  obtain ⟨y,hy⟩ := round_channel J x (by simpa using hm)
  simp only [card_fin] at hy
  refine ⟨y,fun a b => ?_⟩
  exact (hy a b).trans_lt (by linarith [hx a])

def Stable (J : Pool.Joint P) (ε δ : ℝ) : Prop :=
  ∀ {Q : Pool.Source k} (K : Pool.Joint Q), (∀ a b, |K.p a b - J.p a b| < δ) →
    Pool.info K ≤ Pool.info J + ε ∧ Pool.load K.out ≤ Pool.load J.out + ε ∧
    Pool.distortion K ≤ Pool.distortion J + ε

theorem nearby_codebook {J : Pool.Joint P} {ε δ c D : ℝ} (stable : Stable J ε δ)
    (hm : 0 < M) (big : (card (Pool.Word k) : ℝ) / M ≤ δ/2)
    (budget : M * ((Pool.info J + ε) * log 2) +
      listOverhead (Fin M) (Pool.Word k) (Pool.Word k) k ≤ m * log 2)
    (load : M * (Pool.load J.out + ε) ≤ c * m)
    (error : Pool.distortion J + ε ≤ D * k)
    (x : Fin M → Pool.Word k) (hx : Near P (δ/2) x) :
    ∃ C : Finset (Pool.Word (M*k)), C.card ≤ 2^m ∧
      (∀ v ∈ C, Pool.weight v ≤ c*m) ∧
      ∀ u : Words x, ∃ v ∈ C, Pool.hamming (flatten u.val) v ≤ D*(M*k : ℕ) := by
  obtain ⟨y,hy⟩ := nearby_output J x hm big hx
  obtain ⟨hi,hw,hd⟩ := stable (measured x y hm) hy
  apply flattened_codebook (measured_realizes x y hm) hm _ _ (hd.trans error)
  · exact (add_le_add_right (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right hi Pool.log_two_pos.le) (Nat.cast_nonneg M)) _).trans budget
  · exact (mul_le_mul_of_nonneg_left hw (Nat.cast_nonneg M)).trans load

end
end Crease.Entropy.Breadth.Cover
