import Peak

/-!
# Restricting fully assigned strips

All coordinates are physical integer positions. No equal-spacing assumption.
Reflecting and complementing preserves the length of a history. Hence we
can restrict a history to a subinterval even if its surviving side changes.
-/

namespace Crease.Mixed

variable {m s : Nat → Bool} {l r h a b c : Nat} {moves : Moves}

-- Interiors of [l,r] and [a,b] correspond by x+y=c. Signs need only
-- be opposite at genuine marks. No condition on the two paper edges.
structure Reflection (m s : Nat → Bool) (l r a b c : Nat) : Prop where
  lo : l+b = c
  hi : r+a = c
  labels : ∀ x y, l < x → x < r → x+y = c →
    m x = m y ∧ (m x = true → s x ≠ s y)

private theorem reflected_valid (flip : Reflection m s l r a b c)
    (v : Valid m s l r h) : Valid m s a b (c-h) := by
  have lo := flip.lo
  have hi := flip.hi
  obtain ⟨⟨lh, hr, mh, pairs⟩, signs⟩ := v
  have mj := flip.labels h (c-h) lh hr (by omega)
  refine ⟨⟨by omega, by omega, mj.1.symm.trans mh, ?_⟩, ?_⟩
  · intro x y ax xj yb sum
    have mx := flip.labels (c-x) x (by omega) (by omega) (by omega)
    have my := flip.labels (c-y) y (by omega) (by omega) (by omega)
    rw [← mx.1, ← my.1]
    exact (pairs _ _ (by omega) (by omega) (by omega) (by omega)).symm
  · intro x y ax xj yb sum marked
    have mx := flip.labels (c-x) x (by omega) (by omega) (by omega)
    have my := flip.labels (c-y) y (by omega) (by omega) (by omega)
    have px := mx.1.trans marked
    have py := (pairs (c-y) (c-x) (by omega) (by omega) (by omega) (by omega)).trans px
    have ne := signs (c-y) (c-x) (by omega) (by omega) (by omega) (by omega) py
    rw [Bool.eq_not_of_ne (my.2 py), Bool.eq_not_of_ne (mx.2 px)] at ne
    exact fun same => ne (congrArg Bool.not same.symm)

theorem reflect_history (run : History m s l r moves) (flip : Reflection m s l r a b c) :
    ∃ other, History m s a b other ∧ other.length = moves.length := by
  induction run generalizing a b with
  | done empty =>
    refine ⟨[], .done ?_, rfl⟩
    rintro ⟨y, ay, yb, mark⟩
    have lo := flip.lo
    have hi := flip.hi
    have mx := flip.labels (c-y) y (by omega) (by omega) (by omega)
    exact empty ⟨c-y, by omega, by omega, mx.1.trans mark⟩
  | @turn l r h left tail valid legal _ ih =>
    have lo := flip.lo
    have hi := flip.hi
    have lh := valid.1.1
    have hr := valid.1.2.1
    let j := c-h
    have rest : Reflection m s (if left then h else l) (if left then r else h)
        (if !left then j else a) (if !left then b else j) c := by
      constructor
      · cases left <;> simp <;> omega
      · cases left <;> simp <;> omega
      · intro x y lx xr pair
        apply flip.labels x y _ _ pair
        · split at lx <;> omega
        · split at xr <;> omega
    obtain ⟨other, run, length⟩ := ih rest
    refine ⟨(j,!left) :: other, .turn (reflected_valid flip valid) ?_ run, by simp [length]⟩
    cases left <;> simp at legal ⊢ <;> omega

-- The discarded part of a legal fold is reflected into the survivor.
-- Any subinterval of that part inherits this exact reflection.
private theorem folded_reflection (v : Valid m s l r h)
    (la : l ≤ a) (ab : a ≤ b) (br : b ≤ r) (side : b ≤ h ∨ h ≤ a)
    (room : l+b ≤ 2*h ∧ 2*h ≤ a+r) :
    Reflection m s (2*h-b) (2*h-a) a b (2*h) := by
  refine ⟨by omega, by omega, ?_⟩
  intro x y lx xr pair
  by_cases small : x < h
  · exact ⟨v.1.2.2.2 x y (by omega) small (by omega) pair,
      v.2 x y (by omega) small (by omega) pair⟩
  · have mark := v.1.2.2.2 y x (by omega) (by omega) (by omega) (by omega)
    exact ⟨mark.symm, fun mx => Ne.symm
      (v.2 y x (by omega) (by omega) (by omega) (by omega) (mark.trans mx))⟩

