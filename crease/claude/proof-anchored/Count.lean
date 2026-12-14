import Radius
import Ordinal

/-!
# Counting right-anchored intervals

Lemma 4 of `PROOF.md` (density, here obtained from upstream
`Ordinal.density`) and its counting consequences:

* `window`: any `t` consecutive positions hold at most two centres of radius `≥ t`;
* `centres`: `t · #{h < n : rad h ≥ t} ≤ 2 (n + t)`;
* `radius_sum`: `Σ_{h<N} rad h ≤ 2 N (⌊log₂ N⌋ + 3)`;
* `anchored_count`: the number of pairs `l < r ≤ N` with `r - l < 4·rad r`
  is at most `8 N (⌊log₂ N⌋ + 3)`.
-/

namespace Crease.Anchored
open Crease.Mixed Crease.Bounds Crease.Light Crease.Ordinal

variable {s : Nat → Bool} {N t a b c n k : Nat}

/-! ## Density -/

/-- The unit strip `[0,N]` as an upstream ordinal strip (cut `i` at coordinate `i`). -/
def unitStrip (N : Nat) (s : Nat → Bool) : Strip where
  n := N
  P := id
  m := fun _ => true
  s := s
  inc := fun ij => ij
  mark := fun _ _ => rfl
  indexed := fun {u} _ => ⟨u, rfl⟩

theorem heavy_of_rad {h : Nat} (big : t + 1 ≤ rad N s h) :
    Heavy (tests (unitStrip N s)) t h := by
  obtain ⟨⟨kh, kN, clear⟩, _⟩ := rad_spec N s h
  refine .inl ⟨h - (t+1), ⟨by omega, h + (t+1), by omega, ?_, ?_, ?_⟩, by omega⟩
  · show h + (t+1) ≤ N
    omega
  · show 2 * h ≤ (h - (t+1)) + (h + (t+1))
    omega
  · intro i j ai ih sum
    refine ⟨sum, ?_⟩
    show s i ≠ s j
    have := clear (h - i) (by omega) (by omega)
    rwa [show h - (h - i) = i by omega, show h + (h - i) = j by omega] at this

/-- **Lemma 4 (density).** Three centres of radius at least `t` span at least `t`. -/
theorem density_rad (ab : a < b) (bc : b < c)
    (one : t ≤ rad N s a) (two : t ≤ rad N s b) (three : t ≤ rad N s c) : a + t ≤ c := by
  cases t with
  | zero => omega
  | succ t =>
    have := density ab bc (heavy_of_rad one) (heavy_of_rad two) (heavy_of_rad three)
    omega

/-! ## Counting and sums over initial segments -/

open Classical in
/-- `count p n = #{i < n : p i}`. -/
noncomputable def count (p : Nat → Prop) : Nat → Nat
  | 0 => 0
  | n+1 => count p n + if p n then 1 else 0

