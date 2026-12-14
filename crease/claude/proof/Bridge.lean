import Trim

/-!
# The layered coordinate model and its bridge to `History`

Everything upstream (`Route`, `History`, `Valid`) lives in the *reduced*
model: the state is always one interval of the original strip. This file
defines the model of the brief directly (every original point has a current
position; a turn reflects all layers on one side of a hinge) and proves that
complete programs in that model correspond exactly, turn for turn, to
`History` objects.

Conventions. The strip occupies the integer points `l..r`. `m u = true`
marks a vertex that must bend (`l < u < r`); an unmarked interior integer
point is the inside of a rigid panel. Widths are integers, so a panel's
interior lies across an integer position exactly when one of its interior
integer points sits there. `s u` is the prescribed sign of mark `u`.
-/

namespace Crease.Layered
open Crease.Mixed

/-- A folded state: the current position of every original integer point. -/
abbrev State := Nat → Int

/-- The paper is bent at `u`: its two neighbours lie on the same side. -/
def Bent (f : State) (u : Nat) : Prop := f (u-1) = f (u+1)

/-- Does point `u` lie strictly on the chosen (moving) side of position `H`? -/
def moved (f : State) (H : Int) (side : Bool) (u : Nat) : Bool :=
  decide (if side then f u < H else H < f u)

/-- A turn at position `H`: reflect every layer on one side through `H`. -/
def fold (f : State) (H : Int) (side : Bool) : State := fun u =>
  if moved f H side u then 2*H - f u else f u

/-- The layer through `u` currently runs right-to-left. -/
def flipped (f : State) (u : Nat) : Bool := decide (f (u+1) < f u)

/-- World sense a turn must have in order to give mark `u` its sign `s u`. -/
def sense (f : State) (s : Nat → Bool) (u : Nat) : Bool := s u ^^ flipped f u

/-- Legality of a turn at position `H` (rules 1 and 3 of the brief).
`rigid`: no panel interior lies across `H`.
`fresh`: at least one still-straight mark is at `H`.
`signs`: one world sense suits every still-straight mark at `H`. -/
structure Legal (m s : Nat → Bool) (l r : Nat) (f : State) (H : Int) : Prop where
  rigid : ∀ w, l < w → w < r → f w = H → m w = true
  fresh : ∃ u, l < u ∧ u < r ∧ m u = true ∧ f u = H ∧ ¬ Bent f u
  signs : ∃ σ : Bool, ∀ u, l < u → u < r → m u = true → f u = H → ¬ Bent f u →
    sense f s u = σ

/-- `Folds m s l r f k`: from state `f`, some `k` legal turns bend every mark.
Either side may be the one that moves (the result differs by a mirror). -/
inductive Folds (m s : Nat → Bool) (l r : Nat) : State → Nat → Prop where
  | done (all : ∀ u, l < u → u < r → m u = true → Bent f u) : Folds m s l r f 0
  | turn (legal : Legal m s l r f H) (side : Bool)
      (rest : Folds m s l r (fold f H side) k) : Folds m s l r f (k+1)

/-- The unfolded strip. -/
def flat : State := fun u => (u : Int)

variable {m s : Nat → Bool} {l r a b h u v : Nat} {f : State} {H : Int} {side : Bool}

/-- Neighbouring points stay at distance one. -/
def Step (l r : Nat) (f : State) : Prop :=
  ∀ u, l ≤ u → u < r → f (u+1) = f u + 1 ∨ f (u+1) = f u - 1

private theorem fold_step (st : Step l r f) : Step l r (fold f H side) := by
  intro u lu ur
  have := st u lu ur
  cases side <;> simp only [fold, moved] <;> split <;> split <;> simp_all <;> omega

private theorem same_place (e : f u = f v) : fold f H side u = fold f H side v := by
  simp [fold, moved, e]

private theorem bent_fold (bt : Bent f u) : Bent (fold f H side) u :=
  same_place bt

