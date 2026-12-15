import RelayPack

/-! A concrete tiling of a requested matrix, from any alignment in
each row. We count entries exactly, including the final partial row. -/
namespace Crease.Law.Relay
open Finset
noncomputable section
variable {m k : ℕ}

abbrev Tile (k : ℕ) := Finset (Fin k)

def jump (j : Fin m) (t : ℕ) : Fin m :=
  if h : j.val + t < m then ⟨j.val+t,h⟩ else j

theorem jump_val {j : Fin m} {t : ℕ} (h : j.val + t < m) :
    (jump j t).val = j.val + t := by simp [jump,h]

def step (k : ℕ) (j : Fin m) : Fin m := jump j k

def pattern (j : Fin m) (x : Tile k) : Finset (Fin m) :=
  x.image (fun b => jump j b.val)

theorem pattern_bound (j : Fin m) (x : Tile k) :
    (pattern j x).card ≤ x.card := card_image_le

def tile (k : ℕ) (X : Matrix m) (i j : Fin m) : Tile k :=
  univ.filter (fun b => (i, jump j b.val) ∈ X)

def tiles (k : ℕ) (X : Matrix m) (i : Fin m) : Fin m → ℕ → List (Tile k)
  | _,0 => []
  | j,n+1 => tile k X i j :: tiles k X i (step k j) n

theorem aligned_tile {i j : Fin m} {X : Matrix m} (h : j.val + k ≤ m) :
    (pattern j (tile k X i j)).card = (tile k X i j).card ∧
    ∀ a, a ∈ pattern j (tile k X i j) ↔
      (i,a) ∈ X ∧ j.val ≤ a.val ∧ a.val < j.val + k := by
  have pos (b : Fin k) := jump_val (j:=j) (t:=b.val) (by omega)
  constructor
  · apply card_image_iff.mpr
    intro a _ b _ he
    have t : (jump j a.val).val = (jump j b.val).val := congrArg Fin.val he
    rw [pos,pos] at t
    exact Fin.ext (by omega)
  intro a
  simp only [pattern,mem_image, tile, mem_filter,mem_univ,true_and]
  constructor
  · rintro ⟨b,hb,rfl⟩
    exact ⟨hb,by rw [pos]; omega,by rw [pos]; omega⟩
  rintro ⟨ha,hj,hb⟩
  let b : Fin k := ⟨a.val - j.val,by omega⟩
  have e : jump j b.val = a := Fin.ext (by rw [pos]; dsimp [b]; omega)
  exact ⟨b,by rw [e]; exact ha,e⟩

theorem aligned_run (X : Matrix m) (i j : Fin m) (n : ℕ)
    (hk : 0 < k) (h : j.val + k*n ≤ m) :
    let l := tiles k X i j n
    let r := lights (step k) pattern j l
    r.card = mass Finset.card l ∧
      ∀ a, a ∈ r ↔ (i,a) ∈ X ∧ j.val ≤ a.val ∧ a.val < j.val + k*n := by
  induction n generalizing j with
  | zero => simp [tiles,lights,mass]
  | succ n ih =>
    rw [Nat.mul_succ] at h
    obtain ⟨cnt,mem⟩ := aligned_tile (i:=i) (j:=j) (X:=X) (k:=k) (by omega)
    rcases n with _|n
    · simp [tiles,lights,mass,cnt,mem]
    have d : (step k j).val = j.val + k := jump_val (by
      rw [Nat.mul_succ] at h; omega)
    specialize ih (step k j) (by rw [d]; omega)
    dsimp only at ih ⊢
    rw [tiles,lights,mass_cons]
    have dis : Disjoint (pattern j (tile k X i j))
        (lights (step k) pattern (step k j) (tiles k X i (step k j) (n+1))) := by
      apply disjoint_left.mpr
      intro a ha hb
      have ha' := (mem a).mp ha
      have hb' := (ih.2 a).mp hb
      omega
    constructor
    · rw [card_union_of_disjoint dis, cnt, ih.1]
    intro a
    rw [mem_union,mem,ih.2,d,Nat.mul_succ k (n+1)]
    by_cases hz : (i,a) ∈ X <;> simp [hz]; omega

theorem row_count (X : Matrix m) (u : Fin m → Finset (Fin m))
    (h : ∀ i a, (i,a) ∈ X ↔ a ∈ u i) :
    X.card = ∑ i, (u i).card := by
  rw [card_eq_sum_card_fiberwise (f:=Prod.fst) (t:=univ) (by intro a _; exact mem_univ _)]
  apply sum_congr rfl
  intro i _
  have eq : X.filter (fun a => a.1 = i) = ({i} : Finset (Fin m)) ×ˢ u i := by
    ext ⟨j,a⟩
    simp [h]
    by_cases e : j = i <;> simp [e]; exact fun _ => Ne.symm e
  simp [eq]

def aligned (k : ℕ) (X : Matrix m) (off : Fin m → Fin m) (i : Fin m) :=
  tiles k X i (off i) ((m - (off i).val) / k)

def finish (k : ℕ) (j : Fin m) := j.val + k*((m - j.val) / k)

def middle (k : ℕ) (off : Fin m → Fin m) (p : Fin m × Fin m) : Prop :=
  (off p.1).val ≤ p.2.val ∧ p.2.val < finish k (off p.1)

def margin (k : ℕ) (off : Fin m → Fin m) (X : Matrix m) :=
  X.filter (fun p => p.2.val < (off p.1).val ∨ finish k (off p.1) ≤ p.2.val)

theorem margin_bound (X : Matrix m) (off : Fin m → Fin m) (hk : 0 < k)
    (small : ∀ i, (off i).val < k) :
    (margin k off X).card ≤ m * (2*(k-1)) := by
  let tail := fun i => univ.filter (fun a : Fin m => (i,a) ∈ margin k off X)
  rw [row_count _ tail (by simp [tail])]
  have upper : ∀ i, (tail i).card ≤ 2*(k-1) := by
    intro i
    let j := off i
    let g := fun a : Fin m => if a.val < j.val then a.val else k-1+(a.val-finish k j)
    have ends (a : Fin m) (ha : a ∈ tail i) : a.val < j.val ∨ finish k j ≤ a.val :=
      (mem_filter.mp (mem_filter.mp ha).2).2
    have hj : j.val < k := small i
    have rem : m - finish k j < k := by
      unfold finish
      have := Nat.div_add_mod (m - j.val) k
      have := Nat.mod_lt (m-j.val) hk
      omega
    rw [← card_range (2*(k-1))]
    apply card_le_card_of_injOn g
    · intro a ha
      have := ends a ha
      rw [mem_range]
      dsimp [g]
      split <;> omega
    · intro a ha b hb he
      have ea := ends _ ha
      have eb := ends _ hb
      apply Fin.ext
      dsimp [g] at he
      split at he <;> split at he <;> omega
  have := sum_le_card_nsmul univ (fun i => (tail i).card) (2*(k-1)) (fun i _ => upper i)
  simpa using this
end
end Crease.Law.Relay
