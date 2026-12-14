import UniversalGap

/-! Optimal relative fit of three targets. The outer points determine
the gap, and distributing the residual equally fixes the translation. -/
namespace Crease.Balance

/-- Every target suffers exactly a quarter of the absolute residual
when the step is half the span and the origin absorbs the signed error. -/
theorem fit_points {ε x y z : ℝ}
    (safe : ∀ b r : ℝ, 0 < r →
      ε*r ≤ |x-b| ∨ ε*r ≤ |y-(b+r)| ∨ ε*r ≤ |z-(b+2*r)|) (lt : x < z) :
    2 * ε * (z-x) ≤ |x+z-2*y| := by
  let e := (x+z-2*y)/4
  let r := (z-x)/2
  have h : ε*r ≤ |e| := by
    rcases safe (x-e) r (by unfold r; linarith) with h|h|h
    · simpa using h
    · rwa [show y - (x-e+r) = -e by unfold r e; ring, abs_neg] at h
    · rwa [show z - (x-e+2*r) = e by unfold r e; ring] at h
  unfold r e at h
  rw [abs_div, abs_of_pos (by norm_num : (0:ℝ) < 4)] at h
  linarith

theorem fit_bound {s : Set ℝ} {ε x y z : ℝ} (safe : avoidsAt s ε)
    (hx : x ∈ s) (hy : y ∈ s) (hz : z ∈ s) (lt : x < z) :
    2 * ε * (z-x) ≤ |x+z-2*y| := by
  apply fit_points _ lt
  intro b r hr
  obtain ⟨i,hi⟩ := safe b r hr
  have choices : ∀ i : Fin 3, i = 0 ∨ i = 1 ∨ i = 2 := by decide
  rcases choices i with rfl|rfl|rfl
  · left; simpa using hi x hx
  · right; left; simpa using hi y hy
  · right; right; simpa using hi z hz

/-- At tolerance at most a half, strict hits force increasing witnesses.
The endpoint R = 1 is allowed, even though one coefficient vanishes. -/
theorem fit_iff (m : Mask) (R : ℝ) (hR : 1 ≤ R) :
    uniformGap m (1 / (2*R)) ↔
      ∀ a : ℕ → Level, a 0 = root → (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) →
        ∀ x ∈ limitSet a, ∀ y ∈ limitSet a, ∀ z ∈ limitSet a,
          x < y → y < z → z-x ≤ R * |x+z-2*y| := by
  have hd : 0 < 2*R := by linarith
  constructor
  · intro safe a start step x hx y hy z hz xy yz
    have h := fit_bound (safe a start step) hx hy hz (xy.trans yz)
    rw [← mul_div_assoc, div_mul_eq_mul_div, div_le_iff₀ hd] at h
    linarith
  intro order a start step b r hr
  let t := 1 / (2*R) * r
  have price : 2*R*t = r := by
    unfold t
    rw [one_div, ← mul_assoc, mul_inv_cancel₀ hd.ne',one_mul]
  have ht : 0 < t := mul_pos (one_div_pos.mpr hd) hr
  have small : 2*t ≤ r := by nlinarith
  by_contra! bad
  obtain ⟨x,hx,px⟩ := bad 0
  obtain ⟨y,hy,py⟩ := bad 1
  obtain ⟨z,hz,pz⟩ := bad 2
  change |x - (b + ((0:Fin 3).val:ℝ) * r)| < t at px
  change |y - (b + ((1:Fin 3).val:ℝ) * r)| < t at py
  change |z - (b + ((2:Fin 3).val:ℝ) * r)| < t at pz
  norm_num [abs_lt] at px py pz
  have h := order a start step x hx y hy z hz (by linarith) (by linarith)
  have hp : 0 < R+1 := by linarith
  have hm : 0 ≤ R-1 := by linarith
  rcases le_total 0 (x+z-2*y) with pos|neg
  · rw [abs_of_nonneg pos] at h
    linarith only [price,h,mul_lt_mul_of_pos_left px.2 hp,
      mul_lt_mul_of_pos_left py.1 hd,mul_le_mul_of_nonneg_left pz.2.le hm]
  · rw [abs_of_nonpos neg] at h
    linarith only [price,h,mul_le_mul_of_nonneg_left px.1.le hm,
      mul_lt_mul_of_pos_left py.2 hd,mul_lt_mul_of_pos_left pz.1 hp]

/-- Three distinct surviving points make the half-gap inequality strict. -/
theorem uniform_lt_half (m : Mask) (hk : 1 < m.K) {ε : ℝ}
    (safe : uniformGap m ε) : ε < 1/2 := by
  obtain ⟨s,hs⟩ := allows_shift m 0 (by decide)
  let b := refineLevel root m (fun _ => s)
  let c := refineLevel b m (fun _ => s)
  obtain ⟨a,start,step,keep⟩ := keep_two s (fun _ => s) (fun _ => s)
  have count : 3 ≤ c.N := by
    change 3 ≤ 1 * m.K * m.K
    nlinarith
  let p (i : Fin c.N) := ((c.labels i).val:ℝ) / (m.M:ℝ)^2
  have mem (i : Fin c.N) : p i ∈ limitSet a := by
    simpa only [Nat.cast_zero,add_zero] using keep i 0 hs
  have inj : Function.Injective p := by
    intro i j h
    have hm := m.base
    have eq := (div_left_inj' (by positivity : (m.M:ℝ)^2 ≠ 0)).mp h
    exact c.labels.injective (Fin.ext (by exact_mod_cast eq))
  have rule {i j k : Fin c.N} (xy : p i < p j) (yz : p j < p k) : ε < 1/2 := by
    have h := fit_bound (safe a start step) (mem i) (mem j) (mem k) (xy.trans yz)
    have strict : |p i+p k-2*p j| < p k - p i := abs_lt.mpr ⟨by linarith, by linarith⟩
    apply lt_of_mul_lt_mul_right _ (sub_nonneg.mpr (xy.trans yz).le)
    linarith [h.trans_lt strict]
  let i : Fin c.N := ⟨0,by omega⟩
  let j : Fin c.N := ⟨1,by omega⟩
  let k : Fin c.N := ⟨2,by omega⟩
  have ij := lt_or_gt_of_ne (inj.ne (show i ≠ j by simp [i,j]))
  have jk := lt_or_gt_of_ne (inj.ne (show j ≠ k by simp [j,k]))
  have ik := lt_or_gt_of_ne (inj.ne (show i ≠ k by simp [i,k]))
  rcases ij with h|h
  · rcases jk with h'|h'
    · exact rule h h'
    · exact ik.elim (fun h'' => rule h'' h') (fun h'' => rule h'' h)
  · rcases jk with h'|h'
    · exact ik.elim (fun h'' => rule h h'') (fun h'' => rule h' h'')
    · exact rule h' h

theorem uniform_le_half (m : Mask) (hk : 1 < m.K) {ε : ℝ}
    (safe : uniformGap m ε) : ε ≤ 1/2 :=
  (uniform_lt_half m hk safe).le

#print axioms fit_iff
#print axioms uniform_lt_half
end Crease.Balance
