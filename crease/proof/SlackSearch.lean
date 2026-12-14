import Slack
import Directed

/-!
# Capacity-pruned exact budget decision

The executable reference searches surviving panel counts from smallest
to largest. It uses verified directional extents. At equal counts it tries
only the side with the shorter end panel, moving the left on equality.
-/
namespace Crease.Slack
open Crease.Mixed Crease.Ordinal Crease.Light

variable {p : Strip} {n v d x y h k : Nat}

-- k is the budget AFTER the candidate turn. Empty even before geometry
-- when ceil(n/2) exceeds the allowed survivor width.
def band (n k : Nat) : List Nat :=
  List.range' ((n+1)/2) (min n (2^k+1) - (n+1)/2)

theorem mem_band : v ∈ band n k ↔ v < n ∧ n ≤ 2*v ∧ v ≤ 2^k := by
  rw [band, List.mem_range']
  simp only [Nat.one_mul]
  constructor
  · rintro ⟨i, hi, eq⟩
    omega
  · intro fits
    exact ⟨v - (n+1)/2, by omega, by omega⟩

theorem flap_iff (dn : d ≤ n) :
    n-d ∈ band n k ↔ max 1 (n-2^k) ≤ d ∧ d ≤ n/2 := by
  rw [mem_band]
  omega

theorem branches (cap : n ≤ 2^(k+1)) : (band n k).length ≤ slack n (k+1)/2 + 1 := by
  rw [band, List.length_range', slack, Nat.pow_succ]
  rw [Nat.pow_succ] at cap
  omega

theorem only_half (tight : n = 2^(k+1)) : band n k = [2^k] := by
  rw [band]
  rw [Nat.pow_succ] at tight
  have : 0 < 2^k := Nat.pow_pos (by decide)
  rw [show (n+1)/2 = 2^k by omega, show min n (2^k+1) - 2^k = 1 by omega]
  rfl

-- When the two counts are equal a valid opening already forces all
-- interior panels to mirror. Only the outer two widths decide the side.
private theorem prefer_left (yn : y ≤ p.n) (mid : x+y = 2*h)
    (turn : L (tests p) x h) : gap p x ≤ gap p (y-1) := by
  obtain ⟨_, _, _, edge⟩ := (left_gaps yn).mp ((left_iff yn).mp ⟨turn,by omega⟩)
  rw [show 2*h-x = y by omega] at edge
  exact edge

-- If right would work but the rule prefers left, both physical lengths
-- coincide. Reflect the actual right-first suffix while inverting each
-- sign. The new suffix agrees with the SAME original full labelling.
theorem tie_left (yn : y ≤ p.n) (mid : x+y = 2*h) (prefer : gap p x ≤ gap p (y-1))
    (turn : R (tests p) y h) (rest : Plan (tests p) x h k) :
    L (tests p) x h ∧ Plan (tests p) h y k := by
  obtain ⟨valid, right⟩ := (right_iff (x:=x) yn).mp ⟨turn,by omega⟩
  obtain ⟨hy, _, equal, _⟩ := (right_gaps yn).mp ⟨valid,right⟩
  rw [show 2*h-y = x by omega] at equal
  have pair := (left_gaps (x:=x) (h:=h) yn).mpr
    ⟨by omega, by omega, equal, by rw [show 2*h-x = y by omega]; exact prefer⟩
  have left := pair.2
  have flip : Reflection p.m p.s (p.P x) (p.P h) (p.P h) (p.P y) (2*p.P h) := by
    refine ⟨by omega, by omega, ?_⟩
    intro u w xu uh sum
    exact ⟨valid.1.2.2.2 u w xu uh (by omega) sum, valid.2 u w xu uh (by omega) sum⟩
  obtain ⟨moves, run, size⟩ := (plan_iff (show h ≤ p.n by omega)).mp rest
  obtain ⟨other, child, same⟩ := reflect_history run flip
  exact ⟨((left_iff yn).mpr pair).1, (plan_iff yn).mpr ⟨other, child, by omega⟩⟩

-- Positive counts and the room inequality are supplied by the band.
def search (g : Nat → Nat) (s : Nat → Bool) (n x y : Nat) : Nat → Bool
  | 0 => decide (y = x+1)
  | k+1 => decide (y = x+1) || (band (y-x) k).any fun v =>
    (decide (y-v ≠ x+v ∨ g x ≤ g (y-1)) &&
      decide (y-v-x ≤ extent g s n (y-v) true) && search g s n (y-v) y k) ||
    (decide (y-v ≠ x+v ∨ g (y-1) < g x) &&
      decide (y-(x+v) ≤ extent g s n (x+v) false) && search g s n x (x+v) k)

private theorem testL (yn : y ≤ p.n) (xh : x < h) (room : 2*h ≤ x+y) :
    h-x ≤ extent (gap p) (p.s ∘ p.P) p.n h true ↔ L (tests p) x h := by
  have iff := (left_limit (x:=x) (h:=h) yn).symm.trans (left_iff yn).symm
  simpa [xh,room] using iff

private theorem testR (yn : y ≤ p.n) (hy : h < y) (room : x+y ≤ 2*h) :
    y-h ≤ extent (gap p) (p.s ∘ p.P) p.n h false ↔ R (tests p) y h := by
  have iff := (right_limit (x:=x) (h:=h) yn).symm.trans (right_iff yn).symm
  simpa [hy,room] using iff

theorem search_iff (xy : x < y) (yn : y ≤ p.n) :
    search (gap p) (p.s ∘ p.P) p.n x y k = true ↔ Plan (tests p) x y k := by
  induction k generalizing x y with
  | zero =>
    simp only [search, decide_eq_true_eq]
    constructor
    · intro eq
      exact .done (by omega)
    · intro plan
      cases plan
      omega
  | succ k ih =>
    simp only [search, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      List.any_eq_true, mem_band]
    constructor
    · rintro (done | ⟨v, ⟨shrink, fit, cap⟩, ⟨⟨_, limit⟩, tail⟩ | ⟨⟨_, limit⟩, tail⟩⟩)
      · exact .done (by omega)
      · exact .left ((testL yn (by omega) (by omega)).mp limit) (by omega)
          ((ih (by omega) yn).mp tail)
      · exact .right ((testR (x:=x) yn (by omega) (by omega)).mp limit) (by omega)
          ((ih (by omega) (by omega)).mp tail)
    · intro plan
      cases plan with
      | done base => exact Or.inl (by omega)
      | @left _ h _ _ turn room rest =>
        have xh := turn.1
        have cap := capacity (by omega) yn rest
        refine Or.inr ⟨y-h, ⟨by omega, by omega, cap⟩, Or.inl ?_⟩
        rw [show y-(y-h) = h by omega]
        refine ⟨⟨?_, (testL yn xh room).mpr turn⟩, (ih (by omega) yn).mpr rest⟩
        by_cases mid : x+y = 2*h
        · exact Or.inr (prefer_left yn mid turn)
        · exact Or.inl (by omega)
      | @right _ h _ _ turn room rest =>
        have hy := turn.1
        have cap := capacity (by omega) (by omega) rest
        refine Or.inr ⟨h-x, ⟨by omega, by omega, cap⟩, ?_⟩
        rw [show x+(h-x) = h by omega]
        by_cases keep : y-(h-x) ≠ h ∨ gap p (y-1) < gap p x
        · exact Or.inr ⟨⟨keep, (testR yn hy room).mpr turn⟩, (ih (by omega) (by omega)).mpr rest⟩
        · obtain ⟨alt, child⟩ := tie_left yn (by omega) (by omega) turn rest
          refine Or.inl ?_
          rw [show y-(h-x) = h by omega]
          exact ⟨⟨Or.inr (by omega), (testL yn (by omega) (by omega)).mpr alt⟩,
            (ih hy yn).mpr child⟩

theorem budget_iff (xy : x < y) (yn : y ≤ p.n) :
    search (gap p) (p.s ∘ p.P) p.n x y k = true ↔
    ∃ ms, History p.m p.s (p.P x) (p.P y) ms ∧ ms.length ≤ k :=
  (search_iff xy yn).trans (plan_iff yn)

#print axioms mem_band
#print axioms flap_iff
#print axioms branches
#print axioms only_half
#print axioms tie_left
#print axioms search_iff
#print axioms budget_iff
end Crease.Slack
