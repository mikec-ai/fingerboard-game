import Gap

/-!
# The executable even-palindrome index

The input has n gaps. At the start of center h, the array contains a
sentinel zero at 0 and the exact radii for centers 1 through h-1.
The window with center p and radius s is the furthest-reaching palindrome
seen so far. Inside it we start at the smaller of the reflected radius and
the remaining coverage. The proof instantiates Gap.center for every step.
-/

namespace Crease.Gap

-- Return the final radius and the number of comparisons. The last argument
-- counts the gaps left before reaching boundary zero, including untested ones.
private def extend (g : Nat → Nat) (n h : Nat) : Nat → Nat → Nat × Nat
  | i, 0 => (i, 0)
  | i, left+1 =>
    if h+i < n then
      if g (h-1-i) = g (h+i) then
        let next := extend g n h (i+1) left
        (next.1, next.2+1)
      else (i, 1)
    else (i, 0)

private theorem extend_run (g : Nat → Nat) (n h i left : Nat)
    (fuel : i + left = h) (room : h+i ≤ n) :
    Expand g n h i (extend g n h i left).1 (extend g n h i left).2 := by
  induction left generalizing i with
  | zero => exact .edge (Or.inl (by omega))
  | succ left ih =>
    rw [extend]
    split
    · split
      · exact .matchNext (by omega) (by omega) (by assumption)
          (ih (i+1) (by omega) (by omega))
      · exact .mismatch (by assumption)
    · exact .edge (Or.inr (by omega))

private structure Window where
  p : Nat
  s : Nat
  values : Array Nat
  comparisons : Nat

private def startAt (w : Window) (h : Nat) : Nat :=
  if h < w.p+w.s then
    min (w.values[2*w.p-h]?.getD 0) (w.p+w.s-h)
  else 0

private def advance (w : Window) (h r c : Nat) : Window :=
  let beyond := decide (w.p+w.s < h+r)
  { p := if beyond then h else w.p
    s := if beyond then r else w.s
    values := w.values.push r
    comparisons := w.comparisons+c }

private def sweep (g : Nat → Nat) (n : Nat) : Nat → Window
  | 0 => ⟨0, 0, #[0], 0⟩
  | k+1 =>
    let w := sweep g n k
    let i := startAt w (k+1)
    let result := extend g n (k+1) i (k+1-i)
    advance w (k+1) result.1 result.2

private structure Correct (g : Nat → Nat) (n k : Nat) (w : Window) : Prop where
  earlier : w.p ≤ k
  window : Matches g n w.p w.s
  budget : w.comparisons ≤ k + (w.p+w.s)
  size : w.values.size = k+1
  exactAt : ∀ h, 0 < h → h ≤ k → Exact g n h (w.values[h]?.getD 0)

variable {g : Nat → Nat} {n k : Nat} {w : Window}

private theorem start_valid (ok : Correct g n k w) (hn : k+1 < n) :
    Start g n (k+1) w.p w.s (startAt w (k+1)) ∧
    startAt w (k+1) ≤ k+1 ∧ k+1+startAt w (k+1) ≤ n := by
  have hp := ok.earlier
  have hs := ok.window.1
  have he := ok.window.2.1
  unfold startAt
  split
  · have prev := ok.exactAt (2*w.p-(k+1)) (by omega) (by omega)
    exact ⟨Or.inr ⟨by omega, _, _, by omega, prev, rfl⟩, by omega, by omega⟩
  · exact ⟨Or.inl ⟨by omega, rfl⟩, by omega, by omega⟩

private theorem advance_valid (ok : Correct g n k w)
    (e : Exact g n (k+1) r) (cost : c+(w.p+w.s) ≤ 1 + max (w.p+w.s) (k+1+r)) :
    Correct g n (k+1) (advance w (k+1) r c) := by
  have hp := ok.earlier
  have hc := ok.budget
  constructor
  · simp only [advance, decide_eq_true_eq]
    split <;> omega
  · simp only [advance, decide_eq_true_eq]
    split
    · exact e.1
    · exact ok.window
  · simp only [advance, decide_eq_true_eq]
    split <;> omega
  · simp [advance, ok.size]
  · intro h pos bound
    simp only [advance, Array.getElem?_push, ok.size]
    split
    · subst h
      exact e
    · exact ok.exactAt h pos (by omega)

private theorem sweep_valid (g : Nat → Nat) (n k : Nat) (kn : k < n) :
    Correct g n k (sweep g n k) := by
  induction k with
  | zero =>
    exact ⟨by simp [sweep], ⟨by simp [sweep], by simp [sweep], by simp [sweep]⟩,
      by simp [sweep], by simp [sweep], fun _ _ _ => by omega⟩
  | succ k ih =>
    have ok := ih (by omega)
    obtain ⟨init, space, room⟩ := start_valid ok kn
    have run := extend_run g n (k+1) _ (k+1-_) (Nat.add_sub_of_le space) room
    obtain ⟨e, cost⟩ := center ok.window (Nat.lt_succ_of_le ok.earlier) kn init run
    exact advance_valid ok e cost

-- Keep the array itself for repeated lookups. Lean 4.19 eta-expands a
-- function-valued index, so partially applying index can rebuild the table.
def table (g : Nat → Nat) (n : Nat) : Array Nat :=
  (sweep g n (n-1)).values

def index (g : Nat → Nat) (n : Nat) : Nat → Nat :=
  fun h => (table g n)[h]?.getD 0

theorem index_exact (g : Nat → Nat) (n h : Nat) (hp : 0 < h) (hn : h < n) :
    Exact g n h (index g n h) := by
  exact (sweep_valid g n (n-1) (by omega)).exactAt h hp (by omega)

def comparisons (g : Nat → Nat) (n : Nat) := (sweep g n (n-1)).comparisons

theorem comparison_bound (g : Nat → Nat) (n : Nat) :
    comparisons g n ≤ 2*n-1 := by
  cases n with
  | zero => simp [comparisons, sweep]
  | succ n =>
    unfold comparisons
    have ok := sweep_valid g (n+1) (n+1-1) (by omega)
    have bound := ok.budget
    have edge := ok.window.2.1
    omega

#print axioms index_exact
#print axioms comparison_bound
end Crease.Gap
