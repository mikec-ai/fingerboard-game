import Potential

/-!
# End-free, all-layers, all-unfold precreasing: the phase geometry

A coordinate-level model of the folding game of Cardinal et al.,
"Algorithmic Folding Complexity", section 1, read strictly:

* the material is the whole integer line `Int`; a folded state is the map
  `p : Int → Int` sending each material point to its world position;
* a turn has a hinge at world position `c/2` (`c` is the doubled coordinate,
  so half-integer hinges can be expressed and are rejected by legality rather
  than by the type), a side that moves, and a world sense;
* the turn reflects every material point on the moving side through the hinge;
* a material point at the hinge whose two neighbours lie on opposite sides is a
  straight crossing and is bent; it receives a sign from the sense and from the
  orientation of its layer, overwriting any earlier sign;
* the turn is legal iff every straight crossing is one of the sites `1..n` and
  no unit panel has the hinge in its interior;
* a phase starts flat and has no unfolding inside; signs persist across phases.

Nothing about pairing, capacity or "bent" status is stored in the state: all of
it is derived from `p` below.
-/

namespace Crease.Reset

abbrev Shape := Int → Int
/-- `none` blank, `some true` mountain, `some false` valley. -/
abbrev Signs := Int → Option Bool

structure Turn where
  /-- doubled hinge coordinate: the hinge is at world position `c/2` -/
  c : Int
  /-- `true`: the material right of the hinge moves; `false`: the left -/
  right : Bool
  /-- world sense of the fold (over or under), one for all layers -/
  up : Bool

def Turn.moves (t : Turn) (x : Int) : Prop :=
  (t.right = true ∧ t.c < 2 * x) ∨ (t.right = false ∧ 2 * x < t.c)

instance (t : Turn) (x : Int) : Decidable (t.moves x) := by
  unfold Turn.moves; exact inferInstance

/-- Reflection of the moving side through the hinge. -/
def Turn.act (t : Turn) (x : Int) : Int := if t.moves x then t.c - x else x

def fold (p : Shape) (t : Turn) : Shape := fun j => t.act (p j)

/-- Material point `j` is at the hinge and its neighbours are on opposite sides. -/
def Crossing (p : Shape) (c j : Int) : Prop :=
  2 * p j = c ∧ ((p (j-1) < p j ∧ p j < p (j+1)) ∨ (p (j+1) < p j ∧ p j < p (j-1)))

instance (p : Shape) (c j : Int) : Decidable (Crossing p c j) := by
  unfold Crossing; exact inferInstance

/-- The material sign a crossing receives: the world sense, flipped on a
reversed layer. -/
def mark (p : Shape) (t : Turn) (j : Int) : Bool := t.up == decide (p (j-1) < p j)

def write (p : Shape) (t : Turn) (σ : Signs) : Signs :=
  fun j => if Crossing p t.c j then some (mark p t j) else σ j

/-- End-free legality: creases only at sites `1..n`, never inside a panel. -/
def Legal (n : Nat) (p : Shape) (t : Turn) : Prop :=
  (∀ j, Crossing p t.c j → 1 ≤ j ∧ j ≤ (n : Int)) ∧ (∀ j, p j + p (j+1) ≠ t.c)

def LegalFrom (n : Nat) : Shape → List Turn → Prop
  | _, [] => True
  | p, t :: ts => Legal n p t ∧ LegalFrom n (fold p t) ts

def shapeFrom : Shape → List Turn → Shape
  | p, [] => p
  | p, t :: ts => shapeFrom (fold p t) ts

def signsFrom : Shape → Signs → List Turn → Signs
  | _, σ, [] => σ
  | p, σ, t :: ts => signsFrom (fold p t) (write p t σ) ts

def flat : Shape := fun j => j
def blank : Signs := fun _ => none

/-- A phase: turns from the flat state with no unfolding in between. -/
def LegalPhase (n : Nat) (ts : List Turn) : Prop := LegalFrom n flat ts
def phase (σ : Signs) (ts : List Turn) : Signs := signsFrom flat σ ts

/-- A program: phases separated by free complete unfolds. -/
def run (σ : Signs) : List (List Turn) → Signs
  | [] => σ
  | ph :: rest => run (phase σ ph) rest

def cost : List (List Turn) → Nat
  | [] => 0
  | ph :: rest => ph.length + cost rest

/-- Requested sign: `a` on even sites, `b` on odd sites. `target true true` is
the uniform mountain string, `target true false` and `target false true` the
two pleats. -/
def target (a b : Bool) (j : Int) : Bool := if j % 2 = 0 then a else b

/-! ## Window sums over the integers -/

def wsum (f : Int → Nat) (a : Int) : Nat → Nat
  | 0 => 0
  | l+1 => wsum f a l + f (a + l)

/-- Sum over the sites `1..n`. -/
abbrev cnt (n : Nat) (f : Int → Nat) : Nat := wsum f 1 n

theorem wsum_le {f g : Int → Nat} {a : Int} {l : Nat}
    (h : ∀ j, a ≤ j → j < a + l → f j ≤ g j) : wsum f a l ≤ wsum g a l := by
  induction l with
  | zero => exact Nat.le_refl _
  | succ l ih =>
    have h1 := ih (fun j h1 h2 => h j h1 (by omega))
    have h2 := h (a + l) (by omega) (by omega)
    simp only [wsum]; omega

theorem wsum_congr {f g : Int → Nat} {a : Int} {l : Nat}
    (h : ∀ j, a ≤ j → j < a + l → f j = g j) : wsum f a l = wsum g a l :=
  Nat.le_antisymm (wsum_le fun j h1 h2 => Nat.le_of_eq (h j h1 h2))
    (wsum_le fun j h1 h2 => Nat.le_of_eq (h j h1 h2).symm)

