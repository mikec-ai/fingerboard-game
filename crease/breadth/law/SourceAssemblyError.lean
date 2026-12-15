import SourceAssemblyTiles
import PoolLaw

/-! Transport aligned per-block distortion to the final assembled output.
The two end fragments are copied verbatim. -/
namespace Crease.Entropy.Breadth.Repack
open Crease.Law Finset
noncomputable section

private def err : List Bool → List Bool → ℝ
  | [], _ => 0
  | _, [] => 0
  | a::x,b::y => (if a = b then 0 else 1) + err x y

private theorem add_err {a b : List Bool} (same : a.length = b.length) (x y : List Bool) :
    err (a++x) (b++y) = err a b + err x y := by
  induction a generalizing b with
  | nil => cases b <;> simp_all [err]
  | cons h t ih =>
    cases b with
    | nil => simp at same
    | cons g s =>
      simp only [List.length_cons,add_left_inj] at same
      simp [err,ih same,add_assoc]

private theorem err_self (x : List Bool) : err x x = 0 := by
  induction x <;> simp_all [err]

variable {k n : ℕ} {D : ℝ}

private theorem err_bits (x y : Word n) :
    err (List.ofFn x) (List.ofFn y) = Pool.hamming x y := by
  induction n with
  | zero => simp [err,Pool.hamming]
  | succ n ih =>
    rw [List.ofFn_succ,List.ofFn_succ,err,ih]
    unfold Pool.hamming
    rw [Fin.sum_univ_succ]

private theorem block_size (x : Ω) (o m : ℕ) (F : Word k → Word k) :
    (blocks x o m F).flatten.length = m*k := by
  induction m with
  | zero => simp [blocks]
  | succ m ih =>
    unfold blocks at *
    rw [List.range_succ,List.map_append,List.flatten_append,List.length_append,ih,Nat.succ_mul]
    simp

private theorem block_error (x : Ω) (o m : ℕ) (F : Word k → Word k)
    (good : ∀ w, Pool.hamming w (F w) ≤ D*k) :
    err (blocks x o m (id : Word k → Word k)).flatten (blocks x o m F).flatten ≤ D*(m*k:ℕ) := by
  induction m with
  | zero => simp [blocks,err]
  | succ m ih =>
    have len := (block_size x o m (id : Word k → Word k)).trans (block_size x o m F).symm
    unfold blocks at *
    simp only [List.range_succ,List.map_append,List.flatten_append,List.map_singleton,
      List.flatten_cons,List.flatten_nil,List.append_nil]
    rw [add_err len,id_eq,err_bits,Nat.succ_mul,Nat.cast_add,mul_add]
    exact add_le_add ih (good _)

private theorem reindex (w : List Bool) (h : w.length = n) :
    ∃ v : Word n, w = List.ofFn v := by
  subst n
  exact ⟨_,(List.ofFn_get w).symm⟩

theorem distortion (x : Ω) (hk : 0 < k) (hn : 2*k ≤ n) {o : ℕ} (ho : o < k)
    (F : Word k → Word k) (hd : 0 ≤ D) (good : ∀ w, Pool.hamming w (F w) ≤ D*k) :
    ∃ y : Word n, rewriteTiles x n o F = List.ofFn y ∧ Pool.hamming (pref n x) y ≤ D*n := by
  let m := n/k-1
  have sum : m*k+k+n%k = n := parts hk hn
  have sml : m*k ≤ n := by omega
  have len : (rewriteTiles x n o F).length = n := by
    simp only [rewriteTiles,List.length_append,block_size,piece,List.length_ofFn]
    change o + m*k + (n-(o+m*k)) = n
    omega
  obtain ⟨y,e⟩ := reindex _ len
  refine ⟨y,e,?_⟩
  rw [← err_bits,← e,← unchanged x hk hn ho]
  rw [rewriteTiles,rewriteTiles,add_err (by simp only [List.length_append,block_size]),add_err (by rfl),
    err_self,err_self,zero_add,add_zero]
  exact (block_error x o m F good).trans (mul_le_mul_of_nonneg_left (by exact_mod_cast sml) hd)

#print axioms distortion
end
end Crease.Entropy.Breadth.Repack
