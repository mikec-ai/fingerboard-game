import Trim
import Light

/-!
# Directional moves on unequal panels

Strictly increasing natural coordinates P label cuts 0 through n. Every
interior cut carries a mandatory mark. Signs are fixed. All directed tests
use ordinal cut indices. Correspondence with the physical-coordinate
model includes unequal terminal panels and a mark meeting the paper edge.
-/
namespace Crease.Ordinal
open Crease.Light Crease.Mixed

structure Strip where
  n : Nat
  P : Nat → Nat
  m : Nat → Bool
  s : Nat → Bool
  inc : ∀ {i j}, i < j → P i < P j
  mark : ∀ {i}, 0 < i → i < n → m (P i) = true
  indexed : ∀ {u}, m u = true → ∃ i, P i = u

variable {p : Strip} {x y h a c i j k b : Nat}

private theorem le (p : Strip) {i j : Nat} (ij : i ≤ j) : p.P i ≤ p.P j := by
  rcases Nat.eq_or_lt_of_le ij with eq | lt
  · exact eq ▸ Nat.le_refl _
  · exact Nat.le_of_lt (p.inc lt)

private theorem lt {i j : Nat} (ij : p.P i < p.P j) : i < j :=
  Nat.lt_of_not_ge fun ji => Nat.not_le_of_lt ij (le p ji)

-- Within a valid opening the marked partner exists whenever its
-- reflected coordinate lies strictly before the other paper edge.
private theorem mateL (v : Valid p.m p.s (p.P x) (p.P y) (p.P h)) (yn : y ≤ p.n)
    (xi : x < i) (ih : i < h) (room : 2*p.P h < p.P i + p.P y) :
    ∃ j, h < j ∧ j < y ∧ p.P i + p.P j = 2*p.P h := by
  have hy := lt v.1.2.1
  have l := p.inc xi
  have r := p.inc ih
  have mark := p.mark (i:=i) (by omega) (by omega)
  have eq := v.1.2.2.2 (p.P i) (2*p.P h-p.P i) l r (by omega) (by omega)
  obtain ⟨j, pos⟩ := p.indexed (eq.symm.trans mark)
  exact ⟨j, lt (p:=p) (by omega), lt (p:=p) (by omega), by omega⟩

private theorem mateR (v : Valid p.m p.s (p.P x) (p.P y) (p.P h)) (yn : y ≤ p.n)
    (hj : h < j) (jy : j < y) (room : p.P x + p.P j < 2*p.P h) :
    ∃ i, x < i ∧ i < h ∧ p.P i + p.P j = 2*p.P h := by
  have l := p.inc hj
  have r := p.inc jy
  have mark := p.mark (i:=j) (by omega) (by omega)
  have eq := v.1.2.2.2 (2*p.P h-p.P j) (p.P j) (by omega) (by omega) r (by omega)
  obtain ⟨i, pos⟩ := p.indexed (eq.trans mark)
  exact ⟨i, lt (p:=p) (by omega), lt (p:=p) (by omega), by omega⟩

-- Count marks from the outside in. The first left mark is paired with
-- a right mark strictly inside the opposite end, leaving a smaller span.
private theorem roomL (v : Valid p.m p.s (p.P x) (p.P y) (p.P h)) (yn : y ≤ p.n)
    {a c : Nat} (xa : x ≤ a) (ah : a < h) (hc : h < c) (cy : c ≤ y)
    (room : 2*p.P h ≤ p.P a + p.P c) : 2*h ≤ a+c := by
  by_cases base : h ≤ a+1
  · omega
  have next := p.inc (show a < a+1 by omega)
  have last := le p cy
  obtain ⟨j, hj, jy, pair⟩ := mateL v yn (i:=a+1) (by omega) (by omega) (by omega)
  have jc : j < c := lt (p:=p) (by omega)
  have := roomL v yn (by omega) (Nat.lt_of_not_ge base) hj (by omega) (by omega)
  omega
termination_by h-a
decreasing_by omega

private theorem roomR (v : Valid p.m p.s (p.P x) (p.P y) (p.P h)) (yn : y ≤ p.n)
    {a c : Nat} (xa : x ≤ a) (ah : a < h) (hc : h < c) (cy : c ≤ y)
    (room : p.P a + p.P c ≤ 2*p.P h) : a+c ≤ 2*h := by
  by_cases base : c ≤ h+1
  · omega
  have next := p.inc (show c-1 < c by omega)
  have first := le p xa
  obtain ⟨i, xi, ih, pair⟩ := mateR v yn (j:=c-1) (by omega) (by omega) (by omega)
  have ai : a < i := lt (p:=p) (by omega)
  have := roomR v yn (by omega) ih (show h < c-1 by omega) (by omega) (by omega)
  omega
