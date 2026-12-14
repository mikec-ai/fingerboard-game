import Bridge

/-!
# Lower bounds on the number of turns for fully signed unit strips

All statements are proved for the upstream reduced object `History` and then
restated for the layered coordinate model `Folds` through `Layered.bridge`.

A unit strip on `[l,r]` is one where every interior integer point is a mark
(`AllMarked`). It has `r-l` panels and `r-l-1` marks.
-/

namespace Crease.Bounds
open Crease.Mixed Crease.Layered

variable {m s : Nat → Bool} {l r : Nat} {moves : Moves}

/-- Every interior integer point of `(l,r)` is a mark: unit panels. -/
def AllMarked (m : Nat → Bool) (l r : Nat) : Prop := ∀ i, l < i → i < r → m i = true

private theorem sub_marked (unit : AllMarked m l r) {a b : Nat} (la : l ≤ a) (br : b ≤ r) :
    AllMarked m a b := fun i ai ib => unit i (by omega) (by omega)

private theorem short_of_empty (unit : AllMarked m l r) (empty : ¬ Has m l r) : r ≤ l+1 :=
  Nat.le_of_not_lt fun big => empty ⟨l+1, by omega, by omega, unit (l+1) (by omega) (by omega)⟩

/-! ## Halving -/

/-- **Halving bound.** A program of `k` turns on `N = r-l` unit panels has
`N ≤ 2^k`, i.e. `k ≥ ⌈log₂ N⌉`: a turn keeps at least half of the panels. -/
theorem halving (unit : AllMarked m l r) (run : History m s l r moves) :
    r - l ≤ 2 ^ moves.length := by
  induction run with
  | done empty =>
    have := short_of_empty unit empty
    simp
    omega
  | @turn l r h left tail valid legal _ ih =>
    have lh := valid.1.1
    have hr := valid.1.2.1
    have sub : AllMarked m (if left then h else l) (if left then r else h) := by
      apply sub_marked unit <;> cases left <;> simp <;> omega
    have := ih sub
    simp only [List.length_cons, Nat.pow_succ]
    cases left <;> simp at legal this ⊢ <;> omega

/-! ## When is one turn per mark unavoidable? -/

/-- Folding one end panel at a time always works on a unit strip. -/
theorem peel (unit : AllMarked m l r) :
    ∃ moves, History m s l r moves ∧ moves.length = r - l - 1 := by
  generalize size : r - l - 1 = n
  induction n generalizing l with
  | zero =>
    refine ⟨[], .done ?_, rfl⟩
    rintro ⟨i, li, ir, _⟩
    omega
  | succ n ih =>
    obtain ⟨tail, run, len⟩ := ih (l:=l+1) (sub_marked unit (by omega) (Nat.le_refl _)) (by omega)
    have valid : Valid m s l r (l+1) :=
      ⟨⟨by omega, by omega, unit _ (by omega) (by omega), fun x y lx xh _ _ => by omega⟩,
        fun x y lx xh _ _ => by omega⟩
    exact ⟨(l+1, true) :: tail, .turn valid (show 2*(l+1) ≤ l+r by omega) run, by simp [len]⟩

/-- Peel end panels from the left until the left end reaches `a`. -/
private theorem peel_to {a : Nat} {tail : Moves} (unit : AllMarked m l r)
    (rest : History m s a r tail) (la : l ≤ a) (ar : a < r) :
    ∃ moves, History m s l r moves ∧ moves.length = tail.length + (a - l) := by
  generalize size : a - l = d
  induction d generalizing l with
  | zero =>
    obtain rfl : l = a := by omega
    exact ⟨tail, rest, rfl⟩
  | succ d ih =>
    obtain ⟨steps, run, len⟩ := ih (l:=l+1) (sub_marked unit (by omega) (Nat.le_refl _))
      (by omega) (by omega)
    have valid : Valid m s l r (l+1) :=
      ⟨⟨by omega, by omega, unit _ (by omega) (by omega), fun x y lx xh _ _ => by omega⟩,
        fun x y lx xh _ _ => by omega⟩
    exact ⟨(l+1, true) :: steps, .turn valid (show 2*(l+1) ≤ l+r by omega) run,
      by simp [len]; omega⟩

