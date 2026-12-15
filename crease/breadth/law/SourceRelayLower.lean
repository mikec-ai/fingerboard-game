import RelayLimit
import RelayCount
import SourceCost
import Mathlib.Logic.Equiv.Fin.Basic

/-! The dictionary converse applies to the actual rectangle machine.
Square lengths use a genuine reindexing of the input prefix. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy
noncomputable section
variable {m : ℕ}

def matrix (w : Word (m*m)) : Matrix m :=
  univ.filter (fun x => w (finProdFinEquiv x))

def source (m : ℕ) (x : Ω) := matrix (pref (m*m) x)

theorem square_top : Tendsto (fun m : ℕ => m*m) atTop atTop :=
  tendsto_id.atTop_mul_atTop₀ tendsto_id

theorem matrix_injective : Function.Injective (matrix (m:=m)) := by
  intro u v e
  funext i
  obtain ⟨a,rfl⟩ := (finProdFinEquiv (m:=m) (n:=m)).surjective i
  have t : a ∈ matrix u ↔ a ∈ matrix v := by rw [e]
  simpa [matrix] using (show u (finProdFinEquiv a) = v (finProdFinEquiv a) from
    Bool.eq_iff_iff.mpr (by simpa [matrix] using t))

private def cheap (n g : ℕ) (w : Word n) : Prop :=
  ∃ m : ℕ, ∃ eq : n = m*m, ∃ p : Plan m, price p ≤ g ∧ output p = matrix (eq ▸ w)

private theorem dictionary_count (n g : ℕ) (room : g + 2 ≤ n) (D : Finset (Word n))
    (h : ∀ w ∈ D, ∃ k ≤ g, cheap n k w) :
    (D.card:ℝ) ≤ exp (g*((1/2)*log n + 5) + 5*log n) := by
  by_cases hD : D.Nonempty
  · obtain ⟨w,hw⟩ := hD
    obtain ⟨_,_,m,rfl,_⟩ := h w hw
    have hp (y) (hy : y ∈ D.image (matrix (m:=m))) :
        ∃ p : Plan m, price p ≤ g ∧ output p = y := by
      obtain ⟨v,hv,rfl⟩ := mem_image.mp hy
      obtain ⟨k,le,l,eq,p,fee,out⟩ := h v hv
      obtain rfl := Nat.mul_self_inj.mp eq
      exact ⟨p,fee.trans le,out⟩
    have bound := count _ hp
    rw [card_image_of_injective _ matrix_injective] at bound
    apply (Nat.cast_le.mpr bound).trans
    have pm : 0 < m := Nat.pos_of_ne_zero (by rintro rfl; simp at room)
    have gm : (1:ℝ) ≤ m := by exact_mod_cast pm
    push_cast
    apply (log_le_iff_le_exp (by positivity)).mp
    rw [log_pow,log_mul (by positivity) (by positivity)]
    have sm : log (4*m+1 : ℝ) ≤ log m + 5 := calc
      _ ≤ log (5*m : ℝ) := log_le_log (by positivity) (by linarith)
      _ = log m + log 5 := by rw [log_mul (by norm_num) (by positivity), add_comm]
      _ ≤ _ := by linarith [log_le_sub_one_of_pos (by norm_num : (0:ℝ)<5)]
    nlinarith [log_nonneg gm, mul_le_mul_of_nonneg_left sm (Nat.cast_nonneg g)]
  · rw [not_nonempty_iff_eq_empty.mp hD,card_empty,Nat.cast_zero]
    exact (exp_pos _).le

def normalizedPrice (p : Plan m) := (price p:ℝ)*width m/(m:ℝ)^2

theorem information (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ) :
    ∀ᵐ x ∂μ, ∀ a : ℝ, a < rate μ / log 2 → ∀ᶠ m : ℕ in atTop, ∀ p : Plan m,
      output p = source m x → a < normalizedPrice p := by
  have base := Breadth.native_information μ hμ cheap (u:=1/2) (A:=5) (by norm_num)
    (by norm_num) (Eventually.of_forall dictionary_count)
  filter_upwards [base] with x hx a ha
  have l := log_pos (by norm_num : (1:ℝ)<2)
  filter_upwards [square_top.eventually (hx _ ((lt_div_iff₀ l).mp ha)),
    eventually_gt_atTop 0] with m high pos p out
  specialize high (price p) ⟨m,rfl,p,le_rfl,out⟩
  rw [Nat.cast_mul,log_mul (by positivity) (by positivity)] at high
  rw [normalizedPrice,width,logb,lt_div_iff₀ (by positivity),
    ← mul_div_assoc,lt_div_iff₀ l]
  convert high using 1 <;> ring

end
end Crease.Law.Relay
