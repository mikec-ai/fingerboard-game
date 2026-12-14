import Mask
import Mathlib.Tactic.Ring

/-!
Nested base expansions with arbitrary choices at different nodes. A level n
parent has integer index f n and is scaled by the product of the first n
bases. Both endpoints are included, so non-unique expansions are allowed.
-/
namespace Avoidance
variable {I : Type} {P : I → ℝ} {e : ℝ}

/-- A proposed configuration inside the closed digit intervals. -/
def Safe (P : I → ℝ) (e : ℝ) (A : Set ℤ) : Prop :=
  ∀ (b : I → ℤ) (y : I → ℝ), (∀ i, b i ∈ A) →
    (∀ i, (b i : ℝ) ≤ y i ∧ y i ≤ (b i : ℝ) + 1) →
    (∃ i j, b i ≠ b j) → ∀ a l : ℝ, 0 < l → ∃ i, e*l < |y i - (a + l * P i)|

noncomputable def scale (M : ℕ → ℤ) : ℕ → ℝ
  | 0 => 1
  | n+1 => M n * scale M n

def paths (M : ℕ → ℤ) (A : ℕ → ℤ → Set ℤ) : Set ℝ :=
  {x | ∃ f : ℕ → ℤ, f 0 = 0 ∧
    (∀ n, (f n : ℝ) ≤ scale M n * x ∧ scale M n * x ≤ (f n : ℝ) + 1) ∧
    ∀ n, f (n+1) - M n * f n ∈ A n (f n)}