/-- If signs two apart always agree, every program uses exactly one turn per
mark: each turn can only fold a single end panel. -/
theorem rigid_length (unit : AllMarked m l r)
    (same : ∀ i, l < i → i+2 < r → s i = s (i+2)) (run : History m s l r moves) :
    moves.length = r - l - 1 := by
  induction run with
  | done empty =>
    have := short_of_empty unit empty
    simp
    omega
  | @turn l r h left tail valid legal _ ih =>
    have lh := valid.1.1
    have hr := valid.1.2.1
    cases left
    · simp only [Bool.false_eq_true, if_false] at legal ih
      have edge : h = r-1 := by
        apply Classical.byContradiction
        intro deep
        exact valid.2 (h-1) (h+1) (by omega) (by omega) (by omega) (by omega)
          (unit _ (by omega) (by omega))
          ((same (h-1) (by omega) (by omega)).trans (by rw [show h-1+2 = h+1 by omega]))
      have := ih (sub_marked unit (Nat.le_refl _) (by omega))
        (fun i li ir => same i li (by omega))
      simp only [List.length_cons]
      omega
    · simp only [if_true] at legal ih
      have edge : h = l+1 := by
        apply Classical.byContradiction
        intro deep
        exact valid.2 (h-1) (h+1) (by omega) (by omega) (by omega) (by omega)
          (unit _ (by omega) (by omega))
          ((same (h-1) (by omega) (by omega)).trans (by rw [show h-1+2 = h+1 by omega]))
      have := ih (sub_marked unit (by omega) (Nat.le_refl _))
        (fun i li ir => same i (by omega) ir)
      simp only [List.length_cons]
      omega

/-- If some two marks two apart disagree, one turn can be saved. -/
theorem shortcut (unit : AllMarked m l r) {i : Nat} (li : l < i) (ir : i+2 < r)
    (diff : s i ≠ s (i+2)) :
    ∃ moves, History m s l r moves ∧ moves.length = r - l - 2 := by
  obtain ⟨tail, run, len⟩ := peel (s:=s) (sub_marked unit (show l ≤ i+1 by omega) (Nat.le_refl r))
  have valid : Valid m s (i-1) r (i+1) := by
    refine ⟨⟨by omega, by omega, unit _ (by omega) (by omega), ?_⟩, ?_⟩
    · intro x y lx xh yr sum
      rw [unit x (by omega) (by omega), unit y (by omega) (by omega)]
    · intro x y lx xh yr sum _
      obtain rfl : x = i := by omega
      obtain rfl : y = x+2 := by omega
      exact diff
  have middle : History m s (i-1) r ((i+1, true) :: tail) :=
    .turn valid (show 2*(i+1) ≤ i-1+r by omega) run
  obtain ⟨all, whole, size⟩ := peel_to unit middle (show l ≤ i-1 by omega) (by omega)
  exact ⟨all, whole, by simp [size, len]; omega⟩

/-- **All end folds.** On a fully signed unit strip, every program needs one
turn per mark (`r-l-1` turns) iff signs two positions apart always agree.
(`peel` shows that `r-l-1` turns always suffice.) -/
theorem all_end_folds (unit : AllMarked m l r) :
    (∀ moves, History m s l r moves → r - l - 1 ≤ moves.length) ↔
    (∀ i, l < i → i+2 < r → s i = s (i+2)) := by
  constructor
  · intro least i li ir
    apply Classical.byContradiction
    intro diff
    obtain ⟨moves, run, len⟩ := shortcut unit li ir diff
    have := least moves run
    omega
  · intro same moves run
    exact Nat.le_of_eq (rigid_length unit same run).symm

/-! ## The walk range bound of Study 011 -/

/-- Contribution of mark `j` to the walk on parity class `p`: `+1` for
`s j = true`, `-1` for `false`, nothing if `j` has the other parity. -/
def stepOf (s : Nat → Bool) (p j : Nat) : Int :=
  if j % 2 = p then (if s j then 1 else -1) else 0

/-- Height of the parity-`p` walk after marks `1..i`. -/
def walk (s : Nat → Bool) (p : Nat) : Nat → Int
  | 0 => 0
  | j+1 => walk s p j + stepOf s p (j+1)

/-- The parity-`p` walk over the marks of `(a,b)` has range at most `d`:
all heights reached at `i = a, …, b-1` lie in one window of width `d`. -/
def Within (s : Nat → Bool) (p a b d : Nat) : Prop :=
  ∃ c : Int, ∀ i, a ≤ i → i < b → c ≤ walk s p i ∧ walk s p i ≤ c + d

variable {p a b h : Nat}

private theorem opposite_steps {x y : Nat} (even : x + y = 2*h) (ne : s x ≠ s y) :
    stepOf s p x = - stepOf s p y := by
  have par : x % 2 = y % 2 := by omega
  unfold stepOf
  rw [par]
  split
  · cases sx : s x <;> cases sy : s y <;> simp_all
  · rfl

