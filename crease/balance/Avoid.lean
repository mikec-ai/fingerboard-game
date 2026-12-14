import Carrier
import Example

/-! Closed-cell progression avoidance by a two-level argument.
A coarse split can admit an arithmetic progression on its endpoints.
The next split can nevertheless prohibit that endpoint configuration. -/
namespace Crease.Balance
open Set Filter Topology

/-- The error budget of a progression in three closed unit cells. -/
def labelNear (u v w : ℕ) : Prop :=
  u + w ≤ 2 * v + 2 ∧ 2 * v ≤ u + w + 2

/-- A nonconstant near progression must repeat the middle cell and
use opposite endpoints of that cell, exhausting the entire error budget. -/
def endpointPattern (u v w : ℕ) : Prop :=
  (u = v ∧ v = w) ∨ ((u = v ∨ v = w) ∧ (u + w = 2*v + 2 ∨ 2*v = u + w + 2))

/-- A finite condition on the shifted digits. The diameter condition
prevents a parent from keeping both extreme children. -/
def delayedSafe (d : Mask) : Prop :=
  ∀ s : Fin d.M, let r := fun i : Fin d.K => ((d.digit i).val + s.val) % d.M
    (∀ i j, r i + 2 ≤ r j + d.M) ∧
    ∀ i j k, labelNear (r i) (r j) (r k) → endpointPattern (r i) (r j) (r k)

private theorem recover {A B C M i j k : ℕ} (hi : i < M) (hj : j < M) (hk : k < M)
    (xy : A = B → i+2 ≤ j+M ∧ j+2 ≤ i+M)
    (yz : B = C → j+2 ≤ k+M ∧ k+2 ≤ j+M)
    (ha : labelNear A B C → endpointPattern A B C)
    (h : labelNear (i+M*A) (j+M*B) (k+M*C)) : A = B ∧ B = C := by
  unfold labelNear at h
  have parent : labelNear A B C := by
    constructor <;> apply Nat.le_of_mul_le_mul_left _ (by omega : 0 < M) <;>
      simp only [Nat.mul_add, mul_left_comm M 2, Nat.mul_two] <;> omega
  rcases ha parent with eq | ⟨hrep,hedge⟩
  · exact eq
  have diam : (i+2 ≤ j+M ∧ j+2 ≤ i+M) ∨ (j+2 ≤ k+M ∧ k+2 ≤ j+M) :=
    hrep.imp xy yz
  rcases hedge with he|he <;> have he' := congrArg (M * ·) he <;>
    simp only [Nat.mul_add, mul_left_comm M 2, Nat.mul_two] at he' <;> omega

private def protectedLevel (a : Level) : Prop :=
  ∀ i j k : Fin a.N, labelNear (a.labels i).val (a.labels j).val (a.labels k).val →
    endpointPattern (a.labels i).val (a.labels j).val (a.labels k).val

private theorem child_label (a : Level) (d : Mask) (f : Fin a.N → Fin d.M)
    (i : Fin (refineLevel a d f).N) :
    ∃ p : Fin a.N, ∃ u : Fin d.K, ((refineLevel a d f).labels i).val =
      ((d.digit u).val + (f p).val) % d.M + d.M * (a.labels p).val := by
  change Fin (a.N * d.K) at i
  exact ⟨i.divNat, i.modNat, rfl⟩

private theorem protected_step {a : Level} {d : Mask} (hs : delayedSafe d)
    (ha : protectedLevel a) (f : Fin a.N → Fin d.M) :
    protectedLevel (refineLevel a d f) := by
  intro i j k h
  obtain ⟨p,u,hu⟩ := child_label a d f i
  obtain ⟨q,v,hv⟩ := child_label a d f j
  obtain ⟨r,w,hw⟩ := child_label a d f k
  rw [hu,hv,hw] at h ⊢
  have hm : 0 < d.M := lt_of_lt_of_le (by decide) d.base
  have inj {s t : Fin a.N} (e : (a.labels s).val = (a.labels t).val) :
      s = t := a.labels.injective (Fin.ext e)
  have eq := recover (Nat.mod_lt _ hm) (Nat.mod_lt _ hm) (Nat.mod_lt _ hm)
    (fun e => by rw [inj e]; exact ⟨(hs (f q)).1 u v, (hs (f q)).1 v u⟩)
    (fun e => by rw [← inj e]; exact ⟨(hs (f q)).1 v w, (hs (f q)).1 w v⟩)
    (ha p q r) h
  have hp := inj eq.1
  have hr := inj eq.2
  subst p r
  have fin := (hs (f q)).2 u v w (by dsimp only [labelNear] at h ⊢; omega)
  dsimp only [endpointPattern] at fin ⊢
  omega

