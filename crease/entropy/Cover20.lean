import Std

/-!
Partition the strip into rows of length 6kL². Each row contains two half-rows
of 3L² blocks of length k. Leave six initial blocks in *each* half-row to
the single-site correction, together with the margins, offset and tail.
-/

namespace Crease.Entropy

private def chunk (a len : Nat) : List Int :=
  (List.range len).map (fun d => ((a+d+1 : Nat) : Int))

private theorem in_chunk {z : Int} {a len : Nat} (hz : 1 ≤ z)
    (lo : a < z.toNat) (hi : z.toNat ≤ a+len) : z ∈ chunk a len := by
  refine List.mem_map.mpr ⟨z.toNat-a-1, List.mem_range.mpr (by omega), ?_⟩
  omega

private theorem half_starts (o T k : Nat) (qs : List Nat) :
    (qs.flatMap (fun q => chunk (o+T*q) (6*k))).length = qs.length * (6*k) := by
  induction qs with
  | nil => simp
  | cons q qs ih =>
    rw [List.flatMap_cons, List.length_append, ih, List.length_cons, Nat.succ_mul qs.length]
    simp only [chunk, List.length_map, List.length_range, Nat.add_comm]

private theorem margin_size {P n N g w o : Nat} (hp : 0 < P) (ho : o ≤ P)
    (hN : n/P = N+1) (hg : (g+1)*w ≤ N) (hw : 0 < w) :
    (o + P*g + (n-P*(N-g))) * w ≤ 3*n := by
  have hGN : g ≤ N := by have := Nat.le_mul_of_pos_right (g+1) hw; omega
  have hPN : P*N ≤ n := by
    have := Nat.mul_div_le n P
    rw [hN, Nat.mul_succ] at this
    omega
  have hTail : n ≤ P*(N-g)+P*g+2*P := by
    have h : n/P < N+2 := by omega
    have e := (Nat.div_lt_iff_lt_mul hp).mp h
    rw [Nat.mul_comm, show N+2 = (N-g + g)+2 by omega, Nat.mul_add, Nat.mul_add] at e
    omega
  calc
    _ ≤ (P * (3 * (g+1))) * w := Nat.mul_le_mul_right _ (by
      rw [← Nat.mul_assoc P 3 (g+1), Nat.mul_comm P 3,
          Nat.mul_assoc, Nat.mul_succ]
      omega)
    _ = 3 * (P * ((g+1)*w)) := by ac_rfl
    _ ≤ 3*n := Nat.mul_le_mul_left _ (Nat.le_trans (Nat.mul_le_mul_left P hg) hPN)

/-- The list of exceptional sites can contain repetitions. Each member is an
    actual material site. The bound counts repetitions, too. -/
