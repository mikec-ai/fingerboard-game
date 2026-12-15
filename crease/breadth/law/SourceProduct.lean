import Architecture
import Mathlib.MeasureTheory.Constructions.Pi

/-!
A dictionary converse for independent lanes. Product sources need not
be ergodic under the joint shift. We instead partition a dictionary into
fibers and apply the one-source converse twice. All rates here use nats,
and lengths are measured per lane.
-/

namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset
noncomputable section

private theorem eventually_empty {A : ℕ → Type} (D : ∀ n, Finset (A n))
    {a : ℝ} (neg : a < 0) (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) :
    ∀ᶠ n in atTop, ∀ w, w ∉ D n := by
  filter_upwards [hc,eventually_ge_atTop 1] with n bound hn w mem
  have pos : (0 : ℝ) < n := by exact_mod_cast hn
  have h : (1:ℝ) ≤ (D n).card := by exact_mod_cast card_pos.mpr ⟨w,mem⟩
  exact not_le.mpr (exp_lt_one_iff.mpr (mul_neg_of_neg_of_pos neg pos)) (h.trans bound)

private theorem one_lower (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (D : (n : ℕ) → Finset (Word n)) {a : ℝ} (below : a < rate μ)
    (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) :
    ∀ᵐ x ∂μ, ∀ᶠ n in atTop, pref n x ∉ D n := by
  rcases lt_or_ge a 0 with neg|nonneg
  · exact Eventually.of_forall fun x =>
      (eventually_empty D neg hc).mono fun n small => small (pref n x)
  · exact dictionary_lower μ hμ D a nonneg below hc

section fibers
variable {A B : Type} [DecidableEq A] [DecidableEq B]

private def sectionAt (D : Finset (A × B)) (u : A) : Finset B :=
  (D.filter fun z => z.1 = u).image Prod.snd

private def heavy (D : Finset (A × B)) (threshold : ℝ) : Finset A :=
  (D.image Prod.fst).filter fun u => threshold < ((sectionAt D u).card : ℝ)

private theorem heavy_bound (D : Finset (A × B)) (threshold : ℝ) :
    ((heavy D threshold).card : ℝ) * threshold ≤ D.card := by
  let H := heavy D threshold
  have h : ∀ x ∈ H, threshold ≤ ((D.filter fun z => z.1 = x).card : ℝ) := by
    intro x hx
    exact (mem_filter.mp hx).2.le.trans (Nat.cast_le.mpr card_image_le)
  calc
    _ = ∑ _ ∈ H, threshold := by rw [sum_const,nsmul_eq_mul]
    _ ≤ ∑ x ∈ H, ((D.filter fun z => z.1 = x).card : ℝ) := sum_le_sum h
    _ ≤ D.card := by
      rw [← Nat.cast_sum,sum_card_fiberwise_eq_card_filter]
      exact Nat.cast_le.mpr (card_filter_le _ _)

private theorem section_hit (D : Finset (A × B)) (threshold : ℝ) {u : A}
    (small : u ∉ heavy D threshold) : ((sectionAt D u).card : ℝ) ≤ threshold ∨ threshold < 0 := by
  by_cases hu : u ∈ D.image Prod.fst
  · left
    exact le_of_not_gt fun h => small (mem_filter.mpr ⟨hu,h⟩)
  · have emp : sectionAt D u = ∅ := by
      ext v
      simp only [Finset.not_mem_empty,iff_false]
      intro h
      obtain ⟨z,hz,_⟩ := mem_image.mp h
      exact hu (mem_image.mpr ⟨z,mem_filter.mp hz⟩)
    simp only [emp,card_empty,Nat.cast_zero]
    exact le_or_gt _ _
end fibers

private theorem measurable_escape {X : Type} [MeasurableSpace X]
    {A : ℕ → Type} [∀ n, MeasurableSpace (A n)] [∀ n, MeasurableSingletonClass (A n)]
    (D : (n : ℕ) → Finset (A n)) (f : (n : ℕ) → X → A n) (hf : ∀ n, Measurable (f n)) :
    MeasurableSet {x | ∀ᶠ n in atTop, f n x ∉ D n} := by
  have eq : {x | ∀ᶠ n in atTop, f n x ∉ D n} =
      ⋃ m : ℕ, ⋂ n : ℕ, ⋂ _ : m ≤ n, ((f n) ⁻¹' (D n : Set (A n)))ᶜ := by
    ext x
    simp [eventually_atTop]
  rw [eq]
  exact MeasurableSet.iUnion fun _ => MeasurableSet.iInter fun n =>
    MeasurableSet.iInter fun _ => ((hf n) (D n).countable_toSet.measurableSet).compl

private theorem fin_lower {d : ℕ}
    (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (D : (n : ℕ) → Finset (Fin d → Word n)) {a : ℝ} (below : a < ∑ i, rate (μ i))
    (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, (fun i => pref n (x i)) ∉ D n := by
  classical
  induction d generalizing a with
  | zero =>
    simp at below
    exact Eventually.of_forall fun x =>
      (eventually_empty D below hc).mono fun n small => small _
  | succ d ih =>
    let z : Fin (d+1) := 0
    let ν := fun j => μ (z.succAbove j)
    let b := (a + rate (μ z) - ∑ i, rate (ν i)) / 2
    rw [Fin.sum_univ_succAbove _ z] at below
    change a < rate (μ z) + ∑ i, rate (ν i) at below
    have left : b < rate (μ z) := by dsimp [b]; linarith
    have right : a-b < ∑ i, rate (ν i) := by dsimp [b]; linarith
    let E (n : ℕ) := (D n).image fun w => (w z, fun j => w (z.succAbove j))
    let H (n : ℕ) := heavy (E n) (exp ((a-b)*n))
    have cap : ∀ᶠ n in atTop, ((H n).card : ℝ) ≤ exp (b*n) := by
      filter_upwards [hc] with n small
      apply le_of_mul_le_mul_right _ (exp_pos ((a-b)*n))
      rw [← exp_add,show b*n+(a-b)*n=a*n by ring]
      exact (heavy_bound _ _).trans ((Nat.cast_le.mpr card_image_le).trans small)
    let F (n : ℕ) (t : Ω × (Fin d → Ω)) := (pref n t.1, fun i => pref n (t.2 i))
    have paired : ∀ᵐ t ∂(μ z).prod (Measure.pi ν), ∀ᶠ n in atTop, F n t ∉ E n := by
      apply (Measure.ae_prod_iff_ae_ae (measurable_escape E F (fun n => ?_))).mpr
      · filter_upwards [one_lower _ (hμ z) H left cap] with x costs
        let S (n : ℕ) := sectionAt (E n) (pref n x)
        have sc : ∀ᶠ n in atTop, ((S n).card : ℝ) ≤ exp ((a-b)*n) := by
          filter_upwards [costs] with n nx
          exact (section_hit _ _ nx).resolve_right (not_lt.mpr (exp_pos _).le)
        filter_upwards [ih ν (fun i => hμ _) S right sc] with y avoid
        filter_upwards [avoid] with n ny
        intro hit
        exact ny (mem_image.mpr ⟨F n (x,y), mem_filter.mpr ⟨hit,rfl⟩,rfl⟩)
      · exact ((measurable_pref n).comp measurable_fst).prodMk
          (measurable_pi_lambda _ fun i => (measurable_pref n).comp
            ((measurable_pi_apply i).comp measurable_snd))
    filter_upwards [(measurePreserving_piFinSuccAbove μ z).quasiMeasurePreserving.ae paired]
      with x avoid
    filter_upwards [avoid] with n miss
    exact fun hit => miss (mem_image.mpr ⟨_,hit,rfl⟩)

variable {ι : Type} [Fintype ι]

/-- Joint dictionary converse for independent stationary ergodic streams.
The exponent is per *lane length* in nats, not per total input length.
It may even be negative, which forces the dictionary eventually empty. -/
theorem product_dictionary_lower (μ : ι → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (D : (n : ℕ) → Finset (ι → Word n)) {a : ℝ}
    (below : a < ∑ i, rate (μ i)) (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, (fun i => pref n (x i)) ∉ D n := by
  classical
  let e := (Fintype.equivFin ι).symm
  let E (n : ℕ) := (D n).image fun w => w ∘ e
  have cap : ∀ᶠ n in atTop, ((E n).card : ℝ) ≤ exp (a*n) := by
    filter_upwards [hc] with n small
    exact (Nat.cast_le.mpr card_image_le).trans small
  have bound : a < ∑ i, rate (μ (e i)) := by
    rw [e.sum_comp (fun j => rate (μ j))]
    exact below
  have step := fin_lower (fun i => μ (e i)) (fun i => hμ _) E bound cap
  filter_upwards [(MeasurePreserving.symm _ (measurePreserving_piCongrLeft μ e)).quasiMeasurePreserving.ae step]
    with x avoid
  filter_upwards [avoid] with n miss
  exact fun hit => miss (mem_image.mpr ⟨_,hit,rfl⟩)

/-- A small projected book on any selected set of lanes is eventually
avoided almost surely under the original law on *all* lanes. -/
theorem projected_dictionary_lower (μ : ι → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (G : Finset ι)
    (D : (n : ℕ) → Finset (G → Word n)) {a : ℝ} (below : a < ∑ i ∈ G, rate (μ i))
    (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, (fun i : G => pref n (x i)) ∉ D n := by
  classical
  have bound : a < ∑ i : G, rate (μ i) := by
    rw [← Finset.sum_attach G (fun i => rate (μ i))] at below
    exact below
  have step := product_dictionary_lower (fun i : G => μ i) (fun i => hμ _) D bound hc
  have split := measurePreserving_piEquivPiSubtypeProd μ (fun i => i ∈ G)
  have same : (Subtype.fintype (fun i => i ∈ G)) = (Finset.Subtype.fintype G) :=
    Subsingleton.elim _ _
  rw [same] at split
  filter_upwards [split.quasiMeasurePreserving.ae (Measure.quasiMeasurePreserving_fst.ae step)]
    with x avoid
  exact avoid

/-- Covering converse on a projection. All plans may depend on the target.
Only their counts and the sizes of their neighborhoods are charged.
For cost formulas in bits, multiply each coefficient by log 2 first. -/
theorem projected_covering_lower (μ : ι → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (G : Finset ι)
    {P : ℕ → Type*} (plans : (n : ℕ) → Finset (P n))
    (good : (n : ℕ) → P n → Finset (G → Word n))
    {r d : ℝ} (below : r + d < ∑ i ∈ G, rate (μ i))
    (hc : ∀ᶠ n in atTop, ((plans n).card : ℝ) ≤ exp (r*n))
    (hv : ∀ᶠ n in atTop, ∀ p ∈ plans n, ((good n p).card : ℝ) ≤ exp (d*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, ∀ p ∈ plans n,
      (fun i : G => pref n (x i)) ∉ good n p := by
  classical
  let D (n : ℕ) := (plans n).biUnion (good n)
  have size : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp ((r+d)*n) := by
    filter_upwards [hc,hv] with n count volume
    have upper : (D n).card ≤ ∑ p ∈ plans n, (good n p).card := card_biUnion_le
    apply (Nat.cast_le.mpr upper : ((D n).card : ℝ) ≤ _).trans
    rw [Nat.cast_sum]
    apply (sum_le_sum volume).trans
    rw [sum_const,nsmul_eq_mul,add_mul,exp_add]
    exact mul_le_mul_of_nonneg_right count (exp_pos _).le
  filter_upwards [projected_dictionary_lower μ hμ G D below size] with x avoid
  filter_upwards [avoid] with n miss
  exact fun p hp hit => miss (mem_biUnion.mpr ⟨p,hp,hit⟩)

#print axioms product_dictionary_lower
#print axioms projected_dictionary_lower
#print axioms projected_covering_lower
end
end Crease.Entropy.Breadth