/-- `sum f n = Σ_{i<n} f i`. -/
def sum (f : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => sum f n + f n

theorem count_cases (p : Nat → Prop) (n : Nat) :
    (p n ∧ count p (n+1) = count p n + 1) ∨ (¬ p n ∧ count p (n+1) = count p n) := by
  by_cases pn : p n
  · exact .inl ⟨pn, by simp [count, pn]⟩
  · exact .inr ⟨pn, by simp [count, pn]⟩

theorem count_le_add (p : Nat → Prop) (an : a ≤ n) : count p n ≤ count p a + (n - a) := by
  induction n with
  | zero =>
    obtain rfl : a = 0 := by omega
    omega
  | succ n ih =>
    by_cases top : a = n+1
    · subst top; omega
    · have := ih (by omega)
      rcases count_cases p n with ⟨_, e⟩ | ⟨_, e⟩ <;> omega

theorem count_mono (p : Nat → Prop) (an : a ≤ n) : count p a ≤ count p n := by
  induction n with
  | zero =>
    obtain rfl : a = 0 := by omega
    omega
  | succ n ih =>
    by_cases top : a = n+1
    · subst top; omega
    · have := ih (by omega)
      rcases count_cases p n with ⟨_, e⟩ | ⟨_, e⟩ <;> omega

theorem count_zero {p : Nat → Prop} (none : ∀ i, i < n → ¬ p i) : count p n = 0 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have := ih (fun i lt => none i (by omega))
    rcases count_cases p n with ⟨pn, e⟩ | ⟨_, e⟩
    · exact absurd pn (none n (by omega))
    · omega

theorem one_of_count {p : Nat → Prop} (an : a ≤ n) (many : count p a + 1 ≤ count p n) :
    ∃ x, a ≤ x ∧ x < n ∧ p x := by
  induction n with
  | zero =>
    obtain rfl : a = 0 := by omega
    omega
  | succ n ih =>
    by_cases top : a = n+1
    · subst top; omega
    · rcases count_cases p n with ⟨pn, e⟩ | ⟨_, e⟩
      · exact ⟨n, by omega, by omega, pn⟩
      · obtain ⟨x, ax, xn, px⟩ := ih (by omega) (by omega)
        exact ⟨x, ax, by omega, px⟩

theorem two_of_count {p : Nat → Prop} (an : a ≤ n) (many : count p a + 2 ≤ count p n) :
    ∃ x y, a ≤ x ∧ x < y ∧ y < n ∧ p x ∧ p y := by
  induction n with
  | zero =>
    obtain rfl : a = 0 := by omega
    omega
  | succ n ih =>
    by_cases top : a = n+1
    · subst top; omega
    · rcases count_cases p n with ⟨pn, e⟩ | ⟨_, e⟩
      · obtain ⟨x, ax, xn, px⟩ := one_of_count (p := p) (show a ≤ n by omega) (by omega)
        exact ⟨x, n, ax, xn, by omega, px, pn⟩
      · obtain ⟨x, y, ax, xy, yn, px, py⟩ := ih (by omega) (by omega)
        exact ⟨x, y, ax, xy, by omega, px, py⟩

theorem three_of_count {p : Nat → Prop} (an : a ≤ n) (many : count p a + 3 ≤ count p n) :
    ∃ x y z, a ≤ x ∧ x < y ∧ y < z ∧ z < n ∧ p x ∧ p y ∧ p z := by
  induction n with
  | zero =>
    obtain rfl : a = 0 := by omega
    omega
  | succ n ih =>
    by_cases top : a = n+1
    · subst top; omega
    · rcases count_cases p n with ⟨pn, e⟩ | ⟨_, e⟩
      · obtain ⟨x, y, ax, xy, yn, px, py⟩ :=
          two_of_count (p := p) (show a ≤ n by omega) (by omega)
        exact ⟨x, y, n, ax, xy, yn, by omega, px, py, pn⟩
      · obtain ⟨x, y, z, ax, xy, yz, zn, px, py, pz⟩ := ih (by omega) (by omega)
        exact ⟨x, y, z, ax, xy, yz, by omega, px, py, pz⟩

theorem sum_le {f g : Nat → Nat} (le : ∀ j, j < k → f j ≤ g j) : sum f k ≤ sum g k := by
  induction k with
  | zero => exact Nat.le_refl _
  | succ k ih =>
    have := ih (fun j lt => le j (by omega))
    have := le k (by omega)
    show sum f k + f k ≤ sum g k + g k
    omega

theorem sum_add (f g : Nat → Nat) (k : Nat) :
    sum (fun j => f j + g j) k = sum f k + sum g k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    show sum (fun j => f j + g j) k + (f k + g k) = sum f k + f k + (sum g k + g k)
    omega

theorem sum_mul (c : Nat) (f : Nat → Nat) (k : Nat) :
    sum (fun j => c * f j) k = c * sum f k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    show sum (fun j => c * f j) k + c * f k = c * (sum f k + f k)
    rw [ih, Nat.mul_add]

/-! ## Centres of large radius are sparse -/

/-- **Window bound.** Among any `t ≥ 1` consecutive positions `a, …, a+t-1`
at most two have radius `≥ t`. -/
theorem window (N : Nat) (s : Nat → Bool) (pos : 1 ≤ t) (a : Nat) :
    count (fun h => t ≤ rad N s h) (a + t) ≤ count (fun h => t ≤ rad N s h) a + 2 := by
  apply Nat.le_of_not_lt
  intro many
  obtain ⟨x, y, z, ax, xy, yz, zn, px, py, pz⟩ :=
    three_of_count (p := fun h => t ≤ rad N s h) (show a ≤ a + t by omega) (by omega)
  have := density_rad xy yz px py pz
  omega

/-- **Centre count.** `t · #{h < n : rad h ≥ t} ≤ 2 (n + t)`, i.e. at most
`2 (n/t + 1)` centres of radius `≥ t` among the first `n` positions. -/
theorem centres (N : Nat) (s : Nat → Bool) (pos : 1 ≤ t) (n : Nat) :
    t * count (fun h => t ≤ rad N s h) n ≤ 2 * (n + t) := by
  induction n using Nat.strongRecOn with
  | _ n ih =>
    by_cases small : n < t
    · have w := window N s pos 0
      have m := count_mono (fun h => t ≤ rad N s h) (show n ≤ 0 + t by omega)
      have z : count (fun h => t ≤ rad N s h) 0 = 0 := rfl
      have := Nat.mul_le_mul_left t (show count (fun h => t ≤ rad N s h) n ≤ 2 by omega)
      omega
    · have w := window N s pos (n - t)
      rw [show n - t + t = n by omega] at w
      have prev := ih (n - t) (by omega)
      have := Nat.mul_le_mul_left t w
      rw [Nat.mul_add] at this
      omega

/-! ## The sum of all radii -/

/-- `bits L x = Σ_{j ≤ L} 2^j·[2^j ≤ x]`. -/
def bits (L x : Nat) : Nat := sum (fun j => if 2^j ≤ x then 2^j else 0) (L+1)

theorem bits_ge (L x : Nat) : min x (2^(L+1) - 1) ≤ bits L x := by
  induction L with
  | zero =>
    show min x (2^1 - 1) ≤ 0 + (if 2^0 ≤ x then 2^0 else 0)
    by_cases c : 2^0 ≤ x
    · rw [if_pos c]; simp at c ⊢; omega
    · rw [if_neg c]; simp at c ⊢; omega
  | succ L ih =>
    show min x (2^(L+1+1) - 1) ≤ bits L x + (if 2^(L+1) ≤ x then 2^(L+1) else 0)
    have double : 2^(L+1+1) = 2^(L+1) * 2 := by rw [Nat.pow_succ]
    have pos : 0 < 2^(L+1) := Nat.two_pow_pos _
    generalize 2^(L+1+1) = q at *
    generalize 2^(L+1) = p at *
    by_cases c : p ≤ x
    · rw [if_pos c]; omega
    · rw [if_neg c]; omega

/-- Weighted number of centres at scale `2^j` among the first `n` positions. -/
noncomputable def layer (N : Nat) (s : Nat → Bool) (j n : Nat) : Nat :=
  2^j * count (fun h => 2^j ≤ rad N s h) n

theorem layer_succ (N : Nat) (s : Nat → Bool) (j n : Nat) :
    layer N s j (n+1) = layer N s j n + (if 2^j ≤ rad N s n then 2^j else 0) := by
  unfold layer
  rcases count_cases (fun h => 2^j ≤ rad N s h) n with ⟨pn, e⟩ | ⟨pn, e⟩
  · rw [e, if_pos pn, Nat.mul_add, Nat.mul_one]
  · rw [e, if_neg pn, Nat.add_zero]

theorem sum_le_layers (L : Nat) (small : ∀ h, rad N s h < 2^(L+1)) (n : Nat) :
    sum (rad N s) n ≤ sum (fun j => layer N s j n) (L+1) := by
  induction n with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    have e : (fun j => layer N s j (n+1)) =
        (fun j => layer N s j n + (if 2^j ≤ rad N s n then 2^j else 0)) :=
      funext fun j => layer_succ N s j n
    rw [e, sum_add]
    have b := bits_ge L (rad N s n)
    have sm := small n
    show sum (rad N s) n + rad N s n ≤ sum (fun j => layer N s j n) (L+1) + bits L (rad N s n)
    omega

theorem geometric (N k : Nat) : sum (fun j => 2 * (N + 2^j)) k + 2 = 2*N*k + 2 * 2^k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    show sum (fun j => 2 * (N + 2^j)) k + 2 * (N + 2^k) + 2 = 2*N*(k+1) + 2 * 2^(k+1)
    have e1 : 2*N*(k+1) = 2*N*k + 2*N := Nat.mul_succ _ _
    have e2 : 2^(k+1) = 2^k * 2 := by rw [Nat.pow_succ]
    rw [e1, e2]
    omega

/-- **Sum of radii.** `Σ_{h<N} rad h ≤ 2 N (⌊log₂ N⌋ + 3)`. -/
theorem radius_sum (N : Nat) (s : Nat → Bool) :
    sum (rad N s) N ≤ 2 * N * (Nat.log2 N + 3) := by
  by_cases zero : N = 0
  · subst zero; exact Nat.zero_le _
  have small : ∀ h, rad N s h < 2^(Nat.log2 N + 1) := by
    intro h
    obtain ⟨⟨kh, kN, _⟩, _⟩ := rad_spec N s h
    have := Nat.lt_log2_self (n := N)
    omega
  have one := sum_le_layers (Nat.log2 N) small N
  have two : sum (fun j => layer N s j N) (Nat.log2 N + 1) ≤
      sum (fun j => 2 * (N + 2^j)) (Nat.log2 N + 1) :=
    sum_le fun j _ => centres N s (Nat.two_pow_pos _) N
  have three := geometric N (Nat.log2 N + 1)
  have top := Nat.log2_self_le zero
  have e1 : 2 * N * (Nat.log2 N + 1) = 2 * N * Nat.log2 N + 2 * N := Nat.mul_succ _ _
  have e2 : 2 ^ (Nat.log2 N + 1) = 2 ^ Nat.log2 N * 2 := by rw [Nat.pow_succ]
  have e3 : 2 * N * (Nat.log2 N + 3) = 2 * N * Nat.log2 N + 2 * N * 3 := Nat.mul_add _ _ _
  rw [e1, e2] at three
  rw [e3]
  generalize 2 ^ Nat.log2 N = p at *
  generalize 2 * N * Nat.log2 N = q at *
  omega

/-! ## Right-anchored intervals -/

/-- The number of pairs `(l,r)` with `l < r ≤ N` and `r - l < 4·rad r`. -/
noncomputable def anchoredCount (N : Nat) (s : Nat → Bool) : Nat :=
  sum (fun r => count (fun l => r - l < 4 * rad N s r) r) (N+1)

theorem rad_end (N : Nat) (s : Nat → Bool) : rad N s N = 0 := by
  obtain ⟨⟨_, kN, _⟩, _⟩ := rad_spec N s N
  omega

/-- **Counting consequence.** At most `8 N (⌊log₂ N⌋ + 3)` intervals are
right-anchored, so (with the `N` full-length states) the state set `S` of
`PROOF.md` has `O(N log N)` elements. -/
theorem anchored_count (N : Nat) (s : Nat → Bool) :
    anchoredCount N s ≤ 8 * N * (Nat.log2 N + 3) := by
  have each : ∀ r, r < N+1 →
      count (fun l => r - l < 4 * rad N s r) r ≤ 4 * rad N s r := by
    intro r _
    have cut := count_le_add (fun l => r - l < 4 * rad N s r)
      (show r - 4 * rad N s r ≤ r by omega)
    have none : count (fun l => r - l < 4 * rad N s r) (r - 4 * rad N s r) = 0 :=
      count_zero fun i lt => by omega
    omega
  have one : anchoredCount N s ≤ sum (fun r => 4 * rad N s r) (N+1) := sum_le each
  rw [sum_mul] at one
  have two : sum (rad N s) (N+1) = sum (rad N s) N + rad N s N := rfl
  have three := radius_sum N s
  have four := rad_end N s
  rw [show 8 * N * (Nat.log2 N + 3) = 4 * (2 * N * (Nat.log2 N + 3)) by
    rw [← Nat.mul_assoc, ← Nat.mul_assoc]]
  generalize 2 * N * (Nat.log2 N + 3) = q at *
  omega

#print axioms density_rad
#print axioms window
#print axioms centres
#print axioms radius_sum
#print axioms anchored_count
end Crease.Anchored
