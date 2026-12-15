import SourceRelayLaw
import PoolLaw

/-! Rectangular interface. A low-address mask describes a single row,
even when the number of rows differs from the width. The embedding
repeats that row just to reuse the checked alignment convention. -/
namespace Crease.Law.Oracle
open Finset
noncomputable section
variable {m k R : ℕ}

def rowMatrix (y : Pool.Word m) : Relay.Matrix m := univ.filter (fun p => y p.2)

def cost (f : Pool.Word k → ℕ) (y : Pool.Word m) (j : Fin m) :=
  Relay.mass (f ∘ Relay.word) (Relay.aligned k (rowMatrix y) (fun _ => j) j)

def charge (f : Pool.Word k → ℕ) (Y : Fin R → Pool.Word m) (off : Fin R → Fin m) :=
  ∑ i, cost f (Y i) (off i)

def Packed (Y : Fin R → Pool.Word m) (B slots len : ℕ) :=
  ∃ (J : Type) (_inst : Fintype J) (F : J → Fin m → Bool) (l : List (Fin R × J)),
    Fintype.card J ≤ slots ∧ l.length ≤ len ∧
    (∀ j, Join.wt (List.ofFn (F j)) ≤ B) ∧
    ∀ i a, (l.filter (fun p => decide (p.1 = i) && F p.2 a)).length =
      if Y i a then 1 else 0

end
end Crease.Law.Oracle
