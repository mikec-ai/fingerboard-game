import FiniteParity

/-!
# Exact small controls and an obstruction at every even size

The finite examples below use fixed world coordinates. All three
finite successes would touch forbidden exterior material on the line.
-/

namespace Crease.Finite
open Reset

def mtn (h : Int) : Turn := ⟨h, true, true⟩
def uniform : Memory := target (some true) (some true)

private theorem twin_inside {n : Nat} {t : Turn} {ts : List Turn}
    (ok : Allowed n (t::ts)) {x : Int} (hit : (phase (t::ts)).ink x ≠ none) :
    1 ≤ twin t.h x ∧ twin t.h x ≤ (n:Int) := by
  apply ok
  by_cases eq : x = t.h
  · rwa [show twin t.h x = x by unfold twin; omega]
  · rw [(paired t ts).2 x eq]
    cases e : (phase (t::ts)).ink x <;> simp [e] at hit ⊢

/-- Hitting both boundary marks in one legal phase forces its first
hinge to bisect the interval, independently of all remaining turns. -/
theorem first_center {n : Nat} {t : Turn} {ts : List Turn}
    (ok : Allowed n (t::ts)) (l : (phase (t::ts)).ink 1 ≠ none)
    (r : (phase (t::ts)).ink n ≠ none) :
    2*t.h = (n:Int)+1 := by
  have lo := (twin_inside ok r).1
  have hi := (twin_inside ok l).2
  unfold twin at *
  omega

theorem even_failure {n : Nat} {ts : List Turn}
    (positive : 0 < n) (even : n % 2 = 0) (ok : Allowed n ts)
    (all : ∀ i : Int, 1 ≤ i → i ≤ (n:Int) → (phase ts).ink i ≠ none) : False := by
  have l := all 1 (by decide) (by omega)
  cases ts with
  | nil => exact l rfl
  | cons t ts =>
    have eq := first_center ok l (all n (by omega) (by omega))
    omega

theorem two_site_separator :
    Matches 2 uniform (run 2 [[mtn 1, mtn 2]] blank) ∧
    ∀ ts, Allowed 2 ts → (phase ts).ink 1 = none ∨ (phase ts).ink 2 = none := by
  constructor
  · intro x lo hi s req
    have eq : s = true := by simpa [uniform, target, eq_comm] using req
    subst s
    have : x = 1 ∨ x = 2 := by omega
    rcases this with rfl|rfl <;> decide
  · intro ts ok
    by_cases hit : (phase ts).ink 1 = none
    · exact .inl hit
    cases ts with
    | nil => exact (hit rfl).elim
    | cons t ts =>
      right
      apply Classical.byContradiction; intro ne
      have := first_center ok hit ne
      omega

theorem fifteen_site_separator :
    (runPhase 15 [mtn 10, mtn 16]).ink 4 = some false ∧
    ∀ t ts, t.h = 10 → Allowed 15 (t::ts) → (phase (t::ts)).ink 4 = none := by
  constructor
  · decide
  · intro t ts eq ok
    apply Classical.byContradiction; intro hit
    have := (twin_inside ok hit).2
    unfold twin at this
    omega

/-- All phases together can remove at most 2^(c−1) errors for c>0.
The doubled formulation includes the zero-turn base without a split. -/
theorem absolute_capacity {l r c : Nat} (ph : Blocks.Run l r c) :
    2*l ≤ 2*r + 2^c := by
  induction ph with
  | empty => omega
  | @next l m r k c p _ ih =>
    have paid := p.paid
    have cap := p.capacity
    have pow : 2^k = 2^(k-1)*2 := by
      rw [← Nat.pow_succ, show (k-1).succ=k by omega]
    cases c with
    | zero => simp at *; omega
    | succ c =>
      have a := Nat.pow_le_pow_right (n:=2) (by decide) (show k ≤ k+c by omega)
      have b := Nat.pow_le_pow_right (n:=2) (by decide) (show c+1 ≤ k+c by omega)
      rw [← Nat.add_assoc, Nat.pow_succ]
      omega

theorem finite_capacity {n : Nat} {p : Program} {a b : Bool}
    (done : Matches n (target (some a) (some b)) (run n p blank)) :
    2*n ≤ 2^cost p := by
  obtain ⟨ok, price, marks⟩ := simulation n p
  have finish : Matches n (target (some a) (some b)) (Colors.execute (schedule p) blank) := by
    intro i lo hi val req
    rw [marks blank i lo hi]
    exact done i lo hi val req
  simpa [price] using absolute_capacity (Colors.completed ok finish)

def shortcut : Program := [[mtn 2, mtn 4, mtn 5], [mtn 3]]
def singles : Program := [[mtn 1], [mtn 2], [mtn 3], [mtn 4], [mtn 5]]

private theorem single_legal {n : Nat} {h : Int} (lo : 1 ≤ h) (hi : h ≤ (n:Int)) :
    Allowed n [mtn h] := by
  intro x hits
  simp [phase, turn, flat, mtn, crosses] at hits
  omega

theorem five_finite (a b : Bool) :
    Matches 5 (target (some a) (some b)) (run 5 (convert a b shortcut) blank) ∧
    cost (convert a b shortcut) = 4 ∧
    ∀ p, Matches 5 (target (some a) (some b)) (run 5 p blank) → 4 ≤ cost p := by
  refine ⟨(finite_targets a b 5 shortcut).mpr ?_, convert_cost a b shortcut, ?_⟩
  · intro x lo hi s req
    have eq : s = true := by simpa [target, eq_comm] using req
    subst s
    have : x=1 ∨ x=2 ∨ x=3 ∨ x=4 ∨ x=5 := by omega
    rcases this with rfl|rfl|rfl|rfl|rfl <;> decide
  · intro p h
    have := finite_capacity h
    apply Classical.byContradiction; intro low
    have := Nat.pow_le_pow_right (n:=2) (by decide) (show cost p ≤ 3 by omega)
    omega

theorem five_strict (a b : Bool) :
    Legal 5 (convert a b singles) ∧
    Matches 5 (target (some a) (some b)) (play (convert a b singles) blank) ∧
    cost (convert a b singles) = 5 ∧
    ∀ p, Legal 5 p → Matches 5 (target (some a) (some b)) (play p blank) → 5 ≤ cost p := by
  refine ⟨legal_convert a b ?_, (infinite_targets a b 5 singles).mpr ?_, convert_cost a b singles, ?_⟩
  · intro ts h
    simp [singles] at h
    rcases h with rfl|rfl|rfl|rfl|rfl <;> exact single_legal (by decide) (by decide)
  · intro x lo hi s req
    have eq : s = true := by simpa [target, eq_comm] using req
    subst s
    have : x=1 ∨ x=2 ∨ x=3 ∨ x=4 ∨ x=5 := by omega
    rcases this with rfl|rfl|rfl|rfl|rfl <;> decide
  · intro p ok h
    have := fractional (m:=2) (r:=2) ok (by decide) (by decide) h
    change 18 ≤ cost p * 4 at this
    omega

#print axioms first_center
#print axioms even_failure
#print axioms two_site_separator
#print axioms fifteen_site_separator
#print axioms finite_capacity
#print axioms five_finite
#print axioms five_strict

end Crease.Finite
