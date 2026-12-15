import PoolLimit
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog

/-! Pass from empirical laws to a true source marginal at fixed width,
without supposing that the reconstructed word has a limiting profile.
All coordinates of the joint mass table are kept, including zero cells. -/
noncomputable section
namespace Crease.Law.Pool
open Finset Filter Topology
variable {d k : ℕ} {P : Fin d → Source k}
  {Q : ℕ → Fin d → Source k} {J : ∀ n, Choices (Q n)} {L : Choices P}

def Approaches (J : ∀ n, Choices (Q n)) (L : Choices P) :=
  ∀ i a b, Tendsto (fun n => (J n i).p a b) atTop (𝓝 ((L i).p a b))

lemma compact (J : ∀ n, Choices (Q n))
    (h : ∀ i a, Tendsto (fun n => (Q n i).p a) atTop (𝓝 ((P i).p a))) :
    ∃ L : Choices P, ∃ φ : ℕ → ℕ, StrictMono φ ∧ Approaches (fun n => J (φ n)) L := by
  let t := fun n i a b => (J n i).p a b
  have box (n : ℕ) : t n ∈ Set.Icc (fun _ _ _ => (0:ℝ)) (fun _ _ _ => (1:ℝ)) := by
    refine ⟨fun i a b => (J n i).nn a b,?_⟩
    intro i a b
    have l := single_le_sum (f := (J n i).p a) (fun b _ => (J n i).nn a b) (mem_univ b)
    rw [(J n i).rows] at l
    have r := single_le_sum (f := (Q n i).p) (fun a _ => (Q n i).nn a) (mem_univ a)
    rw [(Q n i).total] at r
    exact l.trans r
  obtain ⟨v,hv,φ,mono,lim⟩ := isCompact_Icc.tendsto_subseq box
  have entries (i a b) : Tendsto (fun n => (J (φ n) i).p a b) atTop (𝓝 (v i a b)) :=
    tendsto_pi_nhds.mp (tendsto_pi_nhds.mp (tendsto_pi_nhds.mp lim i) a) b
  have rows (i a) : ∑ b, v i a b = (P i).p a := by
    have u := tendsto_finset_sum univ (fun b _ => entries i a b)
    simp only [Joint.rows] at u
    exact tendsto_nhds_unique u ((h i a).comp mono.tendsto_atTop)
  exact ⟨fun i => ⟨v i, hv.1 i, rows i⟩,φ,mono,entries⟩

lemma entropy_limit {R : ℕ → Source k} {S : Source k}
    (h : ∀ a, Tendsto (fun n => (R n).p a) atTop (𝓝 (S.p a))) :
    Tendsto (fun n => entropy (R n)) atTop (𝓝 (entropy S)) :=
  (tendsto_finset_sum univ (fun a _ =>
    (Real.continuous_mul_log.continuousAt.tendsto.comp (h a)).neg)).div_const _

lemma average_limit {f : ℕ → Fin d → ℝ} {a : Fin d → ℝ}
    (h : ∀ i, Tendsto (fun n => f n i) atTop (𝓝 (a i))) :
    Tendsto (fun n => avg (f n)) atTop (𝓝 (avg a)) :=
  (tendsto_finset_sum (f := fun i n => f n i) univ (fun i _ => h i)).div_const _

lemma objective_limit (pool : Bool) {f g : ℕ → Fin d → ℝ} {a b : Fin d → ℝ}
    (h : ∀ i, Tendsto (fun n => f n i) atTop (𝓝 (a i)))
    (s : ∀ i, Tendsto (fun n => g n i) atTop (𝓝 (b i))) :
    Tendsto (fun n => objective pool (f n) (g n)) atTop (𝓝 (objective pool a b)) := by
  cases pool
  · exact average_limit (f := fun n i => max (f n i) (g n i)) fun i => (h i).max (s i)
  · exact (average_limit h).max (average_limit s)

lemma Approaches.input (h : Approaches J L) (i a) :
    Tendsto (fun n => (Q n i).p a) atTop (𝓝 ((P i).p a)) := by
  have r := tendsto_finset_sum univ fun b _ => h i a b
  simpa only [Joint.rows] using r

lemma Approaches.output (h : Approaches J L) (i b) :
    Tendsto (fun n => (J n i).out.p b) atTop (𝓝 ((L i).out.p b)) :=
  tendsto_finset_sum univ fun a _ => h i a b

lemma Approaches.joint_entropy (h : Approaches J L) (i) :
    Tendsto (fun n => hPair (J n i)) atTop (𝓝 (hPair (L i))) :=
  (tendsto_finset_sum univ fun a _ => tendsto_finset_sum univ fun b _ =>
    (Real.continuous_mul_log.continuousAt.tendsto.comp (h i a b)).neg).div_const _

lemma Approaches.bits (h : Approaches J L) (i) :
    Tendsto (fun n => Pool.bits (J n) i) atTop (𝓝 (Pool.bits L i)) :=
  (((entropy_limit (h.input i)).add
    (entropy_limit (R := fun n => (J n i).out) (h.output i))).sub
      (h.joint_entropy i)).div_const _

lemma Approaches.load (h : Approaches J L) (c : ℝ) (i) :
    Tendsto (fun n => quota c (J n) i) atTop (𝓝 (quota c L i)) :=
  (tendsto_finset_sum univ fun b _ => (h.output i b).mul_const (weight b)).div_const _

