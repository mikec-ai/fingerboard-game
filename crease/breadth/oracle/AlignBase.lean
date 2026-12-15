import OracleRow

/-! The lane index changes fastest. A low address therefore scans one
complete time step of all lanes before moving to the next time step.
This order matches the address permutation in the gate compiler. -/
namespace Crease.Law.Oracle
open Crease.Entropy
noncomputable section
variable {d R T : ℕ}

def rows (y : Fin d → Pool.Word (R*T)) (r : Fin R) (j : Fin (T*d)) : Bool :=
  let z := (finProdFinEquiv.symm j : Fin T × Fin d)
  y z.2 (finProdFinEquiv (r,z.1))

def sample (K : ℕ) (x : Fin d → Ω) (t : ℕ) : Pool.Word (K*d) :=
  fun j =>
    let u := (finProdFinEquiv.symm j : Fin K × Fin d)
    x u.2 (t + u.1.val)

@[simp] theorem rows_pair (y : Fin d → Pool.Word (R*T)) (r : Fin R)
    (t : Fin T) (i : Fin d) :
    rows y r (finProdFinEquiv (t,i)) = y i (finProdFinEquiv (r,t)) := by
  simp [rows]

@[simp] theorem sample_pair (x : Fin d → Ω) (a : ℕ) (t : Fin T) (i : Fin d) :
    sample T x a (finProdFinEquiv (t,i)) = x i (a+t.val) := by
  simp [sample]

end
end Crease.Law.Oracle
