import Anywhere

/-! A compact set realizing the common upper bound of an approximating sequence.
Each copy sits in the top fifth of its own scale, so mixed triples are unbalanced. -/
namespace Crease.Balance
open Set
open scoped NNReal

theorem spaced_gap {S : Set ℝ} (h : spaced S) : avoidsAt S (1/14) := by
  intro b r hr
  by_contra! bad
  obtain ⟨x,hx,px⟩ := bad 0
  obtain ⟨y,hy,py⟩ := bad 1
  obtain ⟨z,hz,pz⟩ := bad 2
  norm_num [abs_lt] at px py pz
  rcases h x hx y hy z hz (by linarith) (by linarith) with h|h <;> linarith

private noncomputable def scale (n : ℕ) : ℝ := (1/4 : ℝ)^n
private noncomputable def place (n : ℕ) (x : ℝ) : ℝ := (4+x)*(scale n/5)

private theorem scale_pos (n : ℕ) : 0 < scale n := by unfold scale; positivity

private theorem location {x : ℝ} (h : x ∈ Icc (0:ℝ) 1) (n : ℕ) :
    4/5*scale n ≤ place n x ∧ place n x ≤ scale n := by
  have hp := scale_pos n
  unfold place
  constructor <;> nlinarith [h.1,h.2]

private theorem later {n m : ℕ} (h : n < m) : scale m ≤ scale n/4 := by
  calc
    _ ≤ scale (n+1) := pow_le_pow_of_le_one (by norm_num : (0:ℝ) ≤ 1/4) (by norm_num) h
    _ = _ := by unfold scale; rw [pow_succ]; ring

private theorem branch_order {n m : ℕ} {x y : ℝ}
    (hx : x ∈ Icc (0:ℝ) 1) (hy : y ∈ Icc (0:ℝ) 1) (h : place n x ≤ place m y) :
    m ≤ n := by
  by_contra! lt
  linarith [later lt, scale_pos n, location hx n, location hy m]

private theorem same_branch {S : Set ℝ} (h : spaced S) (n : ℕ) :
    spaced (place n '' S) := by
  rintro _ ⟨x,hx,rfl⟩ _ ⟨y,hy,rfl⟩ _ ⟨z,hz,rfl⟩ xy yz
  have hp : 0 < scale n/5 := by have := scale_pos n; positivity
  unfold place at *
  have xy' := le_of_mul_le_mul_right xy hp
  have yz' := le_of_mul_le_mul_right yz hp
  rcases h x hx y hy z hz (by linarith) (by linarith) with g|g
  · left; linarith only [mul_le_mul_of_nonneg_right g hp.le]
  · right; linarith only [mul_le_mul_of_nonneg_right g hp.le]

private theorem mixed (S : ℕ → Set ℝ) (unit : ∀ n, S n ⊆ Icc (0:ℝ) 1)
    (safe : ∀ n, avoidsAt (S n) (1/14)) : spaced (⋃ n, place n '' S n) := by
  intro x hx y hy z hz xy yz
  obtain ⟨i,u,hu,rfl⟩ := mem_iUnion.mp hx
  obtain ⟨j,v,hv,rfl⟩ := mem_iUnion.mp hy
  obtain ⟨k,w,hw,rfl⟩ := mem_iUnion.mp hz
  have a := location (unit i hu) i
  have b := location (unit j hv) j
  have c := location (unit k hw) k
  have ji := branch_order (unit i hu) (unit j hv) xy
  have kj := branch_order (unit j hv) (unit k hw) yz
  rcases eq_or_lt_of_le kj with rfl|lt
  · rcases eq_or_lt_of_le ji with rfl|lt'
    · exact same_branch (gap_spaced (safe _)) _ _ ⟨_,hu,rfl⟩ _ ⟨_,hv,rfl⟩ _ ⟨_,hw,rfl⟩ xy yz
    · right; linarith [later lt']
  · left; linarith [later lt, scale_pos i]

private theorem copy_dim {S T : Set ℝ} (n : ℕ) (h : place n '' S ⊆ T) :
    dimH S ≤ dimH T := by
  have hp := scale_pos n
  let inv (z : ℝ) := z * (5/scale n) - 4
  let C : ℝ≥0 := ⟨5/scale n, by positivity⟩
  have lip : LipschitzWith C inv := by
    apply LipschitzWith.of_dist_le_mul
    intro x y
    unfold inv
    rw [Real.dist_eq,Real.dist_eq,sub_sub_sub_cancel_right,← sub_mul,abs_mul,
      abs_of_pos (by positivity : 0 < 5/scale n),mul_comm]
    exact le_rfl
  refine (dimH_mono ?_).trans (lip.dimH_image_le T)
  intro x hx
  refine ⟨place n x,h ⟨x,hx,rfl⟩,?_⟩
  unfold inv place
  field_simp

theorem glue (S : ℕ → Set ℝ) (unit : ∀ n, S n ⊆ Set.Icc (0:ℝ) 1)
    (safe : ∀ n, avoidsAt (S n) (1/14)) :
    ∃ T : Set ℝ, IsCompact T ∧ T ⊆ Set.Icc (0:ℝ) 1 ∧ avoidsAt T (1/14) ∧
      ∀ n, dimH (S n) ≤ dimH T := by
  let U := ⋃ n, place n '' S n
  have bound : closure U ⊆ Icc (0:ℝ) 1 := by
    refine closure_minimal ?_ isClosed_Icc
    intro x hx
    obtain ⟨n,u,hu,rfl⟩ := mem_iUnion.mp hx
    have e := location (unit n hu) n
    have lt : scale n ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
    exact ⟨by linarith [scale_pos n],e.2.trans lt⟩
  refine ⟨closure U,isCompact_Icc.of_isClosed_subset isClosed_closure bound,bound,
    avoids_closure (spaced_gap (mixed S unit safe)),fun n => copy_dim n ?_⟩
  exact (subset_iUnion (fun m => place m '' S m) n).trans subset_closure

#print axioms glue
end Crease.Balance
