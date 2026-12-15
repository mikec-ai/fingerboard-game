import Mathlib.Analysis.Asymptotics.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Nat.Prime.Defs
import Mathlib.Order.Interval.Finset.Nat

-- Source by @jsk1004ha via PR 225727, https://github.com/lefttosolve2/open-math-agents/pull/225727
-- Local statement-level mirror of the two hypotheses in
-- https://github.com/lefttosolve2/open-math-agents/blob/main/reductions/Erdos241.erdos_241.R3.H4.R1.lean
namespace OMA.R_Erdos241_erdos_241_R3_H4_R1

open Filter Finset
open scoped Asymptotics

def H1 : Prop :=
  ∀ (B : Finset ℕ),
    (∀ a₁ b₁ c₁ a₂ b₂ c₂ : ℕ,
      a₁ ∈ B → b₁ ∈ B → c₁ ∈ B → a₂ ∈ B → b₂ ∈ B → c₂ ∈ B →
      a₁ ≤ b₁ → b₁ ≤ c₁ → a₂ ≤ b₂ → b₂ ≤ c₂ →
      a₁ + b₁ + c₁ = a₂ + b₂ + c₂ → a₁ = a₂ ∧ b₁ = b₂ ∧ c₁ = c₂) →
    ((B ×ˢ B ×ˢ B ×ˢ B).filter
        (fun q ↦ (q.1 : ℤ) + q.2.1 - q.2.2.1 - q.2.2.2 = 0)).card =
      2 * B.card ^ 2 - B.card ∧
    ∀ S : Finset ℤ, (0 : ℤ) ∉ S →
      ∑ t ∈ S, ((B ×ˢ B ×ˢ B ×ˢ B).filter
          (fun q ↦ (q.1 : ℤ) + q.2.1 - q.2.2.1 - q.2.2.2 = t)).card ≤
        (4 * B.card - 4) *
          (S ∩ ((B.image Nat.cast ×ˢ B.image Nat.cast).image (fun p ↦ p.1 - p.2))).card +
        (2 * B.card - 2) *
          (S \ ((B.image Nat.cast ×ˢ B.image Nat.cast).image (fun p ↦ p.1 - p.2))).card

def H2 : Prop :=
  (∀ (B : Finset ℕ),
    (∀ a₁ b₁ c₁ a₂ b₂ c₂ : ℕ,
      a₁ ∈ B → b₁ ∈ B → c₁ ∈ B → a₂ ∈ B → b₂ ∈ B → c₂ ∈ B →
      a₁ ≤ b₁ → b₁ ≤ c₁ → a₂ ≤ b₂ → b₂ ≤ c₂ →
      a₁ + b₁ + c₁ = a₂ + b₂ + c₂ → a₁ = a₂ ∧ b₁ = b₂ ∧ c₁ = c₂) →
    ((B ×ˢ B ×ˢ B ×ˢ B).filter
        (fun q ↦ (q.1 : ℤ) + q.2.1 - q.2.2.1 - q.2.2.2 = 0)).card =
      2 * B.card ^ 2 - B.card ∧
    ∀ S : Finset ℤ, (0 : ℤ) ∉ S →
      ∑ t ∈ S, ((B ×ˢ B ×ˢ B ×ˢ B).filter
          (fun q ↦ (q.1 : ℤ) + q.2.1 - q.2.2.1 - q.2.2.2 = t)).card ≤
        (4 * B.card - 4) *
          (S ∩ ((B.image Nat.cast ×ˢ B.image Nat.cast).image (fun p ↦ p.1 - p.2))).card +
        (2 * B.card - 2) *
          (S \ ((B.image Nat.cast ×ˢ B.image Nat.cast).image (fun p ↦ p.1 - p.2))).card) →
  ∃ ε : ℕ → ℝ, ε =o[Filter.atTop] (fun _ ↦ (1 : ℝ)) ∧ (∀ p, 0 ≤ ε p) ∧
    ∀ᶠ p : ℕ in Filter.atTop, p.Prime →
      ∀ B : Finset ℕ, 0 ∈ B → B ⊆ Finset.Icc 0 (p ^ 3) →
        (∃ d ∈ B, p ^ 3 / 24 < d) →
        2 * (∑ x ∈ B, x) ≤ B.card * p ^ 3 →
        (∀ a₁ b₁ c₁ a₂ b₂ c₂ : ℕ,
          a₁ ∈ B → b₁ ∈ B → c₁ ∈ B → a₂ ∈ B → b₂ ∈ B → c₂ ∈ B →
          a₁ ≤ b₁ → b₁ ≤ c₁ → a₂ ≤ b₂ → b₂ ≤ c₂ →
          a₁ + b₁ + c₁ = a₂ + b₂ + c₂ → a₁ = a₂ ∧ b₁ = b₂ ∧ c₁ = c₂) →
        (∀ u : ℤ, (∀ x ∈ B, u ≠ (x : ℤ)) →
          ((B ×ˢ B ×ˢ B).filter (fun t ↦ (t.1 : ℤ) + (t.2.1 : ℤ) - (t.2.2 : ℤ) = u)).card ≤ 2) →
        (B.card : ℝ) ≤ (1 + ε p) * (p : ℝ)

end OMA.R_Erdos241_erdos_241_R3_H4_R1
