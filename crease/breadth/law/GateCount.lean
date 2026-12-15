import GateReadout

/-! Finite table count, without any omission cap. Initial states are
fixed before choosing the circuit. All charges are the native gate costs,
including exact reversal. -/
namespace Crease.Law.Gate.Version
noncomputable section
open Finset
open scoped Classical
variable {W A : Type} [DecidableEq W] [Fintype W] [Fintype A]

def exactTables (init : A → W → Bool) (p q : ℕ) : Finset (A → Bool) :=
  univ.filter (fun f => ∃ g : Circuit W,
    g.prep.length = p ∧ g.readout.length = q ∧ table g init = f)

theorem exact_count (init : A → W → Bool) (p q : ℕ) :
    (exactTables init p q).card ≤
      2^(p + Fintype.card W) * (Fintype.card W + p + 1)^(2*p) *
      (2^(q + (Fintype.card W + 1)) * (Fintype.card W + 1)^q) := by
  let S := exactTables init p q
  have present (f : S) : ∃ g : Circuit W,
      g.prep.length = p ∧ g.readout.length = q ∧ table g init = f.val :=
    (mem_filter.mp f.property).2
  choose g hp hq ht using present
  let code : S → Prep W p × Out W q := fun f =>
    (pack (g f).prep (hp f),group (g f).readout (hq f))
  have inj : Function.Injective code := by
    intro f z eq
    have e := pack_sound _ _ (hp f) (hp z) (congrArg Prod.fst eq)
    have r := group_sound _ _ (hq f) (hq z) (congrArg Prod.snd eq)
    apply Subtype.ext
    rw [← ht,← ht]
    funext x
    simp only [table,e,r]
  have small := Fintype.card_le_of_injective code inj
  rw [Fintype.card_coe,Fintype.card_prod] at small
  exact small.trans (Nat.mul_le_mul (recast (prep_count W p)) (recast (out_count W q)))

def tables (init : A → W → Bool) (T : ℕ) : Finset (A → Bool) :=
  univ.filter (fun f => ∃ g : Circuit W, g.cost ≤ T ∧ table g init = f)

private theorem bounded (w p q T : ℕ) (h : 2*p + q ≤ T) :
    2^(p + w) * (w + p + 1)^(2*p) * (2^(q + (w+1)) * (w+1)^q)
    ≤ 2^(T + 2*w + 1) * (w+T+1)^T := by
  calc
    _ ≤ 2^(p+w) * (w+T+1)^(2*p) * (2^(q+(w+1)) * (w+T+1)^q) :=
      Nat.mul_le_mul (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (by omega) _))
        (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (by omega) _))
    _ = 2^((p+w)+(q+(w+1))) * (w+T+1)^(2*p+q) := by rw [pow_add,pow_add]; ring
    _ ≤ _ := Nat.mul_le_mul (Nat.pow_le_pow_right (by decide) (by omega))
       (Nat.pow_le_pow_right (by omega) h)

theorem count (init : A → W → Bool) (T : ℕ) :
    (tables init T).card ≤ (T+1)^2 *
      (2^(T + 2*Fintype.card W + 1) * (Fintype.card W + T + 1)^T) := by
  let pairs := ((range (T+1)) ×ˢ (range (T+1))).filter (fun x => 2*x.1 + x.2 ≤ T)
  have num : pairs.card ≤ (T+1)^2 := by
    unfold pairs
    refine (card_filter_le _ _).trans ?_
    simp [sq]
  let s (x : ℕ × ℕ) := exactTables init x.1 x.2
  have cover : tables init T ⊆ pairs.biUnion s := by
    intro f hf
    obtain ⟨g,cost,h⟩ := (mem_filter.mp hf).2
    simp only [Circuit.cost,List.length_reverse] at cost
    exact mem_biUnion.mpr ⟨(g.prep.length,g.readout.length),
      by simp [pairs]; omega, mem_filter.mpr ⟨mem_univ _,g,rfl,rfl,h⟩⟩
  let k := 2^(T + 2*Fintype.card W + 1) * (Fintype.card W + T + 1)^T
  have small : (∑ i ∈ pairs, (s i).card) ≤ pairs.card • k :=
    sum_le_card_nsmul _ _ _ (fun i hi => (exact_count init i.1 i.2).trans
      (bounded _ _ _ _ (mem_filter.mp hi).2))
  rw [nsmul_eq_mul] at small
  exact (card_le_card cover).trans (card_biUnion_le.trans (small.trans (Nat.mul_le_mul_right k num)))

#print axioms exact_count
#print axioms count

end
end Crease.Law.Gate.Version
