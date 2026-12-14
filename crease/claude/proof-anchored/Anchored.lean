import Bounds

/-!
# The two-choice recurrence and the one-sided ("anchored") recurrence

Machine check of Lemma 1, Lemma 2, Lemma 3 and Theorem A of
`crease/claude/assigned/PROOF.md`, for fully signed unit strips, stated for
the upstream reduced object `History` (which `Layered.bridge` ties to the
layered coordinate model).

* `F m s l r` is the least length of a `History m s l r moves`
  (characterised by `F_spec`; nothing about hinges enters its definition).
* `hL`, `hR` are the deepest valid left / right hinges (characterised by
  `hL_spec`, `hR_spec`).
* `Q` follows the forced right run (`Q_eq` is the defining equation of
  `PROOF.md` section 2).
-/

namespace Crease.Anchored
open Crease.Mixed Crease.Bounds

variable {m s : Nat → Bool} {l r h a b : Nat} {moves : Moves}

/-! ## Least and greatest witnesses (no Mathlib) -/

theorem exists_least {p : Nat → Prop} (h : ∃ k, p k) : ∃ k, p k ∧ ∀ j, p j → k ≤ j := by
  obtain ⟨k, hk⟩ := h
  induction k using Nat.strongRecOn with
  | _ k ih =>
    by_cases small : ∃ j, j < k ∧ p j
    · obtain ⟨j, jk, pj⟩ := small
      exact ih j jk pj
    · exact ⟨k, hk, fun j pj => Nat.le_of_not_lt fun jk => small ⟨j, jk, pj⟩⟩

theorem exists_greatest {p : Nat → Prop} {b : Nat} (h : ∃ k, p k) (bound : ∀ k, p k → k ≤ b) :
    ∃ k, p k ∧ ∀ j, p j → j ≤ k := by
  obtain ⟨k0, hk0⟩ := h
  have k0b := bound k0 hk0
  obtain ⟨d, ⟨dp, db⟩, least⟩ := exists_least (p := fun d => p (b - d) ∧ d ≤ b)
    ⟨b - k0, by rw [show b - (b - k0) = k0 by omega]; exact hk0, by omega⟩
  refine ⟨b - d, dp, fun j pj => ?_⟩
  have jb := bound j pj
  have := least (b - j) ⟨by rw [show b - (b - j) = j by omega]; exact pj, by omega⟩
  omega

/-! ## The optimum -/

/-- Some complete program on `[l,r]` has exactly `k` turns. -/
def Reach (m s : Nat → Bool) (l r k : Nat) : Prop :=
  ∃ moves, History m s l r moves ∧ moves.length = k

open Classical in
/-- `F m s l r`: the least number of turns of a complete program on `[l,r]`
(and `0` if the interval cannot be folded at all, which never happens on a
unit strip). -/
noncomputable def F (m s : Nat → Bool) (l r : Nat) : Nat :=
  if h : ∃ k, Reach m s l r k then Classical.choose (exists_least h) else 0

theorem F_le (run : History m s l r moves) : F m s l r ≤ moves.length := by
  have ex : ∃ k, Reach m s l r k := ⟨_, moves, run, rfl⟩
  unfold F
  rw [dif_pos ex]
  exact (Classical.choose_spec (exists_least ex)).2 _ ⟨moves, run, rfl⟩

theorem F_attained (ex : ∃ k, Reach m s l r k) : Reach m s l r (F m s l r) := by
  unfold F
  rw [dif_pos ex]
  exact (Classical.choose_spec (exists_least ex)).1

theorem sub_marked (unit : AllMarked m l r) (la : l ≤ a) (br : b ≤ r) : AllMarked m a b :=
  fun i ai ib => unit i (by omega) (by omega)

theorem reach (unit : AllMarked m l r) : ∃ k, Reach m s l r k := by
  obtain ⟨moves, run, _⟩ := peel (s := s) unit
  exact ⟨_, moves, run, rfl⟩

