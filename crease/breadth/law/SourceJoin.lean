import SourceCost
import JoinCount

/-!
The join machine obeys the entropy lower bound, even if its reusable
weight varies arbitrarily with length. No counting hypothesis remains.
-/

namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset
noncomputable section

theorem assembly_count {g n : ℕ} (room : g+2 ≤ n) :
    (Law.Join.size g : ℝ) ≤ exp (g*(log n+3) + 3*log n) := by
  unfold Law.Join.size
  push_cast
  apply (log_le_iff_le_exp (by positivity)).mp
  rw [log_mul (by positivity) (by positivity),log_mul (by positivity) (by positivity),
      log_pow,log_pow]
  push_cast
  have bound : (g:ℝ)+2 ≤ n := by exact_mod_cast room
  have h₁ : log (g+1) ≤ log n := log_le_log (by positivity) (by linarith)
  have h₂ : log (g+2) ≤ log n := log_le_log (by positivity) bound
  have h₃ : log 2 ≤ log n := log_le_log (by norm_num) (by linarith)
  have h₄ : log 2 ≤ 1 := by linarith [log_le_sub_one_of_pos (by norm_num : (0:ℝ)<2)]
  linarith [mul_le_mul_of_nonneg_left h₂ (by positivity : (0:ℝ) ≤ g+1),
    mul_le_mul_of_nonneg_left h₄ (by positivity : (0:ℝ) ≤ g)]

/-- The lower bound in nats holds for every successful execution, even
when the programmer and the number of joins are selected after reading
the target. The charge is g log n for a word of length n. -/
theorem assembly_information (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (B : ℕ → ℕ) :
    ∀ᵐ x ∂μ, ∀ a : ℝ, a < rate μ → ∀ᶠ n : ℕ in atTop, ∀ g : ℕ,
      Law.Join.Prints (B n) g (List.ofFn (pref n x)) → a*n < g*log n := by
  let P (n g : ℕ) (w : Word n) := Law.Join.Prints (B n) g (List.ofFn w)
  have cap : ∀ᶠ n in atTop, ∀ g : ℕ, g+2 ≤ n → ∀ D : Finset (Word n),
      (∀ w ∈ D, ∃ k ≤ g, P n k w) →
      (D.card : ℝ) ≤ exp (g*(1*log n + 3) + 3*log n) := by
    refine Eventually.of_forall fun n g room D good => ?_
    have price (w) (hw : w ∈ D.image List.ofFn) : Law.Join.Prints (B n) g w := by
      obtain ⟨v,hv,rfl⟩ := mem_image.mp hw
      obtain ⟨k,le,i,p,h,r,fee,out⟩ := good v hv
      exact ⟨i,p,h,r,fee.trans le,out⟩
    have card := Law.Join.output_count _ price
    rw [card_image_of_injective _ List.ofFn_injective] at card
    rw [one_mul]
    exact (Nat.cast_le.mpr card).trans (assembly_count room)
  simpa only [P,one_mul] using native_information μ hμ P zero_lt_one (by norm_num) cap

#print axioms assembly_information
end
end Crease.Entropy.Breadth
