import SourceAssemblyCode

namespace Crease.Entropy.Breadth
open Crease.Law.Join (wt Prints)
open MeasureTheory Filter Real Finset
open scoped Topology
noncomputable section

variable {k W B L n : ℕ}

private theorem best_lane (k m n : ℕ) (nonempty : 0 < k) (size : m*k ≤ n)
    (f : ℕ → ℕ) :
    ∃ o < k, k * (∑ j ∈ range m, f (j*k+o)) ≤ ∑ i ∈ range n, f i := by
  have all : ∑ o ∈ range k, ∑ j ∈ range m, f (j*k+o) =
      ∑ i ∈ range (m*k), f i := by
    clear size
    induction m with
    | zero => simp
    | succ m ih =>
      simp only [sum_range_succ, sum_add_distrib,ih,Nat.succ_mul,sum_range_add]
  obtain ⟨o,m0,cheapest⟩ := (range k).exists_min_image
    (fun i => ∑ j ∈ range m, f (j*k+i)) ⟨0,mem_range.mpr nonempty⟩
  have save := Finset.sum_le_sum cheapest
  rw [sum_const,card_range,smul_eq_mul,all] at save
  exact ⟨o,mem_range.mp m0,save.trans
    (sum_le_sum_of_subset_of_nonneg (range_mono size) (fun _ _ _ => Nat.zero_le _))⟩

namespace Repack

def piece (x : Ω) (o n : ℕ) := List.ofFn (pref n (shift^[o] x))

theorem split (x : Ω) (o k m : ℕ) :
    piece x o (m+k) = piece x o m ++ piece x (m+o) k := by
  unfold piece
  rw [List.ofFn_add]
  congr 1
  apply congrArg List.ofFn
  funext i
  simp only [pref,orbit_index,Fin.natAdd]
  congr 1
  omega

def blocks (x : Ω) (o m : ℕ) (F : Word k → Word k) :=
  (List.range m).map fun j => List.ofFn (F (pref k (shift^[j*k+o] x)))

theorem blocks_id (x : Ω) (o k m : ℕ) :
    (blocks x o m (id : Word k → Word k)).flatten = piece x o (m*k) := by
  induction m with
  | zero => simp [blocks,piece]
  | succ m ih =>
    rw [Nat.succ_mul,split,← ih]
    simp [blocks,piece,List.range_succ,List.flatten_append]

theorem parts (hk : 0 < k) (hn : 2*k ≤ n) :
    (n/k-1)*k + k + n%k = n := by
  have two : 2 ≤ n/k := (Nat.le_div_iff_mul_le hk).mpr hn
  rw [← Nat.succ_mul,show (n/k-1).succ = n/k by omega,Nat.mul_comm,Nat.add_comm,Nat.mod_add_div]

def rewriteTiles (x : Ω) (n o : ℕ) (F : Word k → Word k) : List Bool :=
  let m := n/k-1
  piece x 0 o ++ (blocks x o m F).flatten ++ piece x (m*k+o) (n-(o+m*k))

theorem unchanged (x : Ω) (hk : 0 < k) (hn : 2*k ≤ n) {o : ℕ} (ho : o < k) :
    rewriteTiles x n o (id : Word k → Word k) = List.ofFn (pref n x) := by
  let m := n/k-1
  let tail := n-(o+m*k)
  have sum : m*k+k+n%k = n := parts hk hn
  have len : n = o+(m*k+tail) := by unfold tail; omega
  have full : piece x 0 n = List.ofFn (pref n x) := by simp [piece]
  rw [rewriteTiles, ← full]
  conv => rhs; rw [len,split,Nat.add_zero,split,← List.append_assoc]
  rw [blocks_id]

