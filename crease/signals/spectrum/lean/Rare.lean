import Overlap
import Mathlib.Tactic.Linarith

open MeasureTheory Set
open scoped ENNReal
namespace Spectral.Overlap

variable {G : Type*} [AddCommGroup G] [MeasurableSpace G] [MeasurableAdd₂ G]
  [MeasurableSub₂ G] [MeasurableSingletonClass G]
  (σ : Measure G) [IsProbabilityMeasure σ] [NoAtoms σ]

/-- For every accuracy there is one finite list size good for almost all
readings up to that error. The size may diverge with the accuracy. -/
def Approximable : Prop := ∀ e : ℝ, 0 < e →
  ∃ (L : ℕ) (D : G → Finset (G × G)), MeasurableSet (hit D) ∧
    (∀ z, (D z).card ≤ L) ∧ (σ.prod σ) (hit D)ᶜ ≤ ENNReal.ofReal e

def Large (r : ℝ) : Set G := {h | ∃ ν : Measure G, ν ≤ σ ∧
    ν.map (fun x => x+h) ≤ σ ∧ ENNReal.ofReal r ≤ ν univ}

/-- Quantification over all shifts, with no ambient countability assumption. -/
theorem rare (ap : Approximable σ) (r : ℝ) (hr : 0 < r) :
    (Large σ r).Finite := by
  classical
  have hp : 0 < r*r/2 := by nlinarith
  obtain ⟨L,D,hd,bd,miss⟩ := ap _ hp
  obtain ⟨n, hn⟩ := exists_nat_gt ((L : ℝ) / (r*r/2))
  have hn' := (div_lt_iff₀ hp).mp hn
  by_contra hi
  obtain ⟨H,sub,card⟩ := Set.Infinite.exists_subset_card_eq hi n
  have aux (h : G) : ∃ ν : Measure G, ν ≤ σ ∧ ν.map (fun x => x+h) ≤ σ ∧
      (h ∈ H → ENNReal.ofReal r ≤ ν univ) := by
    by_cases hh : h ∈ H
    · obtain ⟨ν,a,b,c⟩ := sub hh
      exact ⟨ν,a,b,fun _ => c⟩
    · exact ⟨0, Measure.zero_le _, by rw [Measure.map_zero]; exact Measure.zero_le _, fun he => (hh he).elim⟩
  choose ν hν using aux
  letI : ∀ h, IsFiniteMeasure (ν h) := fun h => isFiniteMeasure_of_le σ (hν h).1
  have upper := packing σ D hd L bd H ν (fun h _ => (hν h).1) (fun h _ => (hν h).2.1)
  have bound : ENNReal.ofReal ((n:ℝ)*(r*r)) ≤
      ENNReal.ofReal ((L:ℝ) + (n:ℝ)*(r*r/2)) := by
    have nonneg : (0 : ℝ) ≤ n := Nat.cast_nonneg _
    rw [ENNReal.ofReal_add (Nat.cast_nonneg L) (mul_nonneg nonneg hp.le),
      ENNReal.ofReal_mul nonneg, ENNReal.ofReal_mul hr.le,
      ENNReal.ofReal_mul nonneg,ENNReal.ofReal_natCast,ENNReal.ofReal_natCast]
    calc
      _ = ∑ _h ∈ H, ENNReal.ofReal r * ENNReal.ofReal r := by
        rw [Finset.sum_const,card,nsmul_eq_mul]
      _ ≤ ∑ h ∈ H, ν h univ * ν h univ := Finset.sum_le_sum fun h hh =>
        mul_le_mul' ((hν h).2.2 hh) ((hν h).2.2 hh)
      _ ≤ _ := upper.trans (by rw [card]; exact add_le_add le_rfl (mul_le_mul_left' miss _))
  have bad := (ENNReal.ofReal_le_ofReal_iff (add_nonneg (Nat.cast_nonneg L)
    (mul_nonneg (Nat.cast_nonneg n) hp.le))).mp bound
  linarith

/-- Countable support for the function measuring common mass. -/
theorem countable_shifts (ap : Approximable σ) :
    {h : G | ∃ ν : Measure G, ν ≤ σ ∧ ν.map (fun x => x+h) ≤ σ ∧
      ν univ ≠ 0}.Countable := by
  have hp (n : ℕ) : (0:ℝ) < 1/(n+1:ℝ) :=
    div_pos one_pos (add_pos_of_nonneg_of_pos (Nat.cast_nonneg _) one_pos)
  apply (Set.countable_iUnion (fun n : ℕ => (rare σ ap _ (hp n)).countable)).mono
  rintro h ⟨ν,a,b,c⟩
  have ne : ν univ ≠ ⊤ := ne_top_of_le_ne_top (measure_ne_top σ univ) (a univ)
  obtain ⟨n,hlt⟩ := exists_nat_one_div_lt (ENNReal.toReal_pos c ne)
  refine mem_iUnion.mpr ⟨n,ν,a,b,?_⟩
  exact (ENNReal.ofReal_le_ofReal hlt.le).trans (ENNReal.ofReal_toReal ne).le

/-- Including the identity shift in the finite bound quantifies the
obstruction to an exact, single-answer decoder. -/
theorem single_answer (D : G → Finset (G × G)) (hd : MeasurableSet (hit D))
    (bd : ∀ z, (D z).card ≤ 1) (h : G) (hh : h ≠ 0) (ν : Measure G)
    (a : ν ≤ σ) (b : ν.map (fun x => x+h) ≤ σ) :
    ν univ * ν univ ≤ 2 * (σ.prod σ) (hit D)ᶜ := by
  classical
  let ρ : G → Measure G := fun k => if k = 0 then σ else ν
  have ha (k) : ρ k ≤ σ := by unfold ρ; split <;> simp [a]
  letI : ∀ k, IsFiniteMeasure (ρ k) := fun k => isFiniteMeasure_of_le σ (ha k)
  have hb (k) (hk : k ∈ ({0,h} : Finset G)) : (ρ k).map (fun x => x+k) ≤ σ := by
    simp only [Finset.mem_insert,Finset.mem_singleton] at hk
    rcases hk with rfl|rfl
    · simp [ρ]
    · simpa [ρ,hh] using b
  have hu := packing σ D hd 1 bd {0,h} ρ (fun k _ => ha k) hb
  apply ENNReal.le_of_add_le_add_left (a := 1) ENNReal.one_ne_top
  simpa [ρ,hh, Ne.symm hh, one_add_one_eq_two] using hu

end Spectral.Overlap
