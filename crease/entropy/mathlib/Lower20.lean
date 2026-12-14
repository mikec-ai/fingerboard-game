import Upper20
import Converse
import Speed20

/-!
A cheap prefix on a positive-measure set is enough. Ergodicity makes the
union of its shifted copies conull. A finite missing prefix can be printed
separately. The dictionary argument then forces the source rate down.
-/
noncomputable section
namespace Crease.Entropy
open Filter MeasureTheory Real
open scoped BigOperators Topology

private def dictionary (b : ℝ) (n : ℕ) : Finset (Word n) :=
  Finset.univ.filter fun w => log 2 + (turns n w : ℝ) * log (8*(n:ℝ)) ≤ b*n

private theorem dictionary_size (b : ℝ) (n : ℕ) (hn : 0 < n) :
    ((dictionary b n).card : ℝ) ≤ exp (b*n) := by
  classical
  let D := dictionary b n
  by_cases nonempty : D.Nonempty
  · obtain ⟨w,hw,top⟩ := D.exists_max_image (turns n) nonempty
    have cheap : ∀ v ∈ D.toList, turns n v ≤ turns n w :=
      fun v hv => top v (Finset.mem_toList.mp hv)
    have nat := count_cheap hn D.toList D.nodup_toList cheap
    rw [Finset.length_toList] at nat
    have r : (D.card : ℝ) ≤ 2*(8*(n:ℝ))^(turns n w) := by
      exact_mod_cast (show D.card ≤ 2*(8*n)^(turns n w) by omega)
    have fee := (Finset.mem_filter.mp hw).2
    apply r.trans
    calc
      _ = exp (log 2 + (turns n w : ℝ)*log (8*(n:ℝ))) := by
        rw [exp_add,exp_log (by norm_num : (0:ℝ) < 2),← Real.log_pow,
          exp_log (by positivity)]
      _ ≤ _ := Real.exp_le_exp.mpr fee
  change (D.card : ℝ) ≤ _
  rw [Finset.not_nonempty_iff_eq_empty.mp nonempty,Finset.card_empty,Nat.cast_zero]
  exact (exp_pos _).le

theorem before_cost (x : Ω) (m n : ℕ) :
    turns (n+m) (pref (n+m) x) ≤ turns n (pref n (shift^[m] x)) + m := by
  induction m generalizing x with
  | zero => simp
  | succ m ih =>
    rw [← Nat.add_assoc,Function.iterate_succ_apply]
    exact (prepend_le (n+m) x).trans (Nat.succ_le_succ (ih (shift x)))

/-- Paths with infinitely many low-price prefixes. -/
private def cheap (a : ℝ) : Set Ω :=
  {x | ∀ M : ℕ, ∃ n : ℕ, M ≤ n ∧ normalized n x ≤ a}

private theorem measurable_cheap (a : ℝ) : MeasurableSet (cheap a) := by
  have eq : cheap a = ⋂ M : ℕ, ⋃ n : ℕ, ⋃ _ : M ≤ n,
      (pref n) ⁻¹' {w : Word n | (turns n w : ℝ)*log n/(n : ℝ) ≤ a} := by
    ext x
    simp [cheap,normalized]
  rw [eq]
  exact MeasurableSet.iInter fun _ => MeasurableSet.iUnion fun n =>
    MeasurableSet.iUnion fun _ => (measurable_pref n)
      (Set.to_countable _).measurableSet

private theorem transfer {a b : ℝ} (ha : 0 ≤ a) (lt : a < b)
    (x : Ω) (m : ℕ) (low : shift^[m] x ∈ cheap a) (M : ℕ) :
    ∃ n : ℕ, M ≤ n ∧ pref n x ∈ dictionary b n := by
  obtain ⟨q,hq⟩ := eventually_atTop.1 (speed ha lt m)
  obtain ⟨n,hn,ine⟩ := low (max (max M q) 1)
  refine ⟨n+m,by omega, Finset.mem_filter.mpr ⟨Finset.mem_univ _,?_⟩⟩
  have bound := hq n (by omega) (turns n (pref n (shift^[m] x))) ine
  have one : (1:ℝ) ≤ (↑(n+m:ℕ) : ℝ) := by exact_mod_cast (show 1 ≤ n+m by omega)
  have pos : 0 ≤ log (8*(↑(n+m:ℕ):ℝ)) := Real.log_nonneg (by linarith)
  exact le_trans (add_le_add_left (mul_le_mul_of_nonneg_right
    (Nat.cast_le.mpr (before_cost x m n)) pos) _) bound

theorem almost_lower (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {a : ℝ} (below : a < rate μ) :
    ∀ᵐ x ∂μ, ∀ᶠ n in atTop, a < normalized n x := by
  by_cases ha : 0 ≤ a
  · obtain ⟨b,lt,br⟩ := exists_between below
    let S : Set Ω := ⋃ m : ℕ, (shift^[m]) ⁻¹' cheap a
    have sm : MeasurableSet S := MeasurableSet.iUnion fun m =>
      (measurable_shift.iterate m) (measurable_cheap a)
    have back : shift ⁻¹' S ⊆ S := by
      intro x hx
      obtain ⟨m,hm⟩ := Set.mem_iUnion.mp (show shift x ∈ S from hx)
      exact Set.mem_iUnion.mpr ⟨m+1,by simpa [Function.iterate_succ_apply] using hm⟩
    rcases hμ.ae_empty_or_univ_of_preimage_ae_le sm.nullMeasurableSet
        (Eventually.of_forall fun _ h => back h) with null|full
    · filter_upwards [null] with x hx
      have nogood : x ∉ cheap a := by
        intro low
        have here : x ∈ S := Set.mem_iUnion.mpr ⟨0,low⟩
        exact (show x ∈ (∅ : Set Ω) from Eq.mp hx here)
      change ¬∀ M : ℕ, ∃ n : ℕ, M ≤ n ∧ normalized n x ≤ a at nogood
      obtain ⟨M,no⟩ := not_forall.mp nogood
      exact eventually_atTop.2 ⟨M,fun n hn => lt_of_not_ge (fun le => no ⟨n,hn,le⟩)⟩
    · exfalso
      apply (not_le.mpr br)
      apply converse μ hμ (dictionary b) b (ha.trans lt.le)
      · exact (eventually_ge_atTop 1).mono fun n hn => dictionary_size b n hn
      filter_upwards [full] with x hx
      have here : x ∈ S := Eq.mpr hx (Set.mem_univ x)
      obtain ⟨m,low⟩ := Set.mem_iUnion.mp here
      exact transfer ha lt x m low
  · apply Eventually.of_forall
    intro x
    filter_upwards [eventually_ge_atTop 1] with n hn
    have pos : 0 ≤ log (n:ℝ) := Real.log_nonneg (by exact_mod_cast hn)
    exact lt_of_lt_of_le (lt_of_not_ge ha) (div_nonneg (mul_nonneg (by positivity) pos)
      (by positivity))

#print axioms almost_lower
end Crease.Entropy
