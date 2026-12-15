import AlignRun

/-! Minimize the sum over the K time offsets independently on each
row. Omitted starts are nonnegative. Literal margins are retained by
the row patch and charged separately by the packing compiler. -/
namespace Crease.Law.Oracle
open Crease.Entropy Finset
noncomputable section
variable {d K T R : ℕ} {D : ℝ}

private theorem cheapest (hk : 0 < K) (hT : K ≤ T) (g : ℕ → ℕ) :
    ∃ a < K, K * (∑ t ∈ range ((T-a)/K), g (a+K*t)) ≤ ∑ j ∈ range T, g j := by
  let fee a := ∑ t ∈ range ((T-a)/K), g (a+K*t)
  obtain ⟨a,ha,low⟩ := exists_min_image (range K) fee ⟨0,mem_range.mpr hk⟩
  refine ⟨a,mem_range.mp ha,?_⟩
  have le : K * fee a ≤ ∑ j ∈ range K, fee j := by
    simpa using sum_le_sum low
  refine le.trans ?_
  rw [← sum_fiberwise_of_maps_to (g:=fun j => j%K) (s:=range T) (t:=range K)
    (fun j _ => mem_range.mpr (Nat.mod_lt j hk)) g]
  refine sum_le_sum fun j hj => ?_
  have jsmall := mem_range.mp hj
  let p t := j + K*t
  have inj : Function.Injective p := fun _ _ e =>
    Nat.eq_of_mul_eq_mul_left hk (Nat.add_left_cancel e)
  have incl : (range ((T-j)/K)).image p ⊆ (range T).filter (fun i => i%K = j) := by
    intro i hi
    obtain ⟨t,ht,rfl⟩ := mem_image.mp hi
    have tiny := Nat.mul_lt_mul_of_pos_left (mem_range.mp ht) hk
    have := Nat.mul_div_le (T-j) K
    exact mem_filter.mpr ⟨mem_range.mpr (by unfold p; omega),
      (Nat.add_mul_mod_self_left _ _ _).trans (Nat.mod_eq_of_lt jsmall)⟩
  simpa only [sum_image inj.injOn] using sum_le_sum_of_subset (f:=g) incl

private theorem build_row (hd : 0 < d) (hk : 0 < K) (hT : K ≤ T) (hD : 0 ≤ D)
    (X : Fin d → Ω) (F : Pool.Word (K*d) → Pool.Word (K*d)) (f : Pool.Word (K*d) → ℕ)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*(K*d : ℕ)) (q : ℕ) :
    ∃ (y : Pool.Word (T*d)) (j : Fin (T*d)), j.val < K*d ∧
      Pool.hamming (sample T X q) y ≤ D*(T*d:ℕ) ∧
      K * cost f y j ≤ ∑ t ∈ range T, f (F (sample K X (q+t))) := by
  obtain ⟨a,small,cheap⟩ := cheapest hk hT (fun t => f (F (sample K X (q+t))))
  let j : Fin (T*d) := ⟨a*d,Nat.mul_lt_mul_of_pos_right (small.trans_le hT) hd⟩
  obtain ⟨y,err,eq⟩ := row_patch (Nat.mul_pos hk hd) hD F f dist (sample T X q) j
  refine ⟨y,j,Nat.mul_lt_mul_of_pos_right small hd,err,?_⟩
  rw [eq,row_charge hd hk X q _ j a rfl]
  exact cheap

private theorem all_starts (R T : ℕ) (g : ℕ → ℕ) :
    (∑ i : Fin R, ∑ t ∈ range T, g (T*i.val+t)) = ∑ j ∈ range (R*T), g j := by
  simp_rw [← Fin.sum_univ_eq_sum_range]
  rw [← Fintype.sum_prod_type (fun z : Fin R × Fin T => g (T*z.1.val+z.2.val))]
  refine Fintype.sum_equiv finProdFinEquiv _ _ ?_
  intro z
  change g (T*z.1.val+z.2.val) = g (z.2.val+T*z.1.val)
  rw [Nat.add_comm]

theorem build_rows (hd : 0 < d) (hk : 0 < K) (hT : K ≤ T) (hD : 0 ≤ D)
    (X : Fin d → Ω) (F : Pool.Word (K*d) → Pool.Word (K*d)) (f : Pool.Word (K*d) → ℕ)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*(K*d : ℕ)) :
    ∃ (Y : Fin R → Pool.Word (T*d)) (off : Fin R → Fin (T*d)),
      (∀ i, (off i).val < K*d) ∧
      (∀ i, Pool.hamming (sample T X (T*i.val)) (Y i) ≤ D*(T*d:ℕ)) ∧
      K * charge f Y off ≤ ∑ t ∈ range (R*T), f (F (sample K X t)) := by
  choose Y off small err low using fun i : Fin R =>
    build_row hd hk hT hD X F f dist (T*i.val)
  refine ⟨Y,off,small,err,?_⟩
  unfold charge
  rw [Finset.mul_sum,← all_starts R T (fun t => f (F (sample K X t)))]
  exact sum_le_sum fun i _ => low i

#print axioms build_rows
end
end Crease.Law.Oracle