private theorem fresh_bends (st : Step l r f) (lu : l < u) (ur : u < r)
    (at_ : f u = H) : Bent (fold f H side) u := by
  have p := st (u-1) (by omega) (by omega)
  have q := st u (by omega) ur
  rw [show u-1+1 = u by omega] at p
  unfold Bent
  cases side <;> simp only [fold, moved] <;> split <;> split <;> simp_all <;> omega

private theorem keep_straight (st : Step l r f) (lu : l < u) (ur : u < r)
    (nb : ¬ Bent f u) (away : f u ≠ H) : ¬ Bent (fold f H side) u := by
  have p := st (u-1) (by omega) (by omega)
  have q := st u (by omega) ur
  rw [show u-1+1 = u by omega] at p
  unfold Bent at nb ⊢
  cases side <;> simp only [fold, moved] <;> split <;> split <;> simp_all <;> omega

private theorem flipped_fold (st : Step l r f) (lu : l ≤ u) (ur : u < r) (away : f u ≠ H) :
    flipped (fold f H side) u = (flipped f u ^^ moved f H side u) := by
  have q := st u lu ur
  by_cases c1 : f (u+1) < f u <;> by_cases c2 : f u < H <;> by_cases c3 : f (u+1) < H <;>
    by_cases c4 : H < f u <;> by_cases c5 : H < f (u+1) <;>
    cases side <;> simp [flipped, fold, moved, c1, c2, c3, c4, c5] <;> omega

private theorem sense_fold (st : Step l r f) (lu : l ≤ u) (ur : u < r) (away : f u ≠ H) :
    sense (fold f H side) s u = (sense f s u ^^ moved f H side u) := by
  simp [sense, flipped_fold st lu ur away]

/-- The invariant linking a layered state to the reduced interval `(a,b)`.
`iso`: the base interval is still laid out straight.
`cover`: every layer lies over the base interval.
`agree`: a straight point lying over a base interior point has the same mark
status and, if marked, needs the same world sense. -/
structure Inv (m s : Nat → Bool) (l r : Nat) (f : State) (a b : Nat) : Prop where
  inside : l ≤ a ∧ b ≤ r
  step : Step l r f
  iso : ∃ c : Int, (∀ v, a ≤ v → v ≤ b → f v = v + c) ∨ (∀ v, a ≤ v → v ≤ b → f v = c - v)
  cover : ∀ u, l ≤ u → u ≤ r → ∃ v, a ≤ v ∧ v ≤ b ∧ f u = f v
  agree : ∀ u v, l < u → u < r → a < v → v < b → ¬ Bent f u → f u = f v →
    m u = m v ∧ (m u = true → sense f s u = sense f s v)

private theorem base_straight (inv : Inv m s l r f a b) (av : a < v) (vb : v < b) :
    ¬ Bent f v := by
  obtain ⟨c, hc | hc⟩ := inv.iso <;>
  · have p := hc (v-1) (by omega) (by omega)
    have q := hc (v+1) (by omega) (by omega)
    unfold Bent
    omega

/-- A straight point never sits over an end of the base interval. -/
private theorem extreme (inv : Inv m s l r f a b) (lu : l < u) (ur : u < r)
    (nb : ¬ Bent f u) : ∃ v, a < v ∧ v < b ∧ f u = f v := by
  obtain ⟨v, av, vb, e⟩ := inv.cover u (by omega) (by omega)
  obtain ⟨v1, av1, vb1, e1⟩ := inv.cover (u-1) (by omega) (by omega)
  obtain ⟨v2, av2, vb2, e2⟩ := inv.cover (u+1) (by omega) (by omega)
  have p := inv.step (u-1) (by omega) (by omega)
  have q := inv.step u (by omega) ur
  rw [show u-1+1 = u by omega] at p
  unfold Bent at nb
  refine ⟨v, ?_, ?_, e⟩ <;>
  · obtain ⟨c, hc | hc⟩ := inv.iso <;>
    · have := hc v av vb
      have := hc v1 av1 vb1
      have := hc v2 av2 vb2
      omega

