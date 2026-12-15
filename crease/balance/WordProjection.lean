import ReceiverPad

/-! Project a word by integer coefficients. Counting the *differences*
of source words rather than pairs saves a factor of two in the exponent. -/
namespace Crease.Balance
open Filter
noncomputable section

/-- An affine constraint with slope at least two in absolute value vetoes
at most one integer. No quantitative Diophantine approximation is needed. -/
private theorem same_veto {x y : ℕ} {a b : ℝ} (ha : 2 ≤ |a|)
    (hx : |x*a+b| < 1) (hy : |y*a+b| < 1) : x = y := by
  by_contra ne
  have dist : (1:ℝ) ≤ |(x:ℝ)-y| := by
    rcases lt_or_gt_of_ne ne with lt|gt
    · have h : (x:ℝ)+1 ≤ y := by exact_mod_cast lt
      linarith [neg_le_abs ((x:ℝ)-y)]
    · have h : (y:ℝ)+1 ≤ x := by exact_mod_cast gt
      linarith [le_abs_self ((x:ℝ)-y)]
  have small := abs_sub ((x:ℝ)*a+b) (y*a+b)
  rw [add_sub_add_right_eq_sub, ← sub_mul, abs_mul] at small
  linarith only [small,hx,hy,ha,le_mul_of_one_le_left (abs_nonneg a) dist]

private theorem select_linear {ι : Type} [Fintype ι] (ρ : ι → ℝ)
    (gap : ∀ z, ρ z ≠ 0 → 2 ≤ |ρ z|) {B n : ℕ}
    (room : Fintype.card ι ^ n < B) :
    ∃ u : Fin n → Fin B, ∀ z : Fin n → ι,
      |∑ j, ((u j).val : ℝ) * ρ (z j)| < 1 → ∀ j, ρ (z j) = 0 := by
  induction n with
  | zero => exact ⟨Fin.elim0,fun _ _ i => Fin.elim0 i⟩
  | succ n ih =>
    by_cases empty : IsEmpty ι
    · exact ⟨fun _ => ⟨0,by omega⟩, fun z => isEmptyElim (z 0)⟩
    haveI : Nonempty ι := not_isEmpty_iff.mp empty
    have prior : Fintype.card ι ^ n ≤ Fintype.card ι ^ (n+1) := by
      rw [pow_succ]
      exact Nat.le_mul_of_pos_right _ Fintype.card_pos
    obtain ⟨u,good⟩ := ih (prior.trans_lt room)
    let extend (x : Fin B) : Fin (n+1) → Fin B := Fin.cons x u
    let tail (z : Fin (n+1) → ι) := ∑ j : Fin n, ((u j).val : ℝ) * ρ (z j.succ)
    have split (x : Fin B) (z : Fin (n+1) → ι) :
        (∑ j, ((extend x j).val : ℝ) * ρ (z j)) = x.val * ρ (z 0) + tail z := by
      rw [Fin.sum_univ_succ]
      simp [extend,tail]
    by_contra! bad
    have blocked (x : Fin B) : ∃ z : Fin (n+1) → ι,
        |(x.val:ℝ) * ρ (z 0) + tail z| < 1 ∧ ρ (z 0) ≠ 0 := by
      obtain ⟨z,small,j,ne⟩ := bad (extend x)
      rw [split] at small
      refine ⟨z,small,fun e => ne ?_⟩
      rw [e,mul_zero,zero_add] at small
      exact Fin.cases e (good (fun i => z i.succ) small) j
    choose z veto nz using blocked
    have inj : Function.Injective z := by
      intro x y eq
      apply Fin.ext
      have vx := veto x
      rw [eq] at vx
      exact same_veto (gap _ (nz y)) vx (veto y)
    have h := Fintype.card_le_of_injective z inj
    rw [Fintype.card_fun, Fintype.card_fin, Fintype.card_fin] at h
    exact (not_le_of_gt room) h

variable {h k n : ℕ}

def IntegerIndependent (w : Fin h → ℝ) : Prop :=
  ∀ z : Fin h → ℤ, (∑ i, w i * (z i : ℝ)) = 0 → ∀ i, z i = 0

private noncomputable def signedColumn (w : Fin h → ℝ) (k : ℕ) (b : Fin h → Fin (2*k)) : ℝ :=
  ∑ i, w i * (((b i).val : ℝ) - k)

/-- The possibly very expensive scale L is fixed before word length n. -/
private theorem enlarge_columns (w : Fin h → ℝ) (k : ℕ) :
    ∃ L : ℕ, 0 < L ∧ ∀ b, (L:ℝ) * signedColumn w k b ≠ 0 →
      2 ≤ |(L:ℝ) * signedColumn w k b| := by
  have ev : ∀ᶠ L : ℕ in atTop, ∀ b, (L:ℝ) * signedColumn w k b ≠ 0 →
      2 ≤ |(L:ℝ) * signedColumn w k b| := by
    refine eventually_all.mpr fun b => ?_
    by_cases e : signedColumn w k b = 0
    · exact Eventually.of_forall fun _ ne => (ne (by rw [e,mul_zero])).elim
    obtain ⟨l,hl⟩ := exists_nat_gt (2 / |signedColumn w k b|)
    filter_upwards [eventually_ge_atTop l] with L ge _
    rw [abs_mul, Nat.abs_cast]
    exact (div_le_iff₀ (abs_pos.mpr e)).mp (hl.le.trans (by exact_mod_cast ge))
  exact ((eventually_gt_atTop 0).and ev).exists