termination_by c-h
decreasing_by omega

theorem paired_indices (v : Valid p.m p.s (p.P x) (p.P y) (p.P h)) (yn : y ≤ p.n)
    (xi : x ≤ i) (ih : i < h) (hj : h < j) (jy : j ≤ y)
    (pair : p.P i + p.P j = 2*p.P h) : i+j = 2*h :=
  Nat.le_antisymm (roomR v yn xi ih hj jy (by omega)) (roomL v yn xi ih hj jy (by omega))

def Matched (p : Strip) (a h : Nat) : Prop :=
  ∀ i j, a < i → i < h → i+j = 2*h →
    p.P i + p.P j = 2*p.P h ∧ p.s (p.P i) ≠ p.s (p.P j)

-- Local directed tests. The outer inequality permits partial contact
-- in the final panel. No sign condition applies on that boundary.
def tests (p : Strip) : Tests where
  left x h := ∃ c, x+c = 2*h ∧ c ≤ p.n ∧ 2*p.P h ≤ p.P x + p.P c ∧ Matched p x h
  right y h := ∃ a, a+y = 2*h ∧ y ≤ p.n ∧ p.P a + p.P y ≤ 2*p.P h ∧ Matched p a h

-- Once all strict interior partners are fixed, a missed terminal
-- inequality would force an extra partner for a boundary index.
private theorem left_test (v : Valid p.m p.s (p.P x) (p.P y) (p.P h))
    (yn : y ≤ p.n) (room : 2*p.P h ≤ p.P x + p.P y) :
    L (tests p) x h ∧ 2*h ≤ x+y := by
  have xh := lt v.1.1
  have hy := lt v.1.2.1
  have fits := roomL v yn (Nat.le_refl _) xh hy (Nat.le_refl _) room
  let c := 2*h-x
  refine ⟨⟨xh, c, by omega, by omega, ?_, ?_⟩, fits⟩
  · apply Nat.le_of_not_lt
    intro miss
    have cy : c < y := lt (p:=p) (by omega)
    obtain ⟨i, xi, ih, pair⟩ := mateR v yn (j:=c) (by omega) cy miss
    have := paired_indices v yn (Nat.le_of_lt xi) ih (by omega) (Nat.le_of_lt cy) pair
    omega
  · intro i j xi ih sum
    have l := p.inc xi
    obtain ⟨q, hq, qy, eq⟩ := mateL v yn xi ih (by omega)
    have := paired_indices v yn (Nat.le_of_lt xi) ih hq (Nat.le_of_lt qy) eq
    obtain rfl : j = q := by omega
    exact ⟨eq, v.2 _ _ l (p.inc ih) (p.inc qy) eq (p.mark (by omega) (by omega))⟩

private theorem right_test (v : Valid p.m p.s (p.P x) (p.P y) (p.P h))
    (yn : y ≤ p.n) (room : p.P x + p.P y ≤ 2*p.P h) :
    R (tests p) y h ∧ x+y ≤ 2*h := by
  have xh := lt v.1.1
  have hy := lt v.1.2.1
  have fits := roomR v yn (Nat.le_refl _) xh hy (Nat.le_refl _) room
  let a := 2*h-y
  refine ⟨⟨hy, a, by omega, yn, ?_, ?_⟩, fits⟩
  · apply Nat.le_of_not_lt
    intro miss
    have xa : x < a := lt (p:=p) (by omega)
    obtain ⟨j, hj, jy, pair⟩ := mateL v yn xa (by omega) miss
    have := paired_indices v yn (Nat.le_of_lt xa) (by omega) hj (Nat.le_of_lt jy) pair
    omega
  · intro i j ai ih sum
    have hj : h < j := by omega
    have jy : j < y := by omega
    have r := p.inc jy
    obtain ⟨q, xq, qh, eq⟩ := mateR v yn hj jy (by omega)
    have := paired_indices v yn (Nat.le_of_lt xq) qh hj (Nat.le_of_lt jy) eq
    obtain rfl : i = q := by omega
    exact ⟨eq, v.2 _ _ (p.inc xq) (p.inc qh) r eq (p.mark (by omega) (by omega))⟩