theorem six_safe : delayedSafe sixMask := by
  unfold delayedSafe labelNear endpointPattern
  decide

theorem four_safe : delayedSafe fourMask := by
  unfold delayedSafe labelNear endpointPattern
  decide

private theorem scaled {a : Level} {i : Fin a.N} {x : ℝ} (hx : x ∈ piece a i) :
    ((a.labels i).val:ℝ) ≤ x * a.P ∧ x * a.P ≤ (a.labels i).val + 1 := by
  have hp : 0 < (a.P:ℝ) := Nat.cast_pos.mpr a.positive
  obtain ⟨hl,hr⟩ := hx
  rw [← add_div] at hr
  exact ⟨(div_le_iff₀ hp).mp hl,(le_div_iff₀ hp).mp hr⟩

private theorem repeated_cell {a : Level} (ha : protectedLevel a)
    {x y z : ℝ} {i j k : Fin a.N} (hx : x ∈ piece a i) (hy : y ∈ piece a j)
    (hz : z ∈ piece a k) (err : |x + z - 2*y| < 1 / (a.P:ℝ)) : i = j ∨ j = k := by
  have hp : 0 < (a.P:ℝ) := Nat.cast_pos.mpr a.positive
  have e := (lt_div_iff₀ hp).mp err
  rw [← abs_of_pos hp, ← abs_mul, abs_lt] at e
  have h := scaled hx
  have h' := scaled hy
  have h'' := scaled hz
  have close : labelNear (a.labels i).val (a.labels j).val (a.labels k).val := by
    constructor
    · apply Nat.le_of_lt_succ
      exact_mod_cast (show ((a.labels i).val:ℝ) + (a.labels k).val <
        2 * (a.labels j).val + 2 + 1 by linarith)
    · apply Nat.le_of_lt_succ
      exact_mod_cast (show 2 * ((a.labels j).val:ℝ) <
        (a.labels i).val + (a.labels k).val + 2 + 1 by linarith)
  have inj {s t : Fin a.N} (e : (a.labels s).val = (a.labels t).val) :
      s = t := a.labels.injective (Fin.ext e)
  rcases ha i j k close with ⟨hij,_⟩ | ⟨he,_⟩
  · exact Or.inl (inj hij)
  exact he.imp inj inj

private theorem all_protected {masks : ℕ → Mask} (hs : ∀ n, delayedSafe (masks n))
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
    (n : ℕ) : protectedLevel (a n) := by
  induction n with
  | zero =>
    rw [start]
    intro i j k _
    exact Or.inl ⟨congrArg Fin.val (Subsingleton.elim (α:=Fin 1) _ _),
      congrArg Fin.val (Subsingleton.elim (α:=Fin 1) _ _)⟩
  | succ n ih =>
    obtain ⟨f,h⟩ := step n
    rw [h]
    exact protected_step (hs n) ih f

/-- Every mask sequence passing the finite delayed test at every level
avoids nonconstant three-term progressions for every choice of shifts. -/
theorem delayed_avoids {masks : ℕ → Mask} (hs : ∀ n, delayedSafe (masks n))
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) {x y z : ℝ}
    (hx : x ∈ limitSet a) (hy : y ∈ limitSet a) (hz : z ∈ limitSet a)
    (eq : x + z = 2*y) : x = y ∧ y = z := by
  have sep := all_protected hs a start step
  have bound (n : ℕ) : |x-y| ≤ 1 / ((a n).P:ℝ) := by
    obtain ⟨i,hi⟩ := mem_iUnion.mp (mem_iInter.mp hx n)
    obtain ⟨j,hj⟩ := mem_iUnion.mp (mem_iInter.mp hy n)
    obtain ⟨k,hk⟩ := mem_iUnion.mp (mem_iInter.mp hz n)
    have hp := (a n).positive
    have err : |x + z - 2*y| < 1 / ((a n).P:ℝ) := by rw [eq,sub_self,abs_zero]; positivity
    rcases repeated_cell (sep n) hi hj hk err with rfl|rfl
    · rw [piece,mem_Icc] at hi hj
      exact abs_le.mpr ⟨by linarith, by linarith⟩
    · rw [piece,mem_Icc] at hj hk
      exact abs_le.mpr ⟨by linarith, by linarith⟩
  have lim : Tendsto (fun n => 1 / ((a n).P:ℝ)) atTop (𝓝 0) :=
    (tendsto_natCast_atTop_atTop.comp (grid_tendsto step)).const_div_atTop 1
  have hxy := sub_eq_zero.mp (abs_nonpos_iff.mp (ge_of_tendsto lim (Eventually.of_forall bound)))
  exact ⟨hxy, by linarith⟩