theorem cover (n k L g o : Nat) (hk : 1 ≤ k) (hL : 2 ≤ L) (ho : o < k)
    (hg : (g+1)*L^2 ≤ n/(6*(k*L^2))-1) :
    ∃ xs : List Int, xs.length * L^2 ≤ 30*n ∧ (∀ z ∈ xs, 1 ≤ z ∧ z ≤ (n:Int)) ∧
      ∀ z : Int, 1 ≤ z → z ≤ (n:Int) → z ∉ xs →
        ∃ c u i j : Nat, 6 ≤ c ∧ c < 3*L^2 ∧ u < 2 ∧ g ≤ i ∧
          i+g < n/(6*(k*L^2))-1 ∧ 1 ≤ j ∧ j ≤ k ∧
          z = ((o + k*(c + 3*L^2*u) + 6*(k*L^2)*i + j : Nat) : Int) := by
  let P := 6*(k*L^2)
  let T := k*(3*L^2)
  let N := n/P-1
  change (g+1)*L^2 ≤ N at hg
  have hw : 0 < L^2 := Nat.pow_pos (by omega)
  have hkP := Nat.le_mul_of_pos_right k hw
  have hp : 0 < P := by unfold P; omega
  have ht : 0 < T := Nat.mul_pos hk (by omega)
  have hN : n/P = N+1 := by
    have := Nat.le_mul_of_pos_right (g+1) hw
    unfold N at *
    omega
  have hTP : T*2 = P := by
    unfold P T
    change k*(3*L^2)*2 = (2*3)*(k*L^2)
    ac_rfl
  let ys := chunk 0 (o + P*g) ++ chunk (P*(N-g)) (n-P*(N-g)) ++
    (List.range (2*N)).flatMap (fun q => chunk (o+T*q) (6*k))
  let inside := fun z : Int => decide (1 ≤ z ∧ z ≤ (n:Int))
  refine ⟨ys.filter inside, ?_, ?_, ?_⟩
  · have margins := margin_size hp (show o ≤ P by unfold P; omega) hN hg hw
    have strips : (2*N*(6*k)) * L^2 ≤ 2*n := by
      have hn := Nat.mul_div_le n P
      rw [hN, Nat.mul_succ] at hn
      calc
        _ = 2*(P*N) := by unfold P; ac_rfl
        _ ≤ 2*n := by omega
    apply Nat.le_trans (Nat.mul_le_mul_right _ (List.length_filter_le inside ys))
    unfold ys
    rw [List.length_append, List.length_append, half_starts, List.length_range,
      Nat.add_mul]
    simp only [chunk, List.length_map, List.length_range]
    omega
  · intro z hz
    exact of_decide_eq_true (List.mem_filter.mp hz).2
  intro z hz zn out
  have miss : z ∉ ys := fun mem => out (List.mem_filter.mpr
    ⟨mem, decide_eq_true (show 1 ≤ z ∧ z ≤ (n:Int) from ⟨hz,zn⟩)⟩)
  unfold ys at miss
  rw [List.mem_append, List.mem_append] at miss
  have pre : o + P*g < z.toNat := by
    apply Nat.lt_of_not_ge
    intro h
    exact miss (.inl (.inl (in_chunk hz (by omega) (by omega))))
  have post : z.toNat ≤ P*(N-g) := by
    apply Nat.le_of_not_gt
    intro h
    exact miss (.inl (.inr (in_chunk hz (by omega) (by omega))))
  let d := z.toNat - o - 1
  let q := d/T
  have twice (a : Nat) : (2*a)*T = P*a := by
    rw [← hTP]
    ac_rfl
  have lo : 2*g ≤ q := by
    apply Nat.le_of_not_gt
    intro h
    have h' := (Nat.div_lt_iff_lt_mul ht).mp (show d/T < 2*g by omega)
    rw [twice] at h'
    omega
  have hi : q < 2*(N-g) := by
    apply (Nat.div_lt_iff_lt_mul ht).mpr
    rw [twice]
    omega
  have hq : T*q + d%T = d := Nat.div_add_mod _ _
  have small : d%T/k < 3*L^2 := by
    apply (Nat.div_lt_iff_lt_mul hk).mpr
    rw [Nat.mul_comm]
    exact Nat.mod_lt _ ht
  have big : 6 ≤ d%T/k := by
    apply Nat.le_of_not_gt
    intro h
    have h' := (Nat.div_lt_iff_lt_mul hk).mp (show d%T/k < 6 by omega)
    apply miss
    exact .inr (List.mem_flatMap.mpr ⟨q, List.mem_range.mpr (by omega),
      in_chunk hz (by omega) (by omega)⟩)
  refine ⟨d%T/k, q%2, q/2, d%T%k+1, big, small, by omega, by omega, ?_, by omega,
    by have := Nat.mod_lt (d%T) hk; omega, ?_⟩
  · change q/2 + g < N
    omega
  have hhalf : T*q = T*(q%2) + P*(q/2) := by
    calc
      _ = T*(q%2+2*(q/2)) := congrArg (T * ·) (Nat.mod_add_div _ _).symm
      _ = _ := by rw [Nat.mul_add, ← Nat.mul_assoc T 2, hTP]
  have hblock := Nat.div_add_mod (d%T) k
  have coord : o + k*(d%T/k + 3*L^2*(q%2)) + P*(q/2) + (d%T%k+1) = z.toNat := by
    rw [Nat.mul_add, ← Nat.mul_assoc k (3*L^2)]
    change o + (k*(d%T/k) + T*(q%2)) + P*(q/2) + (d%T%k+1) = z.toNat
    omega
  rw [coord, Int.toNat_of_nonneg (by omega)]

#print axioms cover
end Crease.Entropy
