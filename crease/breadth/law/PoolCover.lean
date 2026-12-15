import PoolLaw

/-! Conditional counting on arbitrary finite data. Uniform on Ω, nats,
multiplied by |Ω| throughout. No independence of observations. -/
noncomputable section
namespace Crease.Law.Pool.Count
open Finset
variable {Ω A B C : Type} [Fintype Ω] [Fintype A] [Fintype B] [Fintype C]
  [DecidableEq A] [DecidableEq B] [DecidableEq C]

def count (f : Ω → A) (a : A) : ℝ := ((univ.filter fun w => f w = a).card : ℝ)

omit [Fintype A] in
lemma count_nn (f : Ω → A) (a : A) : 0 ≤ count f a := by unfold count; positivity

omit [Fintype A] in
lemma count_pos (f : Ω → A) (w : Ω) : 0 < count f (f w) :=
  Nat.cast_pos.mpr (card_pos.mpr ⟨w, mem_filter.mpr ⟨mem_univ _, rfl⟩⟩)

omit [Fintype A] in
lemma count_witness {f : Ω → A} {a : A} (h : 0 < count f a) : ∃ w, f w = a := by
  obtain ⟨w,hw⟩ := card_pos.mp (Nat.cast_pos.mp h)
  exact ⟨w,(mem_filter.mp hw).2⟩

abbrev both (f : Ω → A) (g : Ω → B) (w : Ω) := (f w, g w)

omit [Fintype A] in
lemma count_sum (f : Ω → A) (g : Ω → B) (a : A) :
    ∑ b, count (both f g) (a,b) = count f a := by
  unfold count
  have h := sum_fiberwise (univ.filter fun w => f w = a) g (fun _ => (1:ℝ))
  simpa only [both, Prod.mk.injEq, filter_filter, sum_const, nsmul_eq_mul, mul_one] using h

lemma weighted (f : Ω → A) (h : A → ℝ) :
    ∑ a, count f a * h a = ∑ w, h (f w) := by
  rw [← sum_fiberwise univ f (fun w => h (f w))]
  apply sum_congr rfl
  intro a _
  have r : ∑ w ∈ univ.filter (fun w => f w = a), h (f w) =
      ∑ _ ∈ univ.filter (fun w => f w = a), h a := by
    apply sum_congr rfl; intro w hw; rw [(mem_filter.mp hw).2]
  rw [r,sum_const,nsmul_eq_mul]
  rfl

def score (f : Ω → A) : ℝ :=
  ∑ w, (Real.log (Fintype.card Ω) - Real.log (count f (f w)))

def cond (f : Ω → A) (g : Ω → B) (a : A) (b : B) :=
  count (both f g) (a,b) / count f a

omit [Fintype A] [Fintype B] in
lemma cond_pos (f : Ω → A) (g : Ω → B) (w : Ω) : 0 < cond f g (f w) (g w) :=
  div_pos (count_pos (both f g) w) (count_pos f w)

omit [Fintype A] [Fintype B] in
lemma score_gain (f : Ω → A) (g : Ω → B) :
    score (both f g) - score f = -∑ w, Real.log (cond f g (f w) (g w)) := by
  unfold score
  rw [← sum_sub_distrib, ← sum_neg_distrib]
  apply sum_congr rfl
  intro w _
  rw [cond, Real.log_div (count_pos (both f g) w).ne' (count_pos f w).ne']
  simp only [both]
  ring

omit [Fintype A] in
lemma cond_total (f : Ω → A) (g : Ω → B) (w : Ω) :
    ∑ b, cond f g (f w) b = 1 := by
  simp only [cond, div_eq_mul_inv, ← sum_mul, count_sum, mul_inv_cancel₀ (count_pos f w).ne']

lemma likelihood (f : Ω → A) (g : Ω → B) (q : A → B → ℝ)
    (nn : ∀ a b, 0 ≤ q a b) (pos : ∀ w, 0 < q (f w) (g w))
    (norm : ∀ w, ∑ b, q (f w) b = 1) :
    ∑ w, Real.log (q (f w) (g w)) ≤ ∑ w, Real.log (cond f g (f w) (g w)) := by
  have e (a : A) :
      ∑ b, count (both f g) (a,b) * Real.log (q a b) ≤
        ∑ b, count (both f g) (a,b) * Real.log (cond f g a b) := by
    by_cases ha : ∃ w, f w = a
    · obtain ⟨w,rfl⟩ := ha
      have gcell (b : B) :
          count (both f g) (f w,b) * Real.log (q (f w) b) -
          count (both f g) (f w,b) * Real.log (cond f g (f w) b) ≤
            count f (f w) * q (f w) b - count (both f g) (f w,b) := by
        have hq (h : 0 < count (both f g) (f w,b)) : 0 < q (f w) b := by
          obtain ⟨v,hv⟩ := count_witness h
          obtain ⟨h1,h2⟩ := Prod.mk.inj hv
          rw [← h1, ← h2]; exact pos v
        have bound := gibbs_cell (count_nn (both f g) (f w,b))
          (mul_nonneg (count_nn f (f w)) (nn _ _)) (fun h => mul_pos (count_pos f w) (hq h))
        rcases (count_nn (both f g) (f w,b)).eq_or_lt with h|h
        · simpa [← h] using bound
        rw [Real.log_mul (count_pos f w).ne' (hq h).ne'] at bound
        rw [cond, Real.log_div h.ne' (count_pos f w).ne']
        linarith
      have u := sum_le_sum (s := univ) (fun b _ => gcell b)
      rw [sum_sub_distrib, sum_sub_distrib, ← mul_sum, norm w, count_sum,
        mul_one, sub_self] at u
      exact sub_nonpos.mp u
    have z (b : B) : count (both f g) (a,b) = 0 := by
      rcases (count_nn (both f g) (a,b)).eq_or_lt with eq|h
      · exact eq.symm
      obtain ⟨w,hw⟩ := count_witness h
      exact (ha ⟨w,(Prod.mk.inj hw).1⟩).elim
    simp [z]
  rw [← weighted (both f g) (fun p => Real.log (q p.1 p.2)),
      ← weighted (both f g) (fun p => Real.log (cond f g p.1 p.2)),
      Fintype.sum_prod_type, Fintype.sum_prod_type]
  exact sum_le_sum (fun a _ => e a)

omit [Fintype C] in
/-- Conditioning on a refinement can only decrease uncertainty. -/
lemma refine_gain (f : Ω → A) (g : Ω → B) (h : Ω → C)
    (refines : ∀ u v, f u = f v → h u = h v) :
    score (both f g) - score f ≤ score (both h g) - score h := by
  classical
  rw [score_gain,score_gain,neg_le_neg_iff]
  let v (a : A) (p : ∃ w, f w = a) := Classical.choose p
  let q (a : A) (b : B) :=
    if p : ∃ w, f w = a then cond h g (h (v a p)) b else 0
  have eq (w : Ω) : q (f w) = cond h g (h w) := by
    funext b
    have p : ∃ u, f u = f w := ⟨w,rfl⟩
    dsimp [q]
    rw [dif_pos p,refines (v (f w) p) w (Classical.choose_spec p)]
  have nn (a : A) (b : B) : 0 ≤ q a b := by
    dsimp [q]
    split
    · exact div_nonneg (count_nn _ _) (count_nn _ _)
    · exact le_rfl
  have u := likelihood f g q nn (fun w => by rw [eq]; exact cond_pos h g w)
    (fun w => by simp_rw [eq]; exact cond_total h g w)
  simpa only [eq] using u

-- Generate the equations here so independent imports reuse one declaration.
#print equations count

end Crease.Law.Pool.Count
