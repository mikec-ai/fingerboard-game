import Barrier
import MeasureBridge

/-! Recover each corresponding coordinate of a weighted sum, with unrestricted
relative shifts between the different coordinates. -/
namespace Crease.Balance
open Set Filter Topology MeasureTheory
noncomputable section

/-- Within coordinate i the digits share one rotation. The allowance
for the closed-cell tails is the sum of absolute coefficients. -/
def PairedSafe {h : ℕ} (w : Fin h → ℝ) (m : Mask) : Prop :=
  ∀ (s : Fin h → Fin m.M) (x y : Fin h → Fin m.K),
    |∑ i, w i * ((residue m (s i) (x i) : ℝ) - residue m (s i) (y i))| ≤ ∑ i, |w i| →
      x = y

/-- The input is ordered and it may contain repeated values. -/
def UniqueReading {h : ℕ} (w : Fin h → ℝ) (E : Set ℝ) : Prop :=
  ∀ x y : Fin h → ℝ, (∀ i, x i ∈ E) → (∀ i, y i ∈ E) →
    (∑ i, w i * x i) = (∑ i, w i * y i) → x = y

variable {h : ℕ} {w : Fin h → ℝ}

def PairedLevel {h : ℕ} (w : Fin h → ℝ) (a : Level) : Prop :=
  ∀ x y : Fin h → Fin a.N,
    |∑ i, w i * (((a.labels (x i)).val : ℝ) - (a.labels (y i)).val)| ≤ ∑ i, |w i| →
      x = y

private theorem weighted_bound (w z : Fin h → ℝ) {B : ℝ} (hb : ∀ i, |z i| ≤ B) :
    |∑ i, w i * z i| ≤ (∑ i, |w i|) * B := by
  rw [Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ => ?_)
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (hb i) (abs_nonneg _)

private theorem coarse_bound {u v : Fin h → ℝ} {M : ℝ} (hM : 0 < M)
    (near : |∑ i, w i * u i| ≤ ∑ i, |w i|)
    (err : ∀ i, |u i - M * v i| ≤ M - 1) :
    |∑ i, w i * v i| ≤ ∑ i, |w i| := by
  have e := weighted_bound w _ err
  simp only [mul_sub, mul_left_comm _ M, Finset.sum_sub_distrib, ← Finset.mul_sum] at e
  apply le_of_mul_le_mul_left _ hM
  rw [← abs_of_pos hM, ← abs_mul, abs_of_pos hM]
  have aux := abs_sub (∑ i, w i * u i)
    ((∑ i, w i * u i) - M * ∑ i, w i * v i)
  rw [sub_sub_cancel] at aux
  exact aux.trans ((add_le_add near e).trans (le_of_eq (by ring)))

private theorem residue_gap {M u v : ℕ} (hu : u < M) (hv : v < M) :
    |(u : ℝ) - v| ≤ (M : ℝ) - 1 := by
  rw [abs_le]
  have hu' : (u : ℝ) + 1 ≤ M := by exact_mod_cast hu
  have hv' : (v : ℝ) + 1 ≤ M := by exact_mod_cast hv
  constructor <;> linarith [Nat.cast_nonneg (α:=ℝ) u, Nat.cast_nonneg (α:=ℝ) v]

/-- Width of any weighted reading on an integer grid, with arbitrary signs. -/
theorem reading_span (w : Fin h → ℝ) {N : ℕ} (x y : Fin h → Fin N) :
    |∑ i, w i * (((x i).val : ℝ) - (y i).val)| ≤ (∑ i, |w i|) * ((N:ℝ)-1) :=
  weighted_bound w _ fun i => residue_gap (x i).isLt (y i).isLt

/-- A collision of child labels first forces the parent labels to match
coordinate by coordinate. Only then do the shifts in each pair agree. -/
theorem paired_step {a : Level} {m : Mask} (safe : PairedSafe w m)
    (good : PairedLevel w a) (f : Fin a.N → Fin m.M) :
    PairedLevel w (refineLevel a m f) := by
  intro x y near
  choose p u hu using fun i => child_label a m f (x i)
  choose q v hv using fun i => child_label a m f (y i)
  have hm : 0 < (m.M : ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le (by decide) m.base)
  have eq : p = q := by
    refine good p q (coarse_bound hm near ?_)
    intro i
    rw [hu, hv]
    push_cast
    rw [mul_sub, add_sub_add_comm, add_sub_cancel_right]
    exact residue_gap (residue_lt m (f (p i)) (u i)) (residue_lt m (f (q i)) (v i))
  subst q
  have eu : u = v := by
    apply safe (fun i => f (p i)) u v
    simp only [hu, hv, Nat.cast_add, add_sub_add_right_eq_sub] at near
    exact near
  subst v
  funext i
  exact (refineLevel a m f).labels.injective (Fin.ext ((hu i).trans (hv i).symm))