/-- **Faithfulness of `F`.** On a unit strip `F` is attained by a program and
no program is shorter. -/
theorem F_spec (unit : AllMarked m l r) :
    (∃ moves, History m s l r moves ∧ moves.length = F m s l r) ∧
    ∀ moves, History m s l r moves → F m s l r ≤ moves.length :=
  ⟨F_attained (reach unit), fun _ run => F_le run⟩

theorem F_eq_iff (unit : AllMarked m l r) (k : Nat) :
    F m s l r = k ↔
      (∃ moves, History m s l r moves ∧ moves.length = k) ∧
      ∀ moves, History m s l r moves → k ≤ moves.length := by
  constructor
  · rintro rfl
    exact F_spec unit
  · rintro ⟨⟨moves, run, len⟩, least⟩
    obtain ⟨best, brun, blen⟩ := F_attained (s := s) (reach unit)
    have := least best brun
    have := F_le run
    omega

/-- `F` read in the layered coordinate model of `Bridge.lean`: it is the least
number of turns of a complete layered program from the flat state. -/
theorem F_layered (unit : AllMarked m l r) :
    Layered.Folds m s l r Layered.flat (F m s l r) ∧
    ∀ k, Layered.Folds m s l r Layered.flat k → F m s l r ≤ k := by
  refine ⟨Layered.bridge.mpr (F_attained (reach unit)), fun k folds => ?_⟩
  obtain ⟨moves, run, len⟩ := Layered.bridge.mp folds
  have := F_le run
  omega

theorem F_narrow (narrow : r ≤ l + 1) : F m s l r = 0 := by
  have run : History m s l r [] := .done (by rintro ⟨x, lx, xr, _⟩; omega)
  have := F_le run
  simpa using this

/-- **Lemma 1 (restriction)** in terms of `F`; this is `Trim.trim`. -/
theorem F_mono (unit : AllMarked m l r) (la : l ≤ a) (ab : a ≤ b) (br : b ≤ r) :
    F m s a b ≤ F m s l r := by
  obtain ⟨moves, run, len⟩ := F_attained (s := s) (reach unit)
  obtain ⟨shorter, sub, size⟩ := trim run la ab br
  have := F_le sub
  omega

/-! ## Hinges -/

/-- `h` may be used with the left side moving. -/
def LeftHinge (m s : Nat → Bool) (l r h : Nat) : Prop := Valid m s l r h ∧ 2*h ≤ l+r
/-- `h` may be used with the right side moving. -/
def RightHinge (m s : Nat → Bool) (l r h : Nat) : Prop := Valid m s l r h ∧ l+r ≤ 2*h

open Classical in
/-- The deepest valid left hinge: the largest `h` with `LeftHinge m s l r h`. -/
noncomputable def hL (m s : Nat → Bool) (l r : Nat) : Nat :=
  if e : ∃ h, LeftHinge m s l r h ∧ ∀ q, LeftHinge m s l r q → q ≤ h
  then Classical.choose e else l

open Classical in
/-- The deepest valid right hinge: the smallest `h` with `RightHinge m s l r h`. -/
noncomputable def hR (m s : Nat → Bool) (l r : Nat) : Nat :=
  if e : ∃ h, RightHinge m s l r h ∧ ∀ q, RightHinge m s l r q → h ≤ q
  then Classical.choose e else r

theorem end_left (unit : AllMarked m l r) (wide : l + 2 ≤ r) : LeftHinge m s l r (l+1) :=
  ⟨⟨⟨by omega, by omega, unit _ (by omega) (by omega), fun x y lx xh _ _ => by omega⟩,
    fun x y lx xh _ _ => by omega⟩, by omega⟩

theorem end_right (unit : AllMarked m l r) (wide : l + 2 ≤ r) : RightHinge m s l r (r-1) := by
  refine ⟨⟨⟨by omega, by omega, unit _ (by omega) (by omega), ?_⟩, ?_⟩, by omega⟩
  · intro x y lx xh yr sum
    omega
  · intro x y lx xh yr sum
    omega

