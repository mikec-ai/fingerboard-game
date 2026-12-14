import Upper20

/-!
Independent statement check for the deterministic part of Study 020.

Read `primitive` with the first four definitions below. A move reflects
the chosen whole side in `Reset.phase`. At that instant at least one
material site must cross the hinge, and every such site must be inside
1..n. A touching old tip does not cross. `Reset.play` completely unfolds
between phases and preserves the latest signs. The program must write
every requested site from a blank start. The charge counts all turns.

This file reuses the construction in Upper20. It derives the numerical
bound for an actual minimizing program under the stepwise conditions,
with no auxiliary predicates for the sweep, batches, or selection.
`nonvacuous` builds a family of codes and applies the result to an
all-false stream, giving a coefficient at most 10/k for every fixed k.
This checks the deterministic theorem only. It supplies no finite
crossover estimate or layer-order interpretation.
-/

namespace Crease.Entropy.Independent
open Crease.Reset Crease.Entropy

abbrev live (pre : List Turn) (t : Turn) (z : Int) :=
  (phase pre).pos z = t.h ∧ (phase pre).pos (z-1) ≠ (phase pre).pos (z+1)

def permitted (n : Nat) (p : List (List Turn)) : Prop :=
  ∀ ts ∈ p, ∀ pre t rest, ts = pre ++ t::rest →
    (∃ z, live pre t z) ∧ (∀ z, live pre t z → 1 ≤ z ∧ z ≤ (n:Int))

def writes (n : Nat) (x : Nat → Bool) (p : List (List Turn)) : Prop :=
  ∀ i : Nat, i < n → play p (fun _ => none) (↑i+1) = some (x i)

def paid (p : List (List Turn)) := (p.map List.length).sum

theorem paid_eq (p : List (List Turn)) : paid p = cost p := by
  induction p with
  | nil => rfl
  | cons ts ps ih => simp [paid,cost,←ih]

private theorem earlier {z : Int} (ts : List Turn) (ink : (phase ts).ink z ≠ none) :
    ∃ pre t rest, ts = pre ++ t::rest ∧ live pre t z := by
  rw [← List.reverse_reverse ts] at ink ⊢
  generalize ts.reverse = tail at *
  induction tail with
  | nil => exact (ink rfl).elim
  | cons t tail ih =>
    simp only [List.reverse_cons] at ink ⊢
    let ts := tail.reverse
    by_cases now : live ts t z
    · exact ⟨ts,t,[],rfl,now⟩
    have old : (phase ts).ink z ≠ none := by
      unfold live at now
      have last : phase (ts++[t]) = turn (phase ts) t := by
        unfold phase
        rw [List.foldl_append]
        rfl
      change (phase (ts++[t])).ink z ≠ none at ink
      rw [last] at ink
      simpa [turn,crosses,now] using ink
    obtain ⟨pre,u,rest,h,f⟩ := ih old
    exact ⟨pre,u,rest++[t],by rw [h,List.append_assoc,List.cons_append],f⟩

theorem permitted_eq (n : Nat) (p : List (List Turn)) :
    permitted n p ↔ Legal n p ∧ ∀ ts ∈ p, Crease.Credits.Lower.Productive ts := by
  constructor
  · intro h
    constructor
    · intro ts hit z ink
      obtain ⟨pre,t,rest,eq,f⟩ := earlier ts ink
      exact (h ts hit pre t rest eq).2 z f
    · intro ts hit pre t rest eq
      obtain ⟨z,f⟩ := (h ts hit pre t rest eq).1
      exact ⟨z,decide_eq_true f⟩
  rintro ⟨ok,prod⟩ ts hit pre t rest rfl
  obtain ⟨z,f⟩ := prod _ hit pre t rest rfl
  exact ⟨⟨z,of_decide_eq_true f⟩,fun _ h => crossing_inside (ok _ hit) (decide_eq_true h)⟩

/-- Inputs are a fixed positive block size, an integer tolerance and a
complete Kraft code. The threshold is independent of x. The n sliding
windows may read through zero-based index n+k−2. The output is guarded
at n even when that index lies outside the prefix. -/
theorem primitive {k W e : Nat} (ell : (Fin k → Bool) → Nat)
    (ls : List (Fin k → Bool)) (hk : 1 ≤ k) (he : 2 ≤ e)
    (all : ∀ b, b ∈ ls) (unique : ls.Nodup) (width : ∀ b, ell b ≤ W)
    (kraft : (ls.map fun b => 2^(W-ell b)).sum ≤ 2^W) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n → ∀ x : Nat → Bool,
      ∃ p : List (List Turn), permitted n p ∧ writes n x p ∧
        (∀ q, permitted n q → writes n x q → paid p ≤ paid q) ∧
        e*n.log2*k*paid p ≤
          (e+5)*(((List.range n).map fun i => ell (fun j => x (i+j.val))).sum + 4*n) := by
  obtain ⟨n₀,h⟩ := sliding hk he (show Code k W ls ell from ⟨unique,all,width,kraft⟩)
  refine ⟨n₀,?_⟩
  intro n hn x
  obtain ⟨p,ok,prod,fee,full⟩ := turns_attained n (pref n x)
  refine ⟨p,(permitted_eq n p).mpr ⟨ok,prod⟩,?_,?_,?_⟩
  · intro i hi
    have at_i := congrArg (fun xs => xs[i]?) full
    simp [sites,pref,List.getElem?_eq_getElem,hi] at at_i
    exact at_i
  · intro q good done
    obtain ⟨valid,hits⟩ := (permitted_eq n q).mp good
    rw [paid_eq,paid_eq,fee]
    exact turns_of_writes valid hits done
  · rw [paid_eq,fee]
    exact h n hn x

