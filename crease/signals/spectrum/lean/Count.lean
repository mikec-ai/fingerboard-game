import Delay
import Mathlib.Data.Fintype.Card

namespace Spectral.Plan
variable (P : Plan)

/-- On a common output prefix, every distinct interior symbol prefix needs
a different terminal carry. The alphabet size and the level do not matter. -/
theorem four {ι : Type} [Fintype ι] (N : ℕ) (z : Digits) (t : ι → Digits) (x : ι → Stream)
    (ex : ∀ i j, j ≤ N → P.RecordAt z (t i) (x i) j)
    (good : ∀ i j, j ≤ N → (P.table j (x i)).inside (x i j))
    (distinct : ∀ i k, Agree (x i) (x k) (N+1) → i = k) :
    Fintype.card ι ≤ 4 := by
  let f (i : ι) : Fin 4 := ⟨(t i (N+1)+1).toNat, by
    have h := (ex i N le_rfl).2.1
    unfold Carry at h
    omega⟩
  have hi : Function.Injective f := by
    intro i k he
    have h := congrArg Fin.val he
    change (t i (N+1)+1).toNat = (t k (N+1)+1).toNat at h
    have ll := (ex i N le_rfl).2.1
    have rr := (ex k N le_rfl).2.1
    unfold Carry at ll rr
    exact distinct i k (P.last_carry (z := z) (z' := z) N (fun _ _ => rfl)
      (ex i) (ex k) (good i) (by omega))
  simpa using Fintype.card_le_of_injective f hi

/-- The seed index can be chosen AFTER the common first carry is known.
The family may change all later code tables when the seed changes. -/
theorem with_seed {ι : Type} (family : ι → Plan) (z : Digits) (first : Code)
    (shared : ∀ i x, (family i).table 0 x = first)
    (valid : ∀ i, (family i).Safe z) (fits : ι → ℤ → Prop)
    (cover : ∀ a : ℤ, a = 0 ∨ a = 1 → ∃ i, fits i a) :
    ∃ i t x, fits i (t 0) ∧ ∀ j, (family i).RecordAt z t x j := by
  obtain ⟨i, hi⟩ := cover _ (first.out_bit (z 0))
  refine ⟨i,(family i).carry z,(family i).stream z, ?_,(family i).encode_all z (valid i)⟩
  unfold carry
  rw [shared]
  exact hi

/-- Fold the leftmost n digits into a single integer, allowing varying radices. -/
def pack (M f : Digits) : ℕ → ℤ
  | 0 => 0
  | n+1 => M n * pack M f n + f n

def weight (M : Digits) : ℕ → ℤ
  | 0 => 1
  | n+1 => M n * weight M n

theorem telescope {M raw z t : Digits} (n : ℕ)
    (he : ∀ j, j < n → raw j + t (j+1) = z j + M j * t j) :
    pack M raw n + t n = pack M z n + weight M n * t 0 := by
  induction n with
  | zero => simp [pack,weight]
  | succ n ih =>
    simp only [pack,weight]
    linear_combination M n * ih (fun j hj => he j (by omega)) + he n (by omega)

end Spectral.Plan