-- Conversely the matched ordinal window covers every tested physical
-- point, in both directions. Requiring a mate only for marks on the
-- moving side would miss a stationary mark covered by an unmarked panel.
private theorem valid_of_matched (xa : x ≤ a) (ah : a < h) (ac : a+c = 2*h)
    (cy : c ≤ y) (yn : y ≤ p.n) (matched : Matched p a h)
    (cover : ∀ u w, p.P x < u → w < p.P y → u+w = 2*p.P h →
      p.P a < u ∧ w < p.P c) : Valid p.m p.s (p.P x) (p.P y) (p.P h) := by
  have xh := p.inc (show x < h by omega)
  have hy := p.inc (show h < y by omega)
  have right {u w : Nat} (xu : p.P x < u) (uh : u < p.P h) (wy : w < p.P y)
      (sum : u+w = 2*p.P h) (mu : p.m u = true) :
      p.m w = true ∧ p.s u ≠ p.s w := by
    obtain ⟨i, rfl⟩ := p.indexed mu
    have ai := lt (cover _ _ xu wy sum).1
    have ih := lt uh
    let j := 2*h-i
    obtain ⟨pair, opp⟩ := matched i j ai ih (by omega)
    have pos : p.P j = w := by omega
    rw [← pos]
    exact ⟨p.mark (by omega) (by omega), opp⟩
  refine ⟨⟨xh, hy, p.mark (by omega) (by omega), ?_⟩, ?_⟩
  · intro u w xu uh wy sum
    apply Bool.eq_iff_iff.mpr
    refine ⟨fun mu => (right xu uh wy sum mu).1, ?_⟩
    intro mw
    obtain ⟨j, rfl⟩ := p.indexed mw
    have jc := lt (cover _ _ xu wy sum).2
    have hj : h < j := lt (p:=p) (by omega)
    let i := 2*h-j
    obtain ⟨pair, _⟩ := matched i j (by omega) (by omega) (by omega)
    rw [← (show p.P i = u by omega)]
    exact p.mark (by omega) (by omega)
  · intro u w xu uh wy sum mu
    exact (right xu uh wy sum mu).2

theorem left_iff (yn : y ≤ p.n) :
    L (tests p) x h ∧ 2*h ≤ x+y ↔
    Valid p.m p.s (p.P x) (p.P y) (p.P h) ∧ 2*p.P h ≤ p.P x + p.P y := by
  constructor
  · rintro ⟨⟨xh, c, sum, _, room, matched⟩, fits⟩
    have cy : c ≤ y := by omega
    have := le p cy
    refine ⟨valid_of_matched (Nat.le_refl _) xh sum cy yn matched ?_, by omega⟩
    intro u w xu wy pair
    omega
  · rintro ⟨valid, room⟩
    exact left_test valid yn room

theorem right_iff (yn : y ≤ p.n) :
    R (tests p) y h ∧ x+y ≤ 2*h ↔
    Valid p.m p.s (p.P x) (p.P y) (p.P h) ∧ p.P x + p.P y ≤ 2*p.P h := by
  constructor
  · rintro ⟨⟨hy, a, sum, _, room, matched⟩, fits⟩
    have xa : x ≤ a := by omega
    have := le p xa
    refine ⟨valid_of_matched xa (by omega) sum (Nat.le_refl _) yn matched ?_, by omega⟩
    intro u w xu wy pair
    omega
  · rintro ⟨valid, room⟩
    exact right_test valid yn room

-- Bridge the whole unrestricted recurrence before applying normalization.
private theorem of_history {moves : Moves}
    (run : History p.m p.s (p.P x) (p.P y) moves) (yn : y ≤ p.n)
    (budget : moves.length ≤ k) : Plan (tests p) x y k := by
  induction k generalizing x y moves with
  | zero =>
    cases run with
    | done empty =>
      refine .done (Nat.le_of_not_lt ?_)
      intro gap
      exact empty ⟨p.P (x+1), p.inc (by omega), p.inc gap, p.mark (by omega) (by omega)⟩
    | turn => simp at budget
  | succ k ih =>
    cases run with
    | done empty =>
      refine .done (Nat.le_of_not_lt ?_)
      intro gap
      exact empty ⟨p.P (x+1), p.inc (by omega), p.inc gap, p.mark (by omega) (by omega)⟩
    | @turn _ _ u left tail valid room rest =>
      obtain ⟨h, rfl⟩ := p.indexed valid.1.2.2.1
      have hy := lt valid.1.2.1
      have size : tail.length ≤ k := by simpa using budget
      cases left
      · obtain ⟨turn, fits⟩ := right_test valid yn room
        exact .right turn fits (ih rest (by omega) size)
      · obtain ⟨turn, fits⟩ := left_test valid yn room
        exact .left turn fits (ih rest yn size)

