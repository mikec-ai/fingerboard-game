import AlignBase
import SourceRelayPatch

/-!
Compute the charge in the same units as the sliding budget. Offsets
are chosen in time steps, so a start at time a is column a*d, and an
aligned tile contains exactly K complete time steps of all d lanes.
-/
namespace Crease.Law.Oracle
open Crease.Entropy Finset
noncomputable section
variable {d K T m k : ℕ}

/-- Charging any one physical row of a matrix gives the same result as
charging that row in isolation. -/
private theorem project (X : Relay.Matrix m) (i j : Fin m) (k n : ℕ) :
    Relay.tiles k (rowMatrix (Relay.bits X i)) i j n = Relay.tiles k X i j n := by
  induction n generalizing j with
  | zero => rfl
  | succ n ih =>
    rw [Relay.tiles,Relay.tiles,ih]
    congr 1
    ext
    simp [Relay.tile,rowMatrix,Relay.bits]

theorem row_patch {D : ℝ} (hk : 0 < k) (hD : 0 ≤ D)
    (F : Pool.Word k → Pool.Word k) (f : Pool.Word k → ℕ)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*k)
    (w : Pool.Word m) (o : Fin m) :
    ∃ y : Pool.Word m, Pool.hamming w y ≤ D*m ∧ cost f y o = cost (f ∘ F) w o := by
  let U := rowMatrix w
  let s := fun _ : Fin m => o
  let Y := Relay.patch F U s
  have orig : Relay.bits U o = w := by funext; simp [U,Relay.bits,rowMatrix]
  refine ⟨Relay.bits Y o,?_,?_⟩
  · exact orig ▸ Relay.patch_row_error hD F dist U s o
  · unfold cost Relay.aligned
    rw [project]
    exact Relay.patch_mass U s o hk f F

private theorem tile_eq (hd : 0 < d) (X : Fin d → Ω) (q a : ℕ)
    (i o : Fin (T*d)) (start : o.val = a*d) (fits : o.val + K*d ≤ T*d) :
    Relay.word (Relay.tile (K*d) (rowMatrix (sample T X q)) i o) = sample K X (q+a) := by
  have h : a + K ≤ T := Nat.le_of_mul_le_mul_right (by rw [Nat.add_mul,← start]; exact fits) hd
  funext j
  obtain ⟨⟨t,b⟩,rfl⟩ := finProdFinEquiv.surjective j
  let s : Fin T := ⟨a+t.val,by omega⟩
  have loc : Relay.jump o (finProdFinEquiv (t,b)).val = finProdFinEquiv (s,b) := by
    apply Fin.ext
    rw [Relay.jump_val (by omega),start]
    change a*d + (b.val+d*t.val) = b.val + d*(a+t.val)
    ring
  simp only [Relay.word,Equiv.coe_fn_mk,Relay.tile,mem_filter,mem_univ,true_and,
    rowMatrix,loc,sample_pair,decide_eq_true_eq]
  simp [s,Nat.add_assoc]

private theorem run_eq (hd : 0 < d) (hk : 0 < K) (X : Fin d → Ω) (q : ℕ)
    (g : Pool.Word (K*d) → ℕ) (i o : Fin (T*d)) (n a : ℕ)
    (start : o.val = a*d) (fits : o.val + (K*d)*n ≤ T*d) :
    Relay.mass (g ∘ Relay.word) (Relay.tiles (K*d) (rowMatrix (sample T X q)) i o n) =
    ∑ t ∈ range n, g (sample K X (q+(a+K*t))) := by
  induction n generalizing a o with
  | zero => simp [Relay.tiles,Relay.mass]
  | succ n ih =>
    rw [Nat.mul_succ] at fits
    rw [Relay.tiles,Relay.mass_cons,Function.comp_apply,tile_eq hd X q a i o start (by omega),
      sum_range_succ',Nat.add_comm]
    simp only [Nat.mul_zero,Nat.add_zero]
    rcases n with _|n
    · simp [Relay.tiles,Relay.mass]
    have kp : 0 < K*d := Nat.mul_pos hk hd
    have next : (Relay.step (K*d) o).val = o.val + K*d :=
      Relay.jump_val (by rw [Nat.mul_succ] at fits; omega)
    rw [ih _ (a+K) (by rw [next,start,Nat.add_mul]) (by omega)]
    congr 1
    apply sum_congr rfl
    intro j _
    rw [Nat.mul_succ, show a+K+K*j = a+(K*j+K) by omega]

theorem row_charge (hd : 0 < d) (hk : 0 < K) (X : Fin d → Ω) (q : ℕ)
    (g : Pool.Word (K*d) → ℕ) (o : Fin (T*d)) (a : ℕ) (start : o.val = a*d) :
    cost g (sample T X q) o = ∑ t ∈ range ((T-a)/K), g (sample K X (q+(a+K*t))) := by
  unfold cost Relay.aligned
  dsimp only
  rw [run_eq hd hk X q g _ _ _ a start (by
    have := Nat.mul_div_le (T*d-o.val) (K*d)
    omega)]
  rw [start,← Nat.sub_mul,Nat.mul_div_mul_right _ _ hd]

end
end Crease.Law.Oracle