/-- Avoidance for the actual infinite tree follows from the property at every node. -/
theorem nested {M : ℕ → ℤ} {A : ℕ → ℤ → Set ℤ} (hM : ∀ n, 2 ≤ M n)
    (hA : ∀ n k, Safe P e (A n k)) (hlong : ∃ i j, 2*e < P i - P j)
    (x : I → ℝ) (hx : ∀ i, x i ∈ paths M A)
    (a l : ℝ) (hl : 0 < l) : ∃ i, e*l < |x i - (a+l*P i)| := by
  have hscale : ∀ n, (2 : ℝ)^n ≤ scale M n := by
    intro n
    induction n with
    | zero => simp [scale]
    | succ n ih =>
      rw [pow_succ', scale]
      exact mul_le_mul (by exact_mod_cast hM n) ih (by positivity) (by
        have hh : (2 : ℝ) ≤ M n := by exact_mod_cast hM n
        linarith)
  have hpos : ∀ n, 0 < scale M n := fun n => lt_of_lt_of_le (by positivity) (hscale n)
  choose f hf using hx
  by_contra! bad
  have same : ∀ n, ∀ i j, f i n = f j n := by
    intro n
    induction n with
    | zero => exact fun i j => (hf i).1.trans (hf j).1.symm
    | succ n ih =>
      intro i j
      by_contra neq
      let b := fun t => f t (n+1) - M n * f t n
      let y := fun t => scale M (n+1) * x t - ((M n : ℝ) * (f i n : ℝ))
      have hb : ∀ t, b t ∈ A n (f i n) := by
        intro t
        rw [ih i t]
        exact (hf t).2.2 n
      have hy : ∀ t, (b t : ℝ) ≤ y t ∧ y t ≤ (b t : ℝ) + 1 := by
        intro t
        have ht := (hf t).2.1 (n+1)
        dsimp [b, y]
        rw [ih i t]
        push_cast
        constructor <;> linarith
      have diff : ∃ t u, b t ≠ b u := by
        refine ⟨i,j,?_⟩
        dsimp [b]
        rw [ih i j]
        intro h; apply neq; omega
      obtain ⟨t, hbad⟩ := hA n (f i n) b y hb hy diff
        (scale M (n+1)*a - (M n : ℝ)*(f i n : ℝ)) (scale M (n+1)*l)
        (mul_pos (hpos _) hl)
      have ht := mul_le_mul_of_nonneg_left (bad t) (hpos (n+1)).le
      rw [← abs_of_pos (hpos (n+1))] at ht
      rw [← abs_mul, abs_of_pos (hpos (n+1))] at ht
      have hident : y t - (scale M (n+1)*a - (M n : ℝ)*(f i n : ℝ) +
          scale M (n+1)*l*P t) = scale M (n+1)*(x t - (a+l*P t)) := by dsimp [y]; ring
      rw [hident] at hbad
      linarith only [ht,hbad]
  obtain ⟨i,j,hij⟩ := hlong
  have hdiff : 0 < x i - x j := by
    linarith only [mul_lt_mul_of_pos_right hij hl, (abs_le.mp (bad i)).1,
      (abs_le.mp (bad j)).2]
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (1/(x i - x j)) (by norm_num : (1:ℝ) < 2)
  have big := (div_lt_iff₀ hdiff).mp (lt_of_lt_of_le hn (hscale n))
  have hi := ((hf i).2.1 n).2
  rw [same n i j] at hi
  linarith only [big,hi, ((hf j).2.1 n).1]

#print axioms nested
end Avoidance

namespace Avoidance

/-- Every choice of legal children has a point, even when both closed
endpoints of every cell are allowed. No limit set is assumed nonempty. -/
theorem realize {M : ℕ → ℤ} {A : ℕ → ℤ → Set ℤ} (hM : ∀ n, 2 ≤ M n)
    (pick : ℕ → ℤ → ℤ) (legal : ∀ n k, pick n k ∈ A n k)
    (bounds : ∀ n k, 0 ≤ pick n k ∧ pick n k < M n) :
    ∃ x ∈ paths M A, ∃ f : ℕ → ℤ, f 0 = 0 ∧
      (∀ n, (f n : ℝ) ≤ scale M n * x ∧ scale M n * x ≤ (f n : ℝ) + 1) ∧
      ∀ n, f (n+1) = M n * f n + pick n (f n) := by
  let f : ℕ → ℤ := Nat.rec 0 (fun i p => M i * p + pick i p)
  have hnext (i : ℕ) : f (i+1) = M i * f i + pick i (f i) := rfl
  have base (n : ℕ) : 0 < (M n : ℝ) := by
    have h : (2 : ℝ) ≤ M n := by exact_mod_cast hM n
    linarith
  have pos : ∀ n, 0 < scale M n := by
    intro n
    induction n with
    | zero => simp [scale]
    | succ n ih => rw [scale]; exact mul_pos (base _) ih
  let lo := fun (n : ℕ) => (Int.cast (f n) : ℝ) / scale M n
  let hi := fun (n : ℕ) => ((Int.cast (f n) : ℝ)+1) / scale M n
  have cmp (n : ℕ) : lo n ≤ hi n :=
    div_le_div_of_nonneg_right (by linarith) (pos n).le
  have up : Monotone lo := by
    apply monotone_nat_of_le_succ
    intro n
    have h : 0 ≤ (pick n (f n) : ℝ) := by exact_mod_cast (bounds n (f n)).1
    dsimp only [lo]
    apply (div_le_div_iff₀ (pos n) (pos _)).2
    rw [scale, hnext]
    push_cast
    linarith only [mul_nonneg h (pos n).le]
  have down : Antitone hi := by
    apply antitone_nat_of_succ_le
    intro n
    have h : (pick n (f n) : ℝ)+1 ≤ M n := by
      exact_mod_cast (Int.add_one_le_of_lt (bounds n (f n)).2)
    dsimp only [hi]
    apply (div_le_div_iff₀ (pos _) (pos n)).2
    rw [scale, hnext]
    push_cast
    linarith only [mul_le_mul_of_nonneg_right h (pos n).le]
  have across (i j : ℕ) : lo i ≤ hi j := by
    rcases le_total i j with h | h
    · exact (up h).trans (cmp j)
    · exact (cmp i).trans (down h)
  let x := sSup (Set.range lo)
  have hb (n : ℕ) : ∀ y ∈ Set.range lo, y ≤ hi n := by
    rintro _ ⟨j, rfl⟩
    exact across j n
  have fits (n : ℕ) : (Int.cast (f n) : ℝ) ≤ scale M n * x ∧ scale M n * x ≤ (Int.cast (f n) : ℝ)+1 := by
    have h₁ : lo n ≤ x := le_csSup ⟨hi 0,hb 0⟩ (Set.mem_range_self _)
    have h₂ : x ≤ hi n := csSup_le (Set.range_nonempty lo) (hb n)
    rw [mul_comm]
    exact ⟨(div_le_iff₀ (pos n)).mp h₁, (le_div_iff₀ (pos n)).mp h₂⟩
  refine ⟨x, ⟨f,rfl,fits,?_⟩, f,rfl,fits,hnext⟩
  intro n
  rw [hnext, add_sub_cancel_left]
  exact legal n _
#print axioms realize
end Avoidance
