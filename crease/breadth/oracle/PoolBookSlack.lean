import PoolAttain

/-! Select one joint source/reconstruction table per lane. Raise its
information and weight allowances independently. Only their two sums
are constrained, even though the same tables serve both budgets. -/
namespace Crease.Law.Oracle
open Pool Finset
noncomputable section
variable {d k : ℕ} {c D b : ℝ}

/-- I and R are in bits and ones per k-block, respectively.
E is the Hamming allowance per symbol. -/
structure Allowances (P : Fin d → Source k) (c D b : ℝ) where
  J : Choices P
  I : Fin d → ℝ
  R : Fin d → ℝ
  E : Fin d → ℝ
  info_lt : ∀ i, info (J i) < I i
  load_lt : ∀ i, load (J i).out < R i
  err_nn : ∀ i, 0 ≤ E i
  err_ok : ∀ i, distortion (J i) < E i*k ∨ (E i = 0 ∧ J i = diagonal (P i))
  info_rate : avg I / k < b
  load_rate : avg R / k < c*b
  err_rate : avg E ≤ D

private lemma loosen {f : Fin d → ℝ} {a : ℝ} (hd : 1 ≤ d) (lt : avg f < a) :
    ∃ g : Fin d → ℝ, (∀ i, f i < g i) ∧ avg g < a := by
  obtain ⟨g,hg,ga⟩ := split_prices (a:=a) (r:=f) hd (k:=1) (by decide) (by simpa)
  exact ⟨g,by simpa only [Nat.cast_one,one_mul] using hg,ga⟩

private lemma distortion_allowance {P : Fin d → Source k} (hd : 1 ≤ d) (hk : 0 < k)
    (J : Choices P) (h : loss J < D ∨ (loss J ≤ D ∧ D = 0)) :
    ∃ E : Fin d → ℝ, (∀ i, 0 ≤ E i) ∧
      (∀ i, distortion (J i) < E i*k ∨ (E i = 0 ∧ J i = diagonal (P i))) ∧ avg E ≤ D := by
  rcases h with strict | ⟨hJ,rfl⟩
  · obtain ⟨E,he,le⟩ := loosen (f := fun i => distortion (J i) / k) hd strict
    refine ⟨E,fun i => ?_,fun i => .inl ((div_lt_iff₀ (by positivity)).mp (he i)),le.le⟩
    exact (div_nonneg (distortion_nn _) (by positivity)).trans (he i).le
  · have eq : J = ident P := zero_unique hd hk (P:=P) ⟨J,hJ⟩
    refine ⟨fun _ => 0,fun _ => le_rfl,fun i => .inr ⟨rfl,?_⟩,by simp [avg]⟩
    rw [eq]
    rfl

lemma block_allowances (P : Fin d → Source k) (hd : 1 ≤ d) (hk : 0 < k)
    (hc : 0 < c) (hD : 0 ≤ D) (hb : blockC P c D < b) :
    Nonempty (Allowances P c D b) := by
  have obtainJ : ∃ J : Choices P,
      (loss J < D ∨ (loss J ≤ D ∧ D = 0)) ∧ target true c J < b := by
    rcases hD.eq_or_lt with eq|pos
    · obtain ⟨J,hj,he⟩ := attained true P c hD
      exact ⟨J,.inr ⟨hj,eq.symm⟩,he.trans_lt hb⟩
    obtain ⟨J,hj,lt⟩ := strict_slack true P (c:=c) pos hb
    exact ⟨J,.inl hj,lt⟩
  obtain ⟨J,hj,cost⟩ := obtainJ
  obtain ⟨E,pe,ok,avgE⟩ := distortion_allowance hd hk J hj
  have pk : (0:ℝ) < k := by positivity
  have bound := mul_lt_mul_of_pos_left cost pk
  rw [target_total _ _ _ hk] at bound
  change max (avg fun i => info (J i)) (avg fun i => load (J i).out / c) < _ at bound
  obtain ⟨hi,hr⟩ := max_lt_iff.mp bound
  obtain ⟨I,hi,avgI⟩ := loosen hd hi
  obtain ⟨R,hr,avgR⟩ := loosen (f := fun i => load (J i).out) (a := c*b*k) hd (by
    have lt := mul_lt_mul_of_pos_left hr hc
    rw [avg_scale] at lt
    simp only [mul_div_cancel₀ _ hc.ne'] at lt
    exact lt.trans_eq (by ring))
  exact ⟨⟨J,I,R,E,hi,hr,pe,ok,(div_lt_iff₀' pk).mpr avgI,
    (div_lt_iff₀ pk).mpr avgR,avgE⟩⟩

theorem pooled_allowances (X : Process d) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D)
    (hb : rateC (fun t => X (t+1)) c D < b) :
    ∃ k : ℕ, 0 < k ∧ Nonempty (Allowances (X k) c D b) := by
  obtain ⟨_,⟨t,rfl⟩,lt⟩ := exists_lt_of_csInf_lt (Set.range_nonempty _) hb
  exact ⟨t+1,Nat.succ_pos _,block_allowances (X (t+1)) hd (Nat.succ_pos _) hc hD lt⟩

#print axioms pooled_allowances
end
end Crease.Law.Oracle
