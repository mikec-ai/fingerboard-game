import PathLaw

/-! A ball whose radius is at most one cell width meets at most three
closed cells. Their grid labels have distinct residues modulo three. -/
namespace Crease.Balance
open MeasureTheory Set Filter Topology
noncomputable section

private theorem labels_close (b : Level) {x r : ℝ} (hr : r ≤ 1 / (b.P:ℝ))
    {i j : Fin b.N} (hi : (piece b i ∩ Metric.ball x r).Nonempty)
    (hj : (piece b j ∩ Metric.ball x r).Nonempty) :
    (b.labels i).val < (b.labels j).val + 3 := by
  obtain ⟨y,hy,hy'⟩ := hi
  obtain ⟨z,hz,hz'⟩ := hj
  rw [piece, mem_Icc] at hy hz
  rw [Metric.mem_ball, Real.dist_eq, abs_lt] at hy' hz'
  have h : ((b.labels i).val:ℝ) / b.P < ((b.labels j).val + 3:ℝ) / b.P := by
    rw [add_div, show (3:ℝ) / b.P = 3 * (1 / (b.P:ℝ)) by ring]
    linarith
  rw [div_lt_div_iff_of_pos_right (Nat.cast_pos.mpr b.positive)] at h
  exact_mod_cast h

theorem ball_mass {a : ℕ → Level} {masks : ℕ → Mask}
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
    (n : ℕ) (x : ℝ) {r : ℝ} (hr : r ≤ 1 / ((a n).P:ℝ)) :
    pathLaw a (Metric.ball x r) ≤ ENNReal.ofReal (3 / ((a n).N:ℝ)) := by
  classical
  let I := {i : Fin (a n).N // (piece (a n) i ∩ Metric.ball x r).Nonempty}
  let residue (i : I) : Fin 3 :=
    ⟨((a n).labels i.val).val % 3, Nat.mod_lt _ (by decide)⟩
  have inj : Function.Injective residue := by
    intro i j h
    have he := congrArg Fin.val h
    change ((a n).labels i.val).val % 3 = ((a n).labels j.val).val % 3 at he
    have hij := labels_close (a n) hr i.property j.property
    have hji := labels_close (a n) hr j.property i.property
    apply Subtype.ext
    apply (a n).labels.injective
    apply Fin.ext
    omega
  have card : Fintype.card I ≤ 3 := by
    simpa using Fintype.card_le_of_injective residue inj
  let s (i : I) := Ico (0:ℝ) 1 ∩ (slot (a n).N (a n).nonempty ⁻¹' {i.val})
  have cover : address a ⁻¹' (Metric.ball x r) ∩ Ico (0:ℝ) 1 ⊆ ⋃ i, s i := by
    rintro y ⟨hy,hy'⟩
    exact mem_iUnion.mpr ⟨⟨_, address a y, address_inside step n y hy', hy⟩, hy', rfl⟩
  have mass (i : I) : volume (s i) = ENNReal.ofReal (1 / ((a n).N:ℝ)) := by
    unfold s
    rw [slot_fiber, Real.volume_Ico, ← sub_div, add_sub_cancel_left]
  rw [pathLaw, Measure.map_apply (address_measurable a) measurableSet_ball, sourceLaw,
    Measure.restrict_apply ((address_measurable a) measurableSet_ball)]
  refine ((measure_mono cover).trans (measure_iUnion_fintype_le volume s)).trans ?_
  simp only [mass]
  rw [← ENNReal.ofReal_sum_of_nonneg (f := fun _ : I => 1 / ((a n).N:ℝ))
    (by intros; positivity), Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  apply ENNReal.ofReal_le_ofReal
  rw [← mul_div_assoc, mul_one]
  exact div_le_div_of_nonneg_right (by exact_mod_cast card) (Nat.cast_nonneg _)

theorem path_singleton_null {a : ℕ → Level} {masks : ℕ → Mask}
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
    (hN : Tendsto (fun n => (a n).N) atTop atTop) (x : ℝ) : pathLaw a {x} = 0 := by
  have hl : Tendsto (fun n => 3 / ((a n).N:ℝ)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_natCast_atTop_atTop.comp hN)
  have lim := ENNReal.tendsto_ofReal hl
  rw [ENNReal.ofReal_zero] at lim
  refine le_antisymm (ge_of_tendsto' lim (fun n => ?_)) (zero_le _)
  refine (measure_mono ?_).trans (ball_mass step n x le_rfl)
  exact singleton_subset_iff.mpr (Metric.mem_ball_self
    (one_div_pos.mpr (Nat.cast_pos.mpr (a n).positive)))

#print axioms ball_mass
#print axioms path_singleton_null
end
end Crease.Balance