/-- Left side moves: the discarded arm retraces the survivor's walk. -/
private theorem retrace_left (unit : AllMarked m a b) (valid : Valid m s a b h)
    (dir : 2*h ≤ a+b) : ∀ d i, h - 1 - i = d → a ≤ i → i < h →
    walk s p i = walk s p (2*h-1-i) - stepOf s p h := by
  have ah := valid.1.1
  intro d
  induction d with
  | zero =>
    intro i e ai ih
    obtain rfl : i = h-1 := by omega
    rw [show 2*h-1-(h-1) = (h-1)+1 by omega, walk, show h-1+1 = h by omega]
    omega
  | succ d rec =>
    intro i e ai ih
    have next := rec (i+1) (by omega) (by omega) (by omega)
    have opp := opposite_steps (p:=p) (show (i+1) + (2*h-1-i) = 2*h by omega)
      (valid.2 (i+1) (2*h-1-i) (by omega) (by omega) (by omega) (by omega)
        (unit _ (by omega) (by omega)))
    have up : walk s p (2*h-1-i) = walk s p (2*h-1-(i+1)) + stepOf s p (2*h-1-i) := by
      rw [show 2*h-1-i = (2*h-1-(i+1))+1 by omega, walk]
    rw [walk] at next
    omega

/-- Right side moves: the same statement mirrored. -/
private theorem retrace_right (unit : AllMarked m a b) (valid : Valid m s a b h)
    (dir : a+b ≤ 2*h) : ∀ d i, i - h = d → h ≤ i → i < b →
    walk s p i = walk s p (2*h-1-i) + stepOf s p h := by
  have hb := valid.1.2.1
  have ah := valid.1.1
  intro d
  induction d with
  | zero =>
    intro i e hi ib
    obtain rfl : i = h := by omega
    rw [show 2*i-1-i = i-1 by omega]
    have : walk s p i = walk s p (i-1) + stepOf s p i := by
      conv => lhs; rw [show i = (i-1)+1 by omega, walk]
      rw [show i-1+1 = i by omega]
    omega
  | succ d rec =>
    intro i e hi ib
    have prev := rec (i-1) (by omega) (by omega) (by omega)
    have opp := opposite_steps (p:=p) (show (2*h-i) + i = 2*h by omega)
      (valid.2 (2*h-i) i (by omega) (by omega) ib (by omega)
        (unit _ (by omega) (by omega)))
    have up : walk s p i = walk s p (i-1) + stepOf s p i := by
      conv => lhs; rw [show i = (i-1)+1 by omega, walk]
      rw [show i-1+1 = i by omega]
    have down : walk s p (2*h-1-(i-1)) = walk s p (2*h-1-i) + stepOf s p (2*h-i) := by
      rw [show 2*h-1-(i-1) = (2*h-1-i)+1 by omega, walk]
      rw [show 2*h-1-i+1 = 2*h-i by omega]
    omega

private theorem widen {a' b' d k : Nat} {e : Int} (child : Within s p a' b' d)
    (small : -(k:Int) ≤ e ∧ e ≤ k)
    (map : ∀ i, a ≤ i → i < b → ∃ j, a' ≤ j ∧ j < b' ∧
      (walk s p i = walk s p j ∨ walk s p i = walk s p j + e)) :
    Within s p a b (d + k) := by
  obtain ⟨c, box⟩ := child
  by_cases sign : 0 ≤ e
  · refine ⟨c, fun i ai ib => ?_⟩
    obtain ⟨j, lo, hi, eq⟩ := map i ai ib
    have := box j lo hi
    rw [Int.natCast_add]
    omega
  · refine ⟨c + e, fun i ai ib => ?_⟩
    obtain ⟨j, lo, hi, eq⟩ := map i ai ib
    have := box j lo hi
    rw [Int.natCast_add]
    omega

private theorem step_small (s : Nat → Bool) (p h : Nat) :
    -(((if h % 2 = p then 1 else 0 : Nat)) : Int) ≤ stepOf s p h ∧
    stepOf s p h ≤ ((if h % 2 = p then 1 else 0 : Nat) : Int) := by
  unfold stepOf
  split
  · split <;> simp
  · simp

