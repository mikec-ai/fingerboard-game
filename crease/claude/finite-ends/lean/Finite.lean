import Reset

/-!
# Finite strips: every layer at the hinge folds, complete unfolds (model B)

The strip is the segment `[0, n+1]` with sites `1..n`.  We reuse the coordinate
model of `Reset.lean` (`Shape`, `Turn`, `fold`, `Crossing`, `mark`), with two
changes that make the ends finite:

* a turn writes only at sites: `writeB` ignores every material index outside
  `1..n` (indices outside `0..n+1` are phantom and are never read);
* legality asks only that the hinge is at an integer (`c` even) and that no real
  panel `[j, j+1]`, `0 ≤ j ≤ n`, has the hinge in its interior.  There is no
  condition about the ends: a paper end may lie at the hinge, or beyond it.

The pairing lemma of the infinite line is false here.  What survives is the
alternation of crossings along the material: in one turn the correct writes
exceed the incorrect ones by at most one.  With capacity this gives, for a
`k`-turn phase taking `L` wrong sites to `M`,

    L - M ≤ 2^(k-1)   and   L - M ≤ M + k,

and from these alone a quadratic-logarithm lower bound with constant `1/4`.
-/

namespace Crease.Finite
open Crease.Reset

def writeB (n : Nat) (p : Shape) (t : Turn) (σ : Signs) : Signs :=
  fun j => if 1 ≤ j ∧ j ≤ (n : Int) ∧ Crossing p t.c j then some (mark p t j) else σ j

/-- Finite-strip legality: an integer hinge that is not inside a real panel. -/
def LegalB (n : Nat) (p : Shape) (t : Turn) : Prop :=
  t.c % 2 = 0 ∧ ∀ j : Int, 0 ≤ j → j ≤ (n : Int) → p j + p (j+1) ≠ t.c

def LegalFromB (n : Nat) : Shape → List Turn → Prop
  | _, [] => True
  | p, t :: ts => LegalB n p t ∧ LegalFromB n (fold p t) ts

def signsFromB (n : Nat) : Shape → Signs → List Turn → Signs
  | _, σ, [] => σ
  | p, σ, t :: ts => signsFromB n (fold p t) (writeB n p t σ) ts

def LegalPhaseB (n : Nat) (ts : List Turn) : Prop := LegalFromB n flat ts
def phaseB (n : Nat) (σ : Signs) (ts : List Turn) : Signs := signsFromB n flat σ ts

def runB (n : Nat) (σ : Signs) : List (List Turn) → Signs
  | [] => σ
  | ph :: rest => runB n (phaseB n σ ph) rest

/-! ## Invariants -/

/-- Real panels have unit length. -/
def UnitB (n : Nat) (p : Shape) : Prop :=
  ∀ j : Int, 0 ≤ j → j ≤ (n : Int) → p (j+1) = p j + 1 ∨ p (j+1) = p j - 1
/-- World position and material index have the same parity. -/
def Par (p : Shape) : Prop := ∀ j : Int, (p j - j) % 2 = 0

theorem unitB_flat (n : Nat) : UnitB n flat := fun _ _ _ => Or.inl rfl
theorem par_flat : Par flat := fun j => by simp [flat]

theorem unitB_fold {n : Nat} {p : Shape} {t : Turn} (u : UnitB n p) (l : LegalB n p t) :
    UnitB n (fold p t) := by
  intro j h0 hn
  have h1 := u j h0 hn
  have h2 := l.2 j h0 hn
  rcases t with ⟨c, r, up⟩
  simp only [fold, Turn.act, Turn.moves] at *
  cases r <;> simp <;> split <;> split <;> omega

theorem par_fold {p : Shape} {t : Turn} (h : Par p) (e : t.c % 2 = 0) : Par (fold p t) := by
  intro j
  have h1 := h j
  simp only [fold, Turn.act]
  split <;> omega

/-! ## Alternation of crossings along the material -/

def upI (p : Shape) (c j : Int) : Nat := if Crossing p c j ∧ p (j-1) < p j then 1 else 0
def dnI (p : Shape) (c j : Int) : Nat := if Crossing p c j ∧ ¬ p (j-1) < p j then 1 else 0
/-- Panel `[j, j+1]` lies to the right of the hinge. -/
def sideI (p : Shape) (c j : Int) : Nat := if c < p j + p (j+1) then 1 else 0

