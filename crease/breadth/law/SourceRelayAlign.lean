import SourceRelayLower

/-! One-step sliding budgets for a square prefix permit independent
choices of alignment in each row. Ignore the nonnegative fees at
starts with an unfinished tile, but pay for those bits literally. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy
noncomputable section
variable {m k : ℕ}

def word : Tile k ≃ Word k where
  toFun x i := decide (i ∈ x)
  invFun w := univ.filter (fun i => w i)
  left_inv := by intro x; ext; simp
  right_inv := by intro w; funext; simp

private theorem bit_word (x : Ω) (X : Matrix m) (i : Fin m) (q : ℕ)
    (valid : ∀ a, (i,a) ∈ X ↔ x (a.val + q)) (j : Fin m) (h : j.val + k ≤ m) :
    word (tile k X i j) = pref k (shift^[j.val + q] x) := by
  funext a
  have h' := jump_val (j:=j) (t:=a.val) (by omega)
  simp [word,tile,valid,pref,orbit_index,h',Nat.add_assoc,
      Nat.add_left_comm,Nat.add_comm]

private theorem block_sum (x : Ω) (X : Matrix m) (i : Fin m) (q : ℕ)
    (valid : ∀ a, (i,a) ∈ X ↔ x (a.val + q)) (j : Fin m) (hk : 0 < k) (f : Word k → ℕ)
    (n : ℕ) (h : j.val + k*n ≤ m) :
    mass (f ∘ word) (tiles k X i j n) =
      ∑ a ∈ range n, f (pref k (shift^[j.val + k*a + q] x)) := by
  induction n generalizing j with
  | zero => simp [mass,tiles]
  | succ n ih =>
    rw [Nat.mul_succ] at h
    rw [tiles,mass_cons,Function.comp_apply,bit_word x X i q valid _ (by omega),
      sum_range_succ',Nat.add_comm]
    simp only [Nat.mul_zero,Nat.add_zero]
    rcases n with _|n
    · simp [mass,tiles]
    have d : (step k j).val = j.val + k := jump_val (by
      rw [Nat.mul_succ] at h; omega)
    rw [ih _ (by rw [d]; omega)]
    congr 1
    apply sum_congr rfl
    intro a _
    rw [d, Nat.mul_succ]
    rw [show j.val + k + k*a = j.val + (k*a+k) by omega]

private theorem subrows (x : ℕ → ℕ) (hk : 0 < k) (hm : k ≤ m) :
    ∃ o : Fin m, o.val < k ∧
      k * (∑ j ∈ range ((m-o.val)/k), x (o.val+k*j)) ≤ ∑ j ∈ range m, x j := by
  let active := (range k).sigma (fun i => range ((m-i)/k))
  let column := fun z : Σ _ : ℕ, ℕ => z.1 + k*z.2
  have sub : active.image column ⊆ range m := by
    intro a ha
    obtain ⟨⟨i,j⟩,hi,rfl⟩ := mem_image.mp ha
    simp [active] at hi
    have h := Nat.mul_lt_mul_of_pos_left hi.2 hk
    have := Nat.mul_div_le (m-i) k
    simp [column]
    omega
  have inj : Set.InjOn column ↑active := by
    rintro ⟨a,b⟩ ha ⟨c,d⟩ hc e
    simp [active] at ha hc
    change a + k*b = c + k*d at e
    have h := congrArg (· % k) e
    dsimp only at h
    rw [Nat.add_mul_mod_self_left,Nat.add_mul_mod_self_left,
      Nat.mod_eq_of_lt ha.1,Nat.mod_eq_of_lt hc.1] at h
    subst c
    have hb := Nat.eq_of_mul_eq_mul_left hk (Nat.add_left_cancel e)
    subst d
    rfl
  let c := fun i => ∑ j ∈ range ((m-i)/k), x (i+k*j)
  obtain ⟨o,ho,best⟩ := exists_min_image (range k) c (by
    exact ⟨0,mem_range.mpr hk⟩)
  rw [mem_range] at ho
  refine ⟨⟨o,ho.trans_le hm⟩,ho,?_⟩
  change k * c o ≤ _
  calc
    _ = ∑ _ ∈ range k, c o := by simp
    _ ≤ ∑ i ∈ range k, c i := sum_le_sum best
    _ = ∑ j ∈ active.image column, x j := by
      rw [sum_image inj]
      exact sum_sigma' (range k) _ (fun i j => x (i+k*j))
    _ ≤ _ := sum_le_sum_of_subset sub

theorem good_offsets_on {r : ℕ} (x : Ω) (hk : 0 < k) (hm : k ≤ m) (f : Word k → ℕ)
    (X : Matrix m) (e : Fin r → Fin m) (inj : Function.Injective e)
    (valid : ∀ i a, (e i,a) ∈ X ↔ x (a.val + m*i.val)) :
    ∃ off : Fin m → Fin m, (∀ i, (off i).val < k) ∧
      k * ∑ i ∈ univ.image e, mass (f ∘ word) (aligned k X off i) ≤
        ∑ j ∈ range (r*m), f (pref k (shift^[j] x)) := by
  classical
  let val := fun j => f (pref k (shift^[j] x))
  choose o small best using fun i : Fin r =>
    subrows (fun j => val (j+m*i.val)) hk hm
  let off := Function.extend e o (fun _ => (⟨0,hk.trans_le hm⟩ : Fin m))
  have ht : ∀ i, (off i).val < k := by
    intro i
    dsimp only [off, Function.extend]
    split
    · exact small _
    · exact hk
  refine ⟨off,ht,?_⟩
  rw [sum_image inj.injOn, Finset.mul_sum]
  calc
    _ ≤ ∑ i : Fin r, ∑ j ∈ range m, val (j+m*i.val) := by
      apply sum_le_sum
      intro i _
      unfold aligned
      rw [block_sum x X _ _ (valid i) _ hk f _ (by
        have := Nat.div_add_mod (m-(off (e i)).val) k
        omega)]
      have eq : off (e i) = o i := inj.extend_apply _ _ _
      rw [eq]
      exact best i
    _ = ∑ i : Fin r, ∑ j : Fin m, val (j.val+m*i.val) := by
      apply sum_congr rfl
      intro i _
      exact (Fin.sum_univ_eq_sum_range (fun j => val (j+m*i.val)) m).symm
    _ = ∑ j : Fin (r*m), val j.val := by
      rw [← Fintype.sum_prod_type (fun a : Fin r × Fin m => val (a.2.val+m*a.1.val))]
      exact Fintype.sum_equiv finProdFinEquiv _ _ (fun _ => rfl)
    _ = _ := Fin.sum_univ_eq_sum_range val _

theorem good_offsets (x : Ω) (hk : 0 < k) (hm : k ≤ m) (f : Word k → ℕ) :
    ∃ off : Fin m → Fin m, (∀ i, (off i).val < k) ∧
      k * ∑ i, mass (f ∘ word) (aligned k (source m x) off i) ≤
        ∑ j ∈ range (m*m), f (pref k (shift^[j] x)) := by
  simpa using good_offsets_on x hk hm f (source m x) id Function.injective_id
    (fun i j => by simp [source,matrix,pref,finProdFinEquiv])

end
end Crease.Law.Relay
