import Std

/- Interior positions with m x = true are marks, s x is the fixed bend.
   Coordinates are natural numbers. Neither boundary's value is observed.
   A mark is allowed to meet either paper edge, so all comparisons are open. -/
namespace Crease.Mixed

def Has (m : Nat → Bool) (l r : Nat) : Prop :=
  ∃ x, l < x ∧ x < r ∧ m x = true

def Plausible (m : Nat → Bool) (l r h : Nat) : Prop :=
  l < h ∧ h < r ∧ m h = true ∧
  ∀ x y : Nat, l < x → x < h → y < r → x+y = 2*h → m x = m y

def Valid (m s : Nat → Bool) (l r h : Nat) : Prop :=
  Plausible m l r h ∧
  ∀ x y : Nat, l < x → x < h → y < r → x+y = 2*h → m x = true → s x ≠ s y

-- Free choice of hinge, including either retained half on a tie.
inductive Route (m s : Nat → Bool) : Nat → Nat → Prop where
  | done (empty : ¬ Has m l r) : Route m s l r
  | left (v : Valid m s l r h) (dir : 2*h ≤ l+r) (tail : Route m s h r) : Route m s l r
  | right (v : Valid m s l r h) (dir : l+r ≤ 2*h) (tail : Route m s l h) : Route m s l r

def Good (m s : Nat → Bool) (l r : Nat) : Prop :=
  ∀ a b : Nat, l ≤ a → b ≤ r → Has m a b → ∃ h, Valid m s a b h

-- A partial sign assignment admits at least one fully signed route.
abbrev Marks := Nat → Option Bool
def Agrees (m : Nat → Bool) (p : Marks) (s : Nat → Bool) (l r : Nat) : Prop :=
  ∀ i, l < i → i < r → m i = true → ∀ b, p i = some b → s i = b

def Feasible (m : Nat → Bool) (p : Marks) (l r : Nat) : Prop :=
  ∃ s, Agrees m p s l r ∧ Route m s l r

end Crease.Mixed
