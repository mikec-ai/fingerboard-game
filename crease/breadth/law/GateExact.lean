import GatePool

/-! Readout optimality and whole-program bounds for filled slots. The
address map is part of the low-mask library. No permutation of arbitrary
N-bit data is supplied as a free operation. -/
namespace Crease.Law.Gate
noncomputable section
open Finset
open scoped Classical
variable {J : Type} {n k s f : ℕ}

namespace Layout

variable [Fintype J]

theorem total_weight (L : Layout J k s) (u : Piece n J → Bits s) :
    weight (L.output u) = ∑ a : Piece n J, L.load a.2 (u a) := by
  let occurs := fun a : Piece n J =>
    (univ.filter fun x => fires L.library (a.1,a.2,u a,none) x = true)
  have condition (x : Addr n k) (a : Piece n J) :
      x ∈ occurs a ↔ (x.1,L.slot x.2) = a ∧ L.output u x = true := by
    rcases a with ⟨r,j⟩
    by_cases row : x.1 = r
    · by_cases slot : L.slot x.2 = j
      · simp [occurs,fires,library,eligible,row,slot,output]
      · simp [occurs,fires,library,eligible,row,slot]
    · simp [occurs,fires,library,eligible,row]
  have disjoint : (↑(univ : Finset (Piece n J)) : Set (Piece n J)).PairwiseDisjoint occurs := by
    intro a _ b _ ne
    exact disjoint_left.mpr fun {x} ha hb =>
      ne (((condition x a).mp ha).1.symm.trans ((condition x b).mp hb).1)
  have eq : univ.filter (fun x => L.output u x = true) = univ.biUnion occurs := by
    ext x
    simp [mem_biUnion,condition]
  unfold weight
  rw [eq,card_biUnion disjoint]
  exact sum_congr rfl fun a _ => fires_weight L.library (a.1,a.2,u a,none)

/-- Lower bound for every alternative circuit. The initializer can even
be chosen arbitrarily provided its answers and omission bound hold. -/
theorem lower_cost {W : Type} [DecidableEq W] (L : Layout J k s)
    (u : Piece n J → Bits s) (B : ℕ) (g : Circuit W) (init : Addr n k → W → Bool)
    (cap : Capped g init B) (correct : table g init = L.output u) :
    (∑ a : Piece n J, L.load a.2 (u a)) ≤ g.cost * B := by
  rw [← L.total_weight u,← correct]
  refine (capped_weight g init B cap).trans (Nat.mul_le_mul_right B ?_)
  simp only [Circuit.cost]; omega

theorem saturated_weight (L : Layout J k s) (u : Piece n J → Bits s)
    (B : ℕ) (full : ∀ a, L.load a.2 (u a) = B) :
    weight (L.output u) = (2^n * Fintype.card J) * B := by
  rw [total_weight,sum_congr rfl (fun a _ => full a)]
  simp [Piece,Bits,Fintype.card_fun]

theorem saturated_min {W : Type} [DecidableEq W] (L : Layout J k s)
    (u : Piece n J → Bits s) (B : ℕ) (pos : 0 < B)
    (full : ∀ a, L.load a.2 (u a) = B)
    (g : Circuit W) (init : Addr n k → W → Bool)
    (cap : Capped g init B) (correct : table g init = L.output u) :
    2^n * Fintype.card J ≤ g.readout.length := by
  apply Nat.le_of_mul_le_mul_right _ pos
  rw [← L.saturated_weight u _ full,← correct]
  exact capped_weight g init B cap

theorem no_overflow (L : Layout J k s) (u : Piece n J → Bits s) (B : ℕ)
    (fits : ∀ a, L.load a.2 (u a) ≤ B) :
    L.overflows B u = 0 := by
  rw [overflows,Finset.card_eq_zero]
  ext a
  simp [Nat.not_lt.mpr (fits a)]

def writer (L : Layout J k s) (u : Piece n J → Bits s) (B : ℕ) :=
  compile L.library (L.issue B u)

theorem under_budget [DecidableEq J] (L : Layout J k s) (u : Piece n J → Bits s) (B : ℕ)
    (fits : ∀ a, L.load a.2 (u a) ≤ B) :
    let g := L.writer u B
    g.cost ≤ 2 * budget n k (Fintype.card J * (2^s * 3)) + 2^n * Fintype.card J ∧
    g.readout.length = 2^n * Fintype.card J ∧
    Capped g (initial (Label J s)) B ∧
    ∀ x : Addr n k, ∀ z : Bool,
      execute g.prep g.readout (initial (Label J s) x) z =
        (initial (Label J s) x, z ^^ L.output u x) := by
  have len : (L.issue B u).length = 2^n * Fintype.card J := by
    rw [L.ticket_count, L.no_overflow _ _ fits, Nat.add_zero]
  have card : Fintype.card (Label J s) = Fintype.card J * (2^s * 3) := by
    simp [Label,Bits,Fintype.card_fun,Fintype.card_option]
  have price := compiler_price L.library (L.issue B u)
  rw [card,len] at price
  refine ⟨price,by simp only [writer,compile,List.length_map,len],?_,?_⟩
  · apply (compiler_cap L.library (L.issue B u) _).mpr
    intro p hp
    obtain ⟨i,_,mem⟩ := List.mem_flatMap.mp hp
    simp only [ticket, fits i, ite_true, List.mem_singleton] at mem
    subst p
    exact fits i
  · intro x z
    rw [native,writer,low_to_high,L.wrote]

end Layout

/-- Each slot carries one s-bit payload and f fixed ones. A low-address
bijection describes these cells. Its entire mask truth table is paid. -/
def flat (e : Bits k ≃ J × (Fin s ⊕ Fin f)) : Layout J k s where
  slot y := (e y).1
  source y := Sum.elim some (fun _ => none) (e y).2

theorem flat_load (e : Bits k ≃ J × (Fin s ⊕ Fin f)) (j : J) (u : Bits s) :
    (flat e).load j u = weight u + f := by
  let data : Fin s → Bits k := fun i => e.symm (j,.inl i)
  let fixed : Fin f → Bits k := fun i => e.symm (j,.inr i)
  have inj₁ : Function.Injective data := by
    intro i i' h
    simpa [data] using congrArg e h
  have inj₂ : Function.Injective fixed := by
    intro i i' h
    simpa [fixed] using congrArg e h
  let A := (univ.filter (fun i => u i = true)).image data
  let C := univ.image fixed
  have separate : Disjoint A C := by
    apply disjoint_left.mpr
    intro x left right
    obtain ⟨i,_,rfl⟩ := mem_image.mp left
    obtain ⟨v,_,h⟩ := mem_image.mp right
    have nonsense := congrArg e h
    simp [data,fixed] at nonsense
  have same : (univ.filter fun y => (flat e).library (j,u,none) y = true) = A ∪ C := by
    ext y
    obtain ⟨⟨a,z⟩,rfl⟩ := e.symm.surjective y
    cases z <;> simp [A,C,data,fixed,Layout.library,Layout.eligible,Layout.value,flat]
    all_goals rw [eq_comm (a:=a) (b:=j)] <;> exact and_comm
  unfold Layout.load weight
  rw [same,card_union_of_disjoint separate,card_image_of_injective _ inj₁,
    card_image_of_injective _ inj₂,card_univ,Fintype.card_fin]

#print axioms Layout.total_weight
#print axioms Layout.saturated_min
#print axioms Layout.under_budget
#print axioms flat_load

end
end Crease.Law.Gate
