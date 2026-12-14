import PriceLower
import Full

/-!
Lower bound on the actual reset semantics. In addition to exterior legality,
each paid move must bend a straight crossing. The argument allows old tips,
so the same bound applies with an extra no-contact constraint. Empty phases
are allowed. The code uses the last bit for the reset *after* a move.
-/
namespace Crease.Credits.Lower
open Crease.Reset

def Productive (ts : List Turn) : Prop :=
  ∀ pre t rest, ts = pre ++ t::rest → ∃ x, crosses (phase pre) t x

def read (n : Nat) (u : Memory) : List Bool :=
  (sites n).map fun i => (u i).getD false

def machine (n : Nat) : System (Frame × Memory) where
  step s a :=
    let (i,l,v,r) := a
    let f := turn s.1 ⟨s.1.pos (i+1), l, v⟩
    if r then (flat, overlay f.ink s.2) else (f, s.2)
  readout s := read n s.2

variable {n k L g : Nat} {w : List Bool} {p : Program}

private theorem phase_suffix (pre ts : List Turn) (u : Memory)
    (ok : Allowed n (pre++ts)) (live : Productive (pre++ts)) (nonempty : ts ≠ [])
    (rest : w ∈ outputs (machine n) n k (flat, overlay (phase (pre++ts)).ink u)) :
    w ∈ outputs (machine n) n (ts.length+k) (phase pre,u) := by
  induction ts generalizing pre with
  | nil => contradiction
  | cons t ts ih =>
    obtain ⟨x,cross⟩ := live pre t ts rfl
    obtain ⟨lo,hi⟩ := crossing_inside ok cross
    obtain ⟨i,hi',hx⟩ := List.mem_map.mp (show x ∈ sites n from mem_sites.mpr ⟨lo,hi⟩)
    have axis : (phase pre).pos (↑i+1) = t.h := by
      rw [hx]
      simp only [crosses,decide_eq_true_eq] at cross
      exact cross.1
    have moved : phase (pre++[t]) = turn (phase pre) t := by simp [phase,List.foldl_append]
    rw [List.length_cons, Nat.succ_add]
    cases ts with
    | nil =>
      apply step (choose (List.mem_range.mp hi') t.moveLeft t.sense true)
      simp only [machine, axis, ↓reduceIte]
      rw [moved] at rest
      rw [List.length_nil, Nat.zero_add]
      exact rest
    | cons a ts =>
      apply step (choose (List.mem_range.mp hi') t.moveLeft t.sense false)
      simp only [machine, axis, Bool.false_eq_true, ↓reduceIte]
      rw [←moved]
      apply ih (pre++[t]) _ _ (by simp)
      · simpa using rest
      · simpa using ok
      · simpa using live

theorem encode (ok : Legal n p) (live : ∀ ts ∈ p, Productive ts) (limit : cost p ≤ k)
    (u : Memory) : read n (play p u) ∈ outputs (machine n) n k (flat,u) := by
  induction p generalizing u k with
  | nil => exact stop (W:=machine n) (s:=(flat,u))
  | cons ts p ih =>
    rw [cost] at limit
    have rest := ih (fun a h => ok a (List.mem_cons_of_mem _ h))
      (fun a h => live a (List.mem_cons_of_mem _ h))
      (k:=k-ts.length) (by omega) (overlay (phase ts).ink u)
    rw [play]
    by_cases empty : ts=[]
    · subst ts
      simpa only [List.length_nil,Nat.sub_zero] using rest
    · have done := phase_suffix [] ts u (ok ts (by simp)) (live ts (by simp)) empty rest
      rw [show ts.length + (k-ts.length) = k by omega] at done
      exact done


/-- A fully written word, with no unconstrained signs. -/
def Printed (n k : Nat) (w : List Bool) : Prop :=
  ∃ p, Legal n p ∧ (∀ ts ∈ p, Productive ts) ∧ cost p ≤ k ∧
    (sites n).map (play p blank) = w.map some

theorem covered (h : Printed n k w) : w ∈ outputs (machine n) n k (flat,blank) := by
  obtain ⟨p,ok,live,limit,printed⟩ := h
  have eq := congrArg (List.map (fun o : Option Bool => o.getD false)) printed
  simp [List.map_map,Function.comp_def] at eq
  have e := encode ok live limit blank
  unfold read at e
  rw [eq] at e
  exact e

theorem exact_count {ws : List (List Bool)} (nd : ws.Nodup) (small : ∀ w ∈ ws, Printed n k w) :
    ws.length ≤ count n k := by
  rw [←outputs_length (machine n) n k (flat,blank)]
  exact size nd (fun w inws => covered (small w inws))

theorem few {ws : List (List Bool)} (nd : ws.Nodup) (small : ∀ w ∈ ws, Printed n k w)
    (hn : 0 < n) (alphabet : 8*n ≤ 2^L) (gap : 1+k*L+g ≤ n) :
    ws.length*2^g < 2^n :=
  fraction nd (fun w inws => covered (small w inws)) hn alphabet gap

theorem hard (hn : 0 < n) (alphabet : 8*n ≤ 2^L) (gap : k*L < n) :
    ∃ w : List Bool, w.length = n ∧ ¬Printed n k w := by
  apply Classical.byContradiction
  intro nope
  have small : ∀ w ∈ words n, Printed n k w := by
    intro w hw
    exact Classical.byContradiction (fun h => nope ⟨w,binary_length hw,h⟩)
  have impossible := few (g:=0) (words_distinct n) small hn alphabet (by omega)
  simp [words_size] at impossible

private theorem alphabet_bits (hn : 0 < n) : 8*n ≤ 2^(n.log2+4) := by
  have h := (Nat.log2_lt (Nat.ne_of_gt hn)).mp (Nat.lt_succ_self n.log2)
  rw [show n.log2+4=3+(n.log2+1) by omega,Nat.pow_add]
  exact Nat.mul_le_mul_left 8 (Nat.le_of_lt h)

/-- Parameter-free finite form of the almost-everywhere lower bound.
The fraction of easy words is strictly less than 2/n. -/
theorem almost_all {ws : List (List Bool)} (hn : 0 < n) (nd : ws.Nodup)
    (small : ∀ w ∈ ws, Printed n ((n-1-n.log2)/(n.log2+4)) w) :
    ws.length * n < 2*2^n := by
  have h := (Nat.log2_lt (Nat.ne_of_gt hn)).mp (Nat.lt_succ_self n.log2)
  have gap := Nat.div_mul_le_self (n-1-n.log2) (n.log2+4)
  have tight := Nat.lt_of_lt_of_le (Nat.lt_pow_self (a:=2) (by decide))
    (Nat.log2_self_le (Nat.ne_of_gt hn))
  have f := few (g:=n.log2) nd small hn (alphabet_bits hn) (by omega)
  rw [Nat.pow_succ] at h
  have z := Nat.mul_le_mul_left ws.length (Nat.le_of_lt h)
  rw [←Nat.mul_assoc] at z
  omega

theorem worst_case (hn : 0 < n) :
    ∃ w : List Bool, w.length = n ∧ ¬Printed n ((n-1)/(n.log2+4)) w :=
  hard hn (alphabet_bits hn) (Nat.lt_of_le_of_lt (Nat.div_mul_le_self _ _) (by omega))

#print axioms almost_all
#print axioms worst_case
#print axioms encode
#print axioms exact_count
#print axioms few
#print axioms hard
end Crease.Credits.Lower
