import MatrixLowerGap

/-! A map from the unit interval into the geometric construction can
have an inverse which is Hölder only on its range. This already gives
the desired Hausdorff dimension lower bound. -/
namespace Crease.Transfer
open Finset Filter Topology
open scoped ENNReal NNReal
noncomputable section

theorem source_lower (g : SourcePoint → ℝ) {B d : ℝ} (hb : 0 ≤ B) (hd : 0 < d)
    (est : ∀ x y : SourcePoint, |(x:ℝ) - (y:ℝ)| ≤ B * |g x - g y| ^ d) :
    ENNReal.ofReal d ≤ dimH (Set.range g) := by
  have inj : Function.Injective g := by
    intro x y e
    have small := est x y
    rw [e, sub_self, abs_zero, Real.zero_rpow hd.ne', mul_zero] at small
    exact Subtype.ext (sub_eq_zero.mp (abs_nonpos_iff.mp small))
  let f := Function.extend g (fun x => (x:ℝ)) (fun _ => 0)
  have undo (x) : f (g x) = (x:ℝ) := inj.extend_apply _ _ _
  let c : ℝ≥0 := ⟨B,hb⟩
  let r : ℝ≥0 := ⟨d,hd.le⟩
  have hold : HolderOnWith c r f (Set.range g) := by
    rintro _ ⟨x,rfl⟩ _ ⟨y,rfl⟩
    rw [undo, undo, edist_dist, edist_dist, Real.dist_eq, Real.dist_eq, ENNReal.coe_nnreal_eq, show (r:ℝ) = d by rfl, show (c:ℝ) = B by rfl,
      ENNReal.ofReal_rpow_of_nonneg (abs_nonneg _) hd.le, ← ENNReal.ofReal_mul hb]
    exact ENNReal.ofReal_le_ofReal (est x y)
  have ran : f '' Set.range g = SourcePoint := by
    ext y
    constructor
    · rintro ⟨_, ⟨x,rfl⟩, rfl⟩
      rw [undo]
      exact x.property
    · intro hy
      exact ⟨g ⟨y,hy⟩, Set.mem_range_self _, undo ⟨y,hy⟩⟩
  have rp : 0 < r := NNReal.coe_pos.mp hd
  have nonempty : (interior SourcePoint).Nonempty := by
    rw [SourcePoint, interior_Ico, Set.nonempty_Ioo]
    exact zero_lt_one
  have bound := hold.dimH_image_le rp
  rw [ran, Real.dimH_of_nonempty_interior nonempty, Module.finrank_self, Nat.cast_one,
    ENNReal.le_div_iff_mul_le (.inl (ENNReal.coe_pos.mpr rp).ne') (.inl ENNReal.coe_ne_top),
    one_mul, ENNReal.coe_nnreal_eq] at bound
  exact bound

variable {K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {U : ShiftTable K} {C : ℝ} {N : ℕ → ℝ}

private theorem uniform_cost {B P : ℕ → ℝ}
    (pos : ∀ n, 0 < P n) (nn : ∀ n, 0 ≤ B n) (event : ∀ᶠ n in atTop, B n ≤ P n) :
    ∃ c : ℝ, 1 ≤ c ∧ ∀ n, B n ≤ c * P n := by
  obtain ⟨m, hm⟩ := eventually_atTop.mp event
  let c := 1 + ∑ n ∈ range m, B n / P n
  have hnn (n) (_ : n ∈ range m) := div_nonneg (nn n) (pos n).le
  have hc : 1 ≤ c := le_add_of_nonneg_right (sum_nonneg hnn)
  refine ⟨c,hc,fun n => ?_⟩
  rcases le_or_gt m n with le|lt
  · exact (hm n le).trans (le_mul_of_one_le_left (pos n).le hc)
  · exact (div_le_iff₀ (pos n)).mp ((single_le_sum hnn (mem_range.mpr lt)).trans
      (le_add_of_nonneg_left zero_le_one))

/-- The one-step lag turns a first difference into inverse Hölder control. -/
theorem bit_lower (code : TagCode S b) (h : BitBounds C N S U)
    (hk : ∀ j, 2 ≤ K j) (integral : ∀ n i, ∃ z : ℤ, (z:ℝ) = S n i)
    {d : ℝ} (hd : 0 < d)
    (event : ∀ᶠ n in atTop, (radixLevel (fun i => C * N i) (n+1)) ^ d ≤ population K n) :
    ENNReal.ofReal d ≤ dimH (Set.range (bitPoint C N b U)) := by
  let M := fun i => C * N i
  let X := bitPoint C N b U
  let g := X ∘ sourceDigits hk
  have unbounded : Tendsto (population K) atTop atTop :=
    tendsto_atTop_mono' _ event ((tendsto_rpow_atTop hd).comp
      (h.growth.comp (tendsto_add_atTop_nat 1)))
  obtain ⟨B, big, cost⟩ := uniform_cost (population_pos hk)
    (fun n => Real.rpow_nonneg (radix_pos h.base (n+1)).le d) event
  have pos := zero_le_one.trans big
  refine le_trans (source_lower g pos hd ?_) (dimH_mono ?_)
  · intro x y
    by_cases eq : sourceDigits hk x = sourceDigits hk y
    · have small : |(x:ℝ) - y| ≤ 0 :=
        ge_of_tendsto (unbounded.const_div_atTop 1) <|
          Eventually.of_forall fun n => source_close hk x y n fun i _ => congrFun eq i
      exact small.trans (mul_nonneg pos (Real.rpow_nonneg (abs_nonneg _) _))
    have ex := not_forall.mp (fun e => eq (funext e))
    let n := Nat.find ex
    have same : ∀ i < n, sourceDigits hk x i = sourceDigits hk y i :=
      fun i hi => not_not.mp (Nat.find_min ex hi)
    have diff : sourceDigits hk x n ≠ sourceDigits hk y n := Nat.find_spec ex
    have gap := bit_first_gap code h integral _ _ same diff
    have qpos : 0 < radixLevel M (n+1) := radix_pos h.base _
    refine (source_close hk x y n same).trans (le_trans ?_ (mul_le_mul_of_nonneg_left
      (Real.rpow_le_rpow (one_div_pos.mpr qpos).le gap hd.le) pos))
    rw [Real.div_rpow zero_le_one qpos.le, Real.one_rpow, ← mul_div_assoc, mul_one,
      div_le_div_iff₀ (population_pos hk n) (Real.rpow_pos_of_pos qpos d), one_mul]
    exact cost n
  · rintro _ ⟨x,rfl⟩
    exact ⟨sourceDigits hk x, rfl⟩

#print axioms source_lower
#print axioms bit_lower
end
end Crease.Transfer
