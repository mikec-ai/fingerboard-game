import Recognize

/-!
Use zero-based levels.  A plan contains the ordered slopes for two fixed,
already separated prefixes.  At step n the code at n+1 is already known.
No regularity or probability hypotheses enter these sequence results.
-/
namespace Spectral

abbrev Stream := ℕ → Pair
abbrev Digits := ℕ → ℤ

def Agree (x y : Stream) (n : ℕ) : Prop := ∀ j, j < n → x j = y j

structure Plan where
  table : ℕ → Stream → Code
  lag : ∀ n x y, Agree x y (n-1) → table n x = table n y

namespace Plan
variable (P : Plan)

def Safe (z : Digits) : Prop := ∀ n x, (P.table n x).digit (z n)

/-- t n goes left out of level n.  The incoming carry is t (n+1). -/
def RecordAt (z t : Digits) (x : Stream) (n : ℕ) : Prop :=
  Carry (t n) ∧ Carry (t (n+1)) ∧ (P.table n x).allowed (x n) ∧
    (P.table n x).emits (x n) (t (n+1)) (z n) (t n)

/-- A canonical encoding. Zeros in the unused future are only placeholders. -/
def stream (z : Digits) (n : ℕ) : Pair :=
  let past : Stream := fun j => if _h : j < n then stream z j else (0,0)
  (P.table n past).encode (z n) ((P.table (n+1) past).out (z (n+1)))
termination_by n

def carry (z : Digits) (n : ℕ) : ℤ := (P.table n (P.stream z)).out (z n)

theorem stream_step (z : Digits) (n : ℕ) :
    P.stream z n = (P.table n (P.stream z)).encode (z n) (P.carry z (n+1)) := by
  let past : Stream := fun j => if j < n then P.stream z j else (0,0)
  have h : Agree past (P.stream z) n := by
    intro j hj
    simp [past,hj]
  have hc := P.lag n past (P.stream z) (fun j hj => h j (by omega))
  have hn := P.lag (n+1) past (P.stream z) (by simpa using h)
  rw [stream]
  simp only [dite_eq_ite]
  change (P.table n past).encode _ ((P.table (n+1) past).out _) = _
  rw [hc, hn]
  rfl

theorem carry_bit (z : Digits) (n : ℕ) : P.carry z n = 0 ∨ P.carry z n = 1 :=
  Code.out_bit _ _

theorem carries (z : Digits) (n : ℕ) : Carry (P.carry z n) := by
  have h := P.carry_bit z n
  unfold Carry
  omega

theorem encode_all (z : Digits) (hz : P.Safe z) (n : ℕ) :
    P.RecordAt z (P.carry z) (P.stream z) n := by
  refine ⟨P.carries z n, P.carries z (n+1), ?_, ?_⟩
  · rw [P.stream_step z n]
    exact Code.encode_allowed _ _ _ (hz n _) (P.carries _ _)
  · rw [P.stream_step z n]
    exact Code.encode_eq _ _ _

/-- Only the first path must be interior. -/
theorem one_step {z z' t u : Digits} {x y : Stream} {n : ℕ}
    (low : Agree x y (n-1)) (same : z n = z' n)
    (ex : P.RecordAt z t x n) (ey : P.RecordAt z' u y n)
    (good : (P.table n x).inside (x n)) :
    t n = u n ∧ (t (n+1) = u (n+1) → x n = y n) := by
  obtain ⟨ha,ht,_,h⟩ := ex
  obtain ⟨hb,hu,hy,k⟩ := ey
  rw [← P.lag n x y low] at hy k
  rw [← same] at k
  exact Code.recognize _ _ _ _ _ _ _ _ good hy ht hu ha hb h k

/-- One additional observed digit determines all earlier symbols. -/
theorem prefix_agree {z z' t u : Digits} {x y : Stream} (N : ℕ)
    (same : ∀ j, j ≤ N → z j = z' j)
    (ex : ∀ j, j ≤ N → P.RecordAt z t x j)
    (ey : ∀ j, j ≤ N → P.RecordAt z' u y j)
    (good : ∀ j, j ≤ N → (P.table j x).inside (x j)) :
    Agree x y N := by
  induction N with
  | zero => intro j hj; omega
  | succ n ih =>
    have past := ih (fun j hj => same j (by omega)) (fun j hj => ex j (by omega))
      (fun j hj => ey j (by omega)) (fun j hj => good j (by omega))
    have nextLevel := P.one_step (n := n+1) (x := x) (y := y) (by simpa using past)
      (same _ le_rfl) (ex _ le_rfl) (ey _ le_rfl) (good _ le_rfl)
    have here := P.one_step (n := n) (x := x) (y := y) (fun j hj => past j (by omega))
      (same n (by omega)) (ex n (by omega)) (ey n (by omega)) (good n (by omega))
    intro j hj
    rcases Nat.eq_or_lt_of_le (show j ≤ n by omega) with h | h
    · rw [h]; exact here.2 nextLevel.1
    · exact past j h

theorem last_carry {z z' t u : Digits} {x y : Stream} (N : ℕ)
    (same : ∀ j, j ≤ N → z j = z' j)
    (ex : ∀ j, j ≤ N → P.RecordAt z t x j)
    (ey : ∀ j, j ≤ N → P.RecordAt z' u y j)
    (good : ∀ j, j ≤ N → (P.table j x).inside (x j))
    (last : t (N+1) = u (N+1)) : Agree x y (N+1) := by
  have past := P.prefix_agree N same ex ey good
  have one := P.one_step (n := N) (x := x) (y := y) (fun j hj => past j (by omega))
    (same N le_rfl) (ex N le_rfl) (ey N le_rfl) (good N le_rfl)
  intro j hj
  rcases Nat.eq_or_lt_of_le (show j ≤ N by omega) with h | h
  · rw [h]; exact one.2 last
  · exact past j h

/-- Given the whole stream, even boundary competitors are ruled out
against an interior coding with the same delayed plan. -/
theorem unique {z t u : Digits} {x y : Stream}
    (ex : ∀ j, P.RecordAt z t x j) (ey : ∀ j, P.RecordAt z u y j)
    (good : ∀ j, (P.table j x).inside (x j)) :
    x = y ∧ t = u := by
  have h : ∀ N, Agree x y N := fun N =>
    P.prefix_agree (z := z) (z' := z) N (fun _ _ => rfl) (fun j _ => ex j)
      (fun j _ => ey j) (fun j _ => good j)
  refine ⟨funext (fun j => h (j+1) j (by omega)), ?_⟩
  exact funext (fun j => (P.one_step (n := j) (h _) rfl (ex j) (ey j) (good j)).1)

end Plan
end Spectral