theorem paired_levels {masks : ℕ → Mask} (safe : ∀ n, PairedSafe w (masks n))
    {a : ℕ → Level} (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
    (n : ℕ) : PairedLevel w (a n) := by
  induction n with
  | zero =>
    rw [start]
    intro x y _
    exact Subsingleton.elim (α := Fin h → Fin 1) x y
  | succ n ih =>
    obtain ⟨f,e⟩ := step n
    rw [e]
    exact paired_step (safe n) ih f

private theorem paired_cells {a : Level} (good : PairedLevel w a)
    {x y : Fin h → ℝ} {u v : Fin h → Fin a.N}
    (hx : ∀ i, x i ∈ piece a (u i)) (hy : ∀ i, y i ∈ piece a (v i))
    (eq : (∑ i, w i * x i) = (∑ i, w i * y i)) : u = v := by
  let z := fun i => (((a.labels (u i)).val : ℝ) - (a.labels (v i)).val) -
    (x i * a.P - y i * a.P)
  have hz (i) : |z i| ≤ 1 := by
    have h₁ := scaled (hx i)
    have h₂ := scaled (hy i)
    dsimp only [z]
    rw [abs_le]
    constructor <;> linarith
  have bound := weighted_bound w z hz
  simp only [z, mul_sub, ← mul_assoc, Finset.sum_sub_distrib, ← Finset.sum_mul,
    eq, sub_self, sub_zero, mul_one] at bound
  apply good u v
  simpa only [mul_sub, Finset.sum_sub_distrib] using bound

/-- Recover the coordinate labels at every depth independently. No
uniqueness or compatibility of the chosen addresses is assumed. -/
theorem paired_limit {masks : ℕ → Mask} (safe : ∀ n, PairedSafe w (masks n))
    {a : ℕ → Level} (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) :
    UniqueReading w (limitSet a) := by
  intro x y hx hy eq
  funext i
  have bound (n : ℕ) : |x i - y i| ≤ 1 / ((a n).P:ℝ) := by
    choose u hu using fun k => mem_iUnion.mp (mem_iInter.mp (hx k) n)
    choose v hv using fun k => mem_iUnion.mp (mem_iInter.mp (hy k) n)
    have eu := paired_cells (paired_levels safe start step n) hu hv eq
    subst v
    have h₁ := hu i
    have h₂ := hv i
    rw [piece, mem_Icc] at h₁ h₂
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  have lim : Tendsto (fun n => 1 / ((a n).P:ℝ)) atTop (𝓝 0) :=
    (tendsto_natCast_atTop_atTop.comp (grid_tendsto step)).const_div_atTop 1
  exact sub_eq_zero.mp (abs_nonpos_iff.mp (ge_of_tendsto lim (Eventually.of_forall bound)))

/-- One measure works for all exponents. Its carrier has unique readings. -/
theorem paired_tower_levels {D : ℝ} (hD : D ≤ 1) {masks : ℕ → Mask}
    (safe : ∀ n, PairedSafe w (masks n))
    (growth : ∀ a : ℕ → Level, a 0 = root →
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) →
      ∀ d : ℝ, 0 < d → d < D → ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) ∧
      IsCompact (limitSet a) ∧ limitSet a ⊆ Icc (0:ℝ) 1 ∧
      Carries (limitSet a) (pathLaw a) ∧ UniqueReading w (limitSet a) ∧
      ∀ t : ℝ, 0 ≤ t → 2*t < D → PowerDecay (pathLaw a) t := by
  obtain ⟨a,start,step,compact,unit,law,_,decay⟩ := measure_tower masks
  refine ⟨a,start,step,compact,unit,law,paired_limit safe start step,?_⟩
  intro t ht gap
  obtain ⟨d,lt,hd⟩ := exists_between gap
  exact decay t d ht (by linarith) lt (growth a start step d (by linarith) hd)

/-- The transfer statement independent of the choice of level sequence. -/
theorem paired_tower {D : ℝ} (hD : D ≤ 1) {masks : ℕ → Mask}
    (safe : ∀ n, PairedSafe w (masks n))
    (growth : ∀ a : ℕ → Level, a 0 = root →
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) →
      ∀ d : ℝ, 0 < d → d < D → ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N) :
    ∃ E : Set ℝ, ∃ μ : Measure ℝ, IsCompact E ∧ E ⊆ Icc (0:ℝ) 1 ∧
      Carries E μ ∧ UniqueReading w E ∧ ∀ t : ℝ, 0 ≤ t → 2*t < D → PowerDecay μ t := by
  obtain ⟨a,_,_,laws⟩ := paired_tower_levels hD safe growth
  exact ⟨limitSet a,pathLaw a,laws⟩