private theorem flip_pair : ∀ x y F p q : Bool, x ≠ y → p ≠ q →
    ((x ^^ F) ^^ p) = ((y ^^ F) ^^ q) := by decide

private theorem keep_pair : ∀ x y F p q : Bool, x = y → p ≠ q →
    ((x ^^ F) ^^ p) ≠ ((y ^^ F) ^^ q) := by decide

/-- Two base points mirrored in `h`: equal orientation, opposite sides. -/
private theorem mirrored (inv : Inv m s l r f a b) {x y : Nat}
    (ax : a ≤ x) (xh : x < h) (yb : y < b) (sum : x+y = 2*h) (side : Bool) :
    f x + f y = 2 * f h ∧ flipped f x = flipped f y ∧
    moved f (f h) side x ≠ moved f (f h) side y ∧ f x ≠ f h ∧ f y ≠ f h := by
  obtain ⟨c, hc | hc⟩ := inv.iso <;>
  · have := hc x ax (by omega)
    have := hc y (by omega) (by omega)
    have := hc h (by omega) (by omega)
    have := hc (x+1) (by omega) (by omega)
    have := hc (y+1) (by omega) (by omega)
    refine ⟨by omega, ?_, ?_⟩
    · simp only [flipped]
      congr 1
      apply propext
      constructor <;> intro <;> omega
    · refine ⟨?_, by omega, by omega⟩
      cases side <;> simp only [moved] <;> simp <;> omega

private theorem meet {x y : Nat} (sum : f x + f y = 2*H) :
    fold f H side x = fold f H side y := by
  cases side <;> simp only [fold, moved] <;> split <;> split <;> simp_all <;> omega