/-- One reverse turn widens only the hinge's parity class, by at most one. -/
private theorem grow (unit : AllMarked m a b) (valid : Valid m s a b h) {left : Bool}
    (legal : if left then 2*h ≤ a+b else a+b ≤ 2*h) {d : Nat}
    (child : Within s p (if left then h else a) (if left then b else h) d) :
    Within s p a b (d + if h % 2 = p then 1 else 0) := by
  have ah := valid.1.1
  have hb := valid.1.2.1
  cases left
  · simp only [Bool.false_eq_true, if_false] at legal child
    refine widen child (step_small s p h) fun i ai ib => ?_
    by_cases keep : i < h
    · exact ⟨i, ai, keep, Or.inl rfl⟩
    · exact ⟨2*h-1-i, by omega, by omega,
        Or.inr (retrace_right unit valid legal _ i rfl (by omega) ib)⟩
  · simp only [if_true] at legal child
    have small := step_small s p h
    refine widen (e := - stepOf s p h) child ⟨by omega, by omega⟩ fun i ai ib => ?_
    by_cases keep : h ≤ i
    · exact ⟨i, keep, ib, Or.inl rfl⟩
    · refine ⟨2*h-1-i, by omega, by omega, Or.inr ?_⟩
      have := retrace_left (p:=p) unit valid legal _ i rfl ai (by omega)
      omega

/-- **Walk range bound.** For a fully signed unit strip, any program of `k`
turns exhibits windows of widths `d₀` (even marks) and `d₁` (odd marks)
containing the two walks, with `d₀ + d₁ ≤ k`. Hence
`range(even walk) + range(odd walk) ≤ k` for every program. -/
theorem walk_bound (unit : AllMarked m l r) (run : History m s l r moves) :
    ∃ d0 d1, Within s 0 l r d0 ∧ Within s 1 l r d1 ∧ d0 + d1 ≤ moves.length := by
  induction run with
  | @done l r empty =>
    have short := short_of_empty unit empty
    refine ⟨0, 0, ⟨walk s 0 l, fun i li ir => ?_⟩, ⟨walk s 1 l, fun i li ir => ?_⟩,
      Nat.le_refl _⟩ <;>
    · obtain rfl : i = l := by omega
      simp
  | @turn l r h left tail valid legal _ ih =>
    have lh := valid.1.1
    have hr := valid.1.2.1
    have sub : AllMarked m (if left then h else l) (if left then r else h) := by
      apply sub_marked unit <;> cases left <;> simp <;> omega
    obtain ⟨d0, d1, even, odd, total⟩ := ih sub
    refine ⟨_, _, grow unit valid legal even, grow unit valid legal odd, ?_⟩
    simp only [List.length_cons]
    split <;> split <;> omega

/-- A window of width `d` really bounds the range: any two heights of the
walk on `(a,b)` differ by at most `d`. -/
theorem within_range {d i j : Nat} (box : Within s p a b d)
    (ai : a ≤ i) (ib : i < b) (aj : a ≤ j) (jb : j < b) :
    walk s p i - walk s p j ≤ d := by
  obtain ⟨c, all⟩ := box
  have := all i ai ib
  have := all j aj jb
  omega

/-! ## The same statements in the layered coordinate model -/

variable {k : Nat}

/-- Halving bound for coordinate-level programs. -/
theorem layered_halving (unit : AllMarked m l r) (run : Folds m s l r flat k) :
    r - l ≤ 2 ^ k := by
  obtain ⟨moves, hist, rfl⟩ := bridge.mp run
  exact halving unit hist

/-- All-end-folds characterisation for coordinate-level programs. -/
theorem layered_end_folds (unit : AllMarked m l r) :
    (∀ k, Folds m s l r flat k → r - l - 1 ≤ k) ↔
    (∀ i, l < i → i+2 < r → s i = s (i+2)) := by
  rw [← all_end_folds unit]
  constructor
  · intro least moves hist
    exact least _ (bridge.mpr ⟨moves, hist, rfl⟩)
  · intro least k run
    obtain ⟨moves, hist, rfl⟩ := bridge.mp run
    exact least moves hist

/-- One turn per mark is always enough on a unit strip (coordinate model). -/
theorem layered_peel (unit : AllMarked m l r) : Folds m s l r flat (r - l - 1) := by
  obtain ⟨moves, hist, len⟩ := peel (s:=s) unit
  exact bridge.mpr ⟨moves, hist, len⟩

/-- Walk range bound for coordinate-level programs. -/
theorem layered_walk_bound (unit : AllMarked m l r) (run : Folds m s l r flat k) :
    ∃ d0 d1, Within s 0 l r d0 ∧ Within s 1 l r d1 ∧ d0 + d1 ≤ k := by
  obtain ⟨moves, hist, rfl⟩ := bridge.mp run
  exact walk_bound unit hist

#print axioms halving
#print axioms peel
#print axioms rigid_length
#print axioms shortcut
#print axioms all_end_folds
#print axioms walk_bound
#print axioms within_range
#print axioms layered_halving
#print axioms layered_end_folds
#print axioms layered_peel
#print axioms layered_walk_bound
end Crease.Bounds
