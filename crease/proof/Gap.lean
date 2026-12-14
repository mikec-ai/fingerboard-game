import Std

/-!
Even gap palindromes for mixed strips. Gap i is between marks i and i+1,
including endpoints. At hinge h, offset 0 compares gaps h-1 and h.
The sign test is intentionally outside this geometry predicate.
-/

namespace Crease.Gap

def Pair (g : Nat → Nat) (h d : Nat) := g (h-1-d) = g (h+d)

def Matches (g : Nat → Nat) (n h r : Nat) : Prop :=
  r ≤ h ∧ h+r ≤ n ∧ ∀ d, d < r → Pair g h d

def Exact (g : Nat → Nat) (n h r : Nat) : Prop :=
  Matches g n h r ∧ ∀ t, Matches g n h t → t ≤ r

variable {g : Nat → Nat} {n h r k room : Nat}

theorem shorten (m : Matches g n h r) (le : k ≤ r) : Matches g n h k := by
  obtain ⟨a,b,c⟩ := m
  exact ⟨by omega, by omega, fun d hd => c d (by omega)⟩

theorem grow (m : Matches g n h r) (a : r < h) (b : h+r < n)
    (eq : Pair g h r) : Matches g n h (r+1) := by
  refine ⟨by omega, by omega, fun d hd => ?_⟩
  by_cases e : d = r
  · exact e.symm ▸ eq
  · exact m.2.2 d (by omega)

-- The shorter side is given first. Its outermost panel may stop
-- before the opposing panel ends, unlike every interior pair.
def outer (g : Nat → Nat) (h k : Nat) (left : Bool) :=
  if left then (g (h-k), g (h+(k-1))) else (g (h+(k-1)), g (h-k))

def Direct (g : Nat → Nat) (h k room : Nat) (left : Bool) : Prop :=
  k ≤ room ∧ (∀ d, d < k-1 → Pair g h d) ∧
    (outer g h k left).1 ≤ (outer g h k left).2

def Cached (g : Nat → Nat) (h k room r : Nat) (left : Bool) : Prop :=
  k ≤ room ∧ k-1 ≤ r ∧
    (k ≤ r ∨ (outer g h k left).1 < (outer g h k left).2)

theorem lookup (e : Exact g n h r) (positive : 0 < k)
    (a : k ≤ room → k ≤ h) (b : k ≤ room → h+k ≤ n) (left : Bool) :
    Direct g h k room left ↔ Cached g h k room r left := by
  have tie : (outer g h k left).1 = (outer g h k left).2 ↔ Pair g h (k-1) := by
    unfold Pair outer
    rw [show h-1-(k-1) = h-k by omega]
    cases left <;> simp [eq_comm]
  constructor
  · rintro ⟨fits, inside, edge⟩
    have pa := a fits
    have pb := b fits
    have inner : Matches g n h (k-1) := ⟨by omega, by omega, inside⟩
    refine ⟨fits, e.2 _ inner, ?_⟩
    rcases Nat.lt_or_eq_of_le edge with lt | eq
    · exact Or.inr lt
    · have more := e.2 _ (grow inner (by omega) (by omega) (tie.mp eq))
      exact Or.inl (by omega)
  · rintro ⟨fits, inside, edge⟩
    refine ⟨fits, (shorten e.1 inside).2.2, ?_⟩
    rcases edge with le | lt
    · exact Nat.le_of_eq (tie.mpr (e.1.2.2 _ (by omega)))
    · exact Nat.le_of_lt lt

-- Mirrored seeds in the rightmost known palindrome. Its center is p,
-- radius s, and j is the reflection of h through p.
theorem mirrored (m : Matches g n p s) (ph : p < h) (symm : j+h = 2*p)
    (covered : h+d < p+s) : Pair g h d ↔ Pair g j d := by
  have reflect : ∀ i, p-s ≤ i → i < p+s → g i = g (2*p-1-i) := by
    intro i lo hi
    have ps := m.1
    by_cases small : i < p
    · have e := m.2.2 (p-1-i) (by omega)
      unfold Pair at e
      rwa [show p-1-(p-1-i) = i by omega, show p+(p-1-i) = 2*p-1-i by omega] at e
    · have e := m.2.2 (i-p) (by omega)
      unfold Pair at e
      rw [show p-1-(i-p) = 2*p-1-i by omega, show p+(i-p) = i by omega] at e
      exact e.symm
  have ps := m.1
  have x := reflect (h-1-d) (by omega) (by omega)
  have y := reflect (h+d) (by omega) (by omega)
  rw [show 2*p-1-(h-1-d) = j+d by omega] at x
  rw [show 2*p-1-(h+d) = j-1-d by omega] at y
  unfold Pair
  rw [x,y,eq_comm]

theorem seed (m : Matches g n p s) (ph : p < h) (symm : j+h = 2*p)
    (covered : h < p+s) (e : Exact g n j r) :
    Matches g n h (min r (p+s-h)) ∧
    (r < p+s-h → ¬ Pair g h r) := by
  have ps := m.1
  have sn := m.2.1
  constructor
  · refine ⟨by omega, by omega, fun d hd => ?_⟩
    exact (mirrored m ph symm (by omega)).mpr (e.1.2.2 d (by omega))
  · intro small eq
    have larger := grow e.1 (by omega) (by omega) ((mirrored m ph symm (by omega)).mp eq)
    have := e.2 _ larger
    omega

#print axioms lookup
#print axioms seed
end Crease.Gap

namespace Crease.Gap

