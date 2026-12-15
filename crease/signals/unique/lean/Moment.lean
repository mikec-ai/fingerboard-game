import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Prod
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.Data.Set.Finite.Range
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Sum
import Mathlib.Analysis.Complex.Basic
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Constructions.BorelSpace.Complex

/-!
Finite high Fourier moments in Sidon.tex. A column without singleton symbols
factors through a table of m symbols. Rows may be restricted to any family
of distinct words. The product law samples an input per coordinate-symbol
pair. Frequencies can use the same inputs with different phase functions.
-/

namespace SidonMoment

open Finset MeasureTheory
open scoped Classical ComplexConjugate

variable {T A : Type*} [Fintype T] {m : ℕ}

/-- Every position has a different position with the same symbol.
The witnesses need not pair the positions into disjoint pairs. -/
def NoSingleton (f : T → A) : Prop := ∀ t, ∃ u, u ≠ t ∧ f u = f t

/-- Choose two different occurrences of each symbol in the range. -/
theorem range_card_le (ht : Fintype.card T = 2 * m)
    {f : T → A} (hf : NoSingleton f) : Fintype.card (Set.range f) ≤ m := by
  choose i hi using fun a : Set.range f => a.property
  choose j hj hj' using fun a : Set.range f => hf (i a)
  let pos (a : Set.range f) (b : Bool) := if b then j a else i a
  have hp (a : Set.range f) (b : Bool) : f (pos a b) = a.val := by
    cases b <;> simp [pos, hj', hi]
  have inj : Function.Injective (fun z : Set.range f × Bool => pos z.1 z.2) := by
    rintro ⟨a, b⟩ ⟨c, d⟩ he
    change pos a b = pos c d at he
    have : a = c := Subtype.ext ((hp a b).symm.trans ((congrArg f he).trans (hp c d)))
    subst c
    cases b <;> cases d
    · rfl
    · exact (hj a he.symm).elim
    · exact (hj a he).elim
    · rfl
  have bound := Fintype.card_le_of_injective _ inj
  rw [Fintype.card_prod, Fintype.card_bool, ht] at bound
  omega

variable [DecidableEq T]

theorem column_count (ht : Fintype.card T = 2 * m) (A : Type*) [Fintype A] :
    Fintype.card {f : T → A // NoSingleton f} ≤ m ^ (2*m) * Fintype.card A ^ m := by
  let Col := {f : T → A // NoSingleton f}
  obtain ⟨pad⟩ : Nonempty (Fin m ↪ T) := Function.Embedding.nonempty_of_card_le (by
    rw [Fintype.card_fin, ht]
    omega)
  have encode (f : Col) :
      ∃ code : (T → Fin m) × (Fin m → A), code.2 ∘ code.1 = f.val := by
    obtain ⟨e⟩ : Nonempty (Set.range f.val ↪ Fin m) :=
      Function.Embedding.nonempty_of_card_le (by
        rw [Fintype.card_fin]
        exact range_card_le ht f.property)
    refine ⟨⟨fun t => e ⟨f.val t, t, rfl⟩,
        Function.extend e Subtype.val (f.val ∘ pad)⟩, ?_⟩
    funext t
    exact e.injective.extend_apply _ _ _
  choose code decode using encode
  have inj : Function.Injective code := by
    intro f g he
    apply Subtype.ext
    rw [← decode f, ← decode g, he]
  simpa only [Fintype.card_prod, Fintype.card_fun, Fintype.card_fin, ht]
    using Fintype.card_le_of_injective code inj

variable {I W : Type*} [Fintype I] [Fintype W] {S : I → Type*} [∀ i, Fintype (S i)]

/-- Distinct words may have arbitrary dependencies between their columns.
Repeated rows in a tuple are allowed. -/
theorem tuple_count (ht : Fintype.card T = 2 * m) (word : W → ∀ i, S i)
    (hw : Function.Injective word) :
    Fintype.card {x : T → W // ∀ i, NoSingleton (fun t => word (x t) i)} ≤
      m ^ (2 * m * Fintype.card I) * (∏ i, Fintype.card (S i)) ^ m := by
  let Rows := {x : T → W // ∀ i, NoSingleton (fun t => word (x t) i)}
  let Col (i : I) := {f : T → S i // NoSingleton f}
  let transpose (x : Rows) (i : I) : Col i := ⟨fun t => word (x.val t) i, x.property i⟩
  have hinj : Function.Injective transpose := by
    intro x y he
    apply Subtype.ext
    funext t
    apply hw
    funext i
    exact congrFun (congrArg Subtype.val (congrFun he i)) t
  calc
    _ ≤ Fintype.card (∀ i, Col i) := Fintype.card_le_of_injective transpose hinj
    _ = ∏ i, Fintype.card (Col i) := Fintype.card_pi
    _ ≤ ∏ i, m ^ (2*m) * Fintype.card (S i) ^ m :=
      prod_le_prod (fun _ _ => Nat.zero_le _) (fun i _ => column_count ht (S i))
    _ = _ := by rw [prod_mul_distrib, prod_const, card_univ, prod_pow, pow_mul m (2*m)]

/-- The triangle inequality splits the expansion into finitely many heavy
terms and the rest, each of modulus at most ε. -/
theorem expansion_bound (ht : Fintype.card T = 2 * m) (word : W → ∀ i, S i)
    (hw : Function.Injective word) (c : (T → W) → ℂ)
    {ε : ℝ} (hε : 0 ≤ ε) (hunit : ∀ x, ‖c x‖ ≤ 1)
    (hsingle : ∀ x i t, (∀ u, u ≠ t → word (x u) i ≠ word (x t) i) → ‖c x‖ ≤ ε) :
    ‖∑ x, c x‖ ≤ (Fintype.card W : ℝ) ^ (2*m) * ε +
      (m : ℝ) ^ (2 * m * Fintype.card I) * (∏ i, (Fintype.card (S i) : ℝ)) ^ m := by
  let heavy (x : T → W) := ∀ i, NoSingleton (fun t => word (x t) i)
  have hc : (univ.filter heavy).card ≤
      m ^ (2 * m * Fintype.card I) * (∏ i, Fintype.card (S i)) ^ m := by
    rw [← Fintype.card_subtype]
    exact tuple_count ht word hw
  calc
    _ ≤ ∑ x, ‖c x‖ := norm_sum_le _ _
    _ ≤ ∑ x, (ε + if heavy x then 1 else 0) := by
      apply sum_le_sum
      intro x _
      by_cases hx : heavy x
      · rw [if_pos hx]
        exact (hunit x).trans (le_add_of_nonneg_left hε)
      · rw [if_neg hx, add_zero]
        unfold heavy NoSingleton at hx
        push_neg at hx
        obtain ⟨i, t, hs⟩ := hx
        exact hsingle x i t hs
    _ ≤ _ := by
      rw [sum_add_distrib, sum_const, nsmul_eq_mul, card_univ, Fintype.card_fun, ht,
        Nat.cast_pow, sum_boole]
      exact add_le_add le_rfl (by exact_mod_cast hc)

private abbrev Copies (m : ℕ) := Fin m ⊕ Fin m

private def orient : Copies m → ℂ →+* ℂ
  | .inl _ => RingHom.id ℂ
  | .inr _ => conj

private theorem orient_norm (t : Copies m) (z : ℂ) : ‖orient t z‖ = ‖z‖ := by
  cases t <;> simp [orient]

private theorem expand (m : ℕ) (z : W → ℂ) :
    ((‖∑ w, z w‖ ^ (2*m) : ℝ) : ℂ) =
      ∑ x : Copies m → W, ∏ t, orient t (z (x t)) := by
  rw [← Fintype.prod_sum (κ := fun _ : Copies m => W) (fun t w => orient t (z w)),
    Fintype.prod_sum_type]
  simp only [orient, RingHom.id_apply, ← map_sum, prod_const, card_univ, Fintype.card_fin,
    ← mul_pow, Complex.mul_conj, Complex.normSq_eq_norm_sq, pow_mul, Complex.ofReal_pow]

/-- A single independent variable can appear multiple times, possibly with
different signs. Collect all of its occurrences before integrating. -/
private noncomputable def block (f : Copies m → A) (a : A) (z : ℂ) : ℂ :=
  ∏ t, if f t = a then orient t z else 1

private theorem block_continuous (f : Copies m → A) (a : A) :
    Continuous (block f a) := by
  unfold block
  apply continuous_finset_prod
  intro t _
  by_cases h : f t = a
  · simp only [if_pos h]
    cases t
    · exact continuous_id
    · exact Complex.continuous_conj
  · simp only [if_neg h]
    exact continuous_const

private theorem prod_unit {J : Type*} [Fintype J] {z : J → ℂ} (h : ∀ j, ‖z j‖ ≤ 1) :
    ‖∏ j, z j‖ ≤ 1 := by
  rw [norm_prod]
  exact prod_le_one (fun _ _ => norm_nonneg _) (fun j _ => h j)

private theorem prod_le_factor {J : Type*} [Fintype J] {z : J → ℂ} (h : ∀ j, ‖z j‖ ≤ 1)
    (j : J) : ‖∏ k, z k‖ ≤ ‖z j‖ := by
  rw [← prod_erase_mul _ _ (mem_univ j), norm_mul, norm_prod]
  exact mul_le_of_le_one_left (norm_nonneg _) (prod_le_one (fun _ _ => norm_nonneg _)
    (fun k _ => h k))

private theorem block_unit (f : Copies m → A) (a : A) {z : ℂ} (hz : ‖z‖ ≤ 1) :
    ‖block f a z‖ ≤ 1 := by
  apply prod_unit
  intro t
  split
  · rwa [orient_norm]
  · simp

omit [Fintype W] in
private theorem regroup (word : W → ∀ i, S i) (b : W → ℂ) (x : Copies m → W)
    (U : ∀ i, S i → ℂ) :
    (∏ t, orient t (b (x t) * ∏ i, U i (word (x t) i))) =
      (∏ t, orient t (b (x t))) *
      ∏ i, ∏ a, block (fun t => word (x t) i) a (U i a) := by
  simp only [map_mul, map_prod, prod_mul_distrib]
  congr 1
  rw [prod_comm]
  apply prod_congr rfl
  intro i _
  unfold block
  rw [prod_comm (s := (univ : Finset (S i)))]
  apply prod_congr rfl
  intro t _
  exact (Fintype.prod_ite_eq (word (x t) i) (fun a => orient t (U i a))).symm

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]

/-- The required consequence of joint independence, stated for products of
continuous functions of separate entries. All entries used below take values
in the closed unit disk. -/
def Factors (μ : Measure Ω) (U : ∀ i, S i → Ω → ℂ) : Prop :=
  ∀ g : ∀ i, S i → ℂ → ℂ, (∀ i a, Continuous (g i a)) →
    (∫ ω, ∏ i, ∏ a, g i a (U i a ω) ∂μ) =
      ∏ i, ∏ a, ∫ ω, g i a (U i a ω) ∂μ

omit [IsProbabilityMeasure μ] in
private theorem singleton (f : Copies m → A) (t : Copies m)
    (hs : ∀ u, u ≠ t → f u ≠ f t) (U : Ω → ℂ) :
    ‖∫ ω, block f (f t) (U ω) ∂μ‖ = ‖∫ ω, U ω ∂μ‖ := by
  have eq (z : ℂ) : block f (f t) z = orient t z := by
    unfold block
    rw [prod_eq_single_of_mem t (mem_univ t) (fun u _ hn => if_neg (hs u hn)), if_pos rfl]
  simp_rw [eq]
  cases t
  · rfl
  · simp only [orient, integral_conj, Complex.norm_conj]

private theorem mean_unit {z : Ω → ℂ} (h : ∀ ω, ‖z ω‖ ≤ 1) :
    ‖∫ ω, z ω ∂μ‖ ≤ 1 := by
  simpa using norm_integral_le_of_norm_le_const (μ := μ) (f := z) (Filter.Eventually.of_forall h)

/-- Moment bound for an unnormalized sum of products of independent phases.
The coefficients are fixed while the entire table U is averaged. -/
theorem moment_bound (m : ℕ) (word : W → ∀ i, S i) (hw : Function.Injective word)
    (b : W → ℂ) (hb : ∀ w, ‖b w‖ ≤ 1)
    (U : ∀ i, S i → Ω → ℂ) (hU : ∀ i a, Measurable (U i a))
    (hunit : ∀ i a ω, ‖U i a ω‖ ≤ 1) (hfac : Factors μ U)
    {ε : ℝ} (hε : 0 ≤ ε) (hmean : ∀ i a, ‖∫ ω, U i a ω ∂μ‖ ≤ ε) :
    (∫ ω, ‖∑ w, b w * ∏ i, U i (word w i) ω‖ ^ (2*m) ∂μ) ≤
      (Fintype.card W : ℝ) ^ (2*m) * ε +
      (m : ℝ) ^ (2 * m * Fintype.card I) * (∏ i, (Fintype.card (S i) : ℝ)) ^ m := by
  let B (x : Copies m → W) := ∏ t, orient t (b (x t))
  let g (x : Copies m → W) (i : I) (a : S i) := block (fun t => word (x t) i) a
  let term (x : Copies m → W) (ω : Ω) := B x * ∏ i, ∏ a, g x i a (U i a ω)
  have hB (x) : ‖B x‖ ≤ 1 := prod_unit (fun t => by rw [orient_norm]; exact hb _)
  have hg (x i a ω) : ‖g x i a (U i a ω)‖ ≤ 1 := block_unit _ _ (hunit i a ω)
  have ht (x ω) : ‖term x ω‖ ≤ 1 := by
    unfold term
    rw [norm_mul]
    exact mul_le_one₀ (hB x) (norm_nonneg _) (prod_unit (fun i => prod_unit (fun a => hg x i a ω)))
  have hint (x) : Integrable (term x) μ := by
    have hmeas : Measurable (term x) := by
      unfold term
      apply measurable_const.mul
      apply Finset.measurable_prod
      intro i _
      apply Finset.measurable_prod
      intro a _
      exact (block_continuous _ _).measurable.comp (hU i a)
    exact (integrable_const (1 : ℝ)).mono' hmeas.aestronglyMeasurable
      (Filter.Eventually.of_forall (ht x))
  have expn (ω : Ω) :
      ((‖∑ w, b w * ∏ i, U i (word w i) ω‖ ^ (2*m) : ℝ) : ℂ) =
        ∑ x, term x ω := by
    rw [expand]
    exact sum_congr rfl (fun x _ => regroup word b x (fun i a => U i a ω))
  calc
    _ ≤ ‖∑ x, ∫ ω, term x ω ∂μ‖ := by
      rw [← integral_finset_sum _ (fun x _ => hint x)]
      simp_rw [← expn]
      rw [integral_complex_ofReal, Complex.norm_real, Real.norm_eq_abs]
      exact le_abs_self _
    _ ≤ _ := by
      have hc : Fintype.card (Copies m) = 2*m := by
        rw [Fintype.card_sum, Fintype.card_fin, two_mul]
      refine expansion_bound hc word hw (fun x => ∫ ω, term x ω ∂μ) hε
        (fun x => mean_unit (μ := μ) (ht x)) ?_
      intro x i t hs
      let v (k : I) (a : S k) := ∫ ω, g x k a (U k a ω) ∂μ
      have hv (k a) : ‖v k a‖ ≤ 1 := mean_unit (μ := μ) (hg x k a)
      have hprod (k) : ‖∏ a, v k a‖ ≤ 1 := prod_unit (hv k)
      have hsingle : ‖v i (word (x t) i)‖ ≤ ε :=
        (singleton (μ := μ) (fun u => word (x u) i) t hs (U i (word (x t) i))).trans_le
          (hmean _ _)
      dsimp only [term]
      rw [integral_const_mul, hfac (g x) (fun _ _ => block_continuous _ _), norm_mul]
      exact (mul_le_of_le_one_left (norm_nonneg _) (hB x)).trans
        ((prod_le_factor hprod i).trans
          ((prod_le_factor (hv i) (word (x t) i)).trans hsingle))

/-- The estimate for a uniform average over the allowed words. The power
depends on their number, even when they form a sparse subset of all words. -/
theorem normalized_moment [Nonempty W] (m : ℕ)
    (word : W → ∀ i, S i) (hw : Function.Injective word)
    (b : W → ℂ) (hb : ∀ w, ‖b w‖ ≤ 1)
    (U : ∀ i, S i → Ω → ℂ) (hU : ∀ i a, Measurable (U i a))
    (hunit : ∀ i a ω, ‖U i a ω‖ ≤ 1) (hfac : Factors μ U)
    {ε : ℝ} (hε : 0 ≤ ε) (hmean : ∀ i a, ‖∫ ω, U i a ω ∂μ‖ ≤ ε) :
    (∫ ω, ‖(∑ w, b w * ∏ i, U i (word w i) ω) / (Fintype.card W : ℂ)‖ ^ (2*m) ∂μ) ≤
      ε + (m : ℝ) ^ (2 * m * Fintype.card I) * (∏ i, (Fintype.card (S i) : ℝ)) ^ m /
        (Fintype.card W : ℝ) ^ (2*m) := by
  have hp : 0 < (Fintype.card W : ℝ) := by exact_mod_cast Fintype.card_pos
  have hpow := pow_pos hp (2*m)
  simp_rw [norm_div, Complex.norm_natCast, div_pow]
  rw [integral_div]
  apply (div_le_div_of_nonneg_right
    (moment_bound m word hw b hb U hU hunit hfac hε hmean) hpow.le).trans
  rw [add_div, mul_div_cancel_left₀ _ hpow.ne']

/-- Fubini with one copy of the same probability law at each table entry. -/
private theorem table_integral {J : Type*} [Fintype J] (μ : Measure Ω)
    [IsProbabilityMeasure μ] (f : J → Ω → ℂ) :
    (∫ x, ∏ j, f j (x j) ∂Measure.pi (fun _ : J => μ)) = ∏ j, ∫ u, f j u ∂μ := by
  letI : MeasureSpace Ω := ⟨μ⟩
  haveI : IsProbabilityMeasure (volume : Measure Ω) := ‹IsProbabilityMeasure μ›
  exact integral_fintype_prod_eq_prod J (E := fun _ => Ω) f

private theorem table_entry {J : Type*} [Fintype J] (j : J) (μ : Measure Ω)
    [IsProbabilityMeasure μ] (f : Ω → ℂ) :
    (∫ x, f (x j) ∂Measure.pi (fun _ : J => μ)) = ∫ u, f u ∂μ := by
  let h (k : J) (u : Ω) := if j = k then f u else 1
  have eq (x : J → Ω) : (∏ k, h k (x k)) = f (x j) :=
    Fintype.prod_ite_eq j (fun k => f (x k))
  have ih (k : J) : (∫ u, h k u ∂μ) = if j = k then (∫ u, f u ∂μ) else 1 := by
    by_cases he : j = k <;> simp [h, he]
  simp_rw [← eq, table_integral μ h, ih]
  exact Fintype.prod_ite_eq j (fun _ => ∫ u, f u ∂μ)

theorem product_factors (μ : Measure Ω) [IsProbabilityMeasure μ]
    (phase : ∀ i, S i → Ω → ℂ) :
    Factors (Measure.pi (fun _ : Sigma S => μ))
      (fun i a x => phase i a (x ⟨i, a⟩)) := by
  intro g _
  let f (j : Sigma S) (u : Ω) := g j.1 j.2 (phase j.1 j.2 u)
  have eq (x : Sigma S → Ω) :
      (∏ i, ∏ a, g i a (phase i a (x ⟨i, a⟩))) = ∏ j, f j (x j) :=
    (Fintype.prod_sigma (fun j => f j (x j))).symm
  simp_rw [eq, table_integral μ f, Fintype.prod_sigma]
  apply prod_congr rfl
  intro i _
  apply prod_congr rfl
  intro a _
  exact (table_entry (J := Sigma S) ⟨i, a⟩ μ (f ⟨i, a⟩)).symm

/-- The finite single-level estimate with explicit independent sampling of
one random input per coordinate-symbol pair. Only the mean of the individual
phase requires a Fourier estimate. No independence between words is needed. -/
theorem product_moment [Nonempty W] (m : ℕ)
    (word : W → ∀ i, S i) (hw : Function.Injective word)
    (b : W → ℂ) (hb : ∀ w, ‖b w‖ ≤ 1)
    (phase : ∀ i, S i → Ω → ℂ) (hmeas : ∀ i a, Measurable (phase i a))
    (hunit : ∀ i a u, ‖phase i a u‖ ≤ 1)
    {ε : ℝ} (hε : 0 ≤ ε) (hmean : ∀ i a, ‖∫ u, phase i a u ∂μ‖ ≤ ε) :
    (∫ x, ‖(∑ w, b w * ∏ i, phase i (word w i) (x ⟨i, word w i⟩)) /
        (Fintype.card W : ℂ)‖ ^ (2*m) ∂Measure.pi (fun _ : Sigma S => μ)) ≤
      ε + (m : ℝ) ^ (2 * m * Fintype.card I) * (∏ i, (Fintype.card (S i) : ℝ)) ^ m /
        (Fintype.card W : ℝ) ^ (2*m) := by
  refine normalized_moment (μ := Measure.pi (fun _ : Sigma S => μ)) m word hw b hb
    (fun i a x => phase i a (x ⟨i, a⟩))
    (fun i a => (hmeas i a).comp (measurable_pi_apply (X := fun _ : Sigma S => Ω) ⟨i, a⟩))
    (fun i a x => hunit i a (x ⟨i, a⟩))
    (product_factors μ phase) hε ?_
  intro i a
  exact (congrArg norm (table_entry (J := Sigma S) ⟨i, a⟩ μ (phase i a))).trans_le (hmean i a)

omit [∀ i, Fintype (S i)] in
private theorem average_integrable [Nonempty W] (n : ℕ)
    (word : W → ∀ i, S i) (b : W → ℂ) (hb : ∀ w, ‖b w‖ ≤ 1)
    (U : ∀ i, S i → Ω → ℂ) (hU : ∀ i a, Measurable (U i a))
    (hunit : ∀ i a ω, ‖U i a ω‖ ≤ 1) :
    Integrable (fun ω => ‖(∑ w, b w * ∏ i, U i (word w i) ω) / (Fintype.card W : ℂ)‖ ^ n) μ := by
  let y (w : W) (ω : Ω) := b w * ∏ i, U i (word w i) ω
  have hmeas : Measurable (fun ω => ∑ w, y w ω) := by
    apply Finset.measurable_sum
    intro w _
    exact measurable_const.mul (Finset.measurable_prod _ (fun i _ => hU i (word w i)))
  refine (integrable_const (1 : ℝ)).mono'
    (((hmeas.div_const (Fintype.card W : ℂ)).norm.pow_const n).aestronglyMeasurable) ?_
  apply Filter.Eventually.of_forall
  intro ω
  have hy (w : W) : ‖y w ω‖ ≤ 1 := by
    unfold y
    rw [norm_mul]
    exact mul_le_one₀ (hb w) (norm_nonneg _) (prod_unit (fun i => hunit i (word w i) ω))
  have hsum : ‖∑ w, y w ω‖ ≤ (Fintype.card W : ℝ) := by
    simpa using norm_sum_le_of_le (f := fun w => y w ω) (n := fun _ => 1) univ (fun w _ => hy w)
  rw [Real.norm_eq_abs, abs_of_nonneg (pow_nonneg (norm_nonneg _) _)]
  refine pow_le_one₀ (norm_nonneg _) ?_
  rw [norm_div, Complex.norm_natCast]
  exact (div_le_one (by exact_mod_cast Fintype.card_pos : 0 < (Fintype.card W : ℝ))).mpr hsum

private theorem markov_union {F : Type*} [Fintype F] (n : ℕ) (z : F → Ω → ℂ)
    (hint : ∀ f, Integrable (fun x => ‖z f x‖ ^ n) μ)
    {C : ℝ} (hbound : ∀ f, (∫ x, ‖z f x‖ ^ n ∂μ) ≤ C)
    {τ : ℝ} (hτ : 0 < τ) :
    μ.real {x | ∃ f, τ ≤ ‖z f x‖} ≤ (Fintype.card F : ℝ) * (C / τ ^ n) := by
  let bad (f : F) := {x | τ ≤ ‖z f x‖}
  have eq : {x | ∃ f, τ ≤ ‖z f x‖} = ⋃ f, bad f := by ext; simp [bad]
  rw [eq]
  apply (measureReal_iUnion_fintype_le bad).trans
  have hbad (f : F) : μ.real (bad f) ≤ C / τ ^ n := by
    apply (le_div_iff₀' (pow_pos hτ n)).mpr
    have mark := mul_meas_ge_le_integral_of_nonneg
      (Filter.Eventually.of_forall (fun x => pow_nonneg (norm_nonneg (z f x)) n))
      (hint f) (τ ^ n)
    apply le_trans _ (mark.trans (hbound f))
    exact mul_le_mul_of_nonneg_left (measureReal_mono (fun _ h => pow_le_pow_left₀ hτ.le h n))
      (pow_pos hτ n).le
  simpa using sum_le_sum (s := univ) (fun f _ => hbad f)

/-- One shared table works across the frequency family F. The probability
of a large coefficient at any frequency is bounded without any independence
assumption across frequencies. -/
theorem frequency_union [Nonempty W] {F : Type*} [Fintype F] (m : ℕ)
    (word : W → ∀ i, S i) (hw : Function.Injective word)
    (b : F → W → ℂ) (hb : ∀ f w, ‖b f w‖ ≤ 1)
    (phase : F → ∀ i, S i → Ω → ℂ) (hmeas : ∀ f i a, Measurable (phase f i a))
    (hunit : ∀ f i a u, ‖phase f i a u‖ ≤ 1)
    {ε : ℝ} (hε : 0 ≤ ε) (hmean : ∀ f i a, ‖∫ u, phase f i a u ∂μ‖ ≤ ε)
    {τ : ℝ} (hτ : 0 < τ) :
    (Measure.pi (fun _ : Sigma S => μ)).real
      {x | ∃ f, τ ≤ ‖(∑ w, b f w * ∏ i, phase f i (word w i) (x ⟨i, word w i⟩)) /
        (Fintype.card W : ℂ)‖} ≤
      (Fintype.card F : ℝ) * ((ε + (m : ℝ) ^ (2 * m * Fintype.card I) *
        (∏ i, (Fintype.card (S i) : ℝ)) ^ m / (Fintype.card W : ℝ) ^ (2*m)) / τ ^ (2*m)) := by
  refine markov_union (μ := Measure.pi (fun _ : Sigma S => μ)) (2*m)
    (fun f x => (∑ w, b f w * ∏ i, phase f i (word w i) (x ⟨i, word w i⟩)) /
      (Fintype.card W : ℂ)) ?_
    (fun f => product_moment (μ := μ) m word hw (b f) (hb f) (phase f) (hmeas f)
      (hunit f) hε (hmean f)) hτ
  intro f
  exact average_integrable (μ := Measure.pi (fun _ : Sigma S => μ)) (2*m) word (b f) (hb f)
    (fun i a x => phase f i a (x ⟨i, a⟩))
    (fun i a => (hmeas f i a).comp (measurable_pi_apply (X := fun _ : Sigma S => Ω) ⟨i, a⟩))
    (fun i a x => hunit f i a (x ⟨i, a⟩))

end SidonMoment

#print axioms SidonMoment.range_card_le
#print axioms SidonMoment.column_count
#print axioms SidonMoment.tuple_count
#print axioms SidonMoment.expansion_bound
#print axioms SidonMoment.moment_bound
#print axioms SidonMoment.normalized_moment
#print axioms SidonMoment.product_factors
#print axioms SidonMoment.product_moment
#print axioms SidonMoment.frequency_union
