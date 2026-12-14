import Full
import AllPacket

/-! A common interface for physical reset programs. -/
namespace Crease.Credits
open Crease.Reset

def ContactFree (ts : List Turn) : Prop :=
  ∀ pre t rest, ts = pre ++ t::rest → AllPacket.strict (phase pre).pos t.h

def Certified (n : Nat) (p : Program) :=
  Legal n p ∧ ∀ ts ∈ p, ContactFree ts

/-- Observable effect on the two parallel lanes of sites congruent to
    two modulo three. No promise about the other two residue classes. -/
def Paints (p : Program) (a : Int) (ys : List Nat) (b : Bool) : Prop :=
  ∀ (u : Memory) (z : Int), z%3=2 →
    ((∃ i ∈ ys, z = a+6*i) → play p u z = some b) ∧
    ((¬ ∃ i ∈ ys, z = a+6*i) → play p u z = u z)

def Complete (n : Nat) (p : Program) (target : Int → Bool) : Prop :=
  ∀ u : Memory, ∀ z : Int, 1 ≤ z → z ≤ (n:Int) → play p u z = some (target z)

end Crease.Credits
