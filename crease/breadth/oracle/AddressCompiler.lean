import AddressOrder
import AddressMove
import AlignBase

/-! From a finite packed row certificate to the native three-stage
oracle on ordinary binary addresses. Preparation, readout, and cleanup
are all charged. Both readout support and the final truth table are
proved after the input wire permutation. -/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Law.Gate Finset
noncomputable section
open scoped Classical

variable {n u δ L B : ℕ} {J : Type}

namespace Address

def piece (p : Fin (2^n) × J) : Piece n J := ((binary n).symm p.1,p.2)

def mask (u δ : ℕ) (F : J → Fin (2^u*2^δ) → Bool) (j : J) (x : Bits (u+δ)) : Bool :=
  F j (col u δ x)

theorem mask_weight (F : J → Fin (2^u*2^δ) → Bool) (j : J) :
    weight (mask u δ F j) = Join.wt (List.ofFn (F j)) := by
  rw [same_weight (col u δ) (mask u δ F j) (F j) (fun _ => rfl),Breadth.wt_sum,sum_boole]
  rfl

theorem hit (F : J → Fin (2^u*2^δ) → Bool) (p : Fin (2^n) × J) (x : Addr n (u+δ)) :
    fires (mask u δ F) (piece p) x =
      (decide (p.1 = binary n x.1) && F p.2 (col u δ x.2)) := by
  simp only [fires,mask,piece]
  congr 1
  apply Bool.eq_iff_iff.mpr
  simp only [decide_eq_true_eq,Equiv.eq_symm_apply,eq_comm]

theorem eval_row [Fintype J] [DecidableEq (Wire n (u+δ) J)] (y : Fin (2^δ) → Word (2^n*2^u))
    (F : J → Fin (2^u*2^δ) → Bool) (l : List (Fin (2^n) × J))
    (each : ∀ r a, (l.filter (fun p => decide (p.1 = r) && F p.2 a)).length =
      if rows y r a then 1 else 0) (x : Addr n (u+δ)) :
    table (compile (mask u δ F) (l.map piece)) (initial J) x =
      rows y (binary n x.1) (col u δ x.2) := by
  unfold table
  rw [Version.parity]
  simp only [compile,List.countP_map,Function.comp_def,ready,hit]
  simp only [List.countP_eq_length_filter,each]
  cases rows y (binary n x.1) (col u δ x.2) <;> decide

theorem reshape (e : 2^L = 2^δ*(2^n*2^u)) (y : Fin (2^δ) → Word (2^n*2^u))
    (x : Addr n (u+δ)) :
    laneOutput (order (2^δ)) e y (join e x) = rows y (binary n x.1) (col u δ x.2) := by
  simp only [laneOutput,join,Equiv.apply_symm_apply,rows,column,Equiv.trans_apply]

abbrev Scratch (n k : ℕ) (J : Type) :=
  ((Bits n × Fin (n+1)) ⊕ (Bits k × Fin (k+1))) ⊕ J

theorem route_bits (h : L = n+(u+δ)) (e : 2^L = 2^δ*(2^n*2^u))
    (x : Addr n (u+δ)) (i : Wire n (u+δ) J) :
    initial J x i = Version.start id (join e x) (Sum.map (route h) id i) := by
  rw [Version.compiler_start]
  cases i with
  | inl j => exact wire h e x j
  | inr _ => rfl

end Address

open Address

theorem lane_compiler (h : L = n+(u+δ)) (e : 2^L = 2^δ*(2^n*2^u))
    (y : Fin (2^δ) → Word (2^n*2^u)) [Fintype J]
    (F : J → Fin (2^u*2^δ) → Bool) (l : List (Fin (2^n) × J))
    (support : ∀ j, Join.wt (List.ofFn (F j)) ≤ B)
    (each : ∀ r a, (l.filter (fun p => decide (p.1 = r) && F p.2 a)).length =
      if rows y r a then 1 else 0) :
    ∃ (S : Type) (_ : DecidableEq S) (g : Circuit (Fin L ⊕ S)),
      g.cost ≤ 2 * budget n (u+δ) (Fintype.card J) + l.length ∧
      Capped g (Version.start id) B ∧
      table g (Version.start id) = laneOutput (order (2^δ)) e y := by
  letI d : DecidableEq (Scratch n (u+δ) J) := inferInstance
  let map := Sum.map (route h) (id : Scratch n (u+δ) J → Scratch n (u+δ) J)
  let raw := compile (mask u δ F) (l.map piece)
  let key := Equiv.ofBijective (Address.join e) (join_bijective h e)
  have cap : Capped raw (initial J) B := by
    apply (compiler_cap _ _ _).mpr
    intro p _
    rw [mask_weight]
    exact support _
  obtain ⟨g,cost,ok,out⟩ := relocate map ((route_inj h).sumMap Function.injective_id)
    key (initial J) (Version.start id) (route_bits h e) raw B cap
  refine ⟨Scratch n (u+δ) J,d,g,?_,ok,?_⟩
  · rw [cost]
    simpa only [List.length_map] using compiler_price (mask u δ F) (l.map piece)
  · funext a
    obtain ⟨x,rfl⟩ := key.surjective a
    rw [out]
    exact (eval_row y F l each x).trans (reshape e y x).symm

theorem lane_packed (h : L = n+(u+δ)) (e : 2^L = 2^δ*(2^n*2^u))
    (y : Fin (2^δ) → Word (2^n*2^u)) {slots len : ℕ}
    (p : Packed (rows y) B slots len) :
    ∃ (S : Type) (_ : DecidableEq S) (g : Circuit (Fin L ⊕ S)),
      g.cost ≤ 2 * budget n (u+δ) slots + len ∧
      Capped g (Version.start id) B ∧
      table g (Version.start id) = laneOutput (order (2^δ)) e y := by
  obtain ⟨J,f,F,l,size,length,support,each⟩ := p
  obtain ⟨S,d,g,cost,ok,out⟩ := lane_compiler h e y F l support each
  refine ⟨S,d,g,cost.trans (Nat.add_le_add (Nat.mul_le_mul_left 2 ?_) length),ok,out⟩
  exact Nat.add_le_add_left (Nat.mul_le_mul_right _ size) _

#print axioms lane_compiler
#print axioms lane_packed
end
end Crease.Law.Oracle
