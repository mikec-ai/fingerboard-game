import Full
import Blocks

/-!
A relaxation of the two-color rule for some-layer simple folds.

Color i is assigned to the open panel (i,i+1) in *material* order.
The color changes precisely at the new bends. True panels reflect,
false panels stay fixed. At a switch either rule sends the common
vertex to the hinge. A single world sense governs the whole turn.
We intentionally omit accessibility, collision, exterior, and stack
conditions. Even this larger class of traces obeys the cost bound.

The comparison between this model and the physical definition is a
written argument. Lean makes no assertions about continuous motion.
-/
namespace Crease.Colors

open Reset

structure Move where
  h : Int
  color : Int → Bool
  sense : Bool

def toggle (t : Move) (x : Int) := t.color (x-1) != t.color x

def paint (t : Move) : Memory := fun x =>
  if toggle t x then some (t.color x == t.sense) else none

-- pos x follows its right panel. Both choices agree at a color change.
def applyMove (f : Frame) (t : Move) : Frame :=
  ⟨fun x => if t.color x then 2*t.h-f.pos x else f.pos x,
   overlay (paint t) f.ink⟩

def Fresh (f : Frame) (t : Move) :=
  ∀ x, toggle t x → f.pos x = t.h ∧ f.ink x = none

def Parity (f : Frame) := ∀ x, (f.pos x) % 2 = x % 2

theorem keep_parity {f : Frame} (par : Parity f) (t : Move) : Parity (applyMove f t) := by
  intro x
  have := par x
  simp only [applyMove]
  split <;> omega

-- Charge a panel when a change into its color writes the desired sign.
-- Blank requests give zero charge on both sides.
def credit (g : Memory) (t : Move) (x : Int) : Nat :=
  if g t.h = some (t.color x == t.sense) then 1 else 0

variable {f : Frame} {g : Memory} {t : Move}

theorem local_balance (par : Parity f) (ag : Aligned g) (ok : Fresh f t) (x : Int) :
    (if good g (paint t) x then 1 else 0) + credit g t (x-1) =
    (if bad g (paint t) x then 1 else 0) + credit g t x := by
  by_cases same : t.color (x-1) = t.color x
  · cases eq : g x <;> simp [good, bad, credit, paint, toggle, same, eq]
  · have fresh := ok x (by simp [toggle, same])
    have req := ag x t.h (by have := par x; omega)
    have e : t.color (x-1) = !t.color x := by
      cases h₁ : t.color (x-1) <;> cases h₂ : t.color x <;> simp_all
    have p : paint t x = some (t.color x == t.sense) := by simp [paint, toggle, same]
    simp only [good, bad, credit, p, req, e]
    cases val : g t.h with
    | none => simp
    | some b =>
      cases h : t.color x <;> cases hs : t.sense <;> cases b <;> rfl

theorem balance (par : Parity f) (ag : Aligned g) (ok : Fresh f t) (n : Nat) :
    (sites n).countP (good g (paint t)) + credit g t 0 =
    (sites n).countP (bad g (paint t)) + credit g t n := by
  induction n with
  | zero => simp [sites]
  | succ n ih =>
    have h := local_balance par ag ok ((n : Int)+1)
    rw [Int.add_sub_cancel] at h
    unfold sites at *
    rw [List.range_succ, List.map_append, List.countP_append, List.countP_append]
    simp only [List.map_singleton, List.countP_cons, List.countP_nil,
      Nat.zero_add, Int.natCast_succ]
    omega

theorem scored_turn {i : Nat} {n : Nat} (par : Parity f) (ag : Aligned g)
    (ok : Fresh f t) (ld : Load (sites n) f.pos (2^i)) :
    (sites n).countP (good g (paint t)) + (sites n).countP (bad g (paint t)) ≤ 2^i ∧
    (sites n).countP (good g (paint t)) ≤ (sites n).countP (bad g (paint t)) + 1 := by
  constructor
  · rw [split_score]
    apply Nat.le_trans _ (ld t.h)
    apply inject_count id (fun _ _ h => h) (sites_unique n)
    intro x hx hit
    refine ⟨hx, decide_eq_true ?_⟩
    exact (ok x (by unfold paint at hit; split at hit <;> simp_all)).1
  · have h := balance par ag ok n
    have le : credit g t n ≤ 1 := by unfold credit; split <;> omega
    omega

-- Because a turn touches only fresh joints, the new correct and
-- incorrect writes are disjoint additions to the phase's existing ink.
theorem fresh_counts (g : Memory) (ok : Fresh f t) (xs : List Int)
    (test : Memory → Memory → Int → Bool)
    (empty : ∀ u x, u x = none → test g u x = false)
    (localTest : ∀ u v x, u x = v x → test g u x = test g v x) :
    xs.countP (test g (applyMove f t).ink) =
      xs.countP (test g f.ink) + xs.countP (test g (paint t)) := by
  apply partition
  · intro x
    by_cases h : toggle t x
    · have e : (applyMove f t).ink x = paint t x := by
        simp [applyMove, overlay, paint, h, Option.or]
      rw [localTest _ _ _ e, empty _ _ (ok x h).2, Bool.false_or]
    · have e : paint t x = none := by simp [paint, h]
      have eq : (applyMove f t).ink x = f.ink x := by simp [applyMove, overlay, e, Option.or]
      rw [localTest _ _ _ eq, empty _ _ e, Bool.or_false]
  · intro x h
    by_cases hit : toggle t x
    · rw [empty _ _ (ok x hit).2] at h; contradiction
    · rw [empty _ _ (by simp [paint, hit])]; simp

def Invariant (n : Nat) (g : Memory) (f : Frame) (k : Nat) :=
  Parity f ∧ Load (sites n) f.pos (2^k) ∧
    Blocks.Writes k ((sites n).countP (good g f.ink)) ((sites n).countP (bad g f.ink))

theorem start (n : Nat) (g : Memory) : Invariant n g flat 0 := by
  refine ⟨fun _ => rfl, one_site (sites_unique n), ?_⟩
  rw [List.countP_eq_zero.mpr (by
      intro x _; simp [good, flat]; cases g x <;> simp),
      List.countP_eq_zero.mpr (by intro x _; simp [bad, flat])]
  exact .zero

theorem next {n k : Nat} (ag : Aligned g) (inv : Invariant n g f k) (ok : Fresh f t) :
    Invariant n g (applyMove f t) (k+1) := by
  obtain ⟨par, ld, written⟩ := inv
  have ⟨cap, bal⟩ := scored_turn par ag ok ld
  refine ⟨keep_parity par t, ?_, ?_⟩
  · rw [Nat.pow_succ']
    apply load_step t.h ld
    intro x; simp only [applyMove]; split <;> simp
  · have ga := fresh_counts g ok (sites n) good
      (by intro u x eq; simp [good, eq]; cases g x <;> simp)
      (by intro u v x eq; simp [good, eq])
    have gb := fresh_counts g ok (sites n) bad
      (by intro u x eq; simp [bad, eq])
      (by intro u v x eq; simp [bad, eq])
    rw [ga, gb]
    exact .step written cap bal

#print axioms keep_parity
#print axioms local_balance
#print axioms balance
#print axioms scored_turn
#print axioms fresh_counts
#print axioms next

end Crease.Colors
