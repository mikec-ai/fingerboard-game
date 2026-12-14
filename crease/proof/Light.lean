import Std

/-!
# Short turns before a scale change

The geometry is factored into two local tests per hinge. Each depends on
the moving boundary only. A separate room inequality refers to the other
boundary. We assume monotonicity of the budget under restriction for the
general recurrence and instantiate it for signed unequal strips in Ordinal.lean.

A plan uses *at most* its budget. Equivalence for every budget covers
optima, including nonexistence. All widths in the recurrence count panels.
-/
namespace Crease.Light

structure Tests where
  left : Nat → Nat → Prop
  right : Nat → Nat → Prop

def L (t : Tests) (x h : Nat) := x < h ∧ t.left x h
def R (t : Tests) (y h : Nat) := h < y ∧ t.right y h

inductive Plan (t : Tests) : Nat → Nat → Nat → Prop where
  | done (base : y ≤ x+1) : Plan t x y k
  | left (turn : L t x h) (room : 2*h ≤ x+y)
      (rest : Plan t h y k) : Plan t x y (k+1)
  | right (turn : R t y h) (room : x+y ≤ 2*h)
      (rest : Plan t x h k) : Plan t x y (k+1)

def Restricts (t : Tests) (n : Nat) :=
  ∀ {x y u v k}, Plan t x y k → y ≤ n → x ≤ u → u ≤ v → v ≤ y → Plan t u v k

-- A heavy centre may be used for a short turn. Classification belongs
-- to the centre, regardless of the length actually requested.
def Heavy (t : Tests) (b h : Nat) :=
  (∃ x, L t x h ∧ x+b < h) ∨ (∃ y, R t y h ∧ h+b < y)

def JumpL (t : Tests) (b x h : Nat) :=
  (L t x h ∧ ¬ Heavy t b h) ∧ ∀ q, L t x q ∧ ¬ Heavy t b q → q ≤ h

def JumpR (t : Tests) (b y h : Nat) :=
  (R t y h ∧ ¬ Heavy t b h) ∧ ∀ q, R t y q ∧ ¬ Heavy t b q → h ≤ q

section
variable {t : Tests} {b x y h k n : Nat}

private theorem shortL (turn : L t x h) (light : ¬ Heavy t b h) : h ≤ x+b :=
  Nat.le_of_not_lt fun deep => light (Or.inl ⟨x, turn, deep⟩)

private theorem shortR (turn : R t y h) (light : ¬ Heavy t b h) : y ≤ h+b :=
  Nat.le_of_not_lt fun deep => light (Or.inr ⟨y, turn, deep⟩)

-- A wide starting interval can take the deepest light jump regardless
-- of the opposite boundary. Restriction supplies the new continuation.
private theorem deepestL (mono : Restricts t n) (yn : y ≤ n) (wide : x+2*b ≤ y)
    (turn : L t x h) (light : ¬ Heavy t b h) (rest : Plan t h y k) :
    ∃ q, JumpL t b x q ∧ Plan t q y k := by
  classical
  let edges := (List.range (x+b+1)).filter fun i => decide (L t x i ∧ ¬ Heavy t b i)
  have mem (i) : i ∈ edges ↔ L t x i ∧ ¬ Heavy t b i := by
    simp only [edges, List.mem_filter, List.mem_range, Nat.lt_succ_iff, decide_eq_true_eq]
    exact ⟨And.right, fun e => ⟨shortL e.1 e.2, e⟩⟩
  have here := (mem h).mpr ⟨turn, light⟩
  cases e : edges.max? with
  | none =>
    rw [List.max?_eq_none_iff.mp e] at here
    contradiction
  | some q =>
    obtain ⟨inList, last⟩ := List.max?_eq_some_iff'.mp e
    have qe := (mem q).mp inList
    have := shortL qe.1 qe.2
    exact ⟨q, ⟨qe, fun i hi => last i ((mem i).mpr hi)⟩,
      mono rest yn (last h here) (by omega) (Nat.le_refl _)⟩