theorem trim (run : History m s l r moves) (la : l ≤ a) (ab : a ≤ b) (br : b ≤ r) :
    ∃ shorter, History m s a b shorter ∧ shorter.length ≤ moves.length := by
  induction run generalizing a b with
  | done empty =>
    refine ⟨[], .done ?_, Nat.le_refl _⟩
    rintro ⟨i, ai, ib, mark⟩
    exact empty ⟨i, by omega, by omega, mark⟩
  | @turn l r h left tail valid legal _ ih =>
    -- Every interval not straddling the old hinge can skip this turn.
    have away (u w : Nat) (lu : l ≤ u) (uw : u ≤ w) (wr : w ≤ r)
        (side : w ≤ h ∨ h ≤ u) :
        ∃ rest, History m s u w rest ∧ rest.length ≤ tail.length := by
      by_cases held : (if left then h else l) ≤ u ∧ w ≤ (if left then r else h)
      · exact ih held.1 uw held.2
      have room : l+w ≤ 2*h ∧ 2*h ≤ u+r := by
        cases left <;> simp at legal held <;> omega
      have flip := folded_reflection valid lu uw wr side room
      obtain ⟨sub, child, size⟩ := ih (a:=2*h-w) (b:=2*h-u)
        (by cases left <;> simp at held ⊢ <;> omega) (by omega)
        (by cases left <;> simp at held ⊢ <;> omega)
      obtain ⟨rest, final, same⟩ := reflect_history child flip
      exact ⟨rest, final, by omega⟩
    by_cases inside : a < h ∧ h < b
    · have restricted : Valid m s a b h := by
        refine ⟨⟨inside.1, inside.2, valid.1.2.2.1, ?_⟩, ?_⟩
        · intro x y ax xh yb pair
          exact valid.1.2.2.2 x y (by omega) xh (by omega) pair
        · intro x y ax xh yb pair
          exact valid.2 x y (by omega) xh (by omega) pair
      -- The shorter side is determined anew on [a,b].
      by_cases dir : 2*h ≤ a+b
      · obtain ⟨rest, run, size⟩ := away h b (by omega) (by omega) br (by omega)
        exact ⟨(h,true)::rest, .turn restricted dir run, by simp [size]⟩
      · obtain ⟨rest, run, size⟩ := away a h la (by omega) (by omega) (by omega)
        exact ⟨(h,false)::rest, .turn restricted (show a+b ≤ 2*h by omega) run, by simp [size]⟩
    · obtain ⟨rest, run, size⟩ := away a b la ab br (by omega)
      exact ⟨rest, run, by simp only [List.length_cons]; omega⟩

-- On a fixed moving side a deeper valid hinge leaves a nested survivor.
-- There is no comparison here between the left and right candidates.
theorem deeper {left : Bool} {q : Nat}
    (run : History m s l r ((h,left) :: moves))
    (v : Valid m s l r q) (legal : if left then 2*q ≤ l+r else l+r ≤ 2*q)
    (order : if left then h ≤ q else q ≤ h) :
    ∃ tail, History m s l r ((q,left) :: tail) ∧ tail.length ≤ moves.length := by
  cases run with
  | turn _ _ rest =>
    have lq := v.1.1
    have qr := v.1.2.1
    obtain ⟨tail, next, size⟩ := trim rest
      (a:=if left then q else l) (b:=if left then r else q)
      (by cases left <;> simp_all) (by cases left <;> simp <;> omega)
      (by cases left <;> simp_all)
    exact ⟨tail, .turn v legal next, size⟩

#print axioms reflect_history
#print axioms trim
#print axioms deeper
end Crease.Mixed
