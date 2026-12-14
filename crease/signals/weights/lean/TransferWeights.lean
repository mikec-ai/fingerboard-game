import Main

/-! No arithmetic restrictions on T, which is the union of the finitely
many prescribed entries. The exponent bound is on the number of digits.
No assertion about the Hausdorff or Fourier dimension is used here. -/
namespace Weights
open Finset Avoidance

def nodes (M : ℕ → ℤ) (D : ℕ → Finset ℤ) (j : ℕ → ℤ → ℤ) :
    ℕ → ℤ → Set ℤ := fun n i => rotate (D n) (M n) (j n i % M n)

theorem exists_paths {M : ℕ → ℤ} {D : ℕ → Finset ℤ}
    (hM : ∀ n, 2 ≤ M n) (hD : ∀ n, (D n).Nonempty) (j : ℕ → ℤ → ℤ) :
    (paths M (nodes M D j)).Nonempty := by
  apply paths_nonempty hM
  intro n i
  obtain ⟨d,hd⟩ := hD n
  have h : 0 < M n := lt_of_lt_of_le (by decide) (hM n)
  exact ⟨(d+j n i % M n)%M n, ⟨d,hd,rfl⟩, Int.emod_nonneg _ h.ne', Int.emod_lt_of_pos _ h⟩

def Avoids {ι : Type} [Fintype ι] (t : ι → ℝ) (E : Set ℝ) : Prop :=
  ∀ (z : ℝ) (x : ι → ℝ), z ∈ E → (∀ i, x i ∈ E) →
    z = ∑ i, t i * x i → ∀ i, x i = z

theorem nodes_avoid {ι : Type} [Fintype ι] {M : ℕ → ℤ} {D : ℕ → Finset ℤ}
    (hM : ∀ n, 2 ≤ M n) (t : ι → ℝ) (ht : ∑ i, t i = 1)
    (h : ∀ n j, 0 ≤ j → j < M n → Safe t (rotate (D n) (M n) j))
    (j : ℕ → ℤ → ℤ) : Avoids t (paths M (nodes M D j)) := by
  intro z x hz hx he
  apply paths_constant t ht hM _ z x hz hx (sub_eq_zero.mpr he)
  intro n i
  have hp : 0 < M n := lt_of_lt_of_le (by decide) (hM n)
  exact h n _ (Int.emod_nonneg _ hp.ne') (Int.emod_lt_of_pos _ hp)

/-- The same sequence of masks, chosen before the equations and tree
shifts, handles all normalized positive vectors from T of bounded length. -/
theorem weights_transfer (T : Finset ℝ) (k0 : ℕ) (s : ℕ → ℝ)
    (hs : ∀ n, 0 < s n) (hs1 : ∀ n, s n < 1) :
    ∃ (M : ℕ → ℤ) (D : ℕ → Finset ℤ),
      (∀ n, 2 ≤ M n ∧ (D n).Nonempty ∧ (∀ d ∈ D n, 0 ≤ d ∧ d < M n) ∧
        s n * Real.log (M n) < Real.log (D n).card) ∧
      ∀ j : ℕ → ℤ → ℤ, (paths M (nodes M D j)).Nonempty ∧
        ∀ (ι : Type) [Fintype ι], Fintype.card ι ≤ k0 →
          ∀ t : ι → ℝ, (∀ i, t i ∈ T) → (∀ i, 0 < t i) → (∑ i, t i = 1) →
            Avoids t (paths M (nodes M D j)) := by
  choose M D hm hn hd hl h using fun n => finite_weights T k0 (s n) (hs n) (hs1 n)
  refine ⟨M,D,fun n => ⟨hm n,hn n,hd n,hl n⟩,fun j => ⟨exists_paths hm hn j,?_⟩⟩
  intro ι inst hi t ht hp ht1
  exact nodes_avoid hm t ht1 (fun n => h n ι hi t ht hp ht1) j

/-- At a fixed target ratio, an open neighborhood of each prescribed
vector works with the same mask, uniformly over all shifts. -/
theorem stable_transfer (T : Finset ℝ) (k0 : ℕ) (s : ℝ) (hs : 0 < s) (hs1 : s < 1) :
    ∃ (M : ℤ) (D : Finset ℤ), 2 ≤ M ∧ D.Nonempty ∧
      (∀ d ∈ D, 0 ≤ d ∧ d < M) ∧ s * Real.log M < Real.log D.card ∧
      (∀ j : ℕ → ℤ → ℤ, (paths (fun _ => M) (nodes (fun _ => M) (fun _ => D) j)).Nonempty) ∧
      ∀ (ι : Type) [Fintype ι], Fintype.card ι ≤ k0 →
        ∀ t : ι → ℝ, (∀ i, t i ∈ T) → (∀ i, 0 < t i) → (∑ i, t i = 1) →
        ∃ ε : ℝ, 0 < ε ∧ ∀ u : ι → ℝ, (∀ i, 0 < u i) → (∑ i, u i = 1) →
        (∀ i, |u i - t i| < ε) → ∀ j : ℕ → ℤ → ℤ,
          Avoids u (paths (fun _ => M) (nodes (fun _ => M) (fun _ => D) j)) := by
  obtain ⟨M,D,hm,hn,hd,hl,h⟩ := finite_weights T k0 s hs hs1
  refine ⟨M,D,hm,hn,hd,hl,fun j => exists_paths (fun _ => hm) (fun _ => hn) j,?_⟩
  intro ι inst hi t ht hp ht1
  obtain ⟨ε,he,hε⟩ := robust t hp ht1 D M (h ι hi t ht hp ht1)
  exact ⟨ε,he,fun u hu hu1 hub j =>
    nodes_avoid (fun _ => hm) u hu1 (fun _ => hε u hu hu1 hub) j⟩

#print axioms exists_paths
#print axioms nodes_avoid
#print axioms weights_transfer
#print axioms stable_transfer
end Weights