/-- **Faithfulness of `hL`.** -/
theorem hL_spec (unit : AllMarked m l r) (wide : l + 2 ≤ r) :
    LeftHinge m s l r (hL m s l r) ∧ ∀ q, LeftHinge m s l r q → q ≤ hL m s l r := by
  have e : ∃ h, LeftHinge m s l r h ∧ ∀ q, LeftHinge m s l r q → q ≤ h :=
    exists_greatest (b := r) ⟨l+1, end_left unit wide⟩ (fun k v => Nat.le_of_lt v.1.1.2.1)
  unfold hL
  rw [dif_pos e]
  exact Classical.choose_spec e

/-- **Faithfulness of `hR`.** -/
theorem hR_spec (unit : AllMarked m l r) (wide : l + 2 ≤ r) :
    RightHinge m s l r (hR m s l r) ∧ ∀ q, RightHinge m s l r q → hR m s l r ≤ q := by
  have e : ∃ h, RightHinge m s l r h ∧ ∀ q, RightHinge m s l r q → h ≤ q :=
    exists_least ⟨r-1, end_right unit wide⟩
  unfold hR
  rw [dif_pos e]
  exact Classical.choose_spec e

theorem F_left (unit : AllMarked m l r) (v : LeftHinge m s l r h) :
    F m s l r ≤ 1 + F m s h r := by
  obtain ⟨tail, run, len⟩ := F_attained (s := s)
    (reach (sub_marked unit (Nat.le_of_lt v.1.1.1) (Nat.le_refl r)))
  have := F_le (History.turn (left := true) v.1 v.2 run)
  simp only [List.length_cons] at this
  omega

theorem F_right (unit : AllMarked m l r) (v : RightHinge m s l r h) :
    F m s l r ≤ 1 + F m s l h := by
  obtain ⟨tail, run, len⟩ := F_attained (s := s)
    (reach (sub_marked unit (Nat.le_refl l) (Nat.le_of_lt v.1.1.2.1)))
  have := F_le (History.turn (left := false) v.1 v.2 run)
  simp only [List.length_cons] at this
  omega

/-- **Lemma 2 (two candidates).** On a unit strip with at least one interior
mark, the optimum is one more than the better of the two deepest hinges. -/
theorem two_choice (unit : AllMarked m l r) (wide : l + 2 ≤ r) :
    F m s l r = 1 + min (F m s (hL m s l r) r) (F m s l (hR m s l r)) := by
  obtain ⟨vL, maxL⟩ := hL_spec (s := s) unit wide
  obtain ⟨vR, minR⟩ := hR_spec (s := s) unit wide
  have upL := F_left unit vL
  have upR := F_right unit vR
  have low : 1 + min (F m s (hL m s l r) r) (F m s l (hR m s l r)) ≤ F m s l r := by
    obtain ⟨moves, run, len⟩ := F_attained (s := s) (reach unit)
    cases run with
    | done empty =>
      exact absurd ⟨l+1, by omega, by omega, unit _ (by omega) (by omega)⟩ empty
    | @turn _ _ h left tail valid legal rest =>
      have lh := valid.1.1
      have hr := valid.1.2.1
      simp only [List.length_cons] at len
      cases left
      · simp only [Bool.false_eq_true, if_false] at legal rest
        have deep := minR h ⟨valid, legal⟩
        obtain ⟨shorter, sub, size⟩ := trim rest (a := l) (b := hR m s l r)
          (Nat.le_refl l) (Nat.le_of_lt vR.1.1.1) deep
        have := F_le sub
        omega
      · simp only [if_true] at legal rest
        have deep := maxL h ⟨valid, legal⟩
        obtain ⟨shorter, sub, size⟩ := trim rest (a := hL m s l r) (b := r)
          deep (Nat.le_of_lt vL.1.1.2.1) (Nat.le_refl r)
        have := F_le sub
        omega
  omega

