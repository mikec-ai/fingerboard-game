import Specialize
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring

/-! An explicit Sidon alphabet in width 2p². Pack the field coordinates
u and u² in base 2p, which prevents carries in pair sums. -/
namespace Crease.Transfer
noncomputable section

variable {p : ℕ}

/-- The classical parabola packing as an ordinary integer. -/
noncomputable def sidonDigit (i : Fin p) : ℕ :=
  i.val + 2*p * (i.val^2 % p)

theorem sidon_width (i : Fin p) : sidonDigit i < 2*p^2 := by
  have pos : 0 < p := Nat.zero_lt_of_lt i.isLt
  have low : i.val < 2*p := by omega
  have high := Nat.mul_le_mul_left (2*p) (Nat.succ_le_of_lt (Nat.mod_lt (i.val^2) pos))
  rw [Nat.mul_succ, mul_assoc 2 p p, ← pow_two] at high
  unfold sidonDigit
  omega

private theorem split_pair (a b : Fin p) :
    (sidonDigit a + sidonDigit b) % (2*p) = a.val + b.val := by
  have low : a.val + b.val < 2*p := by omega
  unfold sidonDigit
  rw [add_add_add_comm, ← Nat.mul_add, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt low]

private theorem prime_unit [Fact p.Prime] {x : ZMod p} (ne : x ≠ 0) : IsUnit x := by
  have hp : p.Prime := Fact.out
  have cop := hp.coprime_iff_not_dvd.mpr (Nat.not_dvd_of_pos_of_lt
    (Nat.pos_of_ne_zero ((ZMod.val_ne_zero x).mpr ne)) (ZMod.val_lt x))
  simpa only [ZMod.natCast_zmod_val] using (ZMod.isUnit_iff_coprime x.val p).mpr cop.symm

private theorem parabola [Fact p.Prime] (hp : 3 ≤ p)
    (a b c d : ZMod p) (first : a+b = c+d) (second : a^2+b^2 = c^2+d^2) :
    a = c ∨ a = d := by
  have two : IsUnit (2 : ZMod p) := by
    have cop := (Fact.out : p.Prime).coprime_iff_not_dvd.mpr
      (Nat.not_dvd_of_pos_of_lt (by decide : 0 < 2) hp)
    simpa using (ZMod.isUnit_iff_coprime 2 p).mpr cop.symm
  have roots : (a-c)*(a-d) = 0 := by
    apply two.mul_left_cancel
    calc
      _ = (a^2+b^2) - (c^2+d^2) - (a+b-(c+d)) * (a+b+c+d-2*a) := by ring
      _ = _ := by rw [first,second]; ring
  by_cases ac : a = c
  · exact Or.inl ac
  · right
    apply sub_eq_zero.mp
    apply (prime_unit (sub_ne_zero.mpr ac)).mul_left_cancel
    rw [roots, mul_zero]

/-- Equality of sums recovers the two indices up to order, including ties. -/
theorem sidon_digit_pair [Fact p.Prime] (hp : 3 ≤ p) (a b c d : Fin p)
    (eq : sidonDigit a + sidonDigit b = sidonDigit c + sidonDigit d) :
    (a = c ∧ b = d) ∨ (a = d ∧ b = c) := by
  have first : a.val+b.val = c.val+d.val := by rw [← split_pair, eq, split_pair]
  have second : a.val^2%p + b.val^2%p = c.val^2%p + d.val^2%p := by
    unfold sidonDigit at eq
    rw [add_add_add_comm, add_add_add_comm c.val, ← Nat.mul_add, ← Nat.mul_add, first] at eq
    exact Nat.mul_left_cancel (by omega) (Nat.add_left_cancel eq)
  have low := congrArg (fun n : ℕ => (n : ZMod p)) first
  have high := congrArg (fun n : ℕ => (n : ZMod p)) second
  simp only [Nat.cast_add, ZMod.natCast_mod, Nat.cast_pow] at low high
  have lift (x y : Fin p) (same : (x.val:ZMod p) = (y.val:ZMod p)) : x = y := by
    apply Fin.ext
    simpa only [ZMod.val_natCast_of_lt x.isLt, ZMod.val_natCast_of_lt y.isLt] using
      congrArg ZMod.val same
  rcases parabola hp _ _ _ _ low high with ac | ad
  · have e := lift a c ac
    exact Or.inl ⟨e, Fin.ext (by omega)⟩
  · have e := lift a d ad
    exact Or.inr ⟨e, Fin.ext (by omega)⟩

