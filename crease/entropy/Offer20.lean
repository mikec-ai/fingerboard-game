import Carried20
import Common
import BlockSpec

/-!
A contract for incremental writing. A site protected before a phase still
has the requested sign afterwards, unless the contract explicitly gives
permission to disturb that site. This permits duplicate successful writes.
-/
namespace Crease.Entropy
open Crease.Credits Crease.Credits.Lower Crease.Reset

def Junk (a A : Int) (k : Nat) (z : Int) :=
  ∃ r : Int, a+3*A*r-5*k ≤ z ∧ z ≤ a+3*A*r

def At (a A : Int) (k : Nat) (S : Nat → Prop) (z : Int) :=
  ∃ i, S i ∧ ∃ j : Nat, 1 ≤ j ∧ j ≤ k ∧ z = a+6*A*i+j

def Writes (n : Nat) (target : Int → Bool) (good bad : Int → Prop) (p : Program) : Prop :=
  Legal n p ∧ (∀ ts ∈ p, Productive ts) ∧
    ∀ (u : Memory) (z : Int), ¬bad z → good z ∨ u z = some (target z) →
      play p u z = some (target z)

def Offer (n scale fee : Nat) (target : Int → Bool) (good bad : Int → Prop) : Prop :=
  ∃ p, Writes n target good bad p ∧ scale * cost p ≤ fee

