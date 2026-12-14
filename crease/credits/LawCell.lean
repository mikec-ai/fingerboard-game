import Common
import Bridge

/-!
Tile all N candidate labels by C cells of uniform padded width.
A stable maximum retains a list of distinct successful labels, even
when the chosen cell is the last one and extends outside the strip.
-/
namespace Crease.Credits.Law

def cellWidth (N C : Nat) := (N+C-1)/C

def bucket (xs : List Nat) (w i : Nat) := xs.filter fun x => decide (x / w = i)

def most (xs : List Nat) (w C : Nat) :=
  pick (fun i => (bucket xs w i).length) (List.range C)

variable {N C : Nat} {xs : List Nat}

theorem cell_bounds (hc : 0 < C) (cn : C ≤ N) :
    0 < cellWidth N C ∧ N ≤ C*cellWidth N C ∧ C*cellWidth N C ≤ 2*N := by
  have hw := Nat.div_pos (show C ≤ N+C-1 by omega) hc
  have ub := Nat.mul_div_le (N+C-1) C
  have lb := Nat.mod_add_div (N+C-1) C
  have rem := Nat.mod_lt (N+C-1) hc
  unfold cellWidth
  omega

private theorem total_eq_one {n i : Nat} (h : i < n) :
    total (List.range n) (fun a => if i = a then 1 else 0) = 1 := by
  have single {ys : List Nat} (hy : i ∈ ys) (nd : ys.Nodup) :
      total ys (fun a => if i = a then 1 else 0) = 1 := by
    induction ys with
    | nil => simp at hy
    | cons x ys ih =>
      obtain ⟨hx,nd'⟩ := List.nodup_cons.mp nd
      rcases List.mem_cons.mp hy with rfl | mem
      · have z : total ys (fun a => if i = a then 1 else 0) =
            total ys (fun _ => 0) := by
          apply tcongr
          intro y hy
          exact if_neg (by intro e; rw [e] at hx; exact hx hy)
        rw [tc,z,tconst]; simp
      · rw [tc,ih mem nd',if_neg (by intro e; rw [← e] at hx; exact hx mem)]
  exact single (List.mem_range.mpr h) List.nodup_range

theorem bucket_sum {w : Nat} (hw : 0 < w) (inside : ∀ x ∈ xs, x < C*w) :
    total (List.range C) (fun i => (bucket xs w i).length) = xs.length := by
  let f := fun i x : Nat => if x/w = i then 1 else 0
  have h (i : Nat) : (bucket xs w i).length = total xs (f i) := by
    rw [← Nat.mul_one (bucket xs w i).length, ← tconst]
    unfold bucket
    rw [tfilt]
    simp [f]
  have transl : total (List.range C) (fun i => (bucket xs w i).length) =
      total (List.range C) (fun i => total xs (f i)) := tcongr fun i _ => h i
  rw [transl, tswap]
  rw [← Nat.mul_one xs.length, ← tconst]
  exact tcongr fun x hx => total_eq_one ((Nat.div_lt_iff_lt_mul hw).mpr (inside x hx))

theorem cell (hc : 0 < C) (cn : C ≤ N) (nd : xs.Nodup) (bd : ∀ x ∈ xs, x < N) :
    ∃ (start : Nat) (ys : List Nat), ys.Nodup ∧
      (∀ y ∈ ys, y ∈ xs ∧ start ≤ y ∧ y < start + cellWidth N C) ∧
      xs.length ≤ C*ys.length ∧ C*cellWidth N C ≤ 2*N := by
  let w := cellWidth N C
  obtain ⟨hw,lb,ub⟩ := cell_bounds hc cn
  have best := picked (fun i => (bucket xs w i).length) (List.range C)
  cases h : most xs w C with
  | none =>
    unfold most at h
    rw [h] at best
    change List.range C = [] at best
    have zero := congrArg List.length best
    rw [List.length_range, List.length_nil] at zero
    omega
  | some i =>
    unfold most at h
    rw [h] at best
    change i ∈ List.range C ∧ ∀ z ∈ List.range C, (bucket xs w z).length ≤
      (bucket xs w i).length at best
    refine ⟨i*w, bucket xs w i, keepDistinct nd _, ?_, ?_, ub⟩
    · intro y hy
      obtain ⟨mem, belongs⟩ := List.mem_filter.mp hy
      have eq : y/w = i := of_decide_eq_true belongs
      have low := Nat.div_mul_le_self y w
      have high := Nat.mod_add_div y w
      have rem := Nat.mod_lt y (show 0 < w from hw)
      rw [eq] at low high
      rw [Nat.mul_comm w i] at high
      change y ∈ xs ∧ i*w ≤ y ∧ y < i*w + w
      exact ⟨mem,low,by omega⟩
    · have enough := tmono (xs := List.range C) (f := fun i => (bucket xs w i).length)
        (g := fun _ => (bucket xs w i).length) best.2
      rw [bucket_sum hw (fun x mem => Nat.lt_of_lt_of_le (bd x mem) lb), tconst,
        List.length_range] at enough
      exact enough

/-- Transfer the reserve from the selected prefix to the densest padded cell. -/
theorem cellDepth {J j P a d r : Nat}
    (hc : 0 < C) (cn : C ≤ N) (nd : xs.Nodup) (bd : ∀ x ∈ xs, x < N)
    (hd : 0 < d)
    (dens : N*d^j ≤ 128*J^6*a^j*xs.length)
    (fit : (256*J^6*a^j)^(2^r) ≤ 2^P*(d^j)^(2^r)) :
    ∃ (start : Nat) (ys : List Nat), ys.Nodup ∧
      (∀ y ∈ ys, y ∈ xs ∧ start ≤ y ∧ y < start + cellWidth N C) ∧
      (cellWidth N C)^(2^r) ≤ 2^P*ys.length^(2^r) := by
  obtain ⟨start, ys, h₁, h₂, h₃, h₄⟩ := cell hc cn nd bd
  exact ⟨start,ys,h₁,h₂,cell_depth hd (cell_density (Nat.lt_of_lt_of_le hc cn) dens h₃ h₄) fit⟩

#print axioms cell_bounds
#print axioms bucket_sum
#print axioms cell
#print axioms cellDepth

end Crease.Credits.Law
