import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Vector
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-! The clients are rows and records are columns. Each rectangle is
    charged for both ends. Empty relays can be deleted for free. -/
namespace Crease.Law.Relay
open Finset
noncomputable section
variable {m B : ℕ}

abbrev Matrix (m : ℕ) := Finset (Fin m × Fin m)
abbrev Box (m : ℕ) := Finset (Fin m) × Finset (Fin m)
abbrev Plan (m : ℕ) := List (Box m)

def output : Plan m → Matrix m
  | [] => ∅
  | (s,t)::p => s ×ˢ t ∪ output p

def price : Plan m → ℕ
  | [] => 0
  | (s,t)::p => (s.card + t.card) + price p

/-- Counting with multiplicities. Equality with output size means
each delivered pair was served exactly once. -/
def area : Plan m → ℕ
  | [] => 0
  | (s,t)::p => s.card*t.card + area p

def legal (B : ℕ) (p : Plan m) := ∀ r ∈ p, r.2.card ≤ B

theorem serves_le (p : Plan m) : (output p).card ≤ area p := by
  induction p with
  | nil => simp [output, area]
  | cons r p ih =>
    rw [output, area]
    exact (card_union_le _ _).trans (by rw [card_product]; exact Nat.add_le_add_left ih _)

theorem total_weight {p : Plan m} (ok : legal B p) : area p ≤ price p * B := by
  induction p with
  | nil => simp [price, area]
  | cons r p ih =>
    rw [price, area, Nat.add_mul]
    apply Nat.add_le_add _ (ih (fun _ hr => ok _ (List.mem_cons_of_mem _ hr)))
    exact Nat.mul_le_mul (Nat.le_add_right _ _) (ok r (List.mem_cons_self ..))

/-- Trimming useless rectangles leaves legal rectangles with both ends,
preserves all multiplicities in aggregate and never increases price. -/
theorem trim {p : Plan m} (ok : legal B p) :
    ∃ q : Plan m, (∀ r ∈ q, r.1.Nonempty ∧ r.2.Nonempty) ∧
    legal B q ∧ output q = output p ∧ area q = area p ∧ price q ≤ price p := by
  induction p with
  | nil => exact ⟨[],by simp,ok,rfl,rfl,le_rfl⟩
  | cons r p ih =>
    obtain ⟨q,ne,oq,hq,aq,pq⟩ := ih (fun _ hr => ok _ (List.mem_cons_of_mem _ hr))
    by_cases h : r.1.Nonempty ∧ r.2.Nonempty
    · exact ⟨r::q, List.forall_mem_cons.mpr ⟨h,ne⟩,
        List.forall_mem_cons.mpr ⟨ok _ (List.mem_cons_self ..),oq⟩,
        by simp [output,hq], by simp [area,aq], Nat.add_le_add_left pq _⟩
    refine ⟨q,ne,oq,?_,?_,pq.trans (Nat.le_add_left _ _)⟩
    all_goals
      replace h := not_and_or.mp h
      rcases h with h|h <;>
        simp [not_nonempty_iff_eq_empty.mp h,hq,aq,output,area]

def keep (g : Finset (Fin m)) (p : Plan m) : Plan m :=
  p.map (fun r => (r.1.filter (· ∈ g),r.2))

theorem project (p : Plan m) (g : Finset (Fin m)) :
    output (keep g p) = (output p).filter (fun x => x.1 ∈ g) := by
  induction p with
  | nil => simp [keep,output]
  | cons r p ih =>
    change output ((r.1.filter (· ∈ g),r.2) :: keep g p) = _
    rw [output, ih, output, filter_union]
    congr 1
    ext x
    simp [and_assoc,and_comm,and_left_comm]

/-- A kept client pays its own pin. Deleted clients each release one
pin for at most B removed requests, regardless of shared records. -/
theorem deletion {p : Plan m} (ok : legal B p) (g : Finset (Fin m)) :
    legal B (keep g p) ∧ price (keep g p) ≤ price p ∧
    ((output p).filter (fun x => x.1 ∉ g)).card ≤ (price p - price (keep g p))*B := by
  induction p with
  | nil => simp [keep,price,legal,output]
  | cons r p ih =>
    obtain ⟨law,fee,lost⟩ := ih (fun _ hr => ok _ (List.mem_cons_of_mem _ hr))
    have cost := ok r (List.mem_cons_self ..)
    have split := filter_card_add_filter_neg_card_eq_card (s := r.1) (· ∈ g)
    have prep : keep g (r::p) = (r.1.filter (· ∈ g),r.2) :: keep g p := rfl
    rw [prep]
    refine ⟨List.forall_mem_cons.mpr ⟨cost,law⟩,?_,?_⟩
    · rw [price,price]; omega
    rw [output,filter_union,price,price]
    have hf : (r.1 ×ˢ r.2).filter (fun x => x.1 ∉ g) =
        r.1.filter (· ∉ g) ×ˢ r.2 := by
      ext x
      simp [and_assoc,and_comm,and_left_comm]
    rw [hf]
    apply (card_union_le _ _).trans
    rw [card_product]
    have rhs : r.1.card + r.2.card + price p -
        ((r.1.filter (· ∈ g)).card + r.2.card + price (keep g p)) =
        (r.1.filter (· ∉ g)).card + (price p - price (keep g p)) := by omega
    rw [rhs, Nat.add_mul]
    exact Nat.add_le_add (Nat.mul_le_mul_left _ cost) lost
end
end Crease.Law.Relay

namespace Crease.Law.Relay
open Finset
variable {m : ℕ}

private theorem pair_out (b : Box m) (p : Plan m) :
    Disjoint (b.1 ×ˢ b.2) (output p) ↔
      ∀ t ∈ p, Disjoint (b.1 ×ˢ b.2) (t.1 ×ˢ t.2) := by
  induction p with
  | nil => simp [output]
  | cons r p ih => rw [output,disjoint_union_right,ih,List.forall_mem_cons]

/-- The equality test in the partition price excludes exactly the
plans where two distinct relay occurrences deliver the same pair. -/
theorem once_iff (p : Plan m) : area p = (output p).card ↔
    p.Pairwise (fun r t => Disjoint (r.1 ×ˢ r.2) (t.1 ×ˢ t.2)) := by
  induction p with
  | nil => simp [area,output]
  | cons r p ih =>
    rw [area,output,List.pairwise_cons,← pair_out,← ih,← card_product,
      ← card_union_eq_card_add_card]
    have := serves_le p
    have := card_union_le (r.1 ×ˢ r.2) (output p)
    omega

end Crease.Law.Relay