theorem alt_step {p : Shape} {c j : Int}
    (h1 : p j = p (j-1) + 1 ∨ p j = p (j-1) - 1) (h2 : p (j+1) = p j + 1 ∨ p (j+1) = p j - 1)
    (n1 : p (j-1) + p j ≠ c) (n2 : p j + p (j+1) ≠ c) :
    upI p c j + sideI p c (j-1) = dnI p c j + sideI p c j := by
  have e : j - 1 + 1 = j := by omega
  simp only [upI, dnI, sideI, Crossing, e]
  (repeat' split) <;> omega

theorem alt {n : Nat} {p : Shape} {c : Int} (u : UnitB n p)
    (l : ∀ j : Int, 0 ≤ j → j ≤ (n : Int) → p j + p (j+1) ≠ c) :
    ∀ m : Nat, m ≤ n → wsum (upI p c) 1 m + sideI p c 0 = wsum (dnI p c) 1 m + sideI p c m := by
  intro m
  induction m with
  | zero => intro _; simp [wsum]
  | succ m ih =>
    intro hm
    have ih' := ih (by omega)
    have e1 : ((m + 1 : Nat) : Int) = 1 + (m : Int) := by omega
    have e2 : (1 + (m : Int)) - 1 = m := by omega
    have e3 : (1 + (m : Int)) - 1 + 1 = 1 + (m : Int) := by omega
    have u1 := u ((1 + (m : Int)) - 1) (by omega) (by omega)
    have u2 := u (1 + (m : Int)) (by omega) (by omega)
    have l1 := l ((1 + (m : Int)) - 1) (by omega) (by omega)
    have l2 := l (1 + (m : Int)) (by omega) (by omega)
    rw [e3] at u1 l1
    have st := alt_step (p := p) (c := c) (j := 1 + (m : Int)) u1 u2 l1 l2
    rw [e2] at st
    simp only [wsum, e1]
    omega

theorem sideI_le (p : Shape) (c j : Int) : sideI p c j ≤ 1 := by
  simp only [sideI]; split <;> omega

section
variable (a b : Bool)

theorem good_eq {p : Shape} (t : Turn) (h : Par p) (j : Int) :
    good (target a b) p t j
      = if t.up = target a b (t.c / 2) then upI p t.c j else dnI p t.c j := by
  by_cases cr : Crossing p t.c j
  · have hp := h j
    have hc := cr.1
    have tj : target a b j = target a b (t.c / 2) := by
      simp only [target]
      have : j % 2 = 0 ↔ (t.c / 2) % 2 = 0 := by omega
      simp [this]
    simp only [good, upI, dnI, mark, cr, true_and, tj]
    generalize target a b (t.c / 2) = x
    by_cases lt : p (j-1) < p j <;> cases hu : t.up <;> cases x <;> simp [lt]
  · simp [good, upI, dnI, cr]

theorem bad_eq {p : Shape} (t : Turn) (h : Par p) (j : Int) :
    bad (target a b) p t j
      = if t.up = target a b (t.c / 2) then dnI p t.c j else upI p t.c j := by
  by_cases cr : Crossing p t.c j
  · have hp := h j
    have hc := cr.1
    have tj : target a b j = target a b (t.c / 2) := by
      simp only [target]
      have : j % 2 = 0 ↔ (t.c / 2) % 2 = 0 := by omega
      simp [this]
    simp only [bad, upI, dnI, mark, cr, true_and, tj]
    generalize target a b (t.c / 2) = x
    by_cases lt : p (j-1) < p j <;> cases hu : t.up <;> cases x <;> simp [lt]
  · simp [bad, upI, dnI, cr]

/-- **One turn on a finite strip**: correct writes exceed incorrect writes by at
most one (and conversely), for the uniform string and the pleat. -/
theorem turn_alt {n : Nat} {p : Shape} {t : Turn} (u : UnitB n p) (h : Par p) (l : LegalB n p t) :
    cnt n (good (target a b) p t) ≤ cnt n (bad (target a b) p t) + 1
    ∧ cnt n (bad (target a b) p t) ≤ cnt n (good (target a b) p t) + 1 := by
  have al : wsum (fun j => upI p t.c j) 1 n + sideI p t.c 0
      = wsum (fun j => dnI p t.c j) 1 n + sideI p t.c n := alt u l.2 n (Nat.le_refl _)
  have s0 := sideI_le p t.c 0
  have sn := sideI_le p t.c n
  have eg : cnt n (good (target a b) p t)
      = wsum (fun j => if t.up = target a b (t.c / 2) then upI p t.c j else dnI p t.c j) 1 n :=
    wsum_congr fun j _ _ => good_eq a b t h j
  have eb : cnt n (bad (target a b) p t)
      = wsum (fun j => if t.up = target a b (t.c / 2) then dnI p t.c j else upI p t.c j) 1 n :=
    wsum_congr fun j _ _ => bad_eq a b t h j
  rw [eg, eb]
  by_cases e : t.up = target a b (t.c / 2)
  · simp only [e, if_true]; constructor <;> omega
  · simp only [e, if_false]; constructor <;> omega

end

/-! ## Writes within a phase -/

section
variable (τ : Int → Bool)

theorem ok_writeB (n : Nat) (p : Shape) (t : Turn) (σ : Signs) (j : Int) :
    ok τ (writeB n p t σ) j ≤ ok τ σ j + good τ p t j := by
  simp only [ok, good, writeB]
  by_cases h : Crossing p t.c j
  · by_cases e : mark p t j = τ j <;> by_cases r : 1 ≤ j ∧ j ≤ (n : Int) <;> simp [h, e, r] <;> split <;> omega
  · simp [h]

theorem bendB {p : Shape} {t : Turn} {j : Int}
    (h1 : p (j+1) = p j + 1 ∨ p (j+1) = p j - 1) (h2 : p j = p (j-1) + 1 ∨ p j = p (j-1) - 1)
    (h : Crossing p t.c j) : fold p t (j-1) = fold p t (j+1) := by
  obtain ⟨h3, h4⟩ := h
  rcases t with ⟨c, r, up⟩
  simp only [fold, Turn.act, Turn.moves] at *
  cases r <;> simp <;> split <;> split <;> omega

/-- Incorrect writes stay until the end of the phase. -/
theorem stuck_writeB {n : Nat} {p : Shape} (t : Turn) (σ : Signs) (u : UnitB n p) (j : Int)
    (j1 : 1 ≤ j) (jn : j ≤ (n : Int)) :
    stuck τ p σ j + bad τ p t j ≤ stuck τ (fold p t) (writeB n p t σ) j := by
  have r : 1 ≤ j ∧ j ≤ (n : Int) := ⟨j1, jn⟩
  by_cases h : Crossing p t.c j
  · have ne : p (j-1) ≠ p (j+1) := by have := h.2; omega
    have u2 := u (j-1) (by omega) (by omega)
    rw [show j - 1 + 1 = j by omega] at u2
    have b := bendB (u j (by omega) jn) u2 h
    by_cases e : mark p t j = !τ j <;> simp [stuck, bad, writeB, h, e, ne, b, j1, jn]
  · by_cases e : p (j-1) = p (j+1)
    · have e' : fold p t (j-1) = fold p t (j+1) := by simp only [fold, e]
      simp [stuck, bad, writeB, h, e, e']
    · simp [stuck, bad, h, e]

end

/-- Everything after the first turn of a phase.  `G` correct writes, `D`
incorrect writes; each later turn has `G_turn ≤ D_turn + 1`. -/
theorem tailB (n : Nat) (a b : Bool) : ∀ (ts : List Turn) (p : Shape) (σ : Signs) (i : Nat),
    UnitB n p → Par p → Mult n (i+1) p → LegalFromB n p ts →
    ∃ G D, cnt n (ok (target a b) (signsFromB n p σ ts)) ≤ cnt n (ok (target a b) σ) + G
      ∧ cnt n (stuck (target a b) p σ) + D ≤ cnt n (anti (target a b) (signsFromB n p σ ts))
      ∧ G ≤ D + ts.length
      ∧ 2 * G + 2^(i+1) ≤ 2^(i + 1 + ts.length) := by
  intro ts
  induction ts with
  | nil =>
    intro p σ i _ _ _ _
    exact ⟨0, 0, Nat.le_refl _, wsum_le fun j _ _ => stuck_le _ p σ j, Nat.le_refl _, by simp⟩
  | cons t ts ih =>
    intro p σ i u par m l
    obtain ⟨lt, lts⟩ := l
    obtain ⟨G, D, h1, h2, h3, h4⟩ := ih (fold p t) (writeB n p t σ) (i+1) (unitB_fold u lt)
      (par_fold par lt.1) (mult_fold t m) lts
    have al := turn_alt a b u par lt
    have cap := turn_capacity (target a b) t m
    have w1 : cnt n (ok (target a b) (writeB n p t σ))
        ≤ cnt n (fun j => ok (target a b) σ j + good (target a b) p t j) :=
      wsum_le fun j _ _ => ok_writeB _ n p t σ j
    have w3 : cnt n (fun j => stuck (target a b) p σ j + bad (target a b) p t j)
        ≤ cnt n (stuck (target a b) (fold p t) (writeB n p t σ)) :=
      wsum_le fun j hj1 hj2 => stuck_writeB _ t σ u j hj1 (by omega)
    simp only [cnt, wsum_add] at w1 w3
    have e1 : i + 1 + 1 + ts.length = i + 1 + (ts.length + 1) := by omega
    rw [e1] at h4
    have p2 : 2^(i+1) = 2 * 2^i := by rw [Nat.pow_succ]; omega
    have p3 : 2^(i+1+1) = 2 * 2^(i+1) := by rw [Nat.pow_succ]; omega
    simp only [cnt] at *
    refine ⟨cnt n (good (target a b) p t) + G, cnt n (bad (target a b) p t) + D, ?_, ?_, ?_, ?_⟩ <;>
      simp only [signsFromB, List.length_cons, cnt] <;> omega

/-- One whole phase on a finite strip. -/
theorem phase_countB (n : Nat) (a b : Bool) (σ : Signs) (t : Turn) (ts : List Turn)
    (l : LegalPhaseB n (t :: ts)) :
    ∃ g d G D, g + d ≤ 1 ∧ 2 * G + 2 ≤ 2^(ts.length + 1) ∧ G ≤ D + ts.length
      ∧ cnt n (ok (target a b) (phaseB n σ (t :: ts))) ≤ cnt n (ok (target a b) σ) + g + G
      ∧ d + D ≤ cnt n (anti (target a b) (phaseB n σ (t :: ts))) := by
  obtain ⟨lt, lts⟩ := l
  obtain ⟨G, D, h1, h2, h3, h4⟩ := tailB n a b ts (fold flat t) (writeB n flat t σ) 0
    (unitB_fold (unitB_flat n) lt) (par_fold par_flat lt.1) (mult_fold t (mult_flat n)) lts
  have cap := turn_capacity (target a b) t (mult_flat n)
  rw [Nat.pow_zero] at cap
  have w1 : cnt n (ok (target a b) (writeB n flat t σ))
      ≤ cnt n (fun j => ok (target a b) σ j + good (target a b) flat t j) :=
    wsum_le fun j _ _ => ok_writeB _ n flat t σ j
  have w3 : cnt n (fun j => stuck (target a b) flat σ j + bad (target a b) flat t j)
      ≤ cnt n (stuck (target a b) (fold flat t) (writeB n flat t σ)) :=
    wsum_le fun j hj1 hj2 => stuck_writeB _ t σ (unitB_flat n) j hj1 (by omega)
  simp only [cnt, wsum_add] at w1 w3
  rw [show 0 + 1 + ts.length = ts.length + 1 by omega] at h4
  simp only [cnt] at *
  refine ⟨cnt n (good (target a b) flat t), cnt n (bad (target a b) flat t), G, D, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first | omega | (simp only [phaseB, signsFromB, cnt]; omega)

/-! ## The two progress inequalities, and the arithmetic -/

/-- A paid phase on a finite strip, from `L` wrong sites to `M`. -/
structure PhaseB (L M k : Nat) : Prop where
  paid : 0 < k
  capacity : L - M ≤ 2^(k-1)
  covered : L - M ≤ M + k

inductive RunB : Nat → Nat → Nat → Prop where
  | empty {L : Nat} : RunB L L 0
  | next {L M R k c : Nat} (phase : PhaseB L M k) (tail : RunB M R c) : RunB L R (k+c)

/-- **The local inequalities for a finite strip**, for any nonempty legal
phase, any starting signs and any target of period two. -/
theorem phase_localB (n : Nat) (a b : Bool) (σ : Signs) (ts : List Turn) (ne : ts ≠ [])
    (l : LegalPhaseB n ts) :
    PhaseB (wrong a b n σ) (wrong a b n (phaseB n σ ts)) ts.length := by
  cases ts with
  | nil => exact absurd rfl ne
  | cons t ts =>
    obtain ⟨g, d, G, D, h1, h2, h3, h4, h5⟩ := phase_countB n a b σ t ts l
    have c1 := ok_miss (target a b) σ n
    have c2 := ok_miss (target a b) (phaseB n σ (t :: ts)) n
    have c3 : cnt n (anti (target a b) (phaseB n σ (t :: ts)))
        ≤ cnt n (miss (target a b) (phaseB n σ (t :: ts))) :=
      wsum_le fun j _ _ => anti_le _ _ j
    rw [Nat.pow_succ] at h2
    constructor
    · simp
    · simp only [wrong, List.length_cons, Nat.add_sub_cancel, cnt] at *
      omega
    · simp only [wrong, List.length_cons, cnt] at *
      omega

open Crease.Potential in
theorem weight_le (K i : Nat) : weight K i ≤ 2^K := by
  induction K with
  | zero => simp [weight]
  | succ K ih =>
    rw [weight, Nat.pow_succ]
    split
    · omega
    · have : K + 2 ≤ 2 * 2^K := by
        have := Nat.lt_two_pow_self (n := K)
        omega
      omega

open Crease.Potential in
theorem total_step (K a r : Nat) : total K (a + r) ≤ total K a + r * 2^K := by
  induction r with
  | zero => simp
  | succ r ih =>
    have w := weight_le K (a + r)
    rw [← Nat.add_assoc, total, Nat.succ_mul]
    omega

open Crease.Potential in
theorem total_mono (K : Nat) {i j : Nat} (le : i ≤ j) : total K i ≤ total K j := by
  induction le with
  | refl => exact Nat.le_refl _
  | step h ih => rw [total]; omega

open Crease.Potential in
/-- A finite-strip phase lowers the scaled potential by less than `2k`. -/
theorem phaseB_drop {L M k K : Nat} (ph : PhaseB L M k) (scale : k - 1 ≤ K) :
    total K (L+1) ≤ total K (M+1) + (2*k) * 2^K := by
  have pk := ph.paid
  have step := total_step K (M+1) (k-1)
  have e : M + 1 + (k - 1) = M + (k-1) + 1 := by omega
  rw [e] at step
  have m1 : (k-1) * 2^K + k * 2^K ≤ (2*k) * 2^K := by
    rw [← Nat.add_mul]; exact Nat.mul_le_mul_right _ (by omega)
  by_cases small : L ≤ M + (k-1)
  · have := total_mono K (show L + 1 ≤ M + (k-1) + 1 by omega)
    have : 0 ≤ k * 2^K := Nat.zero_le _
    omega
  · have inner : Phase L (M + (k-1)) k := by
      refine ⟨pk, ?_, ?_⟩
      · have := ph.capacity; omega
      · have := ph.covered; omega
    have := phase_drop inner scale
    omega

open Crease.Potential in
theorem runB_drop {L R c K : Nat} (run : RunB L R c) (scale : c ≤ K) :
    total K (L+1) ≤ total K (R+1) + (2*c) * 2^K := by
  induction run with
  | empty => simp
  | next phase _ ih =>
    have := phaseB_drop phase (K := K) (by omega)
    have := ih (by omega)
    rw [Nat.mul_add, Nat.add_mul]
    omega

open Crease.Potential in
theorem at_leastB {L m c : Nat} (start : 2^m - 1 ≤ L) (run : RunB L 0 c) :
    m * (m+1) / 2 ≤ 2 * c := by
  let K := m + c
  have bound := runB_drop run (K := K) (by omega)
  have reach := total_mono K (show 2^m ≤ L + 1 by omega)
  rw [initial (show m ≤ K by omega)] at reach
  rw [show 0 + 1 = 1 by rfl] at bound
  have scaled : triangle m * 2^K ≤ (2*c) * 2^K := by omega
  have le := Nat.le_of_mul_le_mul_right scaled (Nat.pow_pos (by decide))
  rw [← twice_triangle]
  omega

/-! ## End to end -/

theorem run_chainB (n : Nat) (a b : Bool) : ∀ (prog : List (List Turn)) (σ : Signs),
    (∀ ph, ph ∈ prog → LegalPhaseB n ph) →
    RunB (wrong a b n σ) (wrong a b n (runB n σ prog)) (cost prog) := by
  intro prog
  induction prog with
  | nil => intro σ _; exact .empty
  | cons ph rest ih =>
    intro σ l
    have tl := ih (phaseB n σ ph) (fun q hq => l q (List.mem_cons_of_mem _ hq))
    cases ph with
    | nil =>
      simp only [runB, cost, List.length_nil, Nat.zero_add]
      exact tl
    | cons t ts =>
      exact .next (phase_localB n a b σ (t :: ts) (by simp) (l _ (List.mem_cons_self ..))) tl

/-- **Finite strip, end to end.**  On the segment `[0, n+1]` with sites `1..n`,
`n ≥ 2^m - 1`, any program of legal all-layers phases with complete unfolds
that takes the blank strip to the requested period-two string makes at least
`m(m+1)/4` turns. -/
theorem lowerB (m n : Nat) (a b : Bool) (prog : List (List Turn)) (size : 2^m - 1 ≤ n)
    (legal : ∀ ph, ph ∈ prog → LegalPhaseB n ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ (n : Int) → runB n blank prog j = some (target a b j)) :
    m * (m+1) / 2 ≤ 2 * cost prog := by
  have chain := run_chainB n a b prog blank legal
  rw [wrong_blank, wrong_done a b n _ done] at chain
  exact at_leastB size chain

theorem lowerB_uniform (m : Nat) (prog : List (List Turn))
    (legal : ∀ ph, ph ∈ prog → LegalPhaseB (2^m - 1) ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ ((2^m - 1 : Nat) : Int) → runB (2^m - 1) blank prog j = some true) :
    m * (m+1) / 2 ≤ 2 * cost prog :=
  lowerB m (2^m - 1) true true prog (Nat.le_refl _) legal
    (fun j h1 h2 => by rw [done j h1 h2]; simp [target])

theorem lowerB_pleat (m : Nat) (prog : List (List Turn))
    (legal : ∀ ph, ph ∈ prog → LegalPhaseB (2^m - 1) ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ ((2^m - 1 : Nat) : Int) →
      runB (2^m - 1) blank prog j = some (decide (j % 2 = 1))) :
    m * (m+1) / 2 ≤ 2 * cost prog :=
  lowerB m (2^m - 1) false true prog (Nat.le_refl _) legal
    (fun j h1 h2 => by
      rw [done j h1 h2]; simp only [target]
      by_cases e : j % 2 = 0
      · have : ¬ j % 2 = 1 := by omega
        simp [e, this]
      · have : j % 2 = 1 := by omega
        simp [e, this])


/-! ## The finite strip really is cheaper: five mountains in four turns -/

/-- A turn moving the left side. -/
def Lt (c : Int) : Turn := ⟨c, false, true⟩

/-- Hinges 2, 4, 5 without unfolding (four mountains and one valley: an
imbalance of three, impossible on the infinite line), then hinge 3. -/
def five : List (List Turn) := [[Lt 4, Lt 8, Lt 10], [Lt 6]]

theorem act_Lt (c x : Int) : (Lt c).act x = if 2 * x < c then c - x else x := by
  simp [Turn.act, Turn.moves, Lt]

theorem five_finite : (∀ ph, ph ∈ five → LegalPhaseB 5 ph) ∧ cost five = 4
    ∧ ∀ j : Int, 1 ≤ j → j ≤ 5 → runB 5 blank five j = some true := by
  refine ⟨?_, rfl, ?_⟩
  · intro ph h
    simp only [five, List.mem_cons, List.mem_nil_iff, or_false] at h
    rcases h with h | h <;> subst h
    · refine ⟨⟨by decide, fun j _ _ => ?_⟩, ⟨by decide, fun j _ _ => ?_⟩, ⟨by decide, fun j _ _ => ?_⟩, trivial⟩ <;>
        simp only [fold, flat, act_Lt] <;> (try simp only [Lt]) <;> (repeat' split) <;> omega
    · refine ⟨⟨by decide, fun j _ _ => ?_⟩, trivial⟩
      simp only [flat, Lt]; omega
  · intro j h1 h2
    have : j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 ∨ j = 5 := by omega
    rcases this with h | h | h | h | h <;> subst h <;> decide

/-- On the infinite line five mountains need five turns (from `Reset.lower_partial`). -/
theorem five_infinite (prog : List (List Turn)) (legal : ∀ ph, ph ∈ prog → LegalPhase 5 ph)
    (done : ∀ j : Int, 1 ≤ j → j ≤ 5 → run blank prog j = some true) : 5 ≤ cost prog := by
  have h := lower_partial 2 5 2 true true prog (by decide) (by decide) legal
    (fun j h1 h2 => by rw [done j h1 h2]; simp [target])
  have t : Potential.triangle 2 = 3 := by decide
  rw [t] at h
  omega

#print axioms turn_alt
#print axioms phase_localB
#print axioms phaseB_drop
#print axioms at_leastB
#print axioms lowerB
#print axioms lowerB_uniform
#print axioms lowerB_pleat
#print axioms five_finite
#print axioms five_infinite

end Crease.Finite