private theorem deepestR (mono : Restricts t n) (yn : y ≤ n) (wide : x+2*b ≤ y)
    (turn : R t y h) (light : ¬ Heavy t b h) (rest : Plan t x h k) :
    ∃ q, JumpR t b y q ∧ Plan t x q k := by
  classical
  let edges := (List.range y).filter fun i => decide (R t y i ∧ ¬ Heavy t b i)
  have mem (i) : i ∈ edges ↔ R t y i ∧ ¬ Heavy t b i := by
    simp only [edges, List.mem_filter, List.mem_range, decide_eq_true_eq]
    exact ⟨And.right, fun e => ⟨e.1.1, e⟩⟩
  have here := (mem h).mpr ⟨turn, light⟩
  cases e : edges.min? with
  | none =>
    rw [List.min?_eq_none_iff.mp e] at here
    contradiction
  | some q =>
    obtain ⟨inList, first⟩ := List.min?_eq_some_iff'.mp e
    have qe := (mem q).mp inList
    have := shortR qe.1 qe.2
    exact ⟨q, ⟨qe, fun i hi => first i ((mem i).mpr hi)⟩,
      mono rest (Nat.le_trans (Nat.le_of_lt turn.1) yn) (Nat.le_refl _) (by omega) (first h here)⟩

end

-- First possibility: a prefix entirely on one end through the first
-- heavy turn. Its child can be narrow or wide.
inductive ToLeft (t : Tests) (b : Nat) : Nat → Nat → Nat → Prop where
  | heavy (wide : x+2*b ≤ y) (turn : L t x h) (big : Heavy t b h)
      (room : 2*h ≤ x+y) (rest : Plan t h y k) : ToLeft t b x y (k+1)
  | jump (wide : x+2*b ≤ y) (step : JumpL t b x h)
      (next : ToLeft t b h y k) : ToLeft t b x y (k+1)

inductive ToRight (t : Tests) (b : Nat) : Nat → Nat → Nat → Prop where
  | heavy (wide : x+2*b ≤ y) (turn : R t y h) (big : Heavy t b h)
      (room : x+y ≤ 2*h) (rest : Plan t x h k) : ToRight t b x y (k+1)
  | jump (wide : x+2*b ≤ y) (step : JumpR t b y h)
      (next : ToRight t b x h k) : ToRight t b x y (k+1)

-- Second possibility: left jumps, then right jumps, stopping at the
-- first width in [b,2b). Either run may be empty.
inductive Rights (t : Tests) (b : Nat) : Nat → Nat → Nat → Prop where
  | stop (lower : x+b ≤ y) (below : y < x+2*b)
      (rest : Plan t x y k) : Rights t b x y k
  | jump (wide : x+2*b ≤ y) (step : JumpR t b y h)
      (next : Rights t b x h k) : Rights t b x y (k+1)

inductive Crossing (t : Tests) (b : Nat) : Nat → Nat → Nat → Prop where
  | suffix (finish : Rights t b x y k) : Crossing t b x y k
  | jump (wide : x+2*b ≤ y) (step : JumpL t b x h)
      (next : Crossing t b h y k) : Crossing t b x y (k+1)

def Normal (t : Tests) (b x y k : Nat) :=
  ToLeft t b x y k ∨ ToRight t b x y k ∨ Crossing t b x y k

variable {t : Tests} {b x y h k n : Nat}

private theorem runL (wide : x+2*b ≤ y) (step : JumpL t b x h) (rest : Plan t h y k) :
    Plan t x y (k+1) := by
  have := shortL step.1.1 step.1.2
  exact .left step.1.1 (by omega) rest

private theorem runR (wide : x+2*b ≤ y) (step : JumpR t b y h) (rest : Plan t x h k) :
    Plan t x y (k+1) := by
  have := shortR step.1.1 step.1.2
  exact .right step.1.1 (by omega) rest

private theorem Rights.plan (path : Rights t b x y k) : Plan t x y k := by
  induction path with
  | stop _ _ rest => exact rest
  | jump wide step _ ih => exact runR wide step ih

theorem Normal.plan (normal : Normal t b x y k) : Plan t x y k := by
  rcases normal with path | path | path
  · induction path with
    | heavy _ turn _ room rest => exact .left turn room rest
    | jump wide step _ ih => exact runL wide step ih
  · induction path with
    | heavy _ turn _ room rest => exact .right turn room rest
    | jump wide step _ ih => exact runR wide step ih
  · induction path with
    | suffix finish => exact finish.plan
    | jump wide step _ ih => exact runL wide step ih

