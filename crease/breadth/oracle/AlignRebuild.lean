import AlignBuild
import PoolBookWeave

/-!
Convert rectangular outputs back to individual lanes. Reindexing is
bijective and preserves the exact error count. The work here is
deterministic and makes no assumption about joint ergodicity.
-/
namespace Crease.Law.Oracle
open Crease.Entropy Finset
noncomputable section
variable {d R T K : ℕ} {D b : ℝ}

private def lanes (Y : Fin R → Pool.Word (T*d)) : Fin d → Pool.Word (R*T) :=
  fun i j =>
    let z := (finProdFinEquiv.symm j : Fin R × Fin T)
    Y z.1 (finProdFinEquiv (z.2,i))

private theorem bijection (Y : Fin R → Pool.Word (T*d)) :
    rows (lanes Y) = Y := by
  funext r j
  obtain ⟨⟨t,i⟩,rfl⟩ := finProdFinEquiv.surjective j
  rw [rows_pair]
  simp only [lanes,Equiv.symm_apply_apply]

theorem row_distortion (x y : Fin d → Pool.Word (R*T)) :
    (∑ r : Fin R, Pool.hamming (rows x r) (rows y r)) =
    ∑ i, Pool.hamming (x i) (y i) := by
  have eq (r : Fin R) (z : Fin d → Pool.Word (R*T)) :
      rows z r = weave (fun i t => z i (finProdFinEquiv (r,t))) := rfl
  simp_rw [eq,weave_hamming]
  rw [sum_comm]
  refine sum_congr rfl fun i _ => ?_
  unfold Pool.hamming
  rw [← Equiv.sum_comp finProdFinEquiv (fun j : Fin (R*T) =>
    if x i j = y i j then (0:ℝ) else 1), Fintype.sum_prod_type]

private theorem source_rows (X : Fin d → Ω) (r : Fin R) :
    rows (T:=T) (fun i => pref (R*T) (X i)) r = sample T X (T*r.val) := by
  funext j
  obtain ⟨⟨t,i⟩,rfl⟩ := finProdFinEquiv.surjective j
  rw [rows_pair,sample_pair]
  change X i (t.val+T*r.val) = X i (T*r.val+t.val)
  rw [Nat.add_comm]

/-- One alignment per row, with d lanes changing fastest. The premise
prices every sliding window, even those that start near a row end. Only
the complete tiles are packed. All remaining positions are copied. -/
theorem reconstruct (hd : 0 < d) (hk : 0 < K) (hT : K ≤ T) (hD : 0 ≤ D)
    (X : Fin d → Ω) (F : Pool.Word (K*d) → Pool.Word (K*d)) (f : Pool.Word (K*d) → ℕ)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*(K*d : ℕ))
    (sliding : ((∑ t ∈ range (R*T), f (F (sample K X t)) : ℕ):ℝ) ≤
      (↑(K*d) : ℝ)*(↑(R*T) : ℝ)*b) :
    ∃ y : Fin d → Pool.Word (R*T), ∃ off : Fin R → Fin (T*d),
      (∀ i, (off i).val < K*d) ∧
      (∑ i, Pool.hamming (pref (R*T) (X i)) (y i)) ≤ D*d*↑(R*T) ∧
      (charge f (rows y) off : ℝ) ≤ d*↑(R*T)*b := by
  obtain ⟨Y,off,small,err,price⟩ := build_rows (R:=R) hd hk hT hD X F f dist
  refine ⟨lanes Y,off,small,?_,?_⟩
  · rw [← row_distortion (fun i => pref (R*T) (X i)) (lanes Y),bijection]
    simp_rw [source_rows]
    apply (sum_le_sum (fun i _ => err i)).trans
    rw [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,Nat.cast_mul,Nat.cast_mul]
    exact le_of_eq (by ring)
  · rw [bijection]
    have h := (Nat.cast_le.mpr price).trans sliding
    rw [Nat.cast_mul,Nat.cast_mul] at h
    apply le_of_mul_le_mul_left _ (by positivity : (0:ℝ)<K)
    exact h.trans (le_of_eq (by ring))

#print axioms reconstruct
end
end Crease.Law.Oracle
