import CoverBound

/-!
Finite success counts for short lists. A sampled list covers at least
one half of the elementary upper bound at every length. This is a
statement for one joint table, before any union over types or native
machine compilation.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype Real
open scoped Classical
noncomputable section

variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

def covered (x : I → A) (y : I → B) {r : ℕ} (l : Fin r → Words y) :=
  card {u : Words x // ∃ i, hit x y u (l i)}

theorem chance_le (x : I → A) (y : I → B) : chance x y ≤ 1 :=
  (div_le_one (Nat.cast_pos.mpr (words_pos y))).mpr (Nat.cast_le.mpr (hits_le x y))

private theorem miss_estimate {p : ℝ} (lo : 0 ≤ p) (hi : p ≤ 1) (r : ℕ) :
    (1-p)^r ≤ 1 - min 1 (r*p) / 2 := by
  have hpos : 0 < 1+p := by linarith
  have q : 1-p ≤ 1/(1+p) := (le_div_iff₀ hpos).mpr (by nlinarith [sq_nonneg p])
  have step := pow_le_pow_left₀ (sub_nonneg.mpr hi) q r
  rw [div_pow,one_pow] at step
  have hr : 0 ≤ (r:ℝ)*p := by positivity
  have hr' : 0 < 1+(r:ℝ)*p := by linarith
  have h := one_add_mul_le_pow (show -2 ≤ p by linarith) r
  apply (step.trans (div_le_div_of_nonneg_left zero_le_one hr' h)).trans
  apply (div_le_iff₀ hr').mpr
  rcases le_total 1 ((r:ℝ)*p) with lt|lt
  · rw [min_eq_left lt]
    linarith
  · rw [min_eq_right lt]
    nlinarith [mul_le_mul_of_nonneg_right lt hr]

/-- Exact average miss fraction is attainable or improvable by a list. -/
theorem some_coverage (x : I → A) (y : I → B) (r : ℕ) :
    ∃ l : Fin r → Words y,
      card (Words x) * (1 - (1 - chance x y)^r) ≤ (covered x y l : ℝ) := by
  obtain ⟨l, hl⟩ := type_list x y r
  have h : (missed (hit x y) r l : ℝ) * (card (Words y) : ℝ)^r ≤
      card (Words x) * ((card (Words y) - hits x y : ℕ) : ℝ)^r := by exact_mod_cast hl
  have hy : (0 : ℝ) < card (Words y) := Nat.cast_pos.mpr (words_pos y)
  have hm : (missed (hit x y) r l : ℝ) ≤ card (Words x) * (1 - chance x y)^r := by
    unfold chance
    rw [← div_self hy.ne', ← sub_div,div_pow, ← mul_div_assoc]
    rw [Nat.cast_sub (hits_le x y)] at h
    exact (le_div_iff₀ (pow_pos hy r)).mpr h
  have hc : missed (hit x y) r l = card (Words x) - covered x y l := by
    unfold missed covered
    rw [← card_subtype_compl]
    exact card_congr (Equiv.subtypeEquivRight fun _ => not_exists.symm)
  have hle : covered x y l ≤ card (Words x) := card_subtype_le _
  rw [hc,Nat.cast_sub hle] at hm
  exact ⟨l,by linarith⟩

/-- Page 7, lower half of the finite success sandwich. -/
theorem half_cover (x : I → A) (y : I → B) (r : ℕ) :
    ∃ l : Fin r → Words y,
      card (Words x) * min 1 (r * chance x y) / 2 ≤ (covered x y l : ℝ) := by
  obtain ⟨l,hl⟩ := some_coverage x y r
  have step := miss_estimate (chance_pos x y).le (chance_le x y) r
  have up := mul_le_mul_of_nonneg_left step (Nat.cast_nonneg (α := ℝ) (card (Words x)))
  exact ⟨l,by linarith⟩

end
end Crease.Entropy.Breadth.Cover