/-- Pack the images of aligned tiles, copying the two boundary fragments
literally. The code charges the actual outputs. -/
theorem mapped (x : Ω) (ℓ : Word k → ℕ) (F : Word k → Word k)
    (hi : ∀ w, 0 < ℓ w ∧ ℓ w ≤ W ∧ L*wt (List.ofFn w) ≤ ℓ w*B)
    (kraft : ∑ w, 2^(W - ℓ w) ≤ 2^W) (hk : 0 < k) (hn : 2*k ≤ n) (hw : W<L) :
    ∃ o < k, ∃ t : ℕ, k*t ≤ ∑ j ∈ range n, ℓ (F (pref k (shift^[j] x))) ∧
    Prints B (2*k+(L+1)*2^L*(L*k)+t/(L-W)) (rewriteTiles x n o F) := by
  classical
  let m := n/k-1
  have two : 2 ≤ n/k := (Nat.le_div_iff_mul_le hk).mpr hn
  have pos : 0 < m := by unfold m; omega
  have nsum : m*k+k+n%k = n := parts hk hn
  have rem := Nat.mod_lt n hk
  obtain ⟨o,ho,cheapest⟩ :=
    best_lane k m n hk (by omega) (fun j => ℓ (F (pref k (shift^[j] x))))
  let tail := n-(o+m*k)
  let p := blocks x o m F
  let A := (univ : Finset (Word k)).image List.ofFn
  let val : List Bool → ℕ := fun w => ℓ (Function.invFun List.ofFn w)
  have val_at (w : Word k) : val (List.ofFn w) = ℓ w :=
    congrArg ℓ (Function.leftInverse_invFun List.ofFn_injective w)
  have cost : Crease.Law.Join.fee val p = ∑ j ∈ range m, ℓ (F (pref k (shift^[j*k+o] x))) := by
    unfold Crease.Law.Join.fee p blocks
    rw [List.map_map, ← List.sum_toFinset _ List.nodup_range]
    simp [piece,val_at,Function.comp_def]
    rw [show (List.range m).toFinset = range m by ext; simp]
  refine ⟨o,ho,Crease.Law.Join.fee val p,?_,?_⟩
  · rw [cost]
    exact cheapest
  have valid : ∀ w ∈ p, w ∈ A := by
    intro w h
    obtain ⟨j,_,rfl⟩ := List.mem_map.mp h
    exact mem_image.mpr ⟨_,mem_univ _,rfl⟩
  have live : p ≠ [] := by simp [p, blocks, pos.ne']
  have K : ∑ w ∈ A, 2^(W - val w) ≤ 2^W := by
    unfold A
    rw [sum_image List.ofFn_injective.injOn]
    simpa only [val_at] using kraft
  have G : ∀ w ∈ A, 1 ≤ val w ∧ 0 < w.length ∧ w.length ≤ k ∧ L*wt w ≤ val w*B := by
    intro w h
    obtain ⟨v,_,rfl⟩ := mem_image.mp h
    rw [val_at,List.length_ofFn]
    exact ⟨(hi v).1,hk,le_rfl,(hi v).2.2⟩
  have bd : ∀ w ∈ A, val w ≤ W := by
    intro w h
    obtain ⟨v,_,rfl⟩ := mem_image.mp h
    rw [val_at]
    exact (hi v).2.1
  obtain ⟨g,u,t,r,le,mem⟩ := Crease.Law.Join.compiler p (piece x 0 o)
    (piece x (m*k+o) tail) valid live bd K G hw
  simp only [piece,List.length_ofFn] at le
  refine ⟨g,u,t,r,?_,mem⟩
  unfold tail at le
  omega

end Repack

theorem aligned_price (x : Ω) (ℓ : Word k → ℕ)
    (hi : ∀ w, 0 < ℓ w ∧ ℓ w ≤ W ∧ L*wt (List.ofFn w) ≤ ℓ w*B)
    (kraft : ∑ w, 2^(W - ℓ w) ≤ 2^W) (hk : 0 < k) (hn : 2*k ≤ n) (hw : W<L) :
    ∃ t : ℕ, k*t ≤ ∑ j ∈ range n, ℓ (pref k (shift^[j] x)) ∧
    Prints B (2*k+(L+1)*2^L*(L*k)+t/(L-W)) (List.ofFn (pref n x)) := by
  obtain ⟨o,ho,t,cost,h⟩ := Repack.mapped x ℓ id hi kraft hk hn hw
  rw [Repack.unchanged x hk hn ho] at h
  exact ⟨t,cost,h⟩

end
end Crease.Entropy.Breadth
