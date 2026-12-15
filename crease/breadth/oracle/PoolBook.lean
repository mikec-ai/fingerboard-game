import BookSupply
import PoolBookProduct
import PoolBookScale

/-!
At the pooled rate a single interleaved book fits both count and weight
constraints. Fix one source block width first, then choose a common larger
tile for all lanes. The zero-distortion branch allows only exact matches.
-/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth Filter MeasureTheory Finset
noncomputable section
variable {d : ℕ} {c D b η : ℝ}

private lemma widths {k : ℕ} (hk : 0 < k) :
    Tendsto (fun t : ℕ => (t*k+1)*k) atTop atTop := by
  apply tendsto_atTop_mono (f:=fun t => t) _ tendsto_id
  intro t
  exact (Nat.le_mul_of_pos_right t hk).trans
    ((Nat.le_succ _).trans (Nat.le_mul_of_pos_right _ hk))

/-- Each marginal list exists for every sufficiently large common t.
The union of exceptional cylinders is estimated lane by lane. -/
theorem pooled_book (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D)
    (hb : Pool.rateC (fun t => streams μ (t+1)) c D < b) (hη : 0 < η) (K₀ : ℕ) :
    ∃ K m : ℕ, K₀ ≤ K ∧ 0 < K ∧
    ∃ (C : Finset (Pool.Word (K*d))) (bad : Fin d → Finset (Pool.Word K)),
      C.card ≤ 2^m ∧ (∀ v ∈ C, Pool.weight v ≤ c*m) ∧ (m:ℝ) < (K*d:ℕ)*b ∧
      (∀ i, ∑ w ∈ bad i, prob (μ i) K w < η) ∧
      ∀ x : Fin d → Pool.Word K, (∀ i, x i ∉ bad i) →
        ∃ y ∈ C, Pool.hamming (weave x) y ≤ D*(K*d:ℕ) := by
  obtain ⟨k,hk,⟨A⟩⟩ := pooled_allowances (streams μ) hd hc hD hb
  have all := eventually_all.mpr fun i => Cover.supply (μ i) (hμ i) hk (A.J i)
    (A.info_lt i) (A.load_lt i) (A.err_nn i) (A.err_ok i) hη
  obtain ⟨t,lists,room,m,bits,load,strict⟩ := (all.and (((widths hk).eventually_ge_atTop K₀).and
    ((widths hk).eventually (A.scale hd hk hc)))).exists
  let K := (t*k+1)*k
  obtain ⟨C,bad,cap,cost,rare,covers⟩ := combine_books (K:=K) μ hd
    (fun i => ⌈A.I i*K/k⌉₊) (fun i => A.R i*K/k) A.E bits load A.err_rate lists
  exact ⟨K,m,room,Nat.mul_pos (Nat.succ_pos _) hk,C,bad,cap,cost,strict,rare,covers⟩

#print axioms pooled_book
end
end Crease.Law.Oracle