variable {n scale fee price k N : Nat} {a A : Int} {target : Int → Bool}
  {g d b b' : Int → Prop} {p q : Program}

theorem Writes.append (hp : Writes n target g b p) (hq : Writes n target d b q) :
    Writes n target (fun z => g z ∨ d z) b (p++q) := by
  refine ⟨fun ts h => (List.mem_append.mp h).elim (hp.1 ts) (hq.1 ts),
    fun ts h => (List.mem_append.mp h).elim (hp.2.1 ts) (hq.2.1 ts),?_⟩
  intro u z safe need
  rw [play_append]
  apply hq.2.2 _ z safe
  exact need.elim (fun h => h.elim (fun w => Or.inr (hp.2.2 _ _ safe (.inl w))) Or.inl)
    (fun h => Or.inr (hp.2.2 _ _ safe (.inr h)))

theorem Offer.trim (h : Offer n scale fee target g b)
    (less : ∀ z, d z → g z) (more : ∀ z, b z → b' z)
    (bound : fee ≤ price) : Offer n scale price target d b' := by
  obtain ⟨p,⟨s,l,w⟩,cost⟩ := h
  exact ⟨p,⟨s,l,fun u z nz h => w u z (fun bad => nz (more z bad))
    (h.imp_left (less z))⟩,Nat.le_trans cost bound⟩

theorem Offer.append (hp : Offer n scale fee target g b) (hq : Offer n scale price target d b) :
    Offer n scale (fee+price) target (fun z => g z ∨ d z) b := by
  obtain ⟨p,wp,fp⟩ := hp
  obtain ⟨q,wq,fq⟩ := hq
  exact ⟨p++q,wp.append wq,by rw [cost_append,Nat.mul_add]; exact Nat.add_le_add fp fq⟩

theorem Offer.empty (n scale : Nat) (target : Int → Bool) (b : Int → Prop) :
    Offer n scale 0 target (fun _ => False) b := by
  refine ⟨[],⟨fun ts h => by simp at h,fun ts h => by simp at h,?_⟩,by simp [cost]⟩
  exact fun _ _ _ h => h.resolve_left id

theorem Offer.sum {α : Type} (xs : List α) (f : α → Nat) (G : α → Int → Prop)
    (item : ∀ i ∈ xs, Offer n scale (f i) target (G i) b) :
    Offer n scale (total xs f) target (fun z => ∃ i ∈ xs, G i z) b := by
  induction xs with
  | nil => simpa using Offer.empty n scale target b
  | cons x xs ih =>
    have tail := ih (fun i hi => item i (List.mem_cons_of_mem _ hi))
    rw [tc]
    refine ((item x (by simp)).append tail).trim ?_ (fun _ => id) (Nat.le_refl _)
    rintro z ⟨i,mem,hit⟩
    rcases List.mem_cons.mp mem with rfl|rest
    · exact .inl hit
    exact .inr ⟨i,rest,hit⟩

structure Room (n : Nat) (a A : Int) (k N : Nat) : Prop where
  base : 1 ≤ a-5*k
  pitch : 3*(k:Int) ≤ A
  top : a+6*A*((N:Int)-1)+k ≤ n

variable {ys : List Nat} {bit : Nat → Bool}

def Aligned (a A : Int) (k : Nat) (target : Int → Bool)
    (bit : Nat → Bool) (ys : List Nat) : Prop :=
  ∀ i ∈ ys, ∀ j : Nat, 1 ≤ j → j ≤ k → target (a+6*A*i+j) = bit j

theorem from_phase (room : Room n a A k N) (step : Block.Writes a A k N ys fee)
    (agree : Aligned a A k target bit ys) :
    ∃ p, Writes n target (At a A k (· ∈ ys)) (Junk a A k) p ∧ cost p = fee+k := by
  obtain ⟨ts,live,charge,hits,safe⟩ := step bit
  refine ⟨[ts],⟨?_,?_,?_⟩,by simp [cost,charge]⟩
  · intro zs hz z ink
    obtain rfl := List.mem_singleton.mp hz
    obtain ⟨lo,hi,_⟩ := safe z ink
    exact ⟨Int.le_trans room.base lo,Int.le_trans hi room.top⟩
  · simpa using live
  intro u z keep need
  have correct (h : At a A k (· ∈ ys) z) : (phase ts).ink z = some (target z) := by
    obtain ⟨i,hi,j,hj,le,rfl⟩ := h
    rw [agree i hi j hj le,hits i hi j hj le]
  by_cases ink : (phase ts).ink z = none
  · have old := need.resolve_left (fun h => by have := correct h; simp [ink] at this)
    simp [play,overlay,ink,old]
  have hit := (safe z ink).2.2.resolve_left keep
  simp [play,overlay,correct hit]

theorem from_direct (room : Room n a A k N) (valid : ∀ i ∈ ys, i < N)
    (target : Int → Bool) :
    ∃ p, Writes n target (At a A k (· ∈ ys)) (Junk a A k) p ∧ cost p = ys.length*k := by
  let xs := ys.flatMap (fun i : Nat => (sites k).map fun j => a+6*A*i+j)
  have mem (z : Int) : z ∈ xs ↔ At a A k (· ∈ ys) z := by
    simp only [xs,List.mem_flatMap,List.mem_map,mem_sites,At]
    constructor
    · rintro ⟨i,hi,j,⟨lo,up⟩,rfl⟩
      exact ⟨i,hi,j.toNat,by omega,by omega,by omega⟩
    rintro ⟨i,hi,j,lo,up,rfl⟩
    exact ⟨i,hi,j,⟨by omega,by omega⟩,rfl⟩
  have ok := direct_certified n xs target (by
    intro z hz
    obtain ⟨i,hi,j,lo,up,rfl⟩ := (mem z).mp hz
    have pos : 0 ≤ 6*A := by have := room.pitch; omega
    have lower := Int.mul_nonneg pos (Int.ofNat_nonneg i)
    have upper := Int.mul_le_mul_of_nonneg_left
      (show (i:Int) ≤ (N:Int)-1 by have := valid i hi; omega) pos
    have := room.base
    have := room.top
    omega)
  refine ⟨direct xs target,⟨ok.1, productive ok,?_⟩,?_⟩
  · intro u z _ need
    rw [direct_play]
    split
    · rfl
    exact need.resolve_left (fun h => (by assumption : z ∉ xs) ((mem z).mpr h))
  · rw [direct_cost]
    simp [xs,List.length_flatMap,sites,List.map_const',List.sum_replicate_nat]

#print axioms from_phase
#print axioms from_direct
end Crease.Entropy
