import CoverTile
import SourceRelayLower

/-! k staggered runs of t blocks each, with a single copied bit after
every run. This visits every residue even for periodic sources. -/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Finset
noncomputable section
variable {k t : ℕ}

def place (t k : ℕ) : Fin k × Fin (t*k+1) ≃ Fin ((t*k+1)*k) :=
  finProdFinEquiv.trans (finCongr (Nat.mul_comm _ _))

def spaced (w : Pool.Word ((t*k+1)*k)) : Fin (k*t) → Pool.Word k :=
  fun i a =>
    let z := (finProdFinEquiv.symm i : Fin k × Fin t)
    w (place t k (z.1,(finProdFinEquiv (z.2,a)).castSucc))

theorem spaced_pick (t k : ℕ) (r : Fin k) (j : Fin t) (x : Ω) :
    spaced (pref ((t*k+1)*k) x) (finProdFinEquiv (r,j)) =
      pref k (shift^[j.val*k+r.val*(t*k+1)] x) := by
  funext a
  simp only [spaced,Equiv.symm_apply_apply,pref,orbit_index]
  change x (a.val + k*j.val + (t*k+1)*r.val) = _
  congr 1
  ring

def backup (w : Pool.Word ((t*k+1)*k)) : Pool.Word k :=
  fun i => w (place t k (i,Fin.last _))

def reinsert (v : Pool.Word (k*t*k)) (z : Pool.Word k) : Pool.Word ((t*k+1)*k) :=
  fun i =>
    let p := (place t k).symm i
    Fin.lastCases (z p.1)
      (fun a => let u := (finProdFinEquiv.symm a : Fin t × Fin k)
                v (finProdFinEquiv (finProdFinEquiv (p.1,u.1),u.2))) p.2

private theorem tally (g : Bool → Bool → ℝ) (w : Pool.Word ((t*k+1)*k))
    (v : Pool.Word (k*t*k)) (z : Pool.Word k) :
    ∑ i, g (w i) (reinsert v z i) =
    (∑ i, g (flatten (spaced w) i) (v i)) + ∑ i, g (backup w i) (z i) := by
  rw [← Equiv.sum_comp (place t k),Fintype.sum_prod_type]
  simp_rw [Fin.sum_univ_castSucc]
  rw [sum_add_distrib]
  congr 1
  · rw [← Equiv.sum_comp (finProdFinEquiv (m:=k*t) (n:=k)),Fintype.sum_prod_type,
      ← Equiv.sum_comp (finProdFinEquiv (m:=k) (n:=t)),Fintype.sum_prod_type]
    apply sum_congr rfl
    intro i _
    rw [← Equiv.sum_comp (finProdFinEquiv (m:=t) (n:=k)),Fintype.sum_prod_type]
    simp only [reinsert,spaced,flatten_pair,Equiv.symm_apply_apply,Fin.lastCases_castSucc]
  · simp [reinsert,backup]

theorem reinsert_error (w : Pool.Word ((t*k+1)*k)) (v : Pool.Word (k*t*k)) :
    Pool.hamming w (reinsert v (backup w)) = Pool.hamming (flatten (spaced w)) v := by
  simpa [Pool.hamming] using tally (fun a b => if a = b then 0 else 1) w v (backup w)

theorem reinsert_weight (v : Pool.Word (k*t*k)) (z : Pool.Word k) :
    Pool.weight (reinsert v z) ≤ Pool.weight v + k := by
  have e := tally (fun _ b => if b then 1 else 0) (fun _ => false) v z
  unfold Pool.weight
  rw [e]
  apply add_le_add_left
  have q : (∑ i : Fin k, if z i then (1:ℝ) else 0) ≤ ∑ _ : Fin k, (1:ℝ) :=
    sum_le_sum (fun i _ => by split <;> simp)
  simpa using q

/-- All k spacer bits are charged. The number of entries rises by at most
a factor of 2^k and their weights rise by at most k, with no added error. -/
theorem spacer_book {m : ℕ} {c D : ℝ} (hd : 0 ≤ D)
    (C : Finset (Pool.Word (k*t*k))) (size : C.card ≤ 2^m)
    (wt : ∀ v ∈ C, Pool.weight v ≤ c*m) :
    ∃ B : Finset (Pool.Word ((t*k+1)*k)), B.card ≤ 2^(m+k) ∧
      (∀ b ∈ B, Pool.weight b ≤ c*m + k) ∧
      ∀ w, (∃ v ∈ C, Pool.hamming (flatten (spaced w)) v ≤ D*(k*t*k:ℕ)) →
        ∃ b ∈ B, Pool.hamming w b ≤ D*((t*k+1)*k:ℕ) := by
  refine ⟨(C ×ˢ (univ : Finset (Pool.Word k))).image (fun p => reinsert p.1 p.2),?_,?_,?_⟩
  · apply card_image_le.trans
    rw [card_product,card_univ,Fintype.card_fun,Fintype.card_fin,Fintype.card_bool,pow_add]
    exact Nat.mul_le_mul_right _ size
  · intro b hb
    obtain ⟨⟨v,z⟩,h,rfl⟩ := mem_image.mp hb
    exact (reinsert_weight v z).trans (add_le_add_right (wt v (mem_product.mp h).1) _)
  intro w hw
  obtain ⟨v,hv,err⟩ := hw
  refine ⟨reinsert v (backup w),mem_image.mpr ⟨(v,backup w),mem_product.mpr
    ⟨hv,mem_univ _⟩,rfl⟩,?_⟩
  rw [reinsert_error]
  exact err.trans (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr
    (Nat.mul_le_mul_right _ (by rw [Nat.mul_comm k t]; exact Nat.le_succ _))) hd)

end
end Crease.Entropy.Breadth.Cover