/-- One reduced turn keeps the invariant, whichever side physically moves.
The new base `[a',b']` is the retained (longer) part. -/
private theorem advance (inv : Inv m s l r f a b) (valid : Valid m s a b h) (side : Bool)
    {a' b' : Nat} (sub : a ≤ a' ∧ b' ≤ b) (hinge : a' = h ∨ b' = h)
    (mir : ∀ v, a ≤ v → v ≤ b → (a' ≤ v ∧ v ≤ b') ∨ (v ≤ 2*h ∧ a' ≤ 2*h-v ∧ 2*h-v ≤ b')) :
    Inv m s l r (fold f (f h) side) a' b' := by
  have ah := valid.1.1
  have hb := valid.1.2.1
  have lr := inv.inside
  refine ⟨by omega, fold_step inv.step, ?_, ?_, ?_⟩
  · -- the retained part is moved rigidly or not at all
    have key : (∀ v, a' ≤ v → v ≤ b' → fold f (f h) side v = f v) ∨
        (∀ v, a' ≤ v → v ≤ b' → fold f (f h) side v = 2 * f h - f v) := by
      obtain ⟨c, hc | hc⟩ := inv.iso <;> rcases hinge with e | e <;> cases side <;>
        first
        | (left; intro v av vb
           have := hc v (by omega) (by omega)
           have := hc h (by omega) (by omega)
           simp only [fold, moved]; split <;> simp_all <;> omega)
        | (right; intro v av vb
           have := hc v (by omega) (by omega)
           have := hc h (by omega) (by omega)
           simp only [fold, moved]; split <;> simp_all <;> omega)
    obtain ⟨c, hc | hc⟩ := inv.iso <;> rcases key with k | k
    · exact ⟨c, Or.inl fun v av vb => by rw [k v av vb, hc v (by omega) (by omega)]⟩
    · exact ⟨2 * f h - c, Or.inr fun v av vb => by
        rw [k v av vb, hc v (by omega) (by omega)]; omega⟩
    · exact ⟨c, Or.inr fun v av vb => by rw [k v av vb, hc v (by omega) (by omega)]⟩
    · exact ⟨2 * f h - c, Or.inl fun v av vb => by
        rw [k v av vb, hc v (by omega) (by omega)]; omega⟩
  · intro u lu ur
    obtain ⟨v, av, vb, e⟩ := inv.cover u lu ur
    rcases mir v av vb with ⟨lo, hi⟩ | ⟨small, lo, hi⟩
    · exact ⟨v, lo, hi, same_place e⟩
    · refine ⟨2*h-v, lo, hi, (same_place e).trans (meet ?_)⟩
      obtain ⟨c, hc | hc⟩ := inv.iso <;>
      · have := hc v av vb
        have := hc (2*h-v) (by omega) (by omega)
        have := hc h (by omega) (by omega)
        omega
  · intro u w lu ur aw wb nb e
    have nb0 : ¬ Bent f u := fun bt => nb (bent_fold bt)
    have ne : f u ≠ f h := fun eq => nb (fresh_bends inv.step lu ur eq)
    obtain ⟨v, av, vb, fv⟩ := extreme inv lu ur nb0
    have e' : fold f (f h) side v = fold f (f h) side w := (same_place fv).symm.trans e
    have vw : v = w ∨ v + w = 2*h := by
      obtain ⟨c, hc | hc⟩ := inv.iso <;>
      · have := hc v (by omega) (by omega)
        have := hc w (by omega) (by omega)
        have := hc h (by omega) (by omega)
        revert e'
        cases side <;> simp only [fold, moved] <;> split <;> split <;> simp_all <;> omega
    obtain ⟨mu, su⟩ := inv.agree u v lu ur av vb nb0 fv
    have fvh : f v ≠ f h := fv ▸ ne
    rcases vw with rfl | sum
    · refine ⟨mu, fun hm => ?_⟩
      rw [sense_fold inv.step (by omega) ur ne, sense_fold inv.step (by omega) (by omega) fvh,
        su hm]
      simp [moved, fv]
    · have fwh : f w ≠ f h := by
        intro eq
        obtain ⟨c, hc | hc⟩ := inv.iso <;>
        · have := hc v (by omega) (by omega)
          have := hc w (by omega) (by omega)
          have := hc h (by omega) (by omega)
          omega
      have pair : m v = m w ∧ (m v = true → s v ≠ s w) ∧ flipped f v = flipped f w ∧
          moved f (f h) side v ≠ moved f (f h) side w := by
        by_cases vh : v < h
        · obtain ⟨_, fl, mv, _, _⟩ := mirrored inv (Nat.le_of_lt av) vh (by omega) sum side
          exact ⟨valid.1.2.2.2 v w av vh (by omega) sum,
            valid.2 v w av vh (by omega) sum, fl, mv⟩
        · have wh : w < h := by
            obtain ⟨c, hc | hc⟩ := inv.iso <;>
            · have := hc v (by omega) (by omega)
              have := hc h (by omega) (by omega)
              omega
          obtain ⟨_, fl, mv, _, _⟩ := mirrored inv (show a ≤ w by omega) wh vb (by omega) side
          have eq := valid.1.2.2.2 w v (by omega) wh vb (by omega)
          exact ⟨eq.symm, fun mv' => Ne.symm (valid.2 w v (by omega) wh vb (by omega)
            (eq.trans mv')), fl.symm, Ne.symm mv⟩
      obtain ⟨mvw, opp, fl, mv⟩ := pair
      refine ⟨mu.trans mvw, fun hm => ?_⟩
      rw [sense_fold inv.step (by omega) ur ne, sense_fold inv.step (by omega) (by omega) fwh,
        su hm]
      have same : moved f (f h) side u = moved f (f h) side v := by simp [moved, fv]
      rw [same]
      simp only [sense, fl]
      exact flip_pair _ _ _ _ _ (opp (mu ▸ hm)) mv

private theorem advance_left (inv : Inv m s l r f a b) (valid : Valid m s a b h) (side : Bool)
    (dir : 2*h ≤ a+b) : Inv m s l r (fold f (f h) side) h b :=
  advance inv valid side ⟨Nat.le_of_lt valid.1.1, Nat.le_refl _⟩ (Or.inl rfl)
    (fun v _ _ => by have := valid.1.1; omega)

private theorem advance_right (inv : Inv m s l r f a b) (valid : Valid m s a b h) (side : Bool)
    (dir : a+b ≤ 2*h) : Inv m s l r (fold f (f h) side) a h :=
  advance inv valid side ⟨Nat.le_refl _, Nat.le_of_lt valid.1.2.1⟩ (Or.inr rfl)
    (fun v _ _ => by have := valid.1.2.1; omega)

/-- A state is dead when a straight mark lies on a panel interior, or on a
straight mark that needs the other world sense. -/
def Dead (m s : Nat → Bool) (l r : Nat) (f : State) : Prop :=
  ∃ u v, l < u ∧ u < r ∧ l < v ∧ v < r ∧ f u = f v ∧ m u = true ∧ ¬ Bent f u ∧
    (m v = false ∨ (m v = true ∧ ¬ Bent f v ∧ sense f s u ≠ sense f s v))

private theorem sense_ne : ∀ x y p : Bool, x ≠ y → (x ^^ p) ≠ (y ^^ p) := by decide

/-- No legal continuation of a dead state bends every mark. -/
theorem dead_end {k : Nat} (run : Folds m s l r f k) : Step l r f → Dead m s l r f → False := by
  induction run with
  | done all =>
    rintro _ ⟨u, v, lu, ur, _, _, _, mu, nb, _⟩
    exact nb (all u lu ur mu)
  | @turn f H k legal side rest ih =>
    rintro st ⟨u, v, lu, ur, lv, vr, e, mu, nb, alt⟩
    have ne : f u ≠ H := by
      intro eq
      rcases alt with mv | ⟨mv, nbv, diff⟩
      · have := legal.rigid v lv vr (e ▸ eq)
        simp_all
      · obtain ⟨σ, all⟩ := legal.signs
        exact diff ((all u lu ur mu eq nb).trans (all v lv vr mv (e ▸ eq) nbv).symm)
    apply ih (fold_step st)
    refine ⟨u, v, lu, ur, lv, vr, same_place e, mu, keep_straight st lu ur nb ne, ?_⟩
    rcases alt with mv | ⟨mv, nbv, diff⟩
    · exact Or.inl mv
    · refine Or.inr ⟨mv, keep_straight st lv vr nbv (e ▸ ne), ?_⟩
      rw [sense_fold st (by omega) ur ne, sense_fold st (by omega) vr (e ▸ ne)]
      have same : moved f H side u = moved f H side v := by simp [moved, e]
      rw [same]
      exact sense_ne _ _ _ diff

/-- Completeness: a layered program is a reduced history of the same length. -/
theorem to_history {k : Nat} (run : Folds m s l r f k) :
    ∀ a b, Inv m s l r f a b → ∃ moves, History m s a b moves ∧ moves.length = k := by
  induction run with
  | done all =>
    intro a b inv
    refine ⟨[], .done ?_, rfl⟩
    rintro ⟨v, av, vb, mv⟩
    have lr := inv.inside
    exact base_straight inv av vb (all v (by omega) (by omega) mv)
  | @turn f H k legal side rest ih =>
    intro a b inv
    have lr := inv.inside
    obtain ⟨u, lu, ur, mu, fu, nbu⟩ := legal.fresh
    obtain ⟨h, ah, hb, e⟩ := extreme inv lu ur nbu
    have mh : m h = true := (inv.agree u h lu ur ah hb nbu e).1 ▸ mu
    obtain rfl : H = f h := fu.symm.trans e
    have st' : Step l r (fold f (f h) side) := fold_step inv.step
    have stuck {x y : Nat} (ax : a < x) (xh : x < h) (yb : y < b) (sum : x+y = 2*h) :
        m x = m y ∧ (m x = true → s x ≠ s y) := by
      obtain ⟨pos, fl, mv, fxh, fyh⟩ := mirrored inv (Nat.le_of_lt ax) xh yb sum side
      have nx : ¬ Bent (fold f (f h) side) x :=
        keep_straight inv.step (by omega) (by omega) (base_straight inv ax (by omega))
          fxh
      have ny : ¬ Bent (fold f (f h) side) y :=
        keep_straight inv.step (by omega) (by omega) (base_straight inv (by omega) yb)
          fyh
      have together : fold f (f h) side x = fold f (f h) side y := meet pos
      have mxy : m x = m y := by
        cases ex : m x <;> cases ey : m y <;> try rfl
        · exact False.elim (dead_end rest st' ⟨y, x, by omega, by omega, by omega, by omega,
            together.symm, ey, ny, Or.inl ex⟩)
        · exact False.elim (dead_end rest st' ⟨x, y, by omega, by omega, by omega, by omega,
            together, ex, nx, Or.inl ey⟩)
      refine ⟨mxy, fun mx same => ?_⟩
      apply dead_end rest st'
      refine ⟨x, y, by omega, by omega, by omega, by omega, together, mx, nx,
        Or.inr ⟨mxy ▸ mx, ny, ?_⟩⟩
      rw [sense_fold inv.step (by omega) (by omega) fxh,
        sense_fold inv.step (by omega) (by omega) fyh]
      simp only [sense, fl]
      exact keep_pair _ _ _ _ _ same mv
    have valid : Valid m s a b h :=
      ⟨⟨ah, hb, mh, fun x y ax xh yb sum => (stuck ax xh yb sum).1⟩,
        fun x y ax xh yb sum => (stuck ax xh yb sum).2⟩
    by_cases dir : 2*h ≤ a+b
    · obtain ⟨moves, hist, len⟩ := ih h b (advance_left inv valid side dir)
      exact ⟨(h,true) :: moves, .turn valid dir hist, by simp [len]⟩
    · obtain ⟨moves, hist, len⟩ := ih a h (advance_right inv valid side (by omega))
      exact ⟨(h,false) :: moves, .turn valid (show a+b ≤ 2*h by omega) hist, by simp [len]⟩

/-- Soundness: a reduced history is executed turn for turn by layered folds. -/
theorem of_history {moves : Moves} (hist : History m s a b moves) :
    ∀ f, Inv m s l r f a b → (∀ w, l < w → w < r → Bent f w → m w = true) →
      Folds m s l r f moves.length := by
  induction hist with
  | done empty =>
    intro f inv _
    refine .done fun u lu ur mu => Classical.byContradiction fun nb => ?_
    obtain ⟨v, av, vb, e⟩ := extreme inv lu ur nb
    exact empty ⟨v, av, vb, (inv.agree u v lu ur av vb nb e).1 ▸ mu⟩
  | @turn a b h left tail valid legal _ ih =>
    intro f inv marked
    have lr := inv.inside
    have ah := valid.1.1
    have hb := valid.1.2.1
    have mh := valid.1.2.2.1
    have turn : Legal m s l r f (f h) := by
      refine ⟨fun w lw wr at_ => ?_, ⟨h, by omega, by omega, mh, rfl, base_straight inv ah hb⟩,
        ⟨sense f s h, fun u lu ur mu at_ nb => (inv.agree u h lu ur ah hb nb at_).2 mu⟩⟩
      by_cases bt : Bent f w
      · exact marked w lw wr bt
      · exact (inv.agree w h lw wr ah hb bt at_).1.trans mh
    have marked' : ∀ w, l < w → w < r → Bent (fold f (f h) true) w → m w = true := by
      intro w lw wr bt
      by_cases old : Bent f w
      · exact marked w lw wr old
      · by_cases at_ : f w = f h
        · exact (inv.agree w h lw wr ah hb old at_).1.trans mh
        · exact False.elim (keep_straight inv.step lw wr old at_ bt)
    refine .turn turn true (ih _ ?_ marked')
    cases left
    · exact advance_right inv valid true (by simpa using legal)
    · exact advance_left inv valid true (by simpa using legal)

private theorem flat_inv (m s : Nat → Bool) (l r : Nat) : Inv m s l r flat l r := by
  refine ⟨⟨Nat.le_refl _, Nat.le_refl _⟩, fun u _ _ => Or.inl ?_, ⟨0, Or.inl fun v _ _ => ?_⟩,
    fun u lu ur => ⟨u, lu, ur, rfl⟩, fun u v _ _ _ _ _ e => ?_⟩
  · simp only [flat]; omega
  · simp only [flat]; omega
  · obtain rfl : u = v := by simp only [flat] at e; omega
    exact ⟨rfl, fun _ => rfl⟩

/-- **Bridge.** The flat strip `[l,r]` with marks `m` and signs `s` can be
completely folded by `k` legal all-layer turns in the coordinate model iff the
reduced interval model has a `History` with exactly `k` moves. -/
theorem bridge {k : Nat} :
    Folds m s l r flat k ↔ ∃ moves, History m s l r moves ∧ moves.length = k := by
  constructor
  · intro run
    exact to_history run l r (flat_inv m s l r)
  · rintro ⟨moves, hist, rfl⟩
    refine of_history hist flat (flat_inv m s l r) fun w lw _ bt => ?_
    simp only [Bent, flat] at bt
    omega

/-- Foldability in the coordinate model is exactly `Route`. -/
theorem foldable_iff : (∃ k, Folds m s l r flat k) ↔ Route m s l r := by
  rw [history_iff]
  constructor
  · rintro ⟨k, run⟩
    obtain ⟨moves, hist, _⟩ := bridge.mp run
    exact ⟨moves, hist⟩
  · rintro ⟨moves, hist⟩
    exact ⟨_, bridge.mpr ⟨moves, hist, rfl⟩⟩

/-- **Restriction monotonicity in the coordinate model.** If the signed strip
`[l,r]` folds in `k` turns, the contiguous piece `[a,b]` (cut anywhere, keeping
its interior marks and their signs) folds in at most `k` turns. -/
theorem restriction {k : Nat} (run : Folds m s l r flat k)
    (la : l ≤ a) (ab : a ≤ b) (br : b ≤ r) : ∃ j, j ≤ k ∧ Folds m s a b flat j := by
  obtain ⟨moves, hist, rfl⟩ := bridge.mp run
  obtain ⟨shorter, sub, le⟩ := trim hist la ab br
  exact ⟨_, le, bridge.mpr ⟨shorter, sub, rfl⟩⟩

/-- Unknown signs: some completion of the pins folds in the coordinate model
iff the upstream `Feasible` predicate holds. -/
theorem feasible_iff {p : Marks} :
    (∃ s k, Agrees m p s l r ∧ Folds m s l r flat k) ↔ Feasible m p l r := by
  constructor
  · rintro ⟨s, k, pins, run⟩
    exact ⟨s, pins, foldable_iff.mp ⟨k, run⟩⟩
  · rintro ⟨s, pins, route⟩
    obtain ⟨k, run⟩ := foldable_iff.mpr route
    exact ⟨s, k, pins, run⟩

#print axioms dead_end
#print axioms to_history
#print axioms of_history
#print axioms bridge
#print axioms foldable_iff
#print axioms restriction
#print axioms feasible_iff
end Crease.Layered
