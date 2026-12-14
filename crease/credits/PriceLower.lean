import Std

/-!
Counting all binary outputs of bounded-length deterministic programs. Each
move picks an axis using an original label and spends three bits on side,
sense, and whether to reset afterwards. Overcounting illegal programs, blank
outputs and descriptions with duplicate labels is harmless.
-/
namespace Crease.Credits.Lower

abbrev Action := Nat × Bool × Bool × Bool

def choices (n : Nat) : List Action :=
  (List.range n).flatMap fun i =>
    [(i,false,false,false), (i,false,false,true), (i,false,true,false), (i,false,true,true),
     (i,true,false,false), (i,true,false,true), (i,true,true,false), (i,true,true,true)]

theorem choose {i n : Nat} (hi : i < n) (l v r : Bool) : (i,l,v,r) ∈ choices n := by
  apply List.mem_flatMap.mpr
  refine ⟨i, List.mem_range.mpr hi, ?_⟩
  cases l <;> cases v <;> cases r <;> simp

theorem choices_length (n : Nat) : (choices n).length = 8*n := by
  simp [choices, List.length_flatMap, List.map_const', List.sum_replicate_nat, Nat.mul_comm]

def count (n : Nat) : Nat → Nat
  | 0 => 1
  | k+1 => 1 + 8*n*count n k

variable {σ : Type}

structure System (σ : Type) where
  step : σ → Action → σ
  readout : σ → List Bool

def outputs (W : System σ) (n : Nat) : Nat → σ → List (List Bool)
  | 0, s => [W.readout s]
  | k+1, s => W.readout s :: (choices n).flatMap fun a => outputs W n k (W.step s a)

variable {W : System σ} {n k i L g : Nat} {s : σ} {a : Action} {w : List Bool}

theorem stop : W.readout s ∈ outputs W n k s := by
  cases k <;> simp [outputs]

theorem step (ha : a ∈ choices n) (hw : w ∈ outputs W n k (W.step s a)) :
    w ∈ outputs W n (k+1) s := by
  rw [outputs]
  exact List.mem_cons_of_mem _ (List.mem_flatMap.mpr ⟨a,ha,hw⟩)

theorem outputs_length (W : System σ) (n k : Nat) (s : σ) :
    (outputs W n k s).length = count n k := by
  induction k generalizing s with
  | zero => rfl
  | succ k ih =>
    simp only [outputs, List.length_cons, List.length_flatMap, ih, List.map_const',
      List.sum_replicate_nat, choices_length, count]
    omega

theorem size {ws os : List (List Bool)} (nd : ws.Nodup) (inc : ∀ w ∈ ws, w ∈ os) :
    ws.length ≤ os.length := by
  induction ws generalizing os with
  | nil => simp
  | cons x xs ih =>
    rw [List.nodup_cons] at nd
    have mem := inc x (by simp)
    have rest := ih (os:=os.erase x) nd.2 (by
      intro w hw
      apply (List.mem_erase_of_ne (show w≠x from fun h => nd.1 (h ▸ hw))).mpr
      exact inc w (List.mem_cons_of_mem _ hw))
    rw [List.length_erase_of_mem mem] at rest
    have hp : 0 < os.length := List.length_pos_of_mem mem
    rw [List.length_cons]; omega

def words : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => (words n).map (false::·) ++ (words n).map (true::·)

theorem words_size (n : Nat) : (words n).length = 2^n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [words, ih, Nat.pow_succ, Nat.mul_two]

theorem words_distinct (n : Nat) : (words n).Nodup := by
  induction n with
  | zero => simp [words]
  | succ n ih =>
    unfold List.Nodup at *
    rw [words, List.pairwise_append, List.pairwise_map, List.pairwise_map]
    refine ⟨?_,?_,?_⟩
    · simpa using ih
    · simpa using ih
    · intro x hx y hy
      obtain ⟨a,_,rfl⟩ := List.mem_map.mp hx
      obtain ⟨b,_,rfl⟩ := List.mem_map.mp hy
      simp

theorem binary_length (h : w ∈ words n) : w.length = n := by
  induction n generalizing w with
  | zero => simp [words] at h; simp [h]
  | succ n ih =>
    rw [words,List.mem_append] at h
    rcases h with h|h <;> obtain ⟨a, ha, rfl⟩ := List.mem_map.mp h <;> simp [ih ha]

/-- The geometric sum is less than twice its final term, including when
k=0. This avoids paying a rounding bit on every move. -/
theorem sum_bound (hn : 0 < n) : count n k + 1 ≤ 2*(8*n)^k := by
  induction k with
  | zero => simp [count]
  | succ k ih =>
    have h := Nat.mul_le_mul_left (8*n) ih
    rw [Nat.mul_add, Nat.mul_one] at h
    rw [count, Nat.pow_succ', Nat.mul_left_comm 2]
    omega

theorem fraction {ws : List (List Bool)} (nd : ws.Nodup)
    (inc : ∀ w ∈ ws, w ∈ outputs W n k s) (hn : 0 < n)
    (alphabet : 8*n ≤ 2^L) (gap : 1+k*L+g ≤ n) : ws.length*2^g < 2^n := by
  have len := size nd inc
  rw [outputs_length] at len
  have h := sum_bound (k:=k) hn
  calc
    _ < 2*(8*n)^k*2^g := Nat.mul_lt_mul_of_pos_right (by omega) (Nat.two_pow_pos g)
    _ ≤ 2*(2^L)^k*2^g := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left alphabet _))
    _ = 2^(1+k*L+g) := by rw [Nat.pow_add, Nat.pow_add, Nat.pow_one, Nat.mul_comm k L, Nat.pow_mul]
    _ ≤ _ := Nat.pow_le_pow_right (by decide) gap

#print axioms fraction
#print axioms words_distinct
#print axioms words_size

end Crease.Credits.Lower