theorem six_avoids (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) sixMask f) {x y z : ℝ}
    (hx : x ∈ limitSet a) (hy : y ∈ limitSet a) (hz : z ∈ limitSet a)
    (eq : x + z = 2*y) : x = y ∧ y = z :=
  delayed_avoids (masks := fun _ => sixMask) (fun _ => six_safe) a start step hx hy hz eq

/-- The base-four mask permits (0, 1/4, 1/2) at its first unshifted level.
The next level cannot retain both endpoints of the first occupied cell. -/
theorem four_avoids (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) fourMask f) {x y z : ℝ}
    (hx : x ∈ limitSet a) (hy : y ∈ limitSet a) (hz : z ∈ limitSet a)
    (eq : x + z = 2*y) : x = y ∧ y = z :=
  delayed_avoids (masks := fun _ => fourMask) (fun _ => four_safe) a start step hx hy hz eq

/-- A point in a child of p, with coordinates scaled by the child grid. -/
private def below (a : Level) (m : Mask) (f : Fin a.N → Fin m.M)
    (p : Fin a.N) (x : ℝ) : Prop :=
  ∃ u : Fin m.K,
    let j := ((m.digit u).val + (f p).val) % m.M + m.M * (a.labels p).val
    (j:ℝ) ≤ x * (refineLevel a m f).P ∧ x * (refineLevel a m f).P ≤ (j:ℝ) + 1

private theorem finer {a : Level} {m : Mask} (f : Fin a.N → Fin m.M)
    {x : ℝ} (hx : x ∈ ⋃ i, piece (refineLevel a m f) i) :
    ∃ p, x ∈ piece a p ∧ below a m f p x := by
  obtain ⟨i,hi⟩ := mem_iUnion.mp hx
  obtain ⟨p,u,hp⟩ := child_label a m f i
  have h := scaled hi
  rw [hp] at h
  refine ⟨p, ?_, u, h⟩
  let r := ((m.digit u).val + (f p).val) % m.M
  have hM : 0 < m.M := by have := m.base; omega
  have hm : 0 < (m.M:ℝ) := by positivity
  have hr : r < m.M := Nat.mod_lt _ hM
  have hr' : (r:ℝ) + 1 ≤ m.M := by exact_mod_cast hr
  have hP : 0 < (a.P:ℝ) := Nat.cast_pos.mpr a.positive
  change (((r + m.M * (a.labels p).val : ℕ):ℝ) ≤ x * ((a.P*m.M:ℕ):ℝ) ∧
      x * ((a.P*m.M:ℕ):ℝ) ≤ ((r + m.M * (a.labels p).val : ℕ):ℝ) + 1) at h
  rw [piece, mem_Icc, ← add_div, div_le_iff₀ hP, le_div_iff₀ hP]
  push_cast at h
  constructor <;> apply le_of_mul_le_mul_right _ hm <;> linarith [Nat.cast_nonneg (α:=ℝ) r]

/-- A common shift cannot retain both extreme child labels. -/
private theorem narrow {a : Level} {m : Mask} (hs : delayedSafe m)
    {f : Fin a.N → Fin m.M} {p : Fin a.N} {u v : ℝ}
    (hu : below a m f p u) (hv : below a m f p v) :
    |u-v| ≤ ((m.M:ℝ)-1) / ((refineLevel a m f).P:ℝ) := by
  obtain ⟨i,hi⟩ := hu
  obtain ⟨j,hj⟩ := hv
  have hp : 0 < ((refineLevel a m f).P:ℝ) := Nat.cast_pos.mpr (refineLevel a m f).positive
  rw [le_div_iff₀ hp, ← abs_of_pos hp, ← abs_mul, abs_le]
  have l := Nat.cast_le (α:=ℝ) |>.mpr ((hs (f p)).1 i j)
  have r := Nat.cast_le (α:=ℝ) |>.mpr ((hs (f p)).1 j i)
  dsimp only at hi hj
  push_cast at hi hj l r
  constructor <;> linarith

