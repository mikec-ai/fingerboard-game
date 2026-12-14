import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.MeasureTheory.Group.Arithmetic

/-! A measurable list of unordered pairs on an additive group. The success
event alone must be measurable. Neither a density nor a disintegration is used. -/
open MeasureTheory Set Filter
open scoped ENNReal

namespace Spectral
namespace Overlap

variable {G : Type*} [AddCommGroup G] [MeasurableSpace G] [MeasurableAdd₂ G]
  [MeasurableSub₂ G]

def hit (D : G → Finset (G × G)) : Set (G × G) :=
  {u | ∃ v ∈ D (u.1+u.2), v = u ∨ v = u.swap}

def move (h : G) (u : G × G) := (u.1+h, u.2-h)

theorem move_meas (h : G) : Measurable (move h) :=
  (measurable_fst.add_const h).prodMk (measurable_snd.sub_const h)

variable (σ : Measure G) [IsProbabilityMeasure σ]

omit [AddCommGroup G] [MeasurableAdd₂ G] [MeasurableSub₂ G] in
private theorem prod_bound {μ ν : Measure G} [SFinite ν] (a : μ ≤ σ) (b : ν ≤ σ) :
    μ.prod ν ≤ σ.prod σ := by
  apply Measure.le_iff.mpr
  intro s hs
  rw [Measure.prod_apply hs,Measure.prod_apply hs]
  exact lintegral_mono' a (fun x => b _)

private theorem shift_product (h : G) (ν : Measure G) [IsFiniteMeasure ν] :
    (ν.map (fun x => x+h)).prod ν =
      (ν.prod (ν.map (fun x => x+h))).map (move h) := by
  have hm : Measurable (fun x : G => x+h) := measurable_id.add_const h
  have hn : Measurable (fun x : G => x-h) := measurable_id.sub_const h
  unfold move
  change _ = Measure.map (Prod.map (fun x : G => x+h) (fun y : G => y-h)) _
  rw [← Measure.map_prod_map _ _ hm hn,
      Measure.map_map hn hm]
  simp [Function.comp_def]

