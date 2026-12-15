import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.List
import Mathlib.Data.Finset.Card

/-!
Native readout experiment for clean NCT circuits. A configuration consists
of the data/scratch state and one *separate* target bit. In preparation
every instruction addresses only the former. Readout instructions write
only the latter. The exact same preparation list is reversed for cleanup.
-/
namespace Crease.Law.Gate
noncomputable section
open Finset
variable {W A : Type}

/-- Zero, one or two distinct positive controls. -/
inductive Ctrl (W : Type) where
  | top
  | test (u : W)
  | pair (u v : W) (distinct : u ≠ v)

/-- No control may refer to its own target. -/
def Ctrl.away (w : W) : Ctrl W → Prop
  | .top => True
  | .test i => w ≠ i
  | .pair i j _ => w ≠ i ∧ w ≠ j

def Ctrl.eval (x : W → Bool) : Ctrl W → Bool
  | .top => true
  | .test i => x i
  | .pair i j _ => x i && x j

structure Pulse (W : Type) where
  wire : W
  ctrl : Ctrl W
  valid : ctrl.away wire

def step [DecidableEq W] (a : Pulse W) (x : W → Bool) : W → Bool :=
  fun i => if i = a.wire then x i ^^ a.ctrl.eval x else x i

variable [DecidableEq W]

theorem step_away (a : Pulse W) (x : W → Bool) {i : W} (h : a.wire ≠ i) :
    step a x i = x i := by simp [step, Ne.symm h]

theorem step_control (a : Pulse W) (x : W → Bool) :
    a.ctrl.eval (step a x) = a.ctrl.eval x := by
  have h := a.valid
  cases c : a.ctrl with
  | top => rfl
  | test i =>
    rw [c] at h
    exact step_away a x h
  | pair i j diff =>
    rw [c] at h
    change a.wire ≠ i ∧ a.wire ≠ j at h
    simp only [Ctrl.eval, step_away a x h.1, step_away a x h.2]

theorem step_involutive (a : Pulse W) (x : W → Bool) : step a (step a x) = x := by
  funext i
  by_cases h : i = a.wire
  · subst i
    simp only [step, ite_true, ↓reduceIte]
    rw [step_control]
    cases x a.wire <;> cases a.ctrl.eval x <;> rfl
  · rw [step_away a _ (Ne.symm h), step_away a _ (Ne.symm h)]

def run : List (Pulse W) → (W → Bool) → (W → Bool)
  | [], x => x
  | a :: p, x => run p (step a x)

theorem run_append (p q : List (Pulse W)) (x : W → Bool) :
    run (p ++ q) x = run q (run p x) := by
  induction p generalizing x with
  | nil => rfl
  | cons a p ih => exact ih (step a x)

theorem undo (p : List (Pulse W)) (x : W → Bool) : run p.reverse (run p x) = x := by
  induction p generalizing x with
  | nil => rfl
  | cons a p ih =>
    rw [List.reverse_cons, run_append]
    change step a (run p.reverse (run p (step a x))) = x
    rw [ih, step_involutive]

def toggles (x : W → Bool) : List (Ctrl W) → Bool → Bool
  | [], z => z
  | g :: t, z => toggles x t (z ^^ g.eval x)

omit [DecidableEq W] in
theorem toggles_append (x : W → Bool) (p q : List (Ctrl W)) (z : Bool) :
    toggles x (p ++ q) z = toggles x q (toggles x p z) := by
  induction p generalizing z with
  | nil => rfl
  | cons a p ih => exact ih (z ^^ a.eval x)

omit [DecidableEq W] in
theorem toggles_xor (x : W → Bool) (q : List (Ctrl W)) (z : Bool) :
    toggles x q z = (z ^^ toggles x q false) := by
  induction q generalizing z with
  | nil => simp [toggles]
  | cons a q ih =>
    rw [toggles, toggles, ih (z ^^ a.eval x), ih (false ^^ a.eval x)]
    simp [Bool.xor_assoc]