theorem plan_iff (yn : y ≤ p.n) :
    Plan (tests p) x y k ↔
    ∃ moves, History p.m p.s (p.P x) (p.P y) moves ∧ moves.length ≤ k := by
  constructor
  · intro plan
    induction plan with
    | @done x y _ base =>
      refine ⟨[], .done ?_, Nat.zero_le _⟩
      rintro ⟨u, xu, uy, mark⟩
      obtain ⟨i, rfl⟩ := p.indexed mark
      have := lt xu
      have := lt uy
      omega
    | @left x h y k turn room _ ih =>
      obtain ⟨valid, legal⟩ := (left_iff yn).mp ⟨turn,room⟩
      obtain ⟨tail, run, size⟩ := ih yn
      exact ⟨(p.P h, true)::tail, .turn valid legal run, by simpa⟩
    | @right y h x k turn room _ ih =>
      obtain ⟨valid, legal⟩ := (right_iff yn).mp ⟨turn,room⟩
      have := turn.1
      obtain ⟨tail, run, size⟩ := ih (by omega)
      exact ⟨(p.P h, false)::tail, .turn valid legal run, by simpa⟩
  · rintro ⟨moves, run, size⟩
    exact of_history run yn size

theorem restricts (p : Strip) : Restricts (tests p) p.n := by
  intro x y a c k plan yn xa ac cy
  obtain ⟨moves, run, size⟩ := (plan_iff yn).mp plan
  obtain ⟨other, sub, cheaper⟩ := trim run (le p xa) (le p ac) (le p cy)
  exact (plan_iff (Nat.le_trans cy yn)).mpr ⟨other, sub, Nat.le_trans cheaper size⟩

theorem normalized (yn : y ≤ p.n) (positive : 0 < b) (wide : x+2*b ≤ y) :
    (∃ moves, History p.m p.s (p.P x) (p.P y) moves ∧ moves.length ≤ k) ↔
    Normal (tests p) b x y k :=
  (plan_iff yn).symm.trans (normalization (restricts p) yn positive wide)

-- Spell the tests in consecutive widths. For an interior left index
-- i paired with j, gap i and gap (j-1) are the inward-facing panels.
def gap (p : Strip) (i : Nat) := p.P (i+1) - p.P i

def EqualGaps (p : Strip) (a h : Nat) : Prop :=
  ∀ i j, a < i → i < h → i+j = 2*h →
    gap p i = gap p (j-1) ∧ p.s (p.P i) ≠ p.s (p.P j)

private theorem pair_le (matched : Matched p a h) (ai : a < i)
    (ih : i ≤ h) (sum : i+j = 2*h) : p.P i + p.P j = 2*p.P h := by
  by_cases strict : i < h
  · exact (matched i j ai strict sum).1
  · rw [show i = h by omega, show j = h by omega]
    omega

private theorem telescope (equal : EqualGaps p a h) {i j : Nat} (ai : a < i)
    (ih : i ≤ h) (sum : i+j = 2*h) : p.P i + p.P j = 2*p.P h := by
  by_cases strict : i < h
  · have next := telescope equal (i:=i+1) (j:=j-1) (by omega) (by omega) (by omega)
    have eq := (equal i j ai strict sum).1
    unfold gap at eq
    rw [show j-1+1 = j by omega] at eq
    have := p.inc (show i < i+1 by omega)
    have := p.inc (show j-1 < j by omega)
    omega
  · rw [show i = h by omega, show j = h by omega]
    omega
termination_by h-i
decreasing_by omega

theorem matched_iff : Matched p a h ↔ EqualGaps p a h := by
  constructor
  · intro matched i j ai ih sum
    obtain ⟨pair, opp⟩ := matched i j ai ih sum
    refine ⟨?_, opp⟩
    have := pair_le matched (i:=i+1) (j:=j-1) (by omega) (by omega) (by omega)
    unfold gap
    rw [show j-1+1 = j by omega]
    omega
  · intro equal i j ai ih sum
    exact ⟨telescope equal ai (Nat.le_of_lt ih) sum, (equal i j ai ih sum).2⟩