private theorem word_projection {w : Fin h → ℝ} (ind : IntegerIndependent w)
    (hh : 2 ≤ h) (hk : 2 ≤ k) :
    ∃ L : ℕ, 0 < L ∧ ∀ n : ℕ, 0 < n →
      ∃ f : (Fin n → Fin k) → Fin (L*k*((4*k)^h)^n),
        ∀ x y : Fin h → Fin n → Fin k,
        |∑ i, w i * (((f (x i)).val : ℝ) - (f (y i)).val)| < 1 → x = y := by
  obtain ⟨L,pos,large⟩ := enlarge_columns w k
  refine ⟨L,pos,?_⟩
  intro n hn
  let A := ((2*k)^h)^n
  have size : Fintype.card (Fin h → Fin (2*k)) ^ n < A+1 := by
    simp [Fintype.card_fun,A]
  obtain ⟨u,good⟩ := select_linear (fun z => (L:ℝ) * signedColumn w k z) large size
  let eval (d : Fin n → Fin k) := ∑ j, (u j).val * L * (d j).val
  have hp : h ≠ 0 := by omega
  have width (d) : eval d < L*k*((4*k)^h)^n := by
    calc
      eval d ≤ ∑ _ : Fin n, A * L * k :=
        Finset.sum_le_sum (fun j _ =>
          Nat.mul_le_mul (Nat.mul_le_mul_right _ (Nat.le_of_lt_succ (u j).isLt))
            (d j).isLt.le)
      _ = L*k*(n*A) := by simp; ring
      _ < L*k*((2^h)^n*A) := by
        apply Nat.mul_lt_mul_of_pos_left _ (by positivity)
        exact Nat.mul_lt_mul_of_pos_right (Nat.lt_pow_self (one_lt_pow₀ (by decide) hp))
          (by unfold A; positivity)
      _ = L*k*((4*k)^h)^n := by
        unfold A
        rw [← mul_pow, ← mul_pow, show 2*(2*k)=4*k by omega]
  let f := fun d => (⟨eval d,width d⟩ : Fin (L*k*((4*k)^h)^n))
  refine ⟨f,?_⟩
  intro x y small
  let z : Fin n → Fin h → Fin (2*k) := fun j i =>
    ⟨(x i j).val + k - (y i j).val, by have := (x i j).isLt; omega⟩
  have recovered : ∀ j, (L:ℝ) * signedColumn w k (z j) = 0 := by
    apply good z
    apply lt_of_eq_of_lt _ small
    apply congrArg abs
    simp only [signedColumn, Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    change _ = w i * ((eval (x i):ℝ) - (eval (y i):ℝ))
    simp only [eval, Nat.cast_sum, Nat.cast_mul, ← Finset.sum_sub_distrib, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    dsimp [z]
    rw [Nat.cast_sub (by have := (y i j).isLt; omega), Nat.cast_add]
    ring
  funext i j
  have hz := (mul_eq_zero.mp (recovered j)).resolve_left (by positivity)
  have hcol : ∑ l, w l * (((((z j l).val:ℤ)-k):ℤ):ℝ) = 0 := by
    push_cast
    exact hz
  have ij := ind _ hcol i
  dsimp [z] at ij
  exact Fin.ext (by have := (y i j).isLt; omega)

/-- One scale factor (chosen before length n) pays for every word length.
At length n the alphabet has k^n symbols, with width at most L k (4k)^(hn). -/
theorem projected_alphabet {w : Fin h → ℝ} (ind : IntegerIndependent w)
    (hh : 2 ≤ h) (hk : 2 ≤ k) :
    ∃ L : ℕ, 0 < L ∧ ∀ n : ℕ, 0 < n →
      ∃ b : Fin (k^n) ↪ Fin (L*k*((4*k)^h)^n), UnitSeparated w b := by
  obtain ⟨L,pos,all⟩ := word_projection ind hh hk
  refine ⟨L,pos,?_⟩
  intro n hn
  obtain ⟨f,decode⟩ := all n hn
  let e : Fin (k^n) ≃ (Fin n → Fin k) :=
    (Fintype.equivFinOfCardEq (by simp [Fintype.card_fun])).symm
  have inj : Function.Injective f := by
    intro x y eq
    have hxy := decode (fun _ => x) (fun _ => y) (by simp [eq])
    exact congrFun hxy ⟨0,by omega⟩
  refine ⟨⟨fun i => f (e i), inj.comp e.injective⟩, ?_⟩
  intro x y ne
  refine le_of_not_gt fun lt => ne ?_
  have eq := decode (fun i => e (x i)) (fun i => e (y i)) lt
  exact funext fun i => e.injective (congrFun eq i)

#print axioms projected_alphabet
end
end Crease.Balance