/-- The same statement with the hinges quantified instead of chosen: for
*any* deepest valid left hinge `x` and deepest valid right hinge `y`. -/
theorem two_choice' (unit : AllMarked m l r) (wide : l + 2 ≤ r) {x y : Nat}
    (left : LeftHinge m s l r x) (deepest : ∀ q, LeftHinge m s l r q → q ≤ x)
    (right : RightHinge m s l r y) (deepest' : ∀ q, RightHinge m s l r q → y ≤ q) :
    F m s l r = 1 + min (F m s x r) (F m s l y) := by
  obtain ⟨vL, maxL⟩ := hL_spec (s := s) unit wide
  obtain ⟨vR, minR⟩ := hR_spec (s := s) unit wide
  have ex : hL m s l r = x := Nat.le_antisymm (deepest _ vL) (maxL _ left)
  have ey : hR m s l r = y := Nat.le_antisymm (minR _ right) (deepest' _ vR)
  rw [← ex, ← ey]
  exact two_choice unit wide

/-! ## Lemma 3 (swap) -/

/-- If `r → y` is a legal right turn on `[l,r]`, `l → c` is a legal left turn
on `[l,y]`, and `c` is outside the mirror image of the folded part
(`c ≤ y - (r - y)`), then the two turns commute. -/
theorem swap {y c : Nat} (right : RightHinge m s l r y) (left : LeftHinge m s l y c)
    (outside : c + r ≤ 2*y) :
    LeftHinge m s l r c ∧ RightHinge m s c r y := by
  obtain ⟨⟨⟨ly, yr, my, pairs⟩, signs⟩, dir⟩ := right
  obtain ⟨⟨⟨lc, cy, mc, pairs'⟩, signs'⟩, dir'⟩ := left
  refine ⟨⟨⟨⟨lc, by omega, mc, ?_⟩, ?_⟩, by omega⟩, ⟨⟨⟨cy, yr, my, ?_⟩, ?_⟩, by omega⟩⟩
  · intro x z lx xc zr sum
    exact pairs' x z lx xc (by omega) sum
  · intro x z lx xc zr sum
    exact signs' x z lx xc (by omega) sum
  · intro x z cx xy zr sum
    exact pairs x z (by omega) xy zr sum
  · intro x z cx xy zr sum
    exact signs x z (by omega) xy zr sum

/-! ## The forced right run and `Q` -/

/-- `Q` with explicit recursion fuel (`r - l` is always enough). -/
noncomputable def Qfuel (m s : Nat → Bool) : Nat → Nat → Nat → Nat
  | 0, _, _ => 0
  | n+1, l, r =>
    if hR m s l r - l = 1 then 1
    else if hR m s l r - (r - hR m s l r) < hL m s l (hR m s l r) then 1 + F m s l (hR m s l r)
    else 1 + Qfuel m s n l (hR m s l r)

/-- `Q(l,r)` of `PROOF.md` section 2: follow the forced right run
`r → hR(l,r) → …` until the landing has width 1 or is critical (the next
deepest left hinge falls strictly inside the mirror image of the part just
folded), and then continue optimally. See `Q_eq`. -/
noncomputable def Q (m s : Nat → Bool) (l r : Nat) : Nat := Qfuel m s (r - l) l r

private theorem fuel_irrel (n : Nat) : ∀ (k r : Nat), AllMarked m l r → l + 2 ≤ r →
    r - l ≤ n → r - l ≤ k → Qfuel m s n l r = Qfuel m s k l r := by
  induction n with
  | zero => intro k r _ wide small _; omega
  | succ n ih =>
    intro k r unit wide small big
    obtain ⟨k, rfl⟩ : ∃ j, k = j+1 := ⟨k-1, by omega⟩
    obtain ⟨vR, _⟩ := hR_spec (s := s) unit wide
    have ly := vR.1.1.1
    have yr := vR.1.1.2.1
    unfold Qfuel
    by_cases one : hR m s l r - l = 1
    · rw [if_pos one, if_pos one]
    · rw [if_neg one, if_neg one]
      by_cases crit : hR m s l r - (r - hR m s l r) < hL m s l (hR m s l r)
      · rw [if_pos crit, if_pos crit]
      · rw [if_neg crit, if_neg crit]
        rw [ih k (hR m s l r) (sub_marked unit (Nat.le_refl l) (Nat.le_of_lt yr))
          (by omega) (by omega) (by omega)]

/-- **The defining equation of `Q`** (`PROOF.md` section 2, with `y = hR(l,r)`
and `e = r - y`). -/
theorem Q_eq (unit : AllMarked m l r) (wide : l + 2 ≤ r) :
    Q m s l r =
      if hR m s l r - l = 1 then 1
      else if hR m s l r - (r - hR m s l r) < hL m s l (hR m s l r)
        then 1 + F m s l (hR m s l r)
      else 1 + Q m s l (hR m s l r) := by
  obtain ⟨vR, _⟩ := hR_spec (s := s) unit wide
  have ly := vR.1.1.1
  have yr := vR.1.1.2.1
  obtain ⟨n, size⟩ : ∃ n, r - l = n+1 := ⟨r-l-1, by omega⟩
  unfold Q
  rw [size]
  conv => lhs; unfold Qfuel
  by_cases one : hR m s l r - l = 1
  · rw [if_pos one, if_pos one]
  · rw [if_neg one, if_neg one]
    by_cases crit : hR m s l r - (r - hR m s l r) < hL m s l (hR m s l r)
    · rw [if_pos crit, if_pos crit]
    · rw [if_neg crit, if_neg crit]
      rw [fuel_irrel n (hR m s l r - l) (hR m s l r)
        (sub_marked unit (Nat.le_refl l) (Nat.le_of_lt yr)) (by omega) (by omega) (Nat.le_refl _)]

/-! ## Theorem A -/

private theorem theoremA_aux (n : Nat) : ∀ (l r : Nat), r - l ≤ n → l + 2 ≤ r → AllMarked m l r →
    F m s l r ≤ Q m s l r ∧
    F m s l r = min (1 + F m s (hL m s l r) r) (Q m s l r) := by
  induction n with
  | zero => intro l r small wide _; omega
  | succ n ih =>
    intro l r small wide unit
    obtain ⟨vL, maxL⟩ := hL_spec (s := s) unit wide
    obtain ⟨vR, minR⟩ := hR_spec (s := s) unit wide
    have two := two_choice (s := s) unit wide
    have ly := vR.1.1.1
    have yr := vR.1.1.2.1
    have dir := vR.2
    have eq := Q_eq (s := s) unit wide
    by_cases one : hR m s l r - l = 1
    · rw [if_pos one] at eq
      have zero : F m s l (hR m s l r) = 0 := F_narrow (by omega)
      omega
    · rw [if_neg one] at eq
      by_cases crit : hR m s l r - (r - hR m s l r) < hL m s l (hR m s l r)
      · rw [if_pos crit] at eq
        omega
      · rw [if_neg crit] at eq
        have unitY : AllMarked m l (hR m s l r) :=
          sub_marked unit (Nat.le_refl l) (Nat.le_of_lt yr)
        have wideY : l + 2 ≤ hR m s l r := by omega
        obtain ⟨below, split⟩ := ih l (hR m s l r) (by omega) wideY unitY
        obtain ⟨vC, _⟩ := hL_spec (s := s) unitY wideY
        have lc := vC.1.1.1
        have cy := vC.1.1.2.1
        obtain ⟨cLeft, yRight⟩ := swap vR vC (by omega)
        have deep := maxL _ cLeft
        have hLr := vL.1.1.2.1
        -- If the run value is not attained, the first left turn can be moved
        -- in front of the right turn, so the left candidate is at least as good.
        have mono : F m s (hL m s l r) r ≤ F m s (hL m s l (hR m s l r)) r :=
          F_mono (sub_marked unit (Nat.le_of_lt lc) (Nat.le_refl r)) deep
            (Nat.le_of_lt hLr) (Nat.le_refl r)
        have step : F m s (hL m s l (hR m s l r)) r ≤ 1 + F m s (hL m s l (hR m s l r)) (hR m s l r) :=
          F_right (sub_marked unit (Nat.le_of_lt lc) (Nat.le_refl r)) yRight
        omega

/-- **Theorem A** of `PROOF.md`. On a fully signed unit strip, for every
interval with at least one interior mark, `F ≤ Q` and
`F(l,r) = min(1 + F(hL(l,r), r), Q(l,r))`. -/
theorem theoremA (unit : AllMarked m l r) (wide : l + 2 ≤ r) :
    F m s l r ≤ Q m s l r ∧
    F m s l r = min (1 + F m s (hL m s l r) r) (Q m s l r) :=
  theoremA_aux (r - l) l r (Nat.le_refl _) wide unit

/-! ## The unrolled form: `Q` is a point on the forced right run -/

/-- The forced right run from `r`: `run 0 = r`, `run (j+1) = hR(l, run j)`.
It depends on no optimum value. -/
noncomputable def run (m s : Nat → Bool) (l r : Nat) : Nat → Nat
  | 0 => r
  | j+1 => hR m s l (run m s l r j)

theorem run_shift (j : Nat) : run m s l r (j+1) = run m s l (hR m s l r) j := by
  induction j with
  | zero => rfl
  | succ j ih =>
    show hR m s l (run m s l r (j+1)) = hR m s l (run m s l (hR m s l r) j)
    rw [ih]

/-- A landing `y` reached from `x` by one forced right step is *critical*:
its width is 1, or its deepest left hinge lies strictly inside the mirror
image of the part `(y, x]` just folded. -/
def Critical (m s : Nat → Bool) (l x y : Nat) : Prop :=
  y - l = 1 ∨ y - (x - y) < hL m s l y

private theorem unrolled_aux (n : Nat) : ∀ (r : Nat), r - l ≤ n → l + 2 ≤ r → AllMarked m l r →
    ∃ k, Q m s l r = (k+1) + F m s l (run m s l r (k+1)) ∧
      l < run m s l r (k+1) ∧ run m s l r (k+1) < run m s l r k ∧ run m s l r k ≤ r ∧
      RightHinge m s l (run m s l r k) (run m s l r (k+1)) ∧
      Critical m s l (run m s l r k) (run m s l r (k+1)) ∧
      (∀ j, j < k → ¬ Critical m s l (run m s l r j) (run m s l r (j+1))) ∧
      ∀ j, j ≤ k → F m s l r ≤ (j+1) + F m s l (run m s l r (j+1)) ∧
        (j+1) + F m s l (run m s l r (j+1)) ≤ Q m s l r := by
  induction n with
  | zero => intro r small wide _; omega
  | succ n ih =>
    intro r small wide unit
    obtain ⟨vR, _⟩ := hR_spec (s := s) unit wide
    have ly := vR.1.1.1
    have yr := vR.1.1.2.1
    have eq := Q_eq (s := s) unit wide
    have first := F_right unit vR
    have stop (c : Critical m s l r (hR m s l r)) (qv : Q m s l r = 1 + F m s l (hR m s l r)) :
        ∃ k, Q m s l r = (k+1) + F m s l (run m s l r (k+1)) ∧
          l < run m s l r (k+1) ∧ run m s l r (k+1) < run m s l r k ∧ run m s l r k ≤ r ∧
          RightHinge m s l (run m s l r k) (run m s l r (k+1)) ∧
          Critical m s l (run m s l r k) (run m s l r (k+1)) ∧
          (∀ j, j < k → ¬ Critical m s l (run m s l r j) (run m s l r (j+1))) ∧
          ∀ j, j ≤ k → F m s l r ≤ (j+1) + F m s l (run m s l r (j+1)) ∧
            (j+1) + F m s l (run m s l r (j+1)) ≤ Q m s l r := by
      refine ⟨0, ?_, ly, yr, Nat.le_refl r, vR, c, fun j j0 => by omega, ?_⟩
      · show Q m s l r = 0 + 1 + F m s l (hR m s l r)
        omega
      · intro j j0
        obtain rfl : j = 0 := by omega
        show F m s l r ≤ 0 + 1 + F m s l (hR m s l r) ∧ 0 + 1 + F m s l (hR m s l r) ≤ Q m s l r
        omega
    by_cases one : hR m s l r - l = 1
    · rw [if_pos one] at eq
      have zero : F m s l (hR m s l r) = 0 := F_narrow (by omega)
      exact stop (.inl one) (by omega)
    · rw [if_neg one] at eq
      by_cases crit : hR m s l r - (r - hR m s l r) < hL m s l (hR m s l r)
      · rw [if_pos crit] at eq
        exact stop (.inr crit) eq
      · rw [if_neg crit] at eq
        have unitY : AllMarked m l (hR m s l r) :=
          sub_marked unit (Nat.le_refl l) (Nat.le_of_lt yr)
        have wideY : l + 2 ≤ hR m s l r := by omega
        obtain ⟨k, qv, lo, hi, top, hinge, c, before, sandwich⟩ :=
          ih (hR m s l r) (by omega) wideY unitY
        have below := (theoremA (s := s) unitY wideY).1
        refine ⟨k+1, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
        · rw [run_shift, eq, qv]; omega
        · rw [run_shift]; exact lo
        · rw [run_shift (r := r) (k+1), run_shift (r := r) k]; exact hi
        · rw [run_shift]; omega
        · rw [run_shift (r := r) (k+1), run_shift (r := r) k]; exact hinge
        · rw [run_shift (r := r) (k+1), run_shift (r := r) k]; exact c
        · intro j jk
          cases j with
          | zero =>
            show ¬ Critical m s l r (hR m s l r)
            rintro (w | w)
            · exact one w
            · exact crit w
          | succ j =>
            rw [run_shift (r := r) (j+1), run_shift (r := r) j]
            exact before j (by omega)
        · intro j jk
          cases j with
          | zero =>
            show F m s l r ≤ 0 + 1 + F m s l (hR m s l r) ∧ 0 + 1 + F m s l (hR m s l r) ≤ Q m s l r
            omega
          | succ j =>
            obtain ⟨p, q⟩ := sandwich j (by omega)
            rw [run_shift]
            omega

/-- **Unrolled form of `Q`** (`PROOF.md` after Theorem A). There is a first
index `k+1 ≥ 1` on the forced right run at which the landing is critical;
`Q(l,r) = (k+1) + F(l, y_{k+1})`; and every earlier prefix of the run is
sandwiched: `F(l,r) ≤ j + F(l,y_j) ≤ Q(l,r)` for `1 ≤ j ≤ k+1`. -/
theorem unrolled (unit : AllMarked m l r) (wide : l + 2 ≤ r) :
    ∃ k, Q m s l r = (k+1) + F m s l (run m s l r (k+1)) ∧
      l < run m s l r (k+1) ∧ run m s l r (k+1) < run m s l r k ∧ run m s l r k ≤ r ∧
      RightHinge m s l (run m s l r k) (run m s l r (k+1)) ∧
      Critical m s l (run m s l r k) (run m s l r (k+1)) ∧
      (∀ j, j < k → ¬ Critical m s l (run m s l r j) (run m s l r (j+1))) ∧
      ∀ j, j ≤ k → F m s l r ≤ (j+1) + F m s l (run m s l r (j+1)) ∧
        (j+1) + F m s l (run m s l r (j+1)) ≤ Q m s l r :=
  unrolled_aux (r - l) r (Nat.le_refl _) wide unit

#print axioms F_spec
#print axioms F_eq_iff
#print axioms F_layered
#print axioms F_mono
#print axioms hL_spec
#print axioms hR_spec
#print axioms two_choice
#print axioms two_choice'
#print axioms swap
#print axioms Q_eq
#print axioms theoremA
#print axioms unrolled
end Crease.Anchored