theorem wsum_add (f g : Int → Nat) (a : Int) (l : Nat) :
    wsum (fun j => f j + g j) a l = wsum f a l + wsum g a l := by
  induction l with
  | zero => rfl
  | succ l ih => simp only [wsum, ih]; omega

theorem wsum_zero {f : Int → Nat} {a : Int} {l : Nat}
    (h : ∀ j, a ≤ j → j < a + l → f j = 0) : wsum f a l = 0 := by
  induction l with
  | zero => rfl
  | succ l ih =>
    have h1 := ih (fun j h1 h2 => h j h1 (by omega))
    have h2 := h (a + l) (by omega) (by omega)
    simp only [wsum]; omega

theorem wsum_one (a : Int) (l : Nat) : wsum (fun (_ : Int) => 1) a l = l := by
  induction l with
  | zero => rfl
  | succ l ih => simp only [wsum, ih]

theorem wsum_split (f : Int → Nat) (a : Int) (l1 l2 : Nat) :
    wsum f a (l1 + l2) = wsum f a l1 + wsum f (a + l1) l2 := by
  induction l2 with
  | zero => rfl
  | succ l2 ih =>
    have e : a + ((l1 + l2 : Nat) : Int) = a + l1 + l2 := by omega
    rw [← Nat.add_assoc]
    simp only [wsum, ih, e]; omega

theorem wsum_front (f : Int → Nat) (a : Int) (l : Nat) :
    wsum f a (l+1) = f a + wsum f (a+1) l := by
  have h := wsum_split f a 1 l
  rw [Nat.add_comm 1 l] at h
  rw [h]
  simp [wsum]

theorem wsum_reflect (f : Int → Nat) (s a : Int) (l : Nat) :
    wsum (fun j => f (s - j)) a l = wsum f (s - a - l + 1) l := by
  induction l with
  | zero => rfl
  | succ l ih =>
    have e1 : s - a - ((l + 1 : Nat) : Int) + 1 = s - a - l := by omega
    have e2 : s - (a + l) = s - a - l := by omega
    rw [e1, wsum_front f, ← ih]
    simp only [wsum, e2]; omega

/-- A function vanishing off `1..n` has the same sum over any larger window. -/
theorem wsum_ext {f : Int → Nat} {n : Nat} (sup : ∀ j, f j ≠ 0 → 1 ≤ j ∧ j ≤ (n : Int))
    (l1 l3 : Nat) : wsum f (1 - l1) (l1 + n + l3) = cnt n f := by
  have z1 : wsum f (1 - l1) l1 = 0 := wsum_zero fun j h1 h2 =>
    Classical.byContradiction fun h => by have := sup j h; omega
  have z3 : wsum f (1 - l1 + (l1 + n : Nat)) l3 = 0 := wsum_zero fun j h1 h2 =>
    Classical.byContradiction fun h => by have := sup j h; omega
  have e : (1 : Int) - l1 + l1 = 1 := by omega
  rw [wsum_split, wsum_split, z1, z3, e]; simp only [cnt]; omega

/-- Counting through a reflection `j ↦ s - j`. -/
theorem cnt_reflect {f g : Int → Nat} {n : Nat} (s : Int) (h : ∀ j, f (s - j) = g j)
    (sf : ∀ j, f j ≠ 0 → 1 ≤ j ∧ j ≤ (n : Int)) (sg : ∀ j, g j ≠ 0 → 1 ≤ j ∧ j ≤ (n : Int)) :
    cnt n f = cnt n g := by
  have eg : g = fun j => f (s - j) := funext fun j => (h j).symm
  rw [← wsum_ext sf (n + 1 - s).toNat (s - n - 1).toNat,
    ← wsum_ext sg (n + 1 - s).toNat (s - n - 1).toNat, eg, wsum_reflect]
  congr 1
  omega

theorem wsum_point (H a : Int) (l : Nat) : wsum (fun j => if j = H then 1 else 0) a l ≤ 1 := by
  induction l with
  | zero => exact Nat.zero_le _
  | succ l ih =>
    simp only [wsum]
    by_cases e : a + l = H
    · have z : wsum (fun j => if j = H then 1 else 0) a l = 0 := wsum_zero fun j h1 h2 => by
        have : j ≠ H := by omega
        simp [this]
      simp [e, z]
    · simp [e]; exact ih

/-! ## Indicators derived from the state -/

section
variable (τ : Int → Bool)

def ok (σ : Signs) (j : Int) : Nat := if σ j = some (τ j) then 1 else 0
def miss (σ : Signs) (j : Int) : Nat := if σ j = some (τ j) then 0 else 1
def anti (σ : Signs) (j : Int) : Nat := if σ j = some (!τ j) then 1 else 0
def good (p : Shape) (t : Turn) (j : Int) : Nat :=
  if Crossing p t.c j ∧ mark p t j = τ j then 1 else 0
def bad (p : Shape) (t : Turn) (j : Int) : Nat :=
  if Crossing p t.c j ∧ mark p t j = !τ j then 1 else 0
/-- A site already bent in this phase (its neighbours coincide) carrying the
opposite of the requested sign. -/
def stuck (p : Shape) (σ : Signs) (j : Int) : Nat :=
  if p (j-1) = p (j+1) ∧ σ j = some (!τ j) then 1 else 0
end

def here (p : Shape) (H j : Int) : Nat := if p j = H then 1 else 0

