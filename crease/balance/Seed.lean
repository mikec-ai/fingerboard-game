import Cluster
import Mathlib.Combinatorics.Additive.AP.Three.Defs

/-! Encode a largest three-term-progression-free subset of [0,N) as
a cyclic seed. The modulus exceeds every possible pair sum. -/
namespace Crease.Balance

theorem roth_many (N : ℕ) (hN : 2 ≤ N) : 1 < rothNumberNat N := by
  have two : 2 ≤ rothNumberNat 2 :=
    ThreeAPFree.le_rothNumberNat (Finset.range 2) (by decide)
      (fun _ hx => Finset.mem_range.mp hx) (Finset.card_range 2)
  exact two.trans (rothNumberNat.monotone hN)

/-- Any modulus at least 2N−1 works, including the smallest one for
which no sums of elements in the entire interval wrap. -/
theorem roth_seed_of_width (N B : ℕ) (hN : 2 ≤ N) (hB : 2*N ≤ B+1) :
    ∃ m : Mask, m.M = B ∧ m.K = rothNumberNat N ∧ modularFree m := by
  obtain ⟨s,sub,card,free⟩ := rothNumberNat_spec N
  let e := s.orderEmbOfFin card
  have mem (i : Fin (rothNumberNat N)) : e i ∈ s := s.orderEmbOfFin_mem card i
  have lt (i : Fin (rothNumberNat N)) : e i < N := Finset.mem_range.mp (sub (mem i))
  let digit : Fin (rothNumberNat N) ↪ Fin B :=
    ⟨fun i => ⟨e i, by have := lt i; omega⟩, fun _ _ h => e.injective (congrArg Fin.val h)⟩
  have pos : 0 < rothNumberNat N := lt_trans (by decide) (roth_many N hN)
  refine ⟨⟨B,rothNumberNat N,by omega,pos,digit⟩,rfl,rfl,?_⟩
  intro i j k h
  change e i + e k ≡ e j + e j [MOD B] at h
  have hi := lt i
  have hj := lt j
  have hk := lt k
  have eq := h.eq_of_lt_of_lt (by omega) (by omega)
  exact ⟨e.injective (free (mem i) (mem j) (mem k) eq),
    e.injective (free.eq_right (mem i) (mem j) (mem k) eq)⟩

theorem roth_seed (N : ℕ) (hN : 2 ≤ N) :
    ∃ m : Mask, m.M = 2*N ∧ m.K = rothNumberNat N ∧ modularFree m :=
  roth_seed_of_width N (2*N) hN (by omega)

#print axioms roth_seed
#print axioms roth_many
end Crease.Balance