private theorem edge_iff (ah : a < h) (sum : a+c = 2*h) (matched : Matched p a h) :
    (2*p.P h ≤ p.P a + p.P c ↔ gap p a ≤ gap p (c-1)) ∧
    (p.P a + p.P c ≤ 2*p.P h ↔ gap p (c-1) ≤ gap p a) := by
  have := pair_le matched (i:=a+1) (j:=c-1) (by omega) (by omega) (by omega)
  have := p.inc (show a < a+1 by omega)
  have := p.inc (show c-1 < c by omega)
  unfold gap
  rw [show c-1+1 = c by omega]
  omega

theorem left_gaps (yn : y ≤ p.n) :
    Valid p.m p.s (p.P x) (p.P y) (p.P h) ∧ 2*p.P h ≤ p.P x + p.P y ↔
    x < h ∧ 2*h ≤ x+y ∧ EqualGaps p x h ∧ gap p x ≤ gap p (2*h-x-1) := by
  rw [← left_iff yn]
  constructor
  · rintro ⟨⟨xh, c, sum, _, room, matched⟩, fits⟩
    rw [show 2*h-x = c by omega]
    exact ⟨xh, fits, matched_iff.mp matched, (edge_iff xh sum matched).1.mp room⟩
  · rintro ⟨xh, fits, equal, widths⟩
    have matched := matched_iff.mpr equal
    have sum : x + (2*h-x) = 2*h := by omega
    exact ⟨⟨xh, 2*h-x, sum, by omega, (edge_iff xh sum matched).1.mpr widths, matched⟩, fits⟩

theorem right_gaps (yn : y ≤ p.n) :
    Valid p.m p.s (p.P x) (p.P y) (p.P h) ∧ p.P x + p.P y ≤ 2*p.P h ↔
    h < y ∧ x+y ≤ 2*h ∧ EqualGaps p (2*h-y) h ∧ gap p (y-1) ≤ gap p (2*h-y) := by
  rw [← right_iff yn]
  constructor
  · rintro ⟨⟨hy, a, sum, _, room, matched⟩, fits⟩
    rw [show 2*h-y = a by omega]
    exact ⟨hy, fits, matched_iff.mp matched, (edge_iff (by omega) sum matched).2.mp room⟩
  · rintro ⟨hy, fits, equal, widths⟩
    have matched := matched_iff.mpr equal
    have sum : (2*h-y)+y = 2*h := by omega
    exact ⟨⟨hy, 2*h-y, sum, yn, (edge_iff (by omega) sum matched).2.mpr widths, matched⟩, fits⟩

-- Density uses the same reflection tests. If three heavy centres fit
-- in b+1 positions, the three reflected marks form an odd opposition cycle.
private theorem heavy_span (big : Heavy (tests p) b h) :
    ∃ a, a+b < h ∧ Matched p a h := by
  rcases big with ⟨x, ⟨_, _, _, _, _, matched⟩, deep⟩ | ⟨y, ⟨_, a, sum, _, _, matched⟩, deep⟩
  · exact ⟨x, deep, matched⟩
  · exact ⟨a, by omega, matched⟩

theorem density (ah : a < h) (hc : h < c)
    (one : Heavy (tests p) b a) (two : Heavy (tests p) b h) (three : Heavy (tests p) b c) :
    a+b < c := by
  apply Nat.lt_of_not_ge
  intro close
  obtain ⟨u, ua, first⟩ := heavy_span one
  obtain ⟨v, vh, middle⟩ := heavy_span two
  obtain ⟨w, wc, last⟩ := heavy_span three
  let i := a+h-c
  let j := a+c-h
  let k := h+c-a
  have ij := (first i j (by omega) (by omega) (by omega)).2
  have ik := (middle i k (by omega) (by omega) (by omega)).2
  have jk := (last j k (by omega) (by omega) (by omega)).2
  exact ij ((Bool.eq_not_of_ne ik).trans (Bool.eq_not_of_ne jk).symm)

#print axioms paired_indices
#print axioms left_iff
#print axioms right_iff
#print axioms plan_iff
#print axioms restricts
#print axioms normalized
#print axioms matched_iff
#print axioms left_gaps
#print axioms right_gaps
#print axioms density
end Crease.Ordinal
