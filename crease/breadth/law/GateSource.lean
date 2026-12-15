import GateEntropy
import SourceCost

/-! Almost-sure entropy converse for actual three-stage circuits with
an unbounded supply of clean work wires and one per input bit. Any
address order fixed in advance, including ordinary binary order, works.
The exceptional null set may depend on the address order. -/
namespace Crease.Law.Gate
open MeasureTheory Filter Real Finset Crease.Entropy Crease.Entropy.Breadth
noncomputable section
open scoped Classical

abbrev AddressOrder := ∀ L : ℕ, Bits L ≃ Fin (2^L)

def arrange (order : AddressOrder) (L : ℕ) (w : Word (2^L)) : Bits L → Bool :=
  fun a => w (order L a)

def source (order : AddressOrder) (L : ℕ) (x : Ω) := arrange order L (pref (2^L) x)

def price {W : Type} (L : ℕ) (g : Circuit W) : ℝ := (g.cost : ℝ)*L / 2^L

private def represented (order : AddressOrder) (n g : ℕ) (w : Word n) :=
  ∃ L : ℕ, ∃ eq : n = 2^L,
    Version.Implemented (id : Bits L → Bits L) g (arrange order L (eq ▸ w))

private theorem dictionary (order : AddressOrder) (n g : ℕ) (room : g+2 ≤ n)
    (D : Finset (Word n)) (h : ∀ w ∈ D, ∃ k ≤ g, represented order n k w) :
    (D.card : ℝ) ≤ exp (g*(1*log n + 10) + 10*log n) := by
  rcases D.eq_empty_or_nonempty with rfl|⟨w,hw⟩
  · rw [card_empty,Nat.cast_zero]
    exact (exp_pos _).le
  obtain ⟨_,_,L,rfl,_⟩ := h w hw
  have inj : Function.Injective (arrange order L) := by
    intro u v eq
    funext i
    obtain ⟨a,rfl⟩ := (order L).surjective i
    exact congrFun eq a
  have sub : D.image (arrange order L) ⊆ Version.cheap L g := by
    intro y hy
    obtain ⟨u,hu,rfl⟩ := mem_image.mp hy
    obtain ⟨k,le,l,e,S,d,p,cost,out⟩ := h _ hu
    obtain rfl := (Nat.pow_right_inj (by decide : 2 ≤ 2)).mp e
    exact Version.mem_cheap ⟨S,d,p,cost.trans le,out⟩
  have bound := (card_le_card sub).trans (Version.bits_bound L g (by omega))
  rw [card_image_of_injective _ inj] at bound
  apply (Nat.cast_le.mpr bound).trans
  push_cast
  apply (log_le_iff_le_exp (by positivity)).mp
  rw [log_pow,log_pow]
  push_cast
  have large : (1:ℝ) ≤ L := by
    have pos : 1 ≤ L := by
      by_cases zero : L = 0
      · simp [zero] at room
      · omega
    exact_mod_cast pos
  have small : log 2 ≤ 1 := by linarith [log_le_sub_one_of_pos (show (0:ℝ)<2 by norm_num)]
  have l := log_pos (by norm_num : (1:ℝ)<2)
  linarith [mul_le_mul_of_nonneg_left small (Nat.cast_nonneg g),
    mul_le_mul_of_nonneg_right large l.le]

theorem power_top : Tendsto (fun L : ℕ => (2:ℕ)^L) atTop atTop := by
  apply tendsto_atTop.2
  intro b
  filter_upwards [eventually_ge_atTop b] with L large
  exact large.trans (Nat.lt_two_pow_self (n:=L)).le

theorem information (order : AddressOrder) (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) :
    ∀ᵐ x ∂μ, ∀ a : ℝ, a < rate μ / log 2 → ∀ᶠ L : ℕ in atTop,
      ∀ (S : Type) (_ : DecidableEq S) (g : Circuit (Fin L ⊕ S)),
        table g (Version.start id) = source order L x → a < price L g := by
  have lower := native_information μ hμ (represented order) (u:=1) (A:=10)
    (by norm_num) (by norm_num) (Eventually.of_forall (dictionary order))
  filter_upwards [lower] with x hx a ha
  have l := log_pos (by norm_num : (1:ℝ)<2)
  filter_upwards [power_top.eventually (hx _ ((lt_div_iff₀ l).mp ha))] with L high S d g out
  specialize high g.cost ⟨L,rfl,S,d,g,le_rfl,out⟩
  push_cast at high
  rw [log_pow] at high
  rw [price,lt_div_iff₀ (by positivity)]
  apply lt_of_mul_lt_mul_right _ l.le
  linarith

#print axioms information
end
end Crease.Law.Gate