/-- Adjacent material points are one apart. -/
def Unit (p : Shape) : Prop := ∀ j, p (j+1) = p j + 1 ∨ p (j+1) = p j - 1
/-- Material points `j` and `s - j` coincide. -/
def Sym (s : Int) (p : Shape) : Prop := ∀ j, p (s - j) = p j
/-- At most `2^i` sites share any world position. -/
def Mult (n i : Nat) (p : Shape) : Prop := ∀ H, cnt n (here p H) ≤ 2^i

theorem unit_flat : Unit flat := fun _ => Or.inl rfl

theorem unit_fold {p : Shape} {t : Turn} (u : Unit p) (panel : ∀ j, p j + p (j+1) ≠ t.c) :
    Unit (fold p t) := by
  intro j
  have h1 := u j
  have h2 := panel j
  rcases t with ⟨c, r, up⟩
  simp only [fold, Turn.act, Turn.moves] at *
  cases r <;> simp <;> split <;> split <;> omega

theorem sym_fold {s : Int} {p : Shape} (t : Turn) (h : Sym s p) : Sym s (fold p t) := by
  intro j; simp only [fold, h j]

theorem here_fold (p : Shape) (t : Turn) (H j : Int) :
    here (fold p t) H j ≤ here p H j + here p (t.c - H) j := by
  simp only [here, fold, Turn.act]
  by_cases m : t.moves (p j) <;> simp only [m, ↓reduceIte] <;> (repeat' split) <;> omega

theorem mult_fold {n i : Nat} {p : Shape} (t : Turn) (h : Mult n i p) :
    Mult n (i+1) (fold p t) := by
  intro H
  have h1 : cnt n (here (fold p t) H) ≤ cnt n (fun j => here p H j + here p (t.c - H) j) :=
    wsum_le fun j _ _ => here_fold p t H j
  simp only [cnt, wsum_add] at h1
  have h2 := h H
  have h3 := h (t.c - H)
  rw [Nat.pow_succ]
  simp only [cnt] at h2 h3 ⊢
  omega

theorem mult_flat (n : Nat) : Mult n 0 flat := fun H => by
  simp only [cnt, here, flat]; exact wsum_point H 1 n

theorem sym_first (t : Turn) : Sym t.c (fold flat t) := by
  intro j
  rcases t with ⟨c, r, up⟩
  simp only [fold, flat, Turn.act, Turn.moves]
  cases r <;> simp <;> split <;> split <;> omega

/-- The first hinge of a phase is at an integer position. -/
theorem first_even {n : Nat} {t : Turn} (h : Legal n flat t) : t.c % 2 = 0 := by
  have := h.2 ((t.c - 1) / 2)
  simp only [flat] at this
  omega

theorem target_sym (a b : Bool) {s : Int} (e : s % 2 = 0) (j : Int) :
    target a b (s - j) = target a b j := by
  simp only [target]
  have : (s - j) % 2 = 0 ↔ j % 2 = 0 := by omega
  simp [this]

section
variable (τ : Int → Bool)

theorem ok_miss (σ : Signs) (n : Nat) : cnt n (ok τ σ) + cnt n (miss τ σ) = n := by
  have h : wsum (fun j => ok τ σ j + miss τ σ j) 1 n = wsum (fun _ => 1) 1 n :=
    wsum_congr fun j _ _ => by simp only [ok, miss]; split <;> rfl
  rw [wsum_add, wsum_one] at h
  exact h

theorem ok_write (p : Shape) (t : Turn) (σ : Signs) (j : Int) :
    ok τ (write p t σ) j ≤ ok τ σ j + good τ p t j := by
  simp only [ok, good, write]
  by_cases h : Crossing p t.c j
  · by_cases e : mark p t j = τ j <;> simp [h, e]
  · simp [h]

theorem anti_write (p : Shape) (t : Turn) (σ : Signs) (j : Int) :
    anti τ (write p t σ) j ≤ anti τ σ j + bad τ p t j := by
  simp only [anti, bad, write]
  by_cases h : Crossing p t.c j
  · by_cases e : mark p t j = !τ j <;> simp [h, e]
  · simp [h]

theorem stuck_le (p : Shape) (σ : Signs) (j : Int) : stuck τ p σ j ≤ anti τ σ j := by
  simp only [stuck, anti]
  split <;> split <;> simp_all

theorem anti_le (σ : Signs) (j : Int) : anti τ σ j ≤ miss τ σ j := by
  simp only [anti, miss]
  split <;> split <;> simp_all

/-- A crossing becomes a bend (its neighbours coincide afterwards). -/
theorem bend {p : Shape} {t : Turn} (u : Unit p) {j : Int} (h : Crossing p t.c j) :
    fold p t (j-1) = fold p t (j+1) := by
  have h1 := u j
  have h2 := u (j-1)
  rw [show j - 1 + 1 = j by omega] at h2
  obtain ⟨h3, h4⟩ := h
  rcases t with ⟨c, r, up⟩
  simp only [fold, Turn.act, Turn.moves] at *
  cases r <;> simp <;> split <;> split <;> omega

/-- Bad writes stay: a bent site is never a crossing again in the phase. -/
theorem stuck_write {p : Shape} (t : Turn) (σ : Signs) (u : Unit p) (j : Int) :
    stuck τ p σ j + bad τ p t j ≤ stuck τ (fold p t) (write p t σ) j := by
  by_cases h : Crossing p t.c j
  · have ne : p (j-1) ≠ p (j+1) := by have := h.2; omega
    have b := bend u h
    by_cases e : mark p t j = !τ j <;> simp [stuck, bad, write, h, e, ne, b]
  · by_cases e : p (j-1) = p (j+1)
    · have e' : fold p t (j-1) = fold p t (j+1) := by simp only [fold, e]
      simp [stuck, bad, write, h, e, e']
    · simp [stuck, bad, h, e]

theorem good_bad {p : Shape} {s : Int} (t : Turn) (h : Sym s p) (j : Int)
    (e : τ (s - j) = τ j) : good τ p t (s - j) = bad τ p t j := by
  have h0 := h j
  have h1 := h (j+1)
  have h2 := h (j-1)
  rw [show s - (j+1) = s - j - 1 by omega] at h1
  rw [show s - (j-1) = s - j + 1 by omega] at h2
  simp only [good, bad, Crossing, mark, h0, h1, h2, e]
  by_cases c : 2 * p j = t.c ∧ ((p (j-1) < p j ∧ p j < p (j+1)) ∨ (p (j+1) < p j ∧ p j < p (j-1)))
  · have c' : 2 * p j = t.c ∧ ((p (j+1) < p j ∧ p j < p (j-1)) ∨ (p (j-1) < p j ∧ p j < p (j+1))) :=
      ⟨c.1, c.2.symm⟩
    have flip : decide (p (j+1) < p j) = !decide (p (j-1) < p j) := by
      rcases c.2 with ⟨x, y⟩ | ⟨x, y⟩
      · have : ¬ p (j+1) < p j := by omega
        simp [x, this]
      · have : ¬ p (j-1) < p j := by omega
        simp [x, this]
    simp only [c, c', true_and, flip]
    generalize t.up = u
    generalize decide (p (j-1) < p j) = d
    generalize τ j = x
    cases u <;> cases d <;> cases x <;> rfl
  · have c' : ¬ (2 * p j = t.c ∧ ((p (j+1) < p j ∧ p j < p (j-1)) ∨ (p (j-1) < p j ∧ p j < p (j+1)))) :=
      fun x => c ⟨x.1, x.2.symm⟩
    simp [c, c']

theorem good_bad_here (p : Shape) (t : Turn) (j : Int) :
    good τ p t j + bad τ p t j ≤ here p (t.c / 2) j := by
  simp only [good, bad, here, Crossing]
  by_cases c : 2 * p j = t.c
  · have : p j = t.c / 2 := by omega
    cases mark p t j <;> cases τ j <;> simp [c, this] <;> split <;> omega
  · simp [c]

theorem good_sup {n : Nat} {p : Shape} {t : Turn} (l : Legal n p t) (j : Int)
    (h : good τ p t j ≠ 0) : 1 ≤ j ∧ j ≤ (n : Int) := by
  simp only [good] at h
  by_cases c : Crossing p t.c j
  · exact l.1 j c
  · simp [c] at h

theorem bad_sup {n : Nat} {p : Shape} {t : Turn} (l : Legal n p t) (j : Int)
    (h : bad τ p t j ≠ 0) : 1 ≤ j ∧ j ≤ (n : Int) := by
  simp only [bad] at h
  by_cases c : Crossing p t.c j
  · exact l.1 j c
  · simp [c] at h

/-- Writes of one turn number at most the multiplicity of the hinge position. -/
theorem turn_capacity {n i : Nat} {p : Shape} (t : Turn) (m : Mult n i p) :
    cnt n (good τ p t) + cnt n (bad τ p t) ≤ 2^i := by
  have h1 : cnt n (fun j => good τ p t j + bad τ p t j) ≤ cnt n (here p (t.c / 2)) :=
    wsum_le fun j _ _ => good_bad_here τ p t j
  simp only [cnt, wsum_add] at h1
  exact Nat.le_trans h1 (m _)

/-- Every turn after the first: correct and incorrect writes are equinumerous. -/
theorem turn_pairing {n : Nat} {p : Shape} {s : Int} {t : Turn} (l : Legal n p t)
    (h : Sym s p) (e : ∀ j, τ (s - j) = τ j) : cnt n (good τ p t) = cnt n (bad τ p t) :=
  cnt_reflect s (fun j => good_bad τ t h j (e j)) (good_sup τ l) (bad_sup τ l)

/-- Everything after the first turn of a phase. `G` is the common number of
correct and of incorrect writes. -/
theorem tail (n : Nat) : ∀ (ts : List Turn) (p : Shape) (σ : Signs) (i : Nat) (s : Int),
    Unit p → Sym s p → (∀ j, τ (s - j) = τ j) → Mult n i p → LegalFrom n p ts →
    ∃ G, cnt n (ok τ (signsFrom p σ ts)) ≤ cnt n (ok τ σ) + G
      ∧ cnt n (anti τ (signsFrom p σ ts)) ≤ cnt n (anti τ σ) + G
      ∧ cnt n (stuck τ p σ) + G ≤ cnt n (anti τ (signsFrom p σ ts))
      ∧ 2 * G + 2^i ≤ 2^(i + ts.length) := by
  intro ts
  induction ts with
  | nil =>
    intro p σ i s _ _ _ _ _
    exact ⟨0, Nat.le_refl _, Nat.le_refl _, wsum_le fun j _ _ => stuck_le τ p σ j, by simp⟩
  | cons t ts ih =>
    intro p σ i s u sy e m l
    obtain ⟨lt, lts⟩ := l
    obtain ⟨G, h1, h2, h3, h4⟩ := ih (fold p t) (write p t σ) (i+1) s (unit_fold u lt.2)
      (sym_fold t sy) e (mult_fold t m) lts
    have pair := turn_pairing τ lt sy e
    have cap := turn_capacity τ t m
    have w1 : cnt n (ok τ (write p t σ)) ≤ cnt n (fun j => ok τ σ j + good τ p t j) :=
      wsum_le fun j _ _ => ok_write τ p t σ j
    have w2 : cnt n (anti τ (write p t σ)) ≤ cnt n (fun j => anti τ σ j + bad τ p t j) :=
      wsum_le fun j _ _ => anti_write τ p t σ j
    have w3 : cnt n (fun j => stuck τ p σ j + bad τ p t j) ≤ cnt n (stuck τ (fold p t) (write p t σ)) :=
      wsum_le fun j _ _ => stuck_write τ t σ u j
    simp only [cnt, wsum_add] at w1 w2 w3
    have e1 : i + 1 + ts.length = i + (ts.length + 1) := by omega
    rw [e1, Nat.pow_succ] at h4
    simp only [cnt] at *
    refine ⟨cnt n (good τ p t) + G, ?_, ?_, ?_, ?_⟩ <;>
      simp only [signsFrom, List.length_cons, cnt] <;> omega

/-- One whole phase, in terms of writes. `g` and `b` count the correct and
incorrect writes of the first turn (`g + b ≤ 1`), `G` the correct writes of
all later turns, which equal the incorrect ones. -/
theorem phase_count (n : Nat) (a b : Bool) (σ : Signs) (t : Turn) (ts : List Turn)
    (l : LegalPhase n (t :: ts)) :
    ∃ g d G, g + d ≤ 1 ∧ 2 * G + 2 ≤ 2^(ts.length + 1)
      ∧ cnt n (ok (target a b) (phase σ (t :: ts))) ≤ cnt n (ok (target a b) σ) + g + G
      ∧ cnt n (anti (target a b) (phase σ (t :: ts))) ≤ cnt n (anti (target a b) σ) + d + G
      ∧ d + G ≤ cnt n (anti (target a b) (phase σ (t :: ts))) := by
  obtain ⟨lt, lts⟩ := l
  have ev := first_even lt
  obtain ⟨G, h1, h2, h3, h4⟩ := tail (target a b) n ts (fold flat t) (write flat t σ) 1 t.c
    (unit_fold unit_flat lt.2) (sym_first t) (target_sym a b ev) (mult_fold t (mult_flat n)) lts
  have cap := turn_capacity (target a b) t (mult_flat n)
  rw [Nat.pow_zero] at cap
  have w1 : cnt n (ok (target a b) (write flat t σ))
      ≤ cnt n (fun j => ok (target a b) σ j + good (target a b) flat t j) :=
    wsum_le fun j _ _ => ok_write _ flat t σ j
  have w2 : cnt n (anti (target a b) (write flat t σ))
      ≤ cnt n (fun j => anti (target a b) σ j + bad (target a b) flat t j) :=
    wsum_le fun j _ _ => anti_write _ flat t σ j
  have w3 : cnt n (fun j => stuck (target a b) flat σ j + bad (target a b) flat t j)
      ≤ cnt n (stuck (target a b) (fold flat t) (write flat t σ)) :=
    wsum_le fun j _ _ => stuck_write _ t σ unit_flat j
  simp only [cnt, wsum_add] at w1 w2 w3
  rw [Nat.add_comm 1 ts.length] at h4
  simp only [cnt] at *
  refine ⟨cnt n (good (target a b) flat t), cnt n (bad (target a b) flat t), G, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first | omega | (simp only [phase, signsFrom, cnt]; omega)

end

/-! ## Headline lemmas -/

/-- Number of sites `1..n` not carrying the requested sign (blank counts). -/
def wrong (a b : Bool) (n : Nat) (σ : Signs) : Nat := cnt n (miss (target a b) σ)

/-- Sites that a phase wrote mountain / valley: run it on blank signs. -/
def mountains (n : Nat) (ts : List Turn) : Nat := cnt n (ok (target true true) (phase blank ts))
def valleys (n : Nat) (ts : List Turn) : Nat := cnt n (anti (target true true) (phase blank ts))

theorem cnt_blank_ok (a b : Bool) (n : Nat) : cnt n (ok (target a b) blank) = 0 :=
  wsum_zero fun j _ _ => by simp [ok, blank]

theorem cnt_blank_anti (a b : Bool) (n : Nat) : cnt n (anti (target a b) blank) = 0 :=
  wsum_zero fun j _ _ => by simp [anti, blank]

/-- **Pairing lemma.** In a legal phase the numbers of sites written mountain
and written valley differ by at most one. -/
theorem pairing (n : Nat) (ts : List Turn) (l : LegalPhase n ts) :
    mountains n ts ≤ valleys n ts + 1 ∧ valleys n ts ≤ mountains n ts + 1 := by
  cases ts with
  | nil =>
    have h1 := cnt_blank_ok true true n
    have h2 := cnt_blank_anti true true n
    simp only [mountains, valleys, phase, signsFrom, cnt] at *
    omega
  | cons t ts =>
    obtain ⟨g, d, G, h1, _, h3, _, h5⟩ := phase_count n true true blank t ts l
    obtain ⟨g', d', G', k1, _, k3, _, k5⟩ := phase_count n false false blank t ts l
    have z1 := cnt_blank_ok true true n
    have z2 := cnt_blank_ok false false n
    have e1 : ok (target false false) (phase blank (t :: ts)) = anti (target true true) (phase blank (t :: ts)) :=
      funext fun j => by simp [ok, anti, target]
    have e2 : anti (target false false) (phase blank (t :: ts)) = ok (target true true) (phase blank (t :: ts)) :=
      funext fun j => by simp [ok, anti, target]
    rw [e1] at k3
    rw [e2] at k5
    simp only [mountains, valleys, cnt] at *
    omega

/-- **Capacity lemma, whole phase.** A legal phase of `k ≥ 1` turns writes at
most `2^k - 1` sites. -/
theorem capacity (n : Nat) (ts : List Turn) (ne : ts ≠ []) (l : LegalPhase n ts) :
    mountains n ts + valleys n ts ≤ 2^ts.length - 1 := by
  cases ts with
  | nil => exact absurd rfl ne
  | cons t ts =>
    obtain ⟨g, d, G, h1, h2, h3, h4, _⟩ := phase_count n true true blank t ts l
    have z1 := cnt_blank_ok true true n
    have z2 := cnt_blank_anti true true n
    simp only [mountains, valleys, List.length_cons, cnt] at *
    omega

theorem legal_append (n : Nat) : ∀ (xs ys : List Turn) (p : Shape),
    LegalFrom n p (xs ++ ys) → LegalFrom n p xs ∧ LegalFrom n (shapeFrom p xs) ys := by
  intro xs
  induction xs with
  | nil => intro ys p h; exact ⟨trivial, h⟩
  | cons x xs ih =>
    intro ys p h
    obtain ⟨h1, h2⟩ := h
    obtain ⟨h3, h4⟩ := ih ys (fold p x) h2
    exact ⟨⟨h1, h3⟩, h4⟩

theorem mult_shape (n : Nat) : ∀ (xs : List Turn) (p : Shape) (i : Nat),
    Mult n i p → Mult n (i + xs.length) (shapeFrom p xs) := by
  intro xs
  induction xs with
  | nil => intro p i h; exact h
  | cons x xs ih =>
    intro p i h
    have := ih (fold p x) (i+1) (mult_fold x h)
    rw [show i + 1 + xs.length = i + (x :: xs).length by simp; omega] at this
    exact this

theorem unit_shape (n : Nat) : ∀ (xs : List Turn) (p : Shape),
    Unit p → LegalFrom n p xs → Unit (shapeFrom p xs) := by
  intro xs
  induction xs with
  | nil => intro p u _; exact u
  | cons x xs ih => intro p u l; exact ih (fold p x) (unit_fold u l.1.2) l.2

theorem same_shape : ∀ (xs : List Turn) (p : Shape) (x y : Int),
    p x = p y → shapeFrom p xs x = shapeFrom p xs y := by
  intro xs
  induction xs with
  | nil => intro p x y h; exact h
  | cons t xs ih => intro p x y h; exact ih (fold p t) x y (by simp only [fold, h])

/-- Number of sites that are straight crossings of a hinge at `c/2`. -/
def crossings (n : Nat) (p : Shape) (c : Int) : Nat :=
  cnt n (fun j => if Crossing p c j then 1 else 0)

/-- **Capacity lemma, per turn.** The turn that follows `i` earlier turns of a
phase writes at most `2^i` sites (whatever its hinge). -/
theorem capacity_turn (n : Nat) (pre : List Turn) (c : Int) :
    crossings n (shapeFrom flat pre) c ≤ 2^pre.length := by
  have m := mult_shape n pre flat 0 (mult_flat n) (c / 2)
  rw [Nat.zero_add] at m
  refine Nat.le_trans (wsum_le fun j _ _ => ?_) m
  simp only [here, Crossing]
  by_cases h : 2 * shapeFrom flat pre j = c
  · have : shapeFrom flat pre j = c / 2 := by omega
    simp [this]; split <;> omega
  · simp [h]

/-- **Written at most once.** A site bent by one turn of a legal phase is not
a straight crossing of any hinge at any later moment of that phase. -/
theorem once (n : Nat) (pre : List Turn) (t : Turn) (mid : List Turn) (j c' : Int)
    (l : LegalPhase n (pre ++ [t])) (h : Crossing (shapeFrom flat pre) t.c j) :
    ¬ Crossing (shapeFrom flat (pre ++ t :: mid)) c' j := by
  obtain ⟨l1, _⟩ := legal_append n pre [t] flat l
  have u := unit_shape n pre flat unit_flat l1
  have b := bend u h
  have e : shapeFrom flat (pre ++ t :: mid) = shapeFrom (fold (shapeFrom flat pre) t) mid := by
    have : ∀ (xs : List Turn) (p : Shape), shapeFrom p (xs ++ t :: mid) = shapeFrom (fold (shapeFrom p xs) t) mid := by
      intro xs
      induction xs with
      | nil => intro p; rfl
      | cons x xs ih => intro p; exact ih (fold p x)
    exact this pre flat
  have s := same_shape mid _ _ _ b
  rw [e]
  intro x
  have := x.2
  omega

/-- **The two local inequalities of `Potential.Phase`**, for any nonempty legal
phase, any starting signs, and any target of period two. -/
theorem phase_local (n : Nat) (a b : Bool) (σ : Signs) (ts : List Turn) (ne : ts ≠ [])
    (l : LegalPhase n ts) :
    Potential.Phase (wrong a b n σ) (wrong a b n (phase σ ts)) ts.length := by
  cases ts with
  | nil => exact absurd rfl ne
  | cons t ts =>
    obtain ⟨g, d, G, h1, h2, h3, h4, h5⟩ := phase_count n a b σ t ts l
    have c1 := ok_miss (target a b) σ n
    have c2 := ok_miss (target a b) (phase σ (t :: ts)) n
    have c3 : cnt n (anti (target a b) (phase σ (t :: ts))) ≤ cnt n (miss (target a b) (phase σ (t :: ts))) :=
      wsum_le fun j _ _ => anti_le _ _ j
    rw [Nat.pow_succ] at h2
    constructor
    · simp
    · simp only [wrong, List.length_cons, Nat.add_sub_cancel, cnt] at *
      omega
    · simp only [wrong, cnt] at *
      omega

/-- A program is a chain of abstract phases in the sense of `Potential.Run`. -/
theorem run_chain (n : Nat) (a b : Bool) : ∀ (prog : List (List Turn)) (σ : Signs),
    (∀ ph, ph ∈ prog → LegalPhase n ph) →
    Potential.Run (wrong a b n σ) (wrong a b n (run σ prog)) (cost prog) := by
  intro prog
  induction prog with
  | nil => intro σ _; exact .empty
  | cons ph rest ih =>
    intro σ l
    have tl := ih (phase σ ph) (fun q hq => l q (List.mem_cons_of_mem _ hq))
    cases ph with
    | nil =>
      simp only [run, cost, List.length_nil, Nat.zero_add]
      exact tl
    | cons t ts =>
      exact .next (phase_local n a b σ (t :: ts) (by simp) (l _ (List.mem_cons_self ..))) tl

theorem wrong_blank (a b : Bool) (n : Nat) : wrong a b n blank = n := by
  have h : cnt n (miss (target a b) blank) = wsum (fun _ => 1) 1 n :=
    wsum_congr fun j _ _ => by simp [miss, blank]
  rw [wrong, h, wsum_one]

theorem wrong_done (a b : Bool) (n : Nat) (σ : Signs)
    (h : ∀ j : Int, 1 ≤ j → j ≤ (n : Int) → σ j = some (target a b j)) : wrong a b n σ = 0 :=
  wsum_zero fun j h1 h2 => by simp [miss, h j h1 (by omega)]

/-- **End-to-end lower bound.** On the infinite line with sites `1..n`,
`n ≥ 2^m - 1`, any program of legal phases that takes the blank strip to the
requested period-two string (`a` on even sites, `b` on odd sites) makes at
least `m(m+1)/2` turns. -/
theorem lower (m n : Nat) (a b : Bool) (prog : List (List Turn)) (size : 2^m - 1 ≤ n)
    (legal : ∀ ph, ph ∈ prog → LegalPhase n ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ (n : Int) → run blank prog j = some (target a b j)) :
    m * (m+1) / 2 ≤ cost prog := by
  have chain := run_chain n a b prog blank legal
  rw [wrong_blank, wrong_done a b n _ done] at chain
  exact Potential.at_least size chain

/-- The uniform mountain string on exactly `2^m - 1` sites. -/
theorem lower_uniform (m : Nat) (prog : List (List Turn))
    (legal : ∀ ph, ph ∈ prog → LegalPhase (2^m - 1) ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ ((2^m - 1 : Nat) : Int) → run blank prog j = some true) :
    m * (m+1) / 2 ≤ cost prog :=
  lower m (2^m - 1) true true prog (Nat.le_refl _) legal
    (fun j h1 h2 => by rw [done j h1 h2]; simp [target])

/-- The pleat (mountain on odd sites, valley on even sites). -/
theorem lower_pleat (m : Nat) (prog : List (List Turn))
    (legal : ∀ ph, ph ∈ prog → LegalPhase (2^m - 1) ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ ((2^m - 1 : Nat) : Int) →
      run blank prog j = some (decide (j % 2 = 1))) :
    m * (m+1) / 2 ≤ cost prog :=
  lower m (2^m - 1) false true prog (Nat.le_refl _) legal
    (fun j h1 h2 => by
      rw [done j h1 h2]; simp only [target]
      by_cases e : j % 2 = 0
      · have : ¬ j % 2 = 1 := by omega
        simp [e, this]
      · have : j % 2 = 1 := by omega
        simp [e, this])

/-- Non-dyadic sizes: the fractional part of the potential, scaled by `2^m`. -/
theorem lower_partial (m n r : Nat) (a b : Bool) (prog : List (List Turn)) (inside : r ≤ 2^m)
    (size : 2^m + r ≤ n + 1) (legal : ∀ ph, ph ∈ prog → LegalPhase n ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ (n : Int) → run blank prog j = some (target a b j)) :
    Potential.triangle m * 2^m + r * (m+1) ≤ cost prog * 2^m := by
  have chain := run_chain n a b prog blank legal
  rw [wrong_blank, wrong_done a b n _ done] at chain
  exact Potential.partial_band inside size chain

/-! ## A phase cannot bend an even number of sites: the paper's Lemma 1 -/

theorem crossing_sym {p : Shape} {s : Int} (h : Sym s p) (c j : Int) :
    Crossing p c (s - j) ↔ Crossing p c j := by
  have h0 := h j
  have h1 := h (j+1)
  have h2 := h (j-1)
  rw [show s - (j+1) = s - j - 1 by omega] at h1
  rw [show s - (j-1) = s - j + 1 by omega] at h2
  simp only [Crossing, h0, h1, h2]
  constructor <;> exact fun x => ⟨x.1, x.2.symm⟩

theorem written_sym {s : Int} : ∀ (ts : List Turn) (p : Shape) (σ : Signs), Sym s p →
    (∀ j, σ (s - j) = none ↔ σ j = none) →
    ∀ j, signsFrom p σ ts (s - j) = none ↔ signsFrom p σ ts j = none := by
  intro ts
  induction ts with
  | nil => intro p σ _ h; exact h
  | cons t ts ih =>
    intro p σ sy h
    refine ih (fold p t) (write p t σ) (sym_fold t sy) fun j => ?_
    have c := crossing_sym sy t.c j
    simp only [write]
    by_cases x : Crossing p t.c j
    · simp [x, c.2 x]
    · have y : ¬ Crossing p t.c (s - j) := fun y => x (c.1 y)
      simp [x, y, h j]

theorem written_sup {n : Nat} : ∀ (ts : List Turn) (p : Shape) (σ : Signs), LegalFrom n p ts →
    ∀ j, signsFrom p σ ts j ≠ none → σ j ≠ none ∨ (1 ≤ j ∧ j ≤ (n : Int)) := by
  intro ts
  induction ts with
  | nil => intro p σ _ j h; exact Or.inl h
  | cons t ts ih =>
    intro p σ l j h
    rcases ih (fold p t) (write p t σ) l.2 j h with h1 | h1
    · by_cases x : Crossing p t.c j
      · exact Or.inr (l.1.1 j x)
      · simp only [write, x, if_false] at h1; exact Or.inl h1
    · exact Or.inr h1

/-- If one legal phase, started blank, leaves every one of the `n ≥ 1` sites
signed, then `n` is odd. So for even `n` no single phase bends all the sites,
whatever its length: Lemma 1 of Cardinal et al. does not hold in this model. -/
theorem all_bent_odd (n : Nat) (pos : 0 < n) (ts : List Turn) (l : LegalPhase n ts)
    (all : ∀ j : Int, 1 ≤ j → j ≤ (n : Int) → phase blank ts j ≠ none) : n % 2 = 1 := by
  cases ts with
  | nil => exact absurd rfl (all 1 (by omega) (by omega))
  | cons t ts =>
    have ev := first_even l.1
    have sy : ∀ j, phase blank (t :: ts) (t.c - j) = none ↔ phase blank (t :: ts) j = none := by
      refine written_sym ts (fold flat t) (write flat t blank) (sym_first t) fun j => ?_
      have x : Crossing flat t.c (t.c - j) ↔ Crossing flat t.c j := by
        simp only [Crossing, flat]
        constructor <;> intro ⟨a, _⟩ <;> exact ⟨by omega, by omega⟩
      simp only [write, blank]
      by_cases y : Crossing flat t.c j
      · simp [y, x.2 y]
      · have z : ¬ Crossing flat t.c (t.c - j) := fun z => y (x.1 z)
        simp [y, z]
    have sup : ∀ j, phase blank (t :: ts) j ≠ none → 1 ≤ j ∧ j ≤ (n : Int) := by
      intro j h
      rcases written_sup ts (fold flat t) (write flat t blank) l.2 j h with h1 | h1
      · by_cases x : Crossing flat t.c j
        · exact l.1.1 j x
        · simp [write, x, blank] at h1
      · exact h1
    have a1 := sup (t.c - 1) (fun h => all 1 (by omega) (by omega) ((sy 1).1 h))
    have a2 := sup (t.c - n) (fun h => all n (by omega) (by omega) ((sy n).1 h))
    omega

/-! ## The model is not vacuous: explicit legal programs meeting the bound -/

def T (c : Int) : Turn := ⟨c, true, true⟩

/-- Three one-turn phases make three mountains; `3 = 2·3/2`. -/
theorem tight_three : (∀ ph, ph ∈ [[T 2], [T 4], [T 6]] → LegalPhase 3 ph)
    ∧ cost [[T 2], [T 4], [T 6]] = 3
    ∧ ∀ j : Int, 1 ≤ j → j ≤ 3 → run blank [[T 2], [T 4], [T 6]] j = some true := by
  refine ⟨?_, rfl, ?_⟩
  · intro ph h
    simp only [List.mem_cons, List.mem_nil_iff, or_false] at h
    rcases h with h | h | h <;> subst h <;>
      refine ⟨⟨fun j x => ?_, fun j => ?_⟩, trivial⟩ <;>
      simp only [Crossing, flat, T] at * <;> omega
  · intro j h1 h2
    have : j = 1 ∨ j = 2 ∨ j = 3 := by omega
    rcases this with h | h | h <;> subst h <;> decide

/-- Seven mountains in six turns, `6 = 3·4/2`: one three-turn phase bending all
seven sites (four mountains, three valleys), then three single repairs. -/
def seven : List (List Turn) := [[T 8, T 4, T 2], [T 12], [T 6], [T 14]]

theorem act_T (c x : Int) : (T c).act x = if c < 2 * x then c - x else x := by
  simp [Turn.act, Turn.moves, T]

theorem tight_seven : (∀ ph, ph ∈ seven → LegalPhase 7 ph) ∧ cost seven = 6
    ∧ ∀ j : Int, 1 ≤ j → j ≤ 7 → run blank seven j = some true := by
  refine ⟨?_, rfl, ?_⟩
  · intro ph h
    simp only [seven, List.mem_cons, List.mem_nil_iff, or_false] at h
    rcases h with h | h | h | h <;> subst h
    · refine ⟨⟨fun j x => ?_, fun j => ?_⟩, ⟨fun j x => ?_, fun j => ?_⟩, ⟨fun j x => ?_, fun j => ?_⟩, trivial⟩ <;>
        simp only [Crossing, fold, flat, act_T] at * <;> (try simp only [T] at *) <;>
        (repeat' split at *) <;> omega
    all_goals
      refine ⟨⟨fun j x => ?_, fun j => ?_⟩, trivial⟩ <;>
      simp only [Crossing, flat, T] at * <;> omega
  · intro j h1 h2
    have : j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 ∨ j = 5 ∨ j = 6 ∨ j = 7 := by omega
    rcases this with h | h | h | h | h | h | h <;> subst h <;> decide

#print axioms all_bent_odd
#print axioms tight_three
#print axioms tight_seven
#print axioms pairing
#print axioms capacity
#print axioms capacity_turn
#print axioms once
#print axioms phase_local
#print axioms run_chain
#print axioms lower
#print axioms lower_uniform
#print axioms lower_pleat
#print axioms lower_partial

end Crease.Reset