/-- A scalar reading of width A*T with gaps strictly larger than A
takes at most T values. Include both endpoints in the first unit bin. -/
private theorem reading_count {α : Type} [Fintype α] [Nonempty α] (z : α → ℝ)
    {T : ℕ} (ht : 0 < T) {A : ℝ} (hA : 0 ≤ A)
    (span : ∀ x y, |z x - z y| ≤ A * T)
    (gap : ∀ x y, |z x - z y| ≤ A → x = y) : Fintype.card α ≤ T := by
  obtain ⟨p,_,hp⟩ := Finset.exists_min_image Finset.univ z Finset.univ_nonempty
  let q (x : α) := (z x - z p) / A
  have lo (x) : 0 ≤ q x := div_nonneg (sub_nonneg.mpr (hp x (Finset.mem_univ _))) hA
  have hi (x) : q x ≤ T := by
    rcases hA.eq_or_lt with rfl|pos
    · simp only [q, div_zero]; positivity
    apply (div_le_iff₀ pos).mpr
    rw [mul_comm]
    exact (le_abs_self _).trans (span x p)
  let code (x : α) : Fin T := ⟨⌈q x - 1⌉₊, Nat.lt_of_le_pred ht (by
    rw [Nat.ceil_le, Nat.pred_eq_sub_one, Nat.cast_pred ht]
    linarith [hi x])⟩
  have lower (x) : (⌈q x - 1⌉₊ : ℝ) ≤ q x := by
    rcases le_total (q x) 1 with le|ge
    · rw [Nat.ceil_eq_zero.mpr (sub_nonpos.mpr le), Nat.cast_zero]
      exact lo x
    simpa only [sub_add_cancel] using (Nat.ceil_lt_add_one (sub_nonneg.mpr ge)).le
  have injective : Function.Injective code := by
    intro x y eq
    apply gap
    rcases hA.eq_or_lt with rfl|pos
    · simpa only [zero_mul] using span x y
    have same : ⌈q x - 1⌉₊ = ⌈q y - 1⌉₊ := congrArg Fin.val eq
    have near : |q x - q y| ≤ 1 := by
      have minx := lower x
      have maxx := Nat.le_ceil (q x - 1)
      rw [same] at minx maxx
      rw [abs_le]
      constructor <;> linarith [lower y, Nat.le_ceil (q y - 1)]
    rw [show q x - q y = (z x - z y) / A by
      simp only [q, ← sub_div, sub_sub_sub_cancel_right],
      abs_div, abs_of_pos pos, div_le_iff₀ pos, one_mul] at near
    exact near
  simpa only [Fintype.card_fin] using Fintype.card_le_of_injective code injective

/-- Universal size bound for any safe alphabet, including signed weights. -/
theorem paired_strict {m : Mask} (safe : PairedSafe w m) : m.K ^ h < m.M := by
  have ht := m.base
  have hm : 0 < m.M := by omega
  let s : Fin h → Fin m.M := fun _ => ⟨0,hm⟩
  let z (x : Fin h → Fin m.K) := ∑ i, w i * (residue m (s i) (x i) : ℝ)
  haveI : Nonempty (Fin h → Fin m.K) := ⟨fun _ => ⟨0,m.nonempty⟩⟩
  have cap := reading_count z (show 0 < m.M - 1 by omega) (A := ∑ i, |w i|)
    (Finset.sum_nonneg fun i _ => abs_nonneg _) (by
      intro x y
      rw [Nat.cast_sub hm, Nat.cast_one]
      simp only [z, ← Finset.sum_sub_distrib, ← mul_sub]
      exact reading_span w (fun i => m.digit (x i) + s i)
        (fun i => m.digit (y i) + s i)) (by
      intro x y e
      apply safe s x y
      simpa only [z, mul_sub, Finset.sum_sub_distrib] using e)
  simp only [Fintype.card_fun, Fintype.card_fin] at cap
  omega

theorem paired_packing {m : Mask} (safe : PairedSafe w m) : m.K ^ h ≤ m.M :=
  (paired_strict safe).le

theorem paired_cap {m : Mask} (safe : PairedSafe w m) (hh : 0 < h) :
    (m.K : ℝ) ≤ (m.M : ℝ)^(1 / (h:ℝ)) := by
  rw [one_div, Real.le_rpow_inv_iff_of_pos (by positivity) (by positivity)
    (Nat.cast_pos.mpr hh), Real.rpow_natCast]
  exact_mod_cast paired_packing safe

#print axioms paired_step
#print axioms paired_limit
#print axioms paired_tower
#print axioms paired_cap
end
end Crease.Balance