lemma Approaches.loss (h : Approaches J L) :
    Tendsto (fun n => Pool.loss (J n)) atTop (𝓝 (Pool.loss L)) :=
  average_limit (f := fun n i => distortion (J n i) / k) fun i =>
    (tendsto_finset_sum univ fun a _ => tendsto_finset_sum univ fun b _ =>
      (h i a b).mul_const (hamming a b)).div_const _

/-- Charge the information rate less the finite marginal correction.
The empirical block entropy occurs with a minus sign. -/
def adjusted (pool : Bool) (u : Fin d → ℝ) (c : ℝ) (L : Choices P) :=
  objective pool (fun i => bits L i + (u i - hRate P i)) (quota c L)

lemma Approaches.adjusted (h : Approaches J L) (pool : Bool) (u : Fin d → ℝ) (c : ℝ) :
    Tendsto (fun n => Pool.adjusted pool u c (J n)) atTop (𝓝 (Pool.adjusted pool u c L)) :=
  objective_limit pool (f := fun n i => Pool.bits (J n) i + (u i - hRate (Q n) i))
    (g := fun n => quota c (J n))
    (a := fun i => Pool.bits L i + (u i - hRate P i)) (b := quota c L)
    (fun i => (h.bits i).add ((entropy_limit (h.input i)).div_const (k:ℝ) |>.const_sub (u i)))
    (h.load c)

lemma correction (pool : Bool) (u : Fin d → ℝ) (c : ℝ) (L : Choices P) :
    target pool c L ≤ adjusted pool u c L + avg (fun i => |hRate P i - u i|) := by
  let g := fun i => |hRate P i - u i|
  have thin : objective pool g g = avg g := by
    cases pool <;> simp [objective,localCost,poolCost]
  change _ ≤ _ + avg g
  rw [← thin]
  apply combine
  · intro i
    unfold g
    linarith [le_abs_self (hRate P i - u i)]
  intro i
  exact le_add_of_nonneg_right (abs_nonneg _)

theorem compact_price (pool : Bool) (u : Fin d → ℝ) (c D a : ℝ)
    (approx : ∀ δ : ℝ, 0 < δ → ∃ Q : Fin d → Source k, ∃ J : Choices Q,
      (∀ i x, |(Q i).p x - (P i).p x| < δ) ∧ loss J ≤ D ∧ adjusted pool u c J ≤ a + δ) :
    price pool P c D ≤ a + avg (fun i => |hRate P i - u i|) := by
  let e := fun n : ℕ => 1 / ((n : ℝ) + 1)
  have ez : Tendsto e atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  choose R K close ok bound using fun n : ℕ => approx (e n) (by unfold e; positivity)
  have convergence (i x) :
      Tendsto (fun n => (R n i).p x) atTop (𝓝 ((P i).p x)) := by
    apply Metric.tendsto_nhds.mpr
    intro δ pos
    filter_upwards [ez.eventually_lt_const pos] with n small
    rw [Real.dist_eq]
    exact (close n i x).trans small
  obtain ⟨M,φ,hφ,conv⟩ := compact K convergence
  have admissible : loss M ≤ D :=
    le_of_tendsto_of_tendsto conv.loss tendsto_const_nhds (Eventually.of_forall fun n => ok (φ n))
  have limit : adjusted pool u c M ≤ a + 0 :=
    le_of_tendsto_of_tendsto (conv.adjusted pool u c) ((ez.comp hφ.tendsto_atTop).const_add a)
      (Eventually.of_forall fun n => bound (φ n))
  rw [add_zero] at limit
  exact (best_le (fun Z : Feasible P D => target_nn pool Z.val c) ⟨M,admissible⟩).trans
    ((correction pool u c M).trans (add_le_add_right limit _))

#print axioms compact_price


section
variable {R : ℕ → Source k} {S : Source k}
  {K : ∀ n, Joint (R n)} {M : Joint S}

private lemma one_approach
    (h : ∀ x y, Tendsto (fun n => (K n).p x y) atTop (𝓝 (M.p x y))) :
    Approaches (fun n (_ : Fin 1) => K n) (fun (_ : Fin 1) => M) := fun _ => h

lemma info_limit (h : ∀ x y, Tendsto (fun n => (K n).p x y) atTop (𝓝 (M.p x y))) :
    Tendsto (fun n => info (K n)) atTop (𝓝 (info M)) := by
  have a := one_approach h
  exact ((entropy_limit (R := R) (S := S) (a.input 0)).add
    (entropy_limit (R := fun n => (K n).out) (S := M.out) (a.output 0))).sub (a.joint_entropy 0)

lemma load_limit (h : ∀ x y, Tendsto (fun n => (K n).p x y) atTop (𝓝 (M.p x y))) :
    Tendsto (fun n => load (K n).out) atTop (𝓝 (load M.out)) :=
  tendsto_finset_sum univ fun b _ => ((one_approach h).output 0 b).mul_const (weight b)

lemma distortion_limit (h : ∀ x y, Tendsto (fun n => (K n).p x y) atTop (𝓝 (M.p x y))) :
    Tendsto (fun n => distortion (K n)) atTop (𝓝 (distortion M)) :=
  tendsto_finset_sum univ fun a _ => tendsto_finset_sum univ fun b _ =>
    (h a b).mul_const (hamming a b)

end
end Crease.Law.Pool