omit [DecidableEq W] in
/-- Omitting one instruction changes a bit iff that gate would have fired.
The result includes repeated and canceling instructions. -/
theorem toggles_missing (x : W → Bool) (l r : List (Ctrl W)) (g : Ctrl W) (z : Bool) :
    toggles x (l ++ g :: r) z ≠ toggles x (l ++ r) z ↔ g.eval x = true := by
  rw [toggles_append, toggles_append, toggles,
    toggles_xor x r (_ ^^ _), toggles_xor x r (toggles x l z)]
  cases toggles x l z <;> cases g.eval x <;> simp

structure Circuit (W : Type) where
  prep : List (Pulse W)
  readout : List (Ctrl W)

def Circuit.cost (g : Circuit W) : ℕ :=
  g.prep.length + g.readout.length + g.prep.reverse.length

def execute (p : List (Pulse W)) (q : List (Ctrl W)) (x : W → Bool) (z : Bool) :
    (W → Bool) × Bool :=
  (run p.reverse (run p x), toggles (run p x) q z)

def table (g : Circuit W) (init : A → W → Bool) (a : A) : Bool :=
  toggles (run g.prep (init a)) g.readout false

theorem native (g : Circuit W) (init : A → W → Bool) (a : A) (z : Bool) :
    execute g.prep g.readout (init a) z = (init a, z ^^ table g init a) := by
  simp only [execute, undo, table]
  rw [toggles_xor _ _ z]

variable [Fintype A]

def weight (f : A → Bool) : ℕ := (univ.filter (fun i => f i = true)).card

def Capped (g : Circuit W) (init : A → W → Bool) (B : ℕ) : Prop :=
  ∀ l r h, g.readout = l ++ h :: r → ∀ z : Bool,
    (univ.filter fun a : A => (execute g.prep g.readout (init a) z).2 ≠
      (execute g.prep (l ++ r) (init a) z).2).card ≤ B

theorem omission_iff (g : Circuit W) (init : A → W → Bool) (B : ℕ) :
    Capped g init B ↔
      ∀ h ∈ g.readout, weight (fun a => h.eval (run g.prep (init a))) ≤ B := by
  constructor
  · intro hc h mem
    obtain ⟨l,r,split⟩ := List.mem_iff_append.mp mem
    have enough := hc l r h split false
    simpa only [weight, split, execute, toggles_missing] using enough
  · intro cap l r h split z
    have enough := cap h (List.mem_iff_append.mpr ⟨l,r,split⟩)
    simpa only [weight, split, execute, toggles_missing] using enough

omit [DecidableEq W] in
theorem readout_bound (x : A → W → Bool) (q : List (Ctrl W)) (B : ℕ)
    (cap : ∀ h ∈ q, weight (fun a => h.eval (x a)) ≤ B) :
    weight (fun a => toggles (x a) q false) ≤ q.length * B := by
  classical
  induction q with
  | nil => simp [weight, toggles]
  | cons h q ih =>
    have old := ih (fun g mem => cap g (List.mem_cons_of_mem h mem))
    have new := cap h List.mem_cons_self
    let s := univ.filter (fun a => toggles (x a) q false = true)
    let t := univ.filter (fun a => h.eval (x a) = true)
    rw [List.length_cons, Nat.succ_mul]
    refine le_trans (b := (s ∪ t).card) (card_le_card ?_)
      (le_trans (card_union_le s t) (Nat.add_le_add old new))
    intro a ha
    have e := (mem_filter.mp ha).2
    simp only [toggles, Bool.false_xor] at e
    rw [toggles_xor] at e
    simp only [s,t,mem_union,mem_filter,mem_univ,true_and]
    cases xh : h.eval (x a) <;> cases xt : toggles (x a) q false <;> simp [xh,xt] at e ⊢

theorem capped_weight (g : Circuit W) (init : A → W → Bool) (B : ℕ)
    (cap : Capped g init B) : weight (table g init) ≤ g.readout.length * B :=
  readout_bound _ _ _ ((omission_iff _ _ _).mp cap)

#print axioms native
#print axioms omission_iff
#print axioms capped_weight

end
end Crease.Law.Gate