/-- Place two copies of ν on opposite sides of a rotation in both orders. -/
theorem single (h : G) (ν : Measure G) [IsFiniteMeasure ν]
    (a : ν ≤ σ) (b : ν.map (fun x => x+h) ≤ σ)
    {A : Set (G × G)} (ha : MeasurableSet A) :
    ν univ * ν univ ≤ (σ.prod σ) (move h ⁻¹' A) + (σ.prod σ) Aᶜ := by
  let τ := (ν.map (fun x => x+h)).prod ν
  have ht : τ univ = ν univ * ν univ := by
    have hm : Measurable (fun x : G => x+h) := measurable_id.add_const h
    unfold τ
    rw [← univ_prod_univ, Measure.prod_prod, Measure.map_apply hm MeasurableSet.univ,
      preimage_univ]
  calc
    _ = τ (A ∪ Aᶜ) := by rw [union_compl_self, ht]
    _ ≤ τ A + τ Aᶜ := measure_union_le _ _
    _ ≤ _ := by
      apply add_le_add _ (prod_bound σ b a _)
      unfold τ
      rw [shift_product,Measure.map_apply (move_meas h) ha]
      exact prod_bound σ a b _

variable [MeasurableSingletonClass G] [NoAtoms σ]

theorem separated (H : Finset G) :
    ∀ᵐ u ∂σ.prod σ, ∀ h ∈ H, ∀ k ∈ H, u.2 ≠ u.1+h+k := by
  refine (ae_ball_iff H.countable_toSet).mpr (fun h _ =>
    (ae_ball_iff H.countable_toSet).mpr (fun k _ => ?_))
  apply (Measure.ae_prod_iff_ae_ae _).mpr
  · exact Eventually.of_forall (fun x => by
      rw [ae_iff]
      simp)
  · exact (measurableSet_eq_fun measurable_snd
        ((measurable_fst.add_const h).add_const k)).compl

omit [MeasurableSpace G] [MeasurableAdd₂ G] [MeasurableSub₂ G] [MeasurableSingletonClass G] in
theorem capacity (D : G → Finset (G × G)) (L : ℕ) (bound : ∀ z, (D z).card ≤ L)
    (u : G × G) (H : Finset G) (sep : ∀ h ∈ H, ∀ k ∈ H, u.2 ≠ u.1+h+k) :
    (∑ h ∈ H, (move h ⁻¹' hit D).indicator (1 : G × G → ℝ≥0∞) u) ≤ L := by
  classical
  let J := H.filter fun h => move h u ∈ hit D
  have choose : ∀ h ∈ J, ∃ v ∈ D (u.1+u.2), v = move h u ∨ v = (move h u).swap := by
    intro h hh
    obtain ⟨v,hv,eq⟩ := (Finset.mem_filter.mp hh).2
    have he : (move h u).1 + (move h u).2 = u.1+u.2 := by
      unfold move
      simp [sub_eq_add_neg,add_assoc,add_comm,add_left_comm]
    rw [he] at hv
    exact ⟨v,hv,eq⟩
  choose! f hf he using choose
  have hc : J.card ≤ (D (u.1+u.2)).card := by
    apply Finset.card_le_card_of_injOn f hf
    intro h hh k hk eq
    have no := sep h (Finset.mem_filter.mp hh).1 k (Finset.mem_filter.mp hk).1
    rcases he h hh with a|a <;> rcases he k hk with b|b <;> rw [a,b] at eq <;>
      simp only [move,Prod.swap_prod_mk,Prod.mk.injEq] at eq
    · exact add_left_cancel eq.1
    · exact False.elim (no ((sub_eq_iff_eq_add).mp eq.1.symm))
    · exact False.elim (no ((sub_eq_iff_eq_add).mp eq.2.symm))
    · exact add_left_cancel eq.2
  have heq : (∑ h ∈ H, (move h ⁻¹' hit D).indicator (1 : G × G → ℝ≥0∞) u)
      = (J.card : ℝ≥0∞) := by
    simp [Set.indicator,J,Finset.sum_boole]
  rw [heq]
  exact Nat.cast_le.mpr (hc.trans (bound _))

/-- A finite list has a fixed total budget of hits under opposite shifts. -/
theorem hit_budget (D : G → Finset (G × G)) (hd : MeasurableSet (hit D))
    (L : ℕ) (bound : ∀ z, (D z).card ≤ L) (H : Finset G) :
    (∑ h ∈ H, (σ.prod σ) (move h ⁻¹' hit D)) ≤ (L : ℝ≥0∞) := by
  let A := fun h => move h ⁻¹' hit D
  have ma (h : G) : MeasurableSet (A h) := hd.preimage (move_meas h)
  have mass : (∑ h ∈ H, (σ.prod σ) (A h)) ≤ (L : ℝ≥0∞) := by
    calc
      _ = ∫⁻ u, ∑ h ∈ H, (A h).indicator (1 : G × G → ℝ≥0∞) u ∂σ.prod σ := by
        rw [lintegral_finset_sum H (fun h _ => measurable_one.indicator (ma h))]
        exact Finset.sum_congr rfl (fun h _ => (lintegral_indicator_one (ma h)).symm)
      _ ≤ ∫⁻ _u, (L : ℝ≥0∞) ∂σ.prod σ := by
        apply lintegral_mono_ae
        filter_upwards [separated σ H] with u hu
        exact capacity D L bound u H hu
      _ = _ := by simp
  exact mass

/-- The same bound for the actual translated product submeasures. -/
theorem translated_hits (D : G → Finset (G × G)) (hd : MeasurableSet (hit D))
    (L : ℕ) (bound : ∀ z, (D z).card ≤ L) (H : Finset G)
    (ν : G → Measure G) [∀ h, IsFiniteMeasure (ν h)]
    (a : ∀ h ∈ H, ν h ≤ σ) (b : ∀ h ∈ H, (ν h).map (fun x => x+h) ≤ σ) :
    (∑ h ∈ H, (((ν h).map (fun x => x+h)).prod (ν h)) (hit D)) ≤ (L : ℝ≥0∞) := by
  refine le_trans (Finset.sum_le_sum ?_) (hit_budget σ D hd L bound H)
  intro h hh
  rw [shift_product h (ν h),Measure.map_apply (move_meas h) hd]
  exact prod_bound σ (a h hh) (b h hh) _

/-- Any finite set of shifts and any measurable list of size at most L.
At h=0 one may take ν 0 = σ. -/
theorem packing (D : G → Finset (G × G)) (hd : MeasurableSet (hit D))
    (L : ℕ) (bound : ∀ z, (D z).card ≤ L) (H : Finset G)
    (ν : G → Measure G) [∀ h, IsFiniteMeasure (ν h)]
    (a : ∀ h ∈ H, ν h ≤ σ) (b : ∀ h ∈ H, (ν h).map (fun x => x+h) ≤ σ) :
    (∑ h ∈ H, ν h univ * ν h univ) ≤
      L + (H.card : ℝ≥0∞) * (σ.prod σ) (hit D)ᶜ := by
  have mass := hit_budget σ D hd L bound H
  have total := Finset.sum_le_sum (s := H)
    (fun h hh => single σ h (ν h) (a h hh) (b h hh) hd)
  rw [Finset.sum_add_distrib,Finset.sum_const,nsmul_eq_mul] at total
  exact total.trans (add_le_add mass le_rfl)
end Overlap
end Spectral