/-- A fixed base M gives a uniform separation margin, independently of
the number of children, the locations of the digits and all shifts. -/
theorem fixed_margin (m : Mask) (hs : delayedSafe m)
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) {x y z : ℝ}
    (hx : x ∈ limitSet a) (hy : y ∈ limitSet a) (hz : z ∈ limitSet a) :
    |x-z| ≤ (2 * (m.M:ℝ) - 1) * |x+z-2*y| := by
  by_contra! bad
  have sep := all_protected (masks := fun _ => m) (fun _ => hs) a start step
  have hm : (2:ℝ) ≤ m.M := by exact_mod_cast m.base
  have b (n : ℕ) : |x-z| ≤ (2 * (m.M:ℝ) - 2) / ((a (n+1)).P:ℝ) + |x+z-2*y| := by
    induction n with
    | zero =>
      have h := unit_limitSet a start hx
      have h' := unit_limitSet a start hz
      rw [mem_Icc] at h h'
      obtain ⟨f,hf⟩ := step 0
      rw [hf]
      have len : (refineLevel (a 0) m f).P = m.M := by
        change (a 0).P * m.M = _
        rw [start]
        exact one_mul _
      rw [len]
      have e : 1 ≤ (2 * (m.M:ℝ) - 2) / (m.M:ℝ) :=
        (le_div_iff₀ (by linarith)).mpr (by linarith)
      exact abs_le.mpr ⟨by linarith [abs_nonneg (x+z-2*y)], by linarith [abs_nonneg (x+z-2*y)]⟩
    | succ n ih =>
      have small : |x+z-2*y| < 1 / ((a (n+1)).P:ℝ) := by
        apply lt_of_mul_lt_mul_left _ (by linarith : 0 ≤ 2 * (m.M:ℝ) - 2)
        rw [← mul_div_assoc, mul_one]
        linarith
      obtain ⟨f,hf⟩ := step (n+1)
      have fine {u : ℝ} (hu : u ∈ limitSet a) : u ∈ ⋃ i, piece (refineLevel (a (n+1)) m f) i :=
        by rw [← hf]; exact mem_iInter.mp hu (n+1+1)
      obtain ⟨i,hi,si⟩ := finer f (fine hx)
      obtain ⟨j,hj,sj⟩ := finer f (fine hy)
      obtain ⟨k,hk,sk⟩ := finer f (fine hz)
      have h := le_abs_self (x+z-2*y)
      have h' := neg_le_abs (x+z-2*y)
      rw [hf,show 2 * (m.M:ℝ) - 2 = 2 * ((m.M:ℝ) - 1) by ring,mul_div_assoc]
      rcases repeated_cell (sep (n+1)) hi hj hk small with rfl|rfl
      · have q := abs_le.mp (narrow hs si sj)
        exact abs_le.mpr ⟨by linarith, by linarith⟩
      · have q := abs_le.mp (narrow hs sj sk)
        exact abs_le.mpr ⟨by linarith, by linarith⟩
  have grid := grid_tendsto (masks := fun _ => m) step
  have lim : Tendsto (fun n => (2 * (m.M:ℝ) - 2) / ((a (n+1)).P:ℝ)) atTop (𝓝 0) :=
    (tendsto_natCast_atTop_atTop.comp ((tendsto_add_atTop_iff_nat 1).mpr grid)).const_div_atTop _
  have h := ge_of_tendsto (lim.add_const |x+z-2*y|) (Eventually.of_forall b)
  rw [zero_add] at h
  exact not_le_of_gt bad (h.trans (le_mul_of_one_le_left (abs_nonneg _) (by linarith)))

theorem four_margin (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) fourMask f) {x y z : ℝ}
    (hx : x ∈ limitSet a) (hy : y ∈ limitSet a) (hz : z ∈ limitSet a) :
    |x-z| ≤ 7 * |x+z-2*y| := by
  have h := fixed_margin fourMask four_safe a start step hx hy hz
  norm_num [fourMask] at h
  exact h

#print axioms fixed_margin
#print axioms four_margin
#print axioms delayed_avoids
#print axioms six_avoids
#print axioms four_avoids
end Crease.Balance
