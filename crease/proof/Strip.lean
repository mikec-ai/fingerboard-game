import Std

/-!
# Spacing of viable left openings

One-indexed binary signs at the interior marks of a strip of `width` unit
panels. The extension of the sign function outside the strip is irrelevant.
Only positive offsets strictly below the hinge are constrained. In particular
the center's own sign and the endpoint are never compared.

This formalizes the predicate in the A1 paper model. The compiler, the
physical interpretation, and the existence of tight examples are separate.
-/

namespace Crease

def Viable (sign : Nat → Bool) (width h : Nat) : Prop :=
  0 < h ∧ 2 * h ≤ width ∧
  ∀ d : Nat, 0 < d → d < h → sign (h - d) ≠ sign (h + d)

private theorem pair {s : Nat → Bool} {w h i j : Nat}
    (v : Viable s w h) (pos : 0 < i) (lt : i < h)
    (sum : i + j = 2 * h) : s i ≠ s j := by
  have opposite := v.2.2 (h - i) (by omega) (by omega)
  rw [show h - (h - i) = i by omega, show h + (h - i) = j by omega] at opposite
  exact opposite

private theorem noTriangle (x y z : Bool)
    (xy : x ≠ y) (yz : y ≠ z) (xz : x ≠ z) : False := by
  cases x <;> cases y <;> cases z <;> simp_all

theorem spacing {s : Nat → Bool} {w a b c : Nat}
    (va : Viable s w a) (vb : Viable s w b) (vc : Viable s w c)
    (ab : a < b) (bc : b < c) : a + b ≤ c := by
  apply Nat.le_of_not_lt
  intro small
  let i := a + b - c
  let j := a + c - b
  let k := b + c - a
  have ij : s i ≠ s j := pair va (by omega) (by omega) (by omega)
  have ik : s i ≠ s k := pair vb (by omega) (by omega) (by omega)
  have jk : s j ≠ s k := pair vc (by omega) (by omega) (by omega)
  exact noTriangle _ _ _ ij jk ik

-- Lower bounds on the zero-indexed sorted list of sizes: 1, 2, 3, 5, ...
def threshold : Nat → Nat
  | 0 => 1
  | 1 => 2
  | k + 2 => threshold k + threshold (k+1)

theorem fibonacci {s : Nat → Bool} {w count : Nat} (h : Nat → Nat)
    (valid : ∀ i, i < count → Viable s w (h i))
    (sorted : ∀ i, i + 1 < count → h i < h (i+1))
    (i : Nat) (inside : i < count) : threshold i ≤ h i := by
  induction i using Nat.strongRecOn with
  | ind i ih =>
    match i with
    | 0 => exact (valid 0 inside).1
    | 1 =>
      have first := (valid 0 (by omega)).1
      have second : h 0 < h 1 := sorted 0 inside
      simp [threshold]
      omega
    | k + 2 =>
      have triple := spacing (valid k (by omega)) (valid (k+1) (by omega))
        (valid (k+2) inside) (sorted k (by omega)) (sorted (k+1) inside)
      exact Nat.le_trans (Nat.add_le_add (ih k (by omega) (by omega))
        (ih (k+1) (by omega) (by omega))) triple

#print axioms spacing
#print axioms fibonacci
end Crease

namespace Crease

-- The executable predicate used for the cross-language check.
def fits (s : Nat → Bool) (w h : Nat) : Bool :=
  decide (0 < h ∧ 2 * h ≤ w) &&
    (List.range h).all (fun d => decide (d = 0 ∨ s (h-d) ≠ s (h+d)))

theorem fits_iff (s : Nat → Bool) (w h : Nat) :
    fits s w h = true ↔ Viable s w h := by
  simp [fits, Viable]
  constructor
  · rintro ⟨⟨pos, room⟩, check⟩
    exact ⟨pos, room, fun d hd lt => (check d lt).resolve_left (by omega)⟩
  · rintro ⟨pos, room, check⟩
    refine ⟨⟨pos, room⟩, fun d lt => ?_⟩
    by_cases zero : d = 0
    · exact Or.inl zero
    · exact Or.inr (check d (by omega) lt)

#print axioms fits_iff
end Crease

namespace Crease

/- A window of four panels admits its center opening exactly when its
   outer marks disagree. These local tests recover the sign word up to
   independently flipping all odd or all even marks. -/
def SameWindows (s t : Nat → Bool) (w : Nat) : Prop :=
  ∀ i : Nat, 0 < i → i + 2 < w → (s i ≠ s (i+2) ↔ t i ≠ t (i+2))

private theorem sameFlip (a b c d : Bool) :
    (a ≠ b ↔ c ≠ d) ↔ (a != c) = (b != d) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

-- Compare the change of sign at i with that at the first index of its parity.
theorem parity {s t : Nat → Bool} {w : Nat} (same : SameWindows s t w)
    (i : Nat) (pos : 0 < i) (inside : i < w) :
    (s i != t i) = (s (2 - i%2) != t (2 - i%2)) := by
  induction i using Nat.strongRecOn with
  | ind i ih =>
    by_cases small : i ≤ 2
    · rw [show 2 - i%2 = i by omega]
    · have step := (sameFlip _ _ _ _).mp (same (i-2) (by omega) (by omega))
      rw [show i-2+2 = i by omega] at step
      rw [← step, ih (i-2) (by omega) (by omega) (by omega),
          show (i-2)%2 = i%2 by omega]

-- Equal signatures imply identical viable left openings, including at
-- every translated subinterval after renumbering its first mark as 1.
theorem window_transfer {s t : Nat → Bool} {w h : Nat}
    (same : SameWindows s t w) (v : Viable s w h) : Viable t w h := by
  have room := v.2.1
  refine ⟨v.1, room, fun d hd lt => ?_⟩
  apply (sameFlip (s (h-d)) (s (h+d)) _ _ |>.mpr ?_).mp (v.2.2 d hd lt)
  rw [parity same (h-d) (by omega) (by omega),
      parity same (h+d) (by omega) (by omega),
      show (h-d)%2 = (h+d)%2 by omega]

#print axioms parity
#print axioms window_transfer
end Crease

-- One mask per M/V word in census order. Bit h-1 marks a viable left hinge.
def main : IO Unit := do
  for n in [1:13] do
    for bits in [0:2^n] do
      let sign := fun i => bits.testBit (n - i)
      let mut mask := 0
      for h in [1:n+1] do
        if Crease.fits sign (n+1) h then mask := mask + 2^(h-1)
      IO.println s!"mask {mask}"
