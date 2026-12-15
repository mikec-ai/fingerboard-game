import PoolShearer

/-! Pool over a random position and a uniform word in the trial class.
The empirical joint profile is specified at every word in the class. -/
noncomputable section
namespace Crease.Law.Pool.Count
open Finset
variable {Ω A ι : Type} [Fintype Ω] [Fintype ι] [DecidableEq ι] {k n : ℕ}

lemma as_sum [DecidableEq A] (f : Ω → A) (a : A) :
    count f a = ∑ w, if f w = a then 1 else 0 := by
  rw [sum_boole]; rfl

lemma row_count [DecidableEq A] (f : ι → Ω → A) (i : ι) (a : A) :
    count (both (fun p : ι × Ω => p.1) (fun p => f p.1 p.2)) (i,a) = count (f i) a := by
  rw [as_sum,as_sum,Fintype.sum_prod_type]
  rw [Fintype.sum_eq_single i]
  · simp [both]
  · intro j hj
    simp [both,hj]

lemma row_score (f : ι → Ω → Word k) :
    score (both (fun p : ι × Ω => p.1) (fun p => f p.1 p.2)) -
      score (fun p : ι × Ω => p.1) = ∑ i, score (f i) := by
  have unit (i : ι) : count (fun p : ι × Ω => p.1) i = Fintype.card Ω := by
    rw [as_sum, Fintype.sum_prod_type, Fintype.sum_eq_single i]
    · simp
    intro j hj
    simp [hj]
  unfold score
  rw [← sum_sub_distrib,Fintype.sum_prod_type]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro w _
  dsimp only
  rw [unit i,row_count]
  ring

lemma score_entropy [Fintype A] [DecidableEq A] (f : Ω → A) (p : A → ℝ)
    (h : ∀ a, count f a = Fintype.card Ω * p a) :
    score f = Fintype.card Ω * ∑ a, -(p a * Real.log (p a)) := by
  unfold score
  rw [← weighted f (fun a => Real.log (Fintype.card Ω) - Real.log (count f a)), mul_sum]
  apply sum_congr rfl
  intro a _
  rcases (count_nn f a).eq_or_lt with eq|ha
  · by_cases ho : (Fintype.card Ω : ℝ) = 0
    · simp only [ho, zero_mul, ← eq]
    have hp := (mul_eq_zero.mp ((h a).symm.trans eq.symm)).resolve_left ho
    simp [hp,← eq]
  rw [h a] at ha ⊢
  rw [Real.log_mul (left_ne_zero_of_mul ha.ne') (right_ne_zero_of_mul ha.ne')]
  ring

def Matches {P : Source k} (J : Joint P) (f : ι → Ω → Word k) (y : ι → Word k) : Prop :=
  ∀ w a b, count (fun i => (f i w, y i)) (a,b) = Fintype.card ι * J.p a b

lemma output_bound {P : Source k} (J : Joint P) (f : ι → Ω → Word k)
    (y : ι → Word k) (h : Matches J f y) :
    ∑ i, score (f i) ≤
      Fintype.card ι * (Fintype.card Ω : ℝ) * (entropy P - info J) * Real.log 2 := by
  let I := fun p : ι × Ω => p.1
  let X := fun p : ι × Ω => f p.1 p.2
  let Y := fun p : ι × Ω => y p.1
  have pair (a b : Word k) :
      count (both Y X) (b,a) = Fintype.card (ι × Ω) * J.p a b := by
    rw [as_sum, Fintype.sum_prod_type_right]
    have each (w : Ω) :
        ∑ i : ι, (if both Y X (i,w) = (b,a) then (1:ℝ) else 0) =
        Fintype.card ι * J.p a b := by
      rw [← h w a b, as_sum]
      simp only [both,Y,X, Prod.mk.injEq,and_comm]
    simp_rw [each]
    rw [sum_const,card_univ,nsmul_eq_mul,Fintype.card_prod,Nat.cast_mul]
    ring
  have out (b : Word k) : count Y b = Fintype.card (ι × Ω) * J.out.p b := by
    rw [← count_sum Y X, Joint.out]
    simp only [pair,mul_sum]
  have pairScore : score (both Y X) = Fintype.card (ι × Ω) * (hPair J * Real.log 2) := by
    rw [score_entropy (both Y X) (fun p => J.p p.2 p.1) (fun p => pair p.2 p.1),
      hPair, div_mul_cancel₀ _ log_two_pos.ne', Fintype.sum_prod_type_right]
  have outScore : score Y = Fintype.card (ι × Ω) * (entropy J.out * Real.log 2) := by
    rw [score_entropy Y J.out.p out,entropy,div_mul_cancel₀ _ log_two_pos.ne']
  have hcond := refine_gain I X Y (fun u v hu => congrArg y hu)
  rw [← row_score f]
  refine hcond.trans ?_
  rw [pairScore,outScore,Fintype.card_prod,Nat.cast_mul,info]
  exact le_of_eq (by ring)

theorem profile_volume {P : Source k} (J : Joint P)
    (x : Ω → Word n) (hx : Function.Injective x)
    (M : ι → Finset (Fin n)) (reg : ∀ i, (univ.filter (fun j => i ∈ M j)).card = k)
    (window : ι → Ω → Word k)
    (proj : ∀ j u v, window j u = window j v ↔ ∀ i ∈ M j, x u i = x v i)
    (y : ι → Word k) (h : Matches J window y) (hk : 0 < k) :
    (Fintype.card Ω : ℝ) ≤
      Real.exp ((entropy P - info J) * Real.log 2 / k * Fintype.card ι) := by
  rcases (Nat.zero_le (Fintype.card Ω)).eq_or_lt with z|z
  · rw [← z,Nat.cast_zero]; exact (Real.exp_pos _).le
  have hp : (0:ℝ) < Fintype.card Ω := by positivity
  have t := (shearer x hx M reg window proj).trans (output_bound J window y h)
  rw [← Real.log_le_iff_le_exp hp,div_mul_eq_mul_div, le_div_iff₀ (by positivity : (0:ℝ) < k)]
  apply le_of_mul_le_mul_left _ hp
  convert t using 1 <;> ring

end Crease.Law.Pool.Count
