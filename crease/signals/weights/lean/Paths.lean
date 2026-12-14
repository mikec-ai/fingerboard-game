import Address
import Safety

/-! Transfer of weighted equations to arbitrary trees of closed digit cells. -/
namespace Weights
open Avoidance (paths scale)
variable {ι : Type} [Fintype ι] {M : ℕ → ℤ} {A : ℕ → ℤ → Set ℤ}

/-- A legal child at every node suffices to realize an infinite path. -/
theorem paths_nonempty (hM : ∀ n, 2 ≤ M n)
    (hA : ∀ n k, ∃ d ∈ A n k, 0 ≤ d ∧ d < M n) :
    (paths M A).Nonempty := by
  choose pick legal bounds using hA
  obtain ⟨x, hx, _⟩ := Avoidance.realize hM pick legal bounds
  exact ⟨x, hx⟩

/-- The output and every input of a solution have the same address at each
level. This works for arbitrary choices of addresses at shared endpoints. -/
theorem paths_constant (t : ι → ℝ) (ht : ∑ i, t i = 1)
    (hM : ∀ n, 2 ≤ M n) (hA : ∀ n k, Safe t (A n k))
    (z : ℝ) (x : ι → ℝ) (hz : z ∈ paths M A) (hx : ∀ i, x i ∈ paths M A)
    (he : err t z x = 0) : ∀ i, x i = z := by
  obtain ⟨g, hg0, hg, hgd⟩ := hz
  choose f hf using hx
  have same : ∀ n i, f i n = g n := by
    intro n
    induction n with
    | zero => exact fun i => (hf i).1.trans hg0.symm
    | succ n ih =>
      let b := fun i => f i (n+1) - M n * g n
      let d := g (n+1) - M n * g n
      let c := -((M n : ℝ) * (g n : ℝ))
      let m := scale M (n+1)
      have hb : ∀ i, b i ∈ A n (g n) := by
        intro i
        simpa only [b, ih i] using (hf i).2.2 n
      have cell (v : ℝ) (l : ℤ) (h : (l : ℝ) ≤ m*v ∧ m*v ≤ (l : ℝ)+1) :
          ((l - M n * g n : ℤ) : ℝ) ≤ m*v+c ∧
            m*v+c ≤ ((l - M n * g n : ℤ) : ℝ)+1 := by
        dsimp only [c]
        push_cast
        constructor <;> linarith
      have he' : err t (m*z+c) (fun i => m*x i+c) = 0 := by
        rw [err_affine t ht, he, mul_zero]
      have hd : ∀ i, b i = d := hA n (g n) d b (hgd n) hb
        (m*z+c) (fun i => m*x i+c) (cell z _ (hg (n+1)))
        (fun i => cell (x i) _ ((hf i).2.1 (n+1))) he'
      exact fun i => sub_left_inj.mp (hd i)
  have hscale : ∀ n, (2 : ℝ)^n ≤ scale M n := by
    intro n
    induction n with
    | zero => simp [scale]
    | succ n ih =>
      have hm : (2 : ℝ) ≤ M n := by exact_mod_cast hM n
      rw [pow_succ', scale]
      exact mul_le_mul hm ih (by positivity) (by linarith)
  intro i
  by_contra h
  have hpos := abs_pos.mpr (sub_ne_zero.mpr h)
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (1 / |x i - z|) (by norm_num : (1:ℝ) < 2)
  have big := (div_lt_iff₀ hpos).mp (hn.trans_le (hscale n))
  have hi := (hf i).2.1 n
  rw [same n i] at hi
  have hsmall : |scale M n * (x i - z)| ≤ 1 := by
    rw [mul_sub]
    exact abs_le.mpr ⟨by linarith [hg n], by linarith [hg n]⟩
  rw [abs_mul, abs_of_nonneg (le_trans (by positivity) (hscale n))] at hsmall
  exact (not_le_of_gt big) hsmall

#print axioms paths_nonempty
#print axioms paths_constant
end Weights
