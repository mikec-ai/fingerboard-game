import Barrier

/-! Turn a finite root obstruction into three points of one infinite
intersection. A child inherits its parent's shift. Every allowed extreme
endpoint therefore persists, even if several paths begin in one cell. -/
namespace Crease.Balance
open Set
noncomputable section

/-- One allowed history, with a shift already prescribed for each live parent. -/
private structure Plan (m : Mask) where
  level : Level
  shift : Fin level.N → Fin m.M

variable {m : Mask}

private noncomputable def Plan.advance (c : Plan m) : Plan m :=
  ⟨refineLevel c.level m c.shift, fun j => c.shift (Fin.divNat
    (show Fin (c.level.N * m.K) from j))⟩

private def Plan.keeps (c : Plan m) (x : ℝ) : Prop :=
  ∃ (i : Fin c.level.N) (b : ℕ), allows m (c.shift i) b ∧
    x = (((c.level.labels i).val:ℝ) + b) / c.level.P

private theorem Plan.lives {c : Plan m} {x : ℝ} (h : c.keeps x) :
    x ∈ ⋃ i, piece c.level i := by
  obtain ⟨i,b,hb,rfl⟩ := h
  have hp : 0 < (c.level.P:ℝ) := Nat.cast_pos.mpr c.level.positive
  refine mem_iUnion.mpr ⟨i,?_⟩
  rw [piece,mem_Icc,← add_div,div_le_div_iff_of_pos_right hp,div_le_div_iff_of_pos_right hp]
  exact ⟨le_add_of_nonneg_right (Nat.cast_nonneg b), add_le_add_left (show (b:ℝ) ≤ 1 by exact_mod_cast hb.1) _⟩

private theorem Plan.persists {c : Plan m} {x : ℝ} (h : c.keeps x) :
    c.advance.keeps x := by
  obtain ⟨i,b,hb,rfl⟩ := h
  obtain ⟨k,hk⟩ := hb.2
  let j : Fin (c.level.N * m.K) := finProdFinEquiv (i,k)
  have addr : j.divNat = i ∧ j.modNat = k := by
    have t : finProdFinEquiv.symm j = (i,k) := finProdFinEquiv.symm_apply_apply _
    exact ⟨congrArg Prod.fst t,congrArg Prod.snd t⟩
  refine ⟨j,b,?_,?_⟩
  · change allows m (c.shift j.divNat) b
    rw [addr.1]
    exact hb
  change _ = (((residue m (c.shift j.divNat) j.modNat +
      m.M * (c.level.labels j.divNat).val : ℕ) : ℝ) + b) / ((c.level.P * m.M:ℕ):ℝ)
  have hm : 0 < m.M := lt_of_lt_of_le (by decide) m.base
  have hscale : b * (m.M-1) + b = b * m.M := by
    rw [← Nat.mul_succ, show (m.M-1).succ = m.M by omega]
  rw [addr.1,addr.2,hk,Nat.cast_mul,← Nat.cast_add (_ + _) b,Nat.add_right_comm,hscale,
    Nat.cast_add,Nat.cast_mul,Nat.cast_mul]
  have hp := c.level.positive
  field_simp
  ring

private noncomputable def initial (s : Fin m.M) (g : Fin m.K → Fin m.M) : Plan m :=
  ⟨refineLevel root m (fun _ => s), fun j => g (Fin.modNat (show Fin (1*m.K) from j))⟩

private theorem initial_keeps (s : Fin m.M) (g : Fin m.K → Fin m.M) (i : Fin m.K)
    (b : ℕ) (hb : allows m (g i) b) :
    (initial s g).keeps (((residue m s i + b:ℕ) : ℝ) / m.M) := by
  let j : Fin (1*m.K) := finProdFinEquiv ((0:Fin 1),i)
  have hi : j.modNat = i :=
    congrArg Prod.snd (finProdFinEquiv.symm_apply_apply ((0:Fin 1),i))
  refine ⟨j,b,?_,?_⟩
  · change allows m (g j.modNat) b
    rwa [hi]
  change _ = (((residue m s j.modNat + m.M * (j.divNat).val:ℕ):ℝ) + b) / ((1*m.M:ℕ):ℝ)
  simp [hi, Nat.cast_add]

private noncomputable def history (c : Plan m) : ℕ → Level
  | 0 => root
  | n+1 => ((Plan.advance^[n]) c).level

