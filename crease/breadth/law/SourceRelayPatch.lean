import SourceRelayLaw
import PoolLaw

/-! Replace every complete aligned tile by a reconstructed tile.
Unaligned ends stay literal. The error is counted at the delivered
entries of the matrix, not on an auxiliary word. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {m k : ℕ}

def bits (X : Matrix m) (i a : Fin m) := decide ((i,a) ∈ X)

def errors (X Y : Matrix m) := ∑ i, Pool.hamming (bits X i) (bits Y i)

private def start (k : ℕ) (j : Fin m) (t : ℕ) := jump j (k*t)

private def span (k : ℕ) (j : Fin m) := (m - j.val) / k

private theorem fits (j : Fin m) (t : Fin (span k j)) :
    j.val + k*t.val + k ≤ m := by
  have h : k * (t.val+1) ≤ k * ((m-j.val)/k) := Nat.mul_le_mul_left k t.isLt
  rw [Nat.mul_succ] at h
  have := Nat.mul_div_le (m-j.val) k
  omega

private def index (k : ℕ) (j : Fin m) (z : Fin (span k j) × Fin k) :=
  jump (start k j z.1.val) z.2.val

private theorem address (j : Fin m) (t : Fin (span k j)) (a : Fin k) :
    (index k j (t,a)).val = j.val + k*t.val + a.val := by
  have h := fits j t
  have ha := a.isLt
  have u : (start k j t.val).val = j.val + k*t.val := jump_val (by omega)
  exact (jump_val (j:=start k j t.val) (t:=a.val) (by omega)).trans (by rw [u])

private theorem inject (k : ℕ) (j : Fin m) : Function.Injective (index k j) := by
  rintro ⟨t,a⟩ ⟨s,b⟩ e
  have h := congrArg Fin.val e
  rw [address,address,Nat.add_assoc,Nat.add_assoc] at h
  have eq := Nat.add_left_cancel h
  rw [Nat.add_comm (k*t.val),Nat.add_comm (k*s.val)] at eq
  have rem := congrArg (· % k) eq
  dsimp only at rem
  rw [Nat.add_mul_mod_self_left,Nat.add_mul_mod_self_left,
    Nat.mod_eq_of_lt a.isLt,Nat.mod_eq_of_lt b.isLt] at rem
  exact Prod.ext (Fin.ext (Nat.eq_of_mul_eq_mul_left (by omega)
    (Nat.add_left_cancel (rem ▸ eq)))) (Fin.ext rem)

private def patchRow (F : Word k → Word k) (X : Matrix m) (i j : Fin m) :=
  Function.extend (index k j)
    (fun z => F (word (tile k X i (start k j z.1.val))) z.2) (bits X i)

def patch (F : Word k → Word k) (X : Matrix m) (off : Fin m → Fin m) : Matrix m :=
  univ.filter (fun z => patchRow F X z.1 (off z.1) z.2)

private theorem original (X : Matrix m) (i j : Fin m) (t : Fin (span k j)) (a : Fin k) :
    bits X i (index k j (t,a)) = word (tile k X i (start k j t.val)) a := by
  simp [bits,word,tile,index]

private theorem edited (F : Word k → Word k) (X : Matrix m) (off : Fin m → Fin m)
    (i : Fin m) : bits (patch F X off) i = patchRow F X i (off i) := by
  funext
  simp [bits,patch]

private theorem rewritten (F : Word k → Word k) (X : Matrix m) (off : Fin m → Fin m)
    (i : Fin m) (t : Fin (span k (off i))) :
    word (tile k (patch F X off) i (start k (off i) t.val)) =
    F (word (tile k X i (start k (off i) t.val))) := by
  funext a
  rw [← original _ _ (off i) t a,edited]
  exact (inject _ _).extend_apply _ _ _