/- The expansion loop from a safe seed stops only at a boundary or
   a mismatch. Charge every successful comparison to the growth of the
   right frontier. A center can contribute at most one more failed test. -/
variable {g : Nat → Nat} {n h r p s : Nat}

inductive Expand (g : Nat → Nat) (n h : Nat) : Nat → Nat → Nat → Prop where
  | edge (stop : i = h ∨ h+i = n) : Expand g n h i i 0
  | mismatch (neq : ¬ Pair g h i) : Expand g n h i i 1
  | matchNext (a : i < h) (b : h+i < n) (eq : Pair g h i)
      (rest : Expand g n h (i+1) j c) : Expand g n h i j (c+1)

theorem expands (run : Expand g n h i j c) (valid : Matches g n h i) :
    Exact g n h j ∧ i ≤ j ∧ c+i ≤ j+1 := by
  induction run with
  | edge stop =>
    refine ⟨⟨valid, fun t m => ?_⟩, by omega, by omega⟩
    obtain ⟨a,b,_⟩ := m
    omega
  | mismatch neq =>
    refine ⟨⟨valid, fun t m => ?_⟩, by omega, by omega⟩
    exact Nat.le_of_not_lt (fun less => neq (m.2.2 _ less))
  | matchNext a b eq rest ih =>
    obtain ⟨e, _, _⟩ := ih (grow valid a b eq)
    exact ⟨e, by omega, by omega⟩

-- One step of even Manacher, with the invariant that earlier radii
-- (here only the reflected center is read) have been computed exactly.
def Start (g : Nat → Nat) (n h p s i : Nat) : Prop :=
  (p+s ≤ h ∧ i = 0) ∨
  (h < p+s ∧ ∃ j r, j+h = 2*p ∧ Exact g n j r ∧ i = min r (p+s-h))

theorem center (old : Matches g n p s) (ph : p < h) (hn : h < n)
    (init : Start g n h p s i) (run : Expand g n h i t c) :
    Exact g n h t ∧ c+(p+s) ≤ 1 + max (p+s) (h+t) := by
  rcases init with ⟨outside, rfl⟩ | ⟨inside, j, r, symm, prev, rfl⟩
  · have zero : Matches g n h 0 := ⟨by omega, by omega, fun d hd => by omega⟩
    obtain ⟨e, _, _⟩ := expands run zero
    exact ⟨e, by omega⟩
  · obtain ⟨valid, blocked⟩ := seed old ph symm inside prev
    obtain ⟨e, _, cost⟩ := expands run valid
    refine ⟨e, ?_⟩
    by_cases small : r < p+s-h
    · have fixed : t ≤ r := Nat.le_of_not_lt (fun lt => blocked small (e.1.2.2 r lt))
      omega
    · omega

-- The next frontier is the maximum of the old and the current right
-- edge. Sum the step inequalities without charging old coverage twice.
inductive Sweep (n : Nat) : Nat → Nat → Nat → Prop where
  | done (bound : front ≤ n) : Sweep n front 0 0
  | step (cost : c + front ≤ 1 + next)
      (rest : Sweep n next k total) : Sweep n front (k+1) (c+total)

theorem preprocess (run : Sweep (n+1) 0 n c) : c ≤ 2*n+1 := by
  have budget : ∀ f k t, Sweep (n+1) f k t → t+f ≤ n+1+k := by
    intro f k t steps
    induction steps <;> omega
  have := budget _ _ _ run
  omega

#print axioms center
#print axioms preprocess
end Crease.Gap

namespace Crease.Gap

-- A skipped direction stays skipped while its own endpoint is fixed.
-- The other end can only remove room. No claim about the reverse direction.
theorem persists (failed : ¬ Cached g h k room r left) (shrinks : less ≤ room) :
    ¬ Cached g h k less r left := by
  rintro ⟨enough,rest⟩
  exact failed ⟨Nat.le_trans enough shrinks,rest⟩

def query (g : Nat → Nat) (h k room r : Nat) (left : Bool) : Bool :=
  if k > room ∨ r < k-1 then false
  else if r ≥ k then true
  else if left then decide (g (h-k) < g (h+k-1)) else decide (g (h+k-1) < g (h-k))

theorem query_correct (e : Exact g n h r) (pos : 0 < k)
    (a : k ≤ room → k ≤ h) (b : k ≤ room → h+k ≤ n) (left : Bool) :
    query g h k room r left = true ↔ Direct g h k room left := by
  rw [lookup e pos a b left]
  have offset : h+k-1 = h+(k-1) := by omega
  unfold query Cached outer
  rw [offset]
  cases left <;> simp only [Bool.false_eq_true, if_false, if_true, decide_eq_true_eq]
    <;> split <;> simp_all <;> first | omega | (split <;> omega)

#print axioms persists
#print axioms query_correct
end Crease.Gap

-- Cross-language fixture. Exhaust every 2–7 panel word over gaps 1,2,3.
-- Compute the raw radius directly here, not with the mirrored shortcut.
def main : IO Unit := do
  for n in [2:8] do
    for code in [0:3^n] do
      let gap := fun i => 1 + (code / 3^i) % 3
      for h in [1:n] do
        let r := ((List.range (min h (n-h))).takeWhile
          (fun d => gap (h-1-d) == gap (h+d))).length
        let mut mask := 0
        for k in [1:n] do
          if k ≤ h && Crease.Gap.query gap h k (n-h) r true then
            mask := mask + 2^(2*k)
          if k ≤ n-h && Crease.Gap.query gap h k h r false then
            mask := mask + 2^(2*k+1)
        IO.println s!"{r},{mask}"