-- An opposite jump delayed past the first heavy turn still fits:
-- its length is at most b and the heavy turn left at least b panels.
theorem delay_right (step : JumpR t b y h) (path : ToLeft t b x h k) :
    ToLeft t b x y (k+1) := by
  have hy := step.1.1.1
  have short := shortR step.1.1 step.1.2
  induction path generalizing y with
  | heavy wide turn big room rest =>
    exact .heavy (by omega) turn big (by omega) (.right step.1.1 (by omega) rest)
  | jump wide jump _ ih =>
    exact .jump (by omega) jump (ih step hy short)

theorem delay_left (step : JumpL t b x h) (path : ToRight t b h y k) :
    ToRight t b x y (k+1) := by
  have xh := step.1.1.1
  have short := shortL step.1.1 step.1.2
  induction path generalizing x with
  | heavy wide turn big room rest =>
    exact .heavy (by omega) turn big (by omega) (.left step.1.1 (by omega) rest)
  | jump wide jump _ ih =>
    exact .jump (by omega) jump (ih step xh short)

-- Moving a right jump after all left jumps may make an earlier left
-- jump the first threshold crossing. In that case the delayed jump
-- belongs to the unrestricted suffix and still has room.
theorem delay_crossing (step : JumpR t b y h) (path : Crossing t b x h k) :
    Crossing t b x y (k+1) := by
  induction path generalizing y with
  | @suffix x h k finish =>
    refine .suffix ?_
    by_cases wide : x+2*b ≤ y
    · exact .jump wide step finish
    · have lower : x+b ≤ h := by
        cases finish <;> omega
      have := step.1.1.1
      have := shortR step.1.1 step.1.2
      exact .stop (by omega) (by omega) (.right step.1.1 (by omega) finish.plan)
  | jump wide jump _ ih =>
    have := step.1.1.1
    exact .jump (by omega) jump (ih step)

-- Induct from a wide source. Its light child has width at least b.
-- Label a heavy terminal by its actual centre, even for a short turn.
private theorem normalize (mono : Restricts t n) (yn : y ≤ n) (positive : 0 < b) (lower : x+b ≤ y)
    (plan : Plan t x y k) : Normal t b x y k := by
  induction k generalizing x y with
  | zero =>
    refine Or.inr (Or.inr (.suffix (.stop lower ?_ plan)))
    cases plan
    omega
  | succ k ih =>
    by_cases wide : x+2*b ≤ y
    · cases plan with
      | done base => omega
      | @left _ h _ _ turn room rest =>
        by_cases big : Heavy t b h
        · exact Or.inl (.heavy wide turn big room rest)
        obtain ⟨q, step, child⟩ := deepestL mono yn wide turn big rest
        have := shortL step.1.1 step.1.2
        have := step.1.1.1
        rcases ih (by omega) (by omega) child with path | path | path
        · exact Or.inl (.jump wide step path)
        · exact Or.inr (Or.inl (delay_left step path))
        · exact Or.inr (Or.inr (.jump wide step path))
      | @right _ h _ _ turn room rest =>
        by_cases big : Heavy t b h
        · exact Or.inr (Or.inl (.heavy wide turn big room rest))
        obtain ⟨q, step, child⟩ := deepestR mono yn wide turn big rest
        have := shortR step.1.1 step.1.2
        have := step.1.1.1
        rcases ih (by omega) (by omega) child with path | path | path
        · exact Or.inl (delay_right step path)
        · exact Or.inr (Or.inl (.jump wide step path))
        · exact Or.inr (Or.inr (delay_crossing step path))
    · exact Or.inr (Or.inr (.suffix (.stop lower (by omega) plan)))

theorem normalization (mono : Restricts t n) (yn : y ≤ n) (positive : 0 < b) (wide : x+2*b ≤ y) :
    Plan t x y k ↔ Normal t b x y k :=
  ⟨normalize mono yn positive (by omega), Normal.plan⟩

#print axioms delay_right
#print axioms delay_left
#print axioms delay_crossing
#print axioms normalization
end Crease.Light
