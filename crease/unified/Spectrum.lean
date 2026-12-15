import Systems
import ValuationCount

/-! A compact receiver for every rational dimension between zero and one.
The Fourier obstruction above the indicated dimension for *other* sets
is a separate argument in the accompanying manuscript. -/
namespace Crease.Transfer
open Filter Topology Finset
noncomputable section

theorem rational_spectrum {p h r : ℕ} [Fact p.Prime] (hr : 0 < r)
    (rh : r ≤ h) (hp : h ≤ p) :
    let W := primeMatrix p h r
    Tendsto (alphabetRate (OnlyBalanced (paired W))) atTop (𝓝 ((r:ℝ)/h)) ∧
    ∃ E, SalemCarrier E ((r:ℝ)/h) ∧
      ∀ x y : Fin h → ℝ, (∀ i, x i ∈ E) → (∀ i, y i ∈ E) →
        rowValue W x = rowValue W y → x = y := by
  let W := primeMatrix p h r
  have rate : Tendsto (alphabetRate (OnlyBalanced (paired W))) atTop (𝓝 ((r:ℝ)/h)) :=
    valuation_exponent hr rh hp
  refine ⟨rate,?_⟩
  have single : OnlyBalanced (paired W) {0} := by
    apply (ordered_iff (prime_subset_unique hr hp)).mpr
    intro x y hx hy _
    exact funext fun i => Eq.trans (show x i = 0 from hx i) (show y i = 0 from hy i).symm
  let cost := fun k => ∑ i, |paired W k i|
  obtain ⟨c,hi⟩ := exists_nat_gt (max (2:ℝ) (∑ k, cost k))
  obtain ⟨lo,top⟩ := max_lt_iff.mp hi
  have margin (k) : cost k < c := lt_of_le_of_lt (single_le_sum
    (f:=cost) (fun _ _ => sum_nonneg fun _ _ => abs_nonneg _) (mem_univ k)) top
  obtain ⟨E,salem,works⟩ := predicate_transfer single c (by exact_mod_cast lo.le)
  have eq : alphabetExponent (OnlyBalanced (paired W)) = (r:ℝ)/h := rate.limsup_eq
  rw [eq] at salem
  refine ⟨E,salem,(ordered_iff (prime_subset_unique hr hp)).mp (works _ margin ?_)⟩
  intro S lat clean
  exact (prime_gap_iff p h r lat).mpr clean

#print axioms rational_spectrum
end
end Crease.Transfer