theorem sidon_alphabet (p : ℕ) [Fact p.Prime] (hp : 3 ≤ p) :
    ∃ a : Fin p ↪ ℝ,
      (∀ i, a i ∈ Set.Icc 0 (((2*p^2 : ℕ) : ℝ) - 1)) ∧
      (∀ i, ∃ z : ℤ, (z:ℝ) = a i) ∧ Bh 2 (Set.range a) := by
  have inj : Function.Injective (fun i : Fin p => (sidonDigit i:ℝ)) := by
    intro i j e
    change (sidonDigit i:ℝ) = (sidonDigit j:ℝ) at e
    have same : sidonDigit i = sidonDigit j := by exact_mod_cast e
    exact (sidon_digit_pair hp i i j j (by rw [same])).elim And.left And.left
  let a : Fin p ↪ ℝ := ⟨fun i => (sidonDigit i:ℝ),inj⟩
  refine ⟨a,?_,?_,?_⟩
  · intro i
    change (sidonDigit i:ℝ) ∈ Set.Icc 0 _
    refine ⟨by positivity, le_sub_iff_add_le.mpr ?_⟩
    exact_mod_cast Nat.succ_le_of_lt (sidon_width i)
  · intro i
    exact ⟨(sidonDigit i:ℤ),Int.cast_natCast _⟩
  · intro x y hx hy same
    obtain ⟨i,hi⟩ := hx 0
    obtain ⟨j,hj⟩ := hx 1
    obtain ⟨k,hk⟩ := hy 0
    obtain ⟨l,hl⟩ := hy 1
    rw [Fin.sum_univ_two, Fin.sum_univ_two, ← hi, ← hj, ← hk, ← hl] at same
    have eq : sidonDigit i + sidonDigit j = sidonDigit k + sidonDigit l := by
      change (sidonDigit i:ℝ) + sidonDigit j = (sidonDigit k:ℝ) + sidonDigit l at same
      exact_mod_cast same
    rcases sidon_digit_pair hp i j k l eq with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
    · exact ⟨Equiv.refl _, Fin.forall_fin_two.mpr ⟨hi.symm.trans hk,hj.symm.trans hl⟩⟩
    · refine ⟨Equiv.swap 0 1, Fin.forall_fin_two.mpr ⟨?_,?_⟩⟩
      · rw [Equiv.swap_apply_left]
        exact hj.symm.trans hk
      · rw [Equiv.swap_apply_right]
        exact hi.symm.trans hl

/-- A reusable bridge for arbitrary integer alphabets with unique unordered sums. -/
theorem bh_gap_iff (h : ℕ) {E : Set ℝ}
    (lattice : ∀ x ∈ E, ∃ z : ℤ, (z:ℝ) = x) :
    UnitGap (paired (fun (_ : Unit) (_ : Fin h) => (1:ℝ))) E ↔ Bh h E := by
  let Z : Unit → Fin h ⊕ Fin h → ℤ := fun _ => Sum.elim (fun _ => 1) (fun _ => -1)
  have cast : (fun r i => ((Z r i):ℝ)) = paired (fun (_ : Unit) (_ : Fin h) => (1:ℝ)) := by
    funext r i
    cases i <;> simp [Z,paired]
  have gap := integer_gap_iff Z lattice
  rw [cast] at gap
  exact gap.trans (unordered_iff h)

/-- The alphabet also provides the unit-gap input for the general transfer. -/
theorem sidon_gap (p : ℕ) [Fact p.Prime] (hp : 3 ≤ p) :
    ∃ a : Fin p ↪ ℝ,
      (∀ i, a i ∈ Set.Icc 0 (((2*p^2 : ℕ) : ℝ) - 1)) ∧
      (∀ i, ∃ z : ℤ, (z:ℝ) = a i) ∧
      UnitGap (paired (fun (_ : Unit) (_ : Fin 2) => (1:ℝ))) (Set.range a) := by
  obtain ⟨a,width,integral,sidon⟩ := sidon_alphabet p hp
  refine ⟨a,width,integral,(bh_gap_iff 2 ?_).mpr sidon⟩
  rintro _ ⟨i,rfl⟩
  exact integral i

#print axioms sidon_width
#print axioms sidon_digit_pair
#print axioms sidon_alphabet
#print axioms bh_gap_iff
#print axioms sidon_gap
end
end Crease.Transfer