private theorem row_error {D : ℝ} (hd : 0 ≤ D) (F : Word k → Word k)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*k) (X : Matrix m) (i j : Fin m) :
    Pool.hamming (bits X i) (patchRow F X i j) ≤ D*m := by
  unfold Pool.hamming
  let f := fun a => if bits X i a = patchRow F X i j a then (0:ℝ) else 1
  have eq : ∑ a, f a = ∑ a ∈ univ.image (index k j), f a := by
    apply Eq.symm
    apply sum_subset (subset_univ _)
    intro a _ ha
    have h : ¬ ∃ z, index k j z = a := by simpa using ha
    simp [f,patchRow,Function.extend_apply' _ _ _ h]
  change ∑ a, f a ≤ _
  rw [eq,sum_image (inject _ _).injOn,Fintype.sum_prod_type]
  calc
    _ ≤ ∑ _ : Fin (span k j), D*k := by
      apply sum_le_sum
      intro t _
      simp only [f,patchRow,original,(inject k j).extend_apply]
      exact dist _
    _ ≤ _ := by
      rw [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,mul_left_comm,← Nat.cast_mul]
      exact mul_le_mul_of_nonneg_left (Nat.cast_le.mpr
        ((Nat.div_mul_le_self (m-j.val) k).trans (Nat.sub_le _ _))) hd

theorem patch_row_error {D : ℝ} (hd : 0 ≤ D) (F : Word k → Word k)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*k) (X : Matrix m) (off : Fin m → Fin m)
    (i : Fin m) : Pool.hamming (bits X i) (bits (patch F X off) i) ≤ D*m := by
  rw [edited]
  exact row_error hd F dist _ _ _

theorem patch_error {D : ℝ} (hd : 0 ≤ D) (F : Word k → Word k)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*k) (X : Matrix m) (off : Fin m → Fin m) :
    errors X (patch F X off) ≤ D*(m:ℝ)^2 := by
  unfold errors
  simp only [edited]
  apply (sum_le_sum (fun i _ => row_error hd F dist X i (off i))).trans
  rw [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,mul_left_comm,pow_two]

private theorem tile_fees (X : Matrix m) (i j : Fin m) (hk : 0 < k)
    (f : Word k → ℕ) (n : ℕ) (valid : j.val + k*n ≤ m) :
    mass (f ∘ word) (tiles k X i j n) =
      ∑ t ∈ range n, f (word (tile k X i (start k j t))) := by
  induction n generalizing j with
  | zero => simp [tiles,mass]
  | succ n ih =>
    rw [Nat.mul_succ] at valid
    rw [tiles,mass_cons,Function.comp_apply,sum_range_succ',Nat.add_comm]
    have eq : start k j 0 = j := Fin.ext (by simp [start,jump])
    rw [eq]
    rcases n with _|n
    · simp [tiles,mass]
    have e : (step k j).val = j.val + k := jump_val (by rw [Nat.mul_succ] at valid; omega)
    rw [ih _ (by omega)]
    congr 1
    apply sum_congr rfl
    intro t ht
    have ht' := Nat.mul_le_mul_left k (mem_range.mp ht)
    change k*(t+1) ≤ k*(n+1) at ht'
    rw [Nat.mul_succ] at ht'
    have q : start k (step k j) t = start k j (t+1) := by
      apply Fin.ext
      unfold start
      rw [Nat.mul_succ]
      rw [jump_val (by omega),jump_val (by omega)]
      omega
    rw [q]

theorem patch_mass (X : Matrix m) (off : Fin m → Fin m) (i : Fin m)
    (hk : 0 < k) (f : Word k → ℕ) (F : Word k → Word k) :
    mass (f ∘ word) (aligned k (patch F X off) off i) =
    mass ((f ∘ F) ∘ word) (aligned k X off i) := by
  have h : (off i).val + k*((m-(off i).val)/k) ≤ m := by
    have := Nat.div_add_mod (m-(off i).val) k
    omega
  unfold aligned
  rw [tile_fees _ _ _ hk _ _ h,tile_fees _ _ _ hk _ _ h]
  apply sum_congr rfl
  intro t ht
  exact congrArg f (rewritten F X off i ⟨t,mem_range.mp ht⟩)

end
end Crease.Law.Relay
