import Price

/-!
Executable decomposition for initializing a lane. Each block is represented
by its binary exponent. Its interval starts directly after the previous one.
-/
namespace Crease.Credits.Price

private def descend (N : Nat) : Nat → List Nat
  | 0 => []
  | e+1 =>
    if 2^e ≤ N then e :: descend (N-2^e) e
    else descend N e

private theorem decompose (N L : Nat) (bound : N < 2^L) :
    ((descend N L).map (2^·)).sum = N ∧ (descend N L).Pairwise (· > ·) ∧
      ∀ e ∈ descend N L, e < L := by
  induction L generalizing N with
  | zero =>
    have z : N = 0 := by simpa using bound
    simp [z,descend]
  | succ L ih =>
    rw [descend]
    split
    · rw [Nat.pow_succ] at bound
      obtain ⟨sum,dec,top⟩ := ih (N-2^L) (by omega)
      rw [List.map_cons,List.sum_cons,sum,List.pairwise_cons]
      refine ⟨by omega, ⟨top,dec⟩, ?_⟩
      intro e he
      rcases List.mem_cons.mp he with rfl | he
      · omega
      · exact Nat.lt_succ_of_lt (top e he)
    · obtain ⟨sum,dec,top⟩ := ih N (by omega)
      exact ⟨sum,dec,fun e he => Nat.lt_succ_of_lt (top e he)⟩

def blocks (N L : Nat) : List Nat := descend N (L+1)

theorem init (N L : Nat) (bound : N < 2^(L+1)) :
    ((blocks N L).map (2^·)).sum = N ∧ (blocks N L).Pairwise (· > ·) ∧
      ∀ e ∈ blocks N L, e ≤ L := by
  obtain ⟨sum,dec,top⟩ := decompose N (L+1) bound
  exact ⟨sum,dec,fun e he => Nat.le_of_lt_succ (top e he)⟩

/-- Each pair is a base index and an exponent. -/
def offsets (start : Nat) : List Nat → List (Nat × Nat)
  | [] => []
  | e::es => (start,e)::offsets (start+2^e) es

def interval (p : Nat × Nat) := List.range' p.1 (2^p.2)

theorem continuous (es : List Nat) (start : Nat) :
    (offsets start es).flatMap interval = List.range' start ((es.map (2^·)).sum) := by
  induction es generalizing start with
  | nil => simp [offsets]
  | cons e es ih =>
    rw [offsets,List.flatMap_cons,ih,List.map_cons,List.sum_cons]
    exact List.range'_append_1

theorem disjoint_cover (N L : Nat) (bound : N < 2^(L+1)) :
    let xs := (offsets 0 (blocks N L)).flatMap interval
    xs = List.range N ∧ xs.Nodup := by
  dsimp only
  rw [continuous, (init N L bound).1, ← List.range_eq_range']
  exact ⟨rfl, List.nodup_range⟩

theorem inside {es : List Nat} {start : Nat} {p : Nat × Nat} (h : p ∈ offsets start es) :
    start ≤ p.1 ∧ p.1 + 2^p.2 ≤ start + (es.map (2^·)).sum := by
  induction es generalizing start with
  | nil => simp [offsets] at h
  | cons e es ih =>
    rw [List.map_cons,List.sum_cons]
    rw [offsets,List.mem_cons] at h
    rcases h with rfl | h
    · dsimp only
      omega
    · have step := ih h
      rw [←Nat.add_assoc start]
      exact ⟨Nat.le_trans (Nat.le_add_right _ _) step.1,step.2⟩

theorem offsets_snd (start : Nat) (es : List Nat) : (offsets start es).map Prod.snd = es := by
  induction es generalizing start with
  | nil => rfl
  | cons e es ih => simp [offsets,ih]

theorem offsets_sorted (start : Nat) (es : List Nat) :
    (offsets start es).Pairwise (fun p q => p.1 + 2^p.2 ≤ q.1) := by
  induction es generalizing start with
  | nil => simp [offsets]
  | cons e es ih =>
    rw [offsets,List.pairwise_cons]
    exact ⟨fun q h => (inside h).1, ih _⟩

#print axioms inside
#print axioms offsets_snd
#print axioms offsets_sorted
#print axioms init
#print axioms disjoint_cover

end Crease.Credits.Price
