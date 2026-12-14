import Increment

/-! A single sequence of nested levels. Each step may have a different
base and a different nonempty set of digits. -/
namespace Crease.Balance
open Real Finset
noncomputable section

/-- N distinct occupied cells of a P-cell partition. -/
structure Level where
  P : ℕ
  N : ℕ
  nonempty : 0 < N
  labels : Fin N ↪ Fin P

structure Mask where
  M : ℕ
  K : ℕ
  base : 2 ≤ M
  nonempty : 0 < K
  digit : Fin K ↪ Fin M

def root : Level := ⟨1, 1, by decide, Function.Embedding.refl _⟩

variable (a : Level) (d : Mask)

theorem Level.size : a.N ≤ a.P := by
  simpa using Fintype.card_le_of_injective a.labels a.labels.injective

/-- The index of a child encodes the pair (parent index, digit index).
Its label encodes (parent label, shifted digit). -/
def refineLevel (f : Fin a.N → Fin d.M) : Level := by
  letI : NeZero d.M := ⟨Nat.ne_of_gt (lt_of_lt_of_le (by decide) d.base)⟩
  let pair : Fin a.N × Fin d.K → Fin a.P × Fin d.M :=
    fun u => (a.labels u.1, d.digit u.2 + f u.1)
  have inj : Function.Injective pair := by
    rintro ⟨i,k⟩ ⟨j,l⟩ h
    have ij : i = j := a.labels.injective (congrArg Prod.fst h)
    subst j
    have kl : d.digit k + f i = d.digit l + f i := congrArg Prod.snd h
    exact Prod.ext rfl (d.digit.injective (add_right_cancel kl))
  exact ⟨a.P*d.M, a.N*d.K, Nat.mul_pos a.nonempty d.nonempty,
    ⟨finProdFinEquiv ∘ pair ∘ finProdFinEquiv.symm, finProdFinEquiv.injective.comp
      (inj.comp finProdFinEquiv.symm.injective)⟩⟩

def coeff (x : ℝ) : ℂ := parentLevel a.labels x

theorem refine_coeff (f : Fin a.N → Fin d.M) (x : ℝ) :
    coeff (refineLevel a d f) x = nextLevel a.labels d.digit f x := by
  letI : NeZero d.M := ⟨Nat.ne_of_gt (lt_of_lt_of_le (by decide) d.base)⟩
  unfold coeff parentLevel nextLevel
  change (∑ i : Fin (a.N*d.K), cell (a.P*d.M) ((refineLevel a d f).labels i).val x)
    / ((↑(a.N*d.K)):ℂ) = _
  rw [← Equiv.sum_comp (finProdFinEquiv (m:=a.N) (n:=d.K)), Fintype.sum_prod_type,
    Nat.cast_mul, mul_comm (a.N:ℂ), ← div_div, Finset.sum_div]
  simp only [refineLevel, Function.Embedding.coeFn_mk, Function.comp_apply,
    Equiv.symm_apply_apply, show ∀ (i : Fin a.P) (j : Fin d.M),
      (finProdFinEquiv (i,j)).val = i.val*d.M + j.val from
        fun i j => (show j.val + d.M*i.val = i.val*d.M + j.val by ac_rfl)]

def estimate (N Q : ℕ) (x : ℝ) : ℝ :=
  ((16+8*π)*√(Real.log Q / N)) * ((Q:ℝ) / max (Q:ℝ) |x|)

theorem can_refine :
    ∃ f : Fin a.N → Fin d.M, ∀ x : ℝ,
      ‖coeff (refineLevel a d f) x - coeff a x‖ ≤ estimate a.N (a.P*d.M) x := by
  have hp := a.nonempty.trans_le a.size
  letI : NeZero a.P := ⟨hp.ne'⟩
  letI : NeZero a.N := ⟨a.nonempty.ne'⟩
  letI : NeZero d.K := ⟨d.nonempty.ne'⟩
  have hm : 0 < d.M := lt_of_lt_of_le (by decide) d.base
  letI : NeZero d.M := ⟨hm.ne'⟩
  obtain ⟨f,hf⟩ := increment a.labels d.digit
    (d.base.trans (Nat.le_mul_of_pos_left _ hp)) (a.size.trans (Nat.le_mul_of_pos_right _ hm))
  refine ⟨f,fun x => ?_⟩
  rw [refine_coeff]
  exact hf x

/-- The same tower works simultaneously for all depths and real frequencies. -/
theorem tower (masks : ℕ → Mask) :
    ∃ levels : ℕ → Level, levels 0 = root ∧ ∀ n,
      (∃ f, levels (n+1) = refineLevel (levels n) (masks n) f) ∧
      ∀ x : ℝ, ‖coeff (levels (n+1)) x - coeff (levels n) x‖ ≤
        estimate (levels n).N (levels (n+1)).P x := by
  let step (n : ℕ) (b : Level) :=
    refineLevel b (masks n) (Classical.choose (can_refine b (masks n)))
  let levels : ℕ → Level := Nat.rec root step
  exact ⟨levels, rfl, fun n => ⟨⟨Classical.choose (can_refine (levels n) (masks n)), rfl⟩,
    Classical.choose_spec (can_refine (levels n) (masks n))⟩⟩

#print axioms tower
end
end Crease.Balance