private theorem in_limit {c : Plan m} {x : ℝ} (h : c.keeps x) :
    x ∈ limitSet (history c) := by
  have all (n : ℕ) : ((Plan.advance^[n]) c).keeps x := by
    induction n with
    | zero => exact h
    | succ n ih => rw [Function.iterate_succ_apply']; exact Plan.persists ih
  apply mem_iInter.mpr
  rintro (_|n)
  · obtain ⟨i,b,hb,rfl⟩ := h
    have hp : 0 < (c.level.P:ℝ) := Nat.cast_pos.mpr c.level.positive
    have top : (c.level.labels i).val + b ≤ c.level.P :=
      by have := (c.level.labels i).isLt; have := hb.1; omega
    refine mem_iUnion.mpr ⟨(0 : Fin 1),?_⟩
    change _ ∈ piece root (0 : Fin 1)
    simp only [piece,root,Function.Embedding.refl_apply,Fin.val_zero,Nat.cast_zero,Nat.cast_one,
      zero_div,one_div,inv_one,zero_add,mem_Icc]
    exact ⟨by positivity,(div_le_one hp).mpr (by exact_mod_cast top)⟩
  · exact Plan.lives (all n)

/-- An AP is allowed to use the endpoints of the closed level cells.
A nonconstant one refutes the universal property even if other choices
of shifts produce a progression-free set. -/
def universalAvoidance (d : Mask) : Prop :=
  ∀ a : ℕ → Level, a 0 = root →
    (∀ n, ∃ f, a (n+1) = refineLevel (a n) d f) →
    ∀ x ∈ limitSet a, ∀ y ∈ limitSet a, ∀ z ∈ limitSet a, x + z = 2*y → x = z

/-- One prefix subdivision. All endpoints allowed by the same local
choice survive together in one history, even in a shared root cell. -/
theorem keep_one (s : Fin m.M) (g : Fin m.K → Fin m.M) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) ∧
      ∀ (i : Fin m.K) (b : ℕ), allows m (g i) b →
        (((residue m s i + b:ℕ) : ℝ) / m.M) ∈ limitSet a := by
  let t := initial s g
  have steps : ∀ n, ∃ f, history t (n+1) = refineLevel (history t n) m f := by
    rintro (_|n)
    · exact ⟨fun _ => s,rfl⟩
    · simp only [history, Function.iterate_succ_apply']
      exact ⟨_, rfl⟩
  exact ⟨history t, rfl, steps, fun i b hb => in_limit (initial_keeps s g i b hb)⟩

theorem realizes_obstruction (h : obstructed m) : ¬ universalAvoidance m := by
  obtain ⟨s,g,i,j,k,b,c,d,hb,hc,hd,eq,ne⟩ := h
  obtain ⟨a,start,steps,keep⟩ := keep_one s g
  have hm : 0 < (m.M:ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le (by decide) m.base)
  intro safe
  have same := safe a start steps
    _ (keep i b hb) _ (keep j c hc)
    _ (keep k d hd) (by
      rw [← add_div, ← mul_div_assoc]
      exact congrArg (fun z : ℝ => z / m.M) (by exact_mod_cast eq))
  apply ne
  exact_mod_cast (div_left_inj' hm.ne').mp same

private theorem child_inside (a : Level) (g : Fin a.N → Fin m.M) {x : ℝ}
    (hx : x ∈ ⋃ i, piece (refineLevel a m g) i) : x ∈ ⋃ i, piece a i := by
  obtain ⟨j,hj⟩ := mem_iUnion.mp hx
  change Fin (a.N*m.K) at j
  let i : Fin a.N := j.divNat
  let k : Fin m.K := j.modNat
  let u := residue m (g i) k
  have h : (u:ℝ) + 1 ≤ m.M := by exact_mod_cast residue_lt m (g i) k
  have hp : 0 < (a.P:ℝ) := Nat.cast_pos.mpr a.positive
  have hm : 0 < (m.M:ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le (by decide) m.base)
  rw [piece,mem_Icc,← add_div] at hj
  change (((u + m.M * (a.labels i).val:ℕ):ℝ) / ((a.P*m.M:ℕ):ℝ) ≤ x ∧
    x ≤ (((u + m.M * (a.labels i).val:ℕ):ℝ) + 1) / ((a.P*m.M:ℕ):ℝ)) at hj
  rw [Nat.cast_mul, Nat.cast_add, Nat.cast_mul, div_le_iff₀ (mul_pos hp hm),
    le_div_iff₀ (mul_pos hp hm)] at hj
  refine mem_iUnion.mpr ⟨i,?_⟩
  rw [piece,mem_Icc,← add_div,div_le_iff₀ hp,le_div_iff₀ hp]
  constructor <;> apply le_of_mul_le_mul_right _ hm <;>
    linarith [Nat.cast_nonneg (α:=ℝ) u]

/-- A prefix of two subdivisions can be extended to keep any compatible
set of level-two endpoints. -/
theorem keep_two (s : Fin m.M) (g : Fin (refineLevel root m (fun _ => s)).N → Fin m.M)
    (h : Fin (refineLevel (refineLevel root m (fun _ => s)) m g).N → Fin m.M) :
    let a := refineLevel (refineLevel root m (fun _ => s)) m g
    ∃ l : ℕ → Level, l 0 = root ∧
      (∀ n, ∃ f, l (n+1) = refineLevel (l n) m f) ∧
      ∀ (i : Fin a.N) (b : ℕ), allows m (h i) b →
        (((a.labels i).val:ℝ) + b) / (m.M:ℝ)^2 ∈ limitSet l := by
  let first := refineLevel root m (fun _ => s)
  let c : Plan m := ⟨refineLevel first m g,h⟩
  let l : ℕ → Level
    | 0 => root
    | 1 => first
    | n+2 => (Plan.advance^[n] c).level
  refine ⟨l,rfl,?_,?_⟩
  · rintro (_|_|n)
    · exact ⟨fun _ => s,rfl⟩
    · exact ⟨g,rfl⟩
    · change ∃ f, (Plan.advance^[n+1] c).level = refineLevel (Plan.advance^[n] c).level m f
      rw [Function.iterate_succ_apply']
      exact ⟨_,rfl⟩
  intro i b hb
  let x := (((c.level.labels i).val:ℝ) + b) / (m.M:ℝ)^2
  have kept : c.keeps x := by
    refine ⟨i,b,hb,?_⟩
    have eq : c.level.P = 1*m.M*m.M := rfl
    unfold x
    have size : (c.level.P:ℝ) = (m.M:ℝ)^2 := by rw [eq,one_mul,Nat.cast_mul,pow_two]
    rw [size]
  refine mem_iInter.mpr ?_
  rintro (_|_|n)
  · exact mem_iInter.mp (in_limit kept) 0
  · exact child_inside first g (Plan.lives kept)
  · exact mem_iInter.mp (in_limit kept) (n+1)
end
end Crease.Balance
