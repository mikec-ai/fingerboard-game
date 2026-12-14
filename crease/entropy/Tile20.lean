import Std

/-!
A charge for starts at which no dictionary entry fits. The charge depends
only on a finite word. Replacing a prefix by a token never increases the
remaining charge. When no match exists, transmitting one raw bit consumes
at least one charge. No prefix-free hypothesis on the dictionary is needed.
-/

namespace Crease.Entropy.Tile
noncomputable section
open Classical

abbrev Bits (n : Nat) := Fin n → Bool
abbrev Dict := (n : Nat) → Bits n → Prop

/-- Count a predicate on [0,n). -/
def hits (p : Nat → Prop) : Nat → Nat
  | 0 => 0
  | n+1 => hits p n + if p n then 1 else 0

theorem hits_add (p : Nat → Prop) (k n : Nat) :
    hits p (k+n) = hits p k + hits (fun i => p (k+i)) n := by
  induction n with
  | zero => simp [hits]
  | succ n ih => rw [← Nat.add_assoc, hits, ih, hits, Nat.add_assoc]

theorem hits_le (p : Nat → Prop) (n : Nat) : hits p n ≤ n := by
  induction n with
  | zero => simp [hits]
  | succ n ih =>
    rw [hits]
    split <;> omega

theorem hits_mono {p q : Nat → Prop} {n : Nat} (h : ∀ i, i < n → p i → q i) :
    hits p n ≤ hits q n := by
  induction n with
  | zero => exact Nat.le_refl 0
  | succ n ih =>
    rw [hits,hits]
    apply Nat.add_le_add (ih (fun i lt => h i (by omega)))
    have := h n (Nat.lt_succ_self _)
    split <;> split <;> simp_all

variable {n : Nat}

def segment (w : Bits n) (i k : Nat) (h : i+k ≤ n) : Bits k :=
  fun j => w ⟨i+j.val, by omega⟩

def first (w : Bits n) (k : Nat) (h : k ≤ n) : Bits k := fun j => w ⟨j.val, by omega⟩

def rest (w : Bits n) (k : Nat) : Bits (n-k) :=
  fun j => w ⟨k+j.val, by omega⟩

def miss (A : Dict) (w : Bits n) (i : Nat) : Prop :=
  ¬∃ k, 0 < k ∧ ∃ h : i+k ≤ n, A k (segment w i k h)

def charge (A : Dict) (w : Bits n) := hits (miss A w) n

theorem miss_rest (A : Dict) (w : Bits n) (k i : Nat) (h : k ≤ n) :
    miss A (rest w k) i ↔ miss A w (k+i) := by
  have eq (r : Nat) (e : i+r ≤ n-k) :
      segment (rest w k) i r e = segment w (k+i) r (by omega) := by
    funext j
    unfold segment rest
    congr 1
    exact Fin.ext (by simp [Nat.add_assoc])
  unfold miss
  apply not_congr
  constructor
  · rintro ⟨r,hr,he,a⟩
    exact ⟨r,hr,by omega,(eq r he) ▸ a⟩
  · rintro ⟨r,hr,he,a⟩
    exact ⟨r,hr,by omega,(eq r (by omega)).symm ▸ a⟩

theorem charge_rest (A : Dict) (w : Bits n) (k : Nat) (h : k ≤ n) :
    charge A w = hits (miss A w) k + charge A (rest w k) := by
  have eq : miss A (rest w k) = fun i => miss A w (k+i) :=
    funext fun i => propext (miss_rest A w k i h)
  unfold charge
  rw [eq, ← hits_add, Nat.add_sub_of_le h]

/-- Each nonempty word either pays for a fallback, or admits a legal first token. -/
theorem split (A : Dict) (w : Bits n) (hn : 0 < n) :
    1 + charge A (rest w 1) ≤ charge A w ∨
    ∃ k, 0 < k ∧ ∃ h : k ≤ n,
      A k (first w k h) ∧ charge A (rest w k) ≤ charge A w := by
  by_cases h : miss A w 0
  · left
    rw [charge_rest A w 1 hn, show hits (miss A w) 1 = 1 by simp [hits,h]]
    exact Nat.le_refl _
  · unfold miss at h
    obtain ⟨k,pos,ok,a⟩ := not_not.mp h
    have hk : k ≤ n := by omega
    have eq : segment w 0 k ok = first w k hk := by
      funext i
      unfold segment first
      congr 1
      exact Fin.ext (by simp)
    have := charge_rest A w k hk
    exact .inr ⟨k,pos,hk,eq ▸ a,by omega⟩

/-- Only the last M starts may be charged because we truncate an infinite input. -/
theorem truncate (A : Dict) (M : Nat) (x : Nat → Bool)
    (bad : Nat → Prop) (cover : ∀ i, ¬ bad i →
      ∃ k, 0 < k ∧ k ≤ M ∧ A k (fun j => x (i+j.val))) :
    charge A (n:=n) (fun i => x i.val) ≤ M + hits bad n := by
  let w : Bits n := fun i => x i.val
  let t := n-M
  have e := hits_mono (p:=miss A w) (q:=bad) (n:=t) (by
    intro i lo no
    apply Classical.byContradiction
    intro ok
    obtain ⟨k,hk,b,a⟩ := cover i ok
    exact no ⟨k,hk,by unfold t at lo; omega,a⟩)
  have u := hits_add (miss A w) t (n-t)
  have v := hits_add bad t (n-t)
  have htn : t ≤ n := Nat.sub_le _ _
  rw [Nat.add_sub_of_le htn] at u v
  have := hits_le (fun i => miss A w (t+i)) (n-t)
  change hits (miss A w) n ≤ _
  unfold t at *
  omega

#print axioms split
#print axioms truncate

end
end Crease.Entropy.Tile

namespace Crease.Entropy.Tile
noncomputable section

/-- Reassemble a fixed-length pair. Using n-k in the type keeps the remainder
    independent of a particular proof of k ≤ n. -/
def join {n k : Nat} (a : Bits k) (b : Bits (n-k)) : Bits n := fun i =>
  if h : i.val < k then a ⟨i.val,h⟩ else b ⟨i.val-k,by omega⟩

theorem join_first_rest {n k : Nat} (h : k ≤ n) (w : Bits n) :
    join (first w k h) (rest w k) = w := by
  funext i
  unfold join
  split
  · rfl
  · unfold rest
    congr 1
    exact Fin.ext (by dsimp; omega)

theorem first_join {n k : Nat} (h : k ≤ n) (a : Bits k) (b : Bits (n-k)) :
    first (join a b) k h = a := by
  funext i
  simp [first, join, i.isLt]

theorem rest_join {n k : Nat} (a : Bits k) (b : Bits (n-k)) :
    rest (n:=n) (join a b) k = b := by
  funext i
  simp [rest, join, Nat.not_lt.mpr (Nat.le_add_right k i.val)]
  congr 1
  exact Fin.ext (by dsimp; omega)

#print axioms join_first_rest
#print axioms first_join
#print axioms rest_join

end
end Crease.Entropy.Tile