/-- A missing sign cannot be treated as false. -/
theorem blank_fails : ¬writes 1 (fun _ => false) [] :=
  fun h => nomatch h 0 (by decide)

/-- A crossing on the exterior ray is illegal, even with later resets. -/
theorem exterior_fails (rest : List (List Turn)) :
    ¬permitted 1 ([⟨0,false,true⟩]::rest) := by
  intro h
  have bad := (h _ (List.mem_cons_self) [] ⟨0,false,true⟩ [] rfl).2 0
    (by simp [live,phase,flat])
  omega

private def prefixed {k : Nat} (b : Bool) (v : Fin k → Bool) : Fin (k+1) → Bool :=
  Fin.cases (motive := fun _ => Bool) b v

private theorem pinj {k : Nat} (b : Bool) {u v : Fin k → Bool}
    (h : prefixed b u = prefixed b v) : u = v := by
  funext i
  simpa [prefixed] using congrFun h i.succ

private theorem labels (k : Nat) :
    ∃ ls : List (Fin k → Bool), ls.length = 2^k ∧ ls.Nodup ∧ ∀ b, b ∈ ls := by
  induction k with
  | zero =>
    refine ⟨[fun _ => false],rfl,by simp,?_⟩
    intro b
    exact List.mem_singleton.mpr (funext fun i => Fin.elim0 i)
  | succ k ih =>
    obtain ⟨ls,len,nd,all⟩ := ih
    refine ⟨ls.map (prefixed false) ++ ls.map (prefixed true),?_,?_,?_⟩
    · simp [len, Nat.pow_succ, Nat.mul_two]
    · unfold List.Nodup at *
      rw [List.pairwise_append,List.pairwise_map,List.pairwise_map]
      refine ⟨nd.imp (fun ne eq => ne (pinj _ eq)),nd.imp (fun ne eq => ne (pinj _ eq)),?_⟩
      intro f hf g hg eq
      obtain ⟨u,_,rfl⟩ := List.mem_map.mp hf
      obtain ⟨v,_,rfl⟩ := List.mem_map.mp hg
      have bad : false = true := congrFun eq 0
      contradiction
    · intro b
      let tail := fun i : Fin k => b i.succ
      have e : prefixed (b 0) tail = b := by
        funext i
        refine Fin.cases ?_ (fun j => ?_) i
        · rfl
        · simp [prefixed,tail]
      cases h : b 0 with
      | false => rw [h] at e; exact List.mem_append.mpr (.inl (List.mem_map.mpr ⟨tail,all tail,e⟩))
      | true => rw [h] at e; exact List.mem_append.mpr (.inr (List.mem_map.mpr ⟨tail,all tail,e⟩))

noncomputable section
open Classical

private def cheap (k : Nat) (b : Fin k → Bool) := if b = (fun _ => false) then 1 else k+1

private theorem budget (k : Nat) (ls : List (Fin k → Bool)) (nd : ls.Nodup) :
    (ls.map fun b => 2^((k+1)-cheap k b)).sum ≤ ls.length + 2^k := by
  induction ls with
  | nil => simp
  | cons b ls ih =>
    obtain ⟨out,nd⟩ := List.nodup_cons.mp nd
    by_cases hz : b = (fun _ => false)
    · have empty : (ls.map fun c => 2^((k+1)-cheap k c)).sum = ls.length := by
        have eq : ls.map (fun c => 2^((k+1)-cheap k c)) = ls.map (fun _ => 1) := by
          apply List.map_congr_left
          intro c hc
          have diff : c ≠ (fun _ => false) := by
            intro e
            rw [← hz] at e
            exact out (e ▸ hc)
          simp [cheap,diff]
        rw [eq]
        simp [List.map_const',List.sum_replicate_nat]
      rw [List.map_cons,List.sum_cons,empty]
      simp [cheap,hz]
      omega
    · have given := ih nd
      rw [List.map_cons,List.sum_cons]
      have bit : cheap k b = k+1 := by simp [cheap,hz]
      rw [bit, Nat.sub_self, Nat.pow_zero, List.length_cons]
      omega

/-- A single bit is assigned to the all-false block. Every other
block has length k+1. For k = 20 the coefficient is at most 1/2. -/
theorem nonvacuous (k : Nat) (hk : 1 ≤ k) :
    ∃ n₀, ∀ n : Nat, n₀ ≤ n →
      ∃ p : List (List Turn), permitted n p ∧ writes n (fun _ => false) p ∧
        n.log2 * k * paid p ≤ 10*n := by
  obtain ⟨ls,len,nd,all⟩ := labels k
  have width (b : Fin k → Bool) : cheap k b ≤ k+1 := by unfold cheap; split <;> omega
  have fit : (ls.map fun b => 2^((k+1)-cheap k b)).sum ≤ 2^(k+1) := by
    have h := budget k ls nd
    rwa [Nat.pow_succ,Nat.mul_two,← len] at *
  obtain ⟨n₀,proof⟩ := primitive (cheap k) ls hk (by decide : 2 ≤ 5) all nd width fit
  refine ⟨n₀,?_⟩
  intro n hn
  obtain ⟨p,ok,done,_,pay⟩ := proof n hn (fun _ => false)
  refine ⟨p,ok,done,?_⟩
  rw [Nat.mul_assoc 5,Nat.mul_assoc 5] at pay
  simp [cheap,List.map_const',List.sum_replicate_nat] at pay
  omega

#print axioms permitted_eq
#print axioms primitive
#print axioms nonvacuous
end
end Crease.Entropy.Independent
