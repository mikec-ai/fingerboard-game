import Std

/-!
Finite cost theorem for the successful lanes of the Crease all-word
construction. Run with lean +leanprover/lean4:v4.19.0 AllCost.lean.

We work in natural numbers. Each possible depth at a given density pays
a base price plus jumps at its failed deeper powers. This gives a finite
sum in place of the real integral in sections 5 and 6 of all-words.tex.
This file counts batches. The existence of those batches is separate.
-/
namespace AllCost

private def greatest (p : Nat → Prop) [DecidablePred p] : Nat → Nat
  | 0 => 0
  | n+1 => if p (n+1) then n+1 else greatest p n

private theorem greatest_bound (p : Nat → Prop) [DecidablePred p] (h : p 0) (n : Nat) :
    p (greatest p n) := by
  induction n with
  | zero => exact h
  | succ n ih =>
    simp only [greatest]
    split <;> assumption

private theorem le_greatest {p : Nat → Prop} [DecidablePred p] {m n : Nat}
    (h : p m) (le : m ≤ n) : m ≤ greatest p n := by
  induction n with
  | zero => exact le
  | succ n ih =>
    simp only [greatest]
    split
    · exact le
    · rename_i no
      have : m ≠ n+1 := fun eq => no (eq ▸ h)
      exact ih (by omega)

def cut (N P i : Nat) := greatest (fun x => x^(2^i)*2^P ≤ N^(2^i)) N

theorem cut_spec (N P i : Nat) :
    (cut N P i)^(2^i) * 2^P ≤ N^(2^i) := by
  apply greatest_bound (fun x => x^(2^i)*2^P ≤ N^(2^i))
  simp [Nat.zero_pow (Nat.pow_pos (show 0 < 2 by decide) : 0 < (2:Nat)^i)]

/-- d+1 fails the test, so every deeper power fails too. -/
theorem failed_deeper {N P m d i : Nat} (h : m^(2^d)*2^P ≤ N^(2^d)) (le : d ≤ i) :
    m^(2^i)*2^P ≤ N^(2^i) := by
  let k := 2^(i-d)
  have pos : k > 0 := Nat.pow_pos (by decide)
  have grow := Nat.pow_le_pow_left h k
  rw [Nat.mul_pow, ← Nat.pow_mul m, ← Nat.pow_mul N] at grow
  have decomp : 2^d * k = 2^i := by
    unfold k
    rw [← Nat.pow_add, Nat.add_sub_of_le le]
  rw [decomp] at grow
  apply Nat.le_trans _ grow
  apply Nat.mul_le_mul_left
  simpa using (Nat.pow_le_pow_right (Nat.pow_pos (by decide) : 0 < (2:Nat)^P) pos)

/-- The additional jumps in price over the basic price one. -/
def extra (N P m : Nat) : Nat → Nat
  | 0 => 0
  | i+1 => 2 * extra N P m i + min m (cut N P (i+1))

def wallet (N P e m : Nat) := m + extra N P m e

theorem extra_mono {x y : Nat} (N P i : Nat) (h : x ≤ y) :
    extra N P x i ≤ extra N P y i := by
  induction i with
  | zero => exact Nat.le_refl _
  | succ i ih =>
    simp only [extra]
    omega

theorem charge {x N P d r e y : Nat}
    (size : x = y + 2^d * r) (cap : x ≤ N) (depth : d ≤ e)
    (fail : x^(2^(d+1))*2^P ≤ N^(2^(d+1))) :
    2^e * r + wallet N P e y ≤ wallet N P e x := by
  induction e with
  | zero =>
    have : d = 0 := by omega
    subst d
    simp only [wallet,extra]
    omega
  | succ i ih =>
    by_cases deep : d = i+1
    · subst d
      have := extra_mono N P (i+1) (show y ≤ x by omega)
      unfold wallet
      omega
    have h := ih (by omega)
    have below : x ≤ cut N P (i+1) :=
      le_greatest (p := fun u => u^(2^(i+1))*2^P ≤ N^(2^(i+1))) (failed_deeper fail (by omega)) cap
    unfold wallet at *
    simp only [extra, Nat.pow_succ 2 i, Nat.mul_right_comm (2^i) 2 r]
    omega

/-- A lane starts at x requests, pays c turns on complete batches, and can
leave z residual requests for singletons. The only depth assumption is that
a further doubling fails or ties at the exact integer feasibility test. -/
inductive Batches (N P e s : Nat) : (x c z : Nat) → Prop
  | stop (z : Nat) : Batches N P e s z 0 z
  | batch {x y c z d r : Nat}
      (size : x = y + 2^d*r) (depth : d ≤ e) (wide : d ≤ s) (long : s*s ≤ r)
      (fail : x^(2^(d+1))*2^P ≤ N^(2^(d+1)))
      (rest : Batches N P e s y c z) :
      Batches N P e s x (d+1+r+c) z

theorem amortize {N P e s x c z : Nat} (b : Batches N P e s x c z) (h : x ≤ N) :
    2^e * (s*s) * c + (s*s+s+1)*wallet N P e z ≤ (s*s+s+1)*wallet N P e x := by
  induction b with
  | stop => simp
  | @batch x y c z d r sz depth wide long fail _ ih =>
    have left := ih (by omega)
    have right := Nat.mul_le_mul_left (s*s+s+1) (charge sz h depth fail)
    have one : (s*s) * (d+1+r) ≤ (s*s+s+1) * r := by
      have v := Nat.mul_le_mul long (show d+1≤s+1 by omega)
      rw [Nat.mul_add, Nat.add_assoc (s*s) s 1, Nat.add_mul,Nat.mul_comm (s+1)]
      omega
    have step := Nat.mul_le_mul_left (2^e) one
    rw [Nat.mul_add (s*s+s+1), Nat.mul_left_comm (s*s+s+1) (2^e)] at right
    rw [Nat.mul_add, Nat.mul_assoc (2^e) (s*s) (d+1+r)]
    omega

/-- A common rational upper bound t/u above 2^(-P/2^i) bounds every
possible jump count at depth i, without roots or transcendentals. -/
theorem cut_upper {N P i t u : Nat} (root : u^(2^i) ≤ t^(2^i)*2^P) :
    u * cut N P i ≤ t * N := by
  have comp := Nat.mul_le_mul_right ((cut N P i)^(2^i)) root
  have goal := Nat.mul_le_mul_left (t^(2^i)) (cut_spec N P i)
  apply Nat.le_of_not_lt
  intro contrary
  have bad := Nat.pow_lt_pow_left contrary (Nat.ne_of_gt (Nat.pow_pos (by decide) : 0 < (2:Nat)^i))
  rw [Nat.mul_pow, Nat.mul_pow] at bad
  rw [Nat.mul_assoc, Nat.mul_comm (2^P)] at comp
  exact (Nat.not_lt_of_ge (Nat.le_trans comp goal)) bad

theorem smaller {P i t u : Nat} (root : u^(2^(i+1)) ≤ t^(2^(i+1))*2^P) :
    (u*u)^(2^i) ≤ (t*t)^(2^i)*2^P := by
  rw [Nat.pow_succ,Nat.mul_comm (2^i), Nat.pow_mul, Nat.pow_mul t] at root
  simpa only [Nat.pow_two] using root


/-- Geometric tail. Squaring a ratio at most one quarter makes twice
the next level's contribution at most half as large. -/
theorem tail {N P m i t u : Nat} (pos : 0 < u)
    (root : u^(2^i) ≤ t^(2^i)*2^P) (small : 4*t ≤ u) :
    u * extra N P m i ≤ 2 * (t * N) := by
  induction i generalizing t u with
  | zero => simp [extra]
  | succ i ih =>
    have small' : 4*(t*t) ≤ u*u := by
      rw [← Nat.mul_assoc]
      exact Nat.mul_le_mul small (by omega)
    have h := ih (Nat.mul_pos pos pos) (smaller root) small'
    have j := Nat.mul_le_mul_right (t*N) small
    have bound : 2 * (u * extra N P m i) ≤ t*N := by
      apply Nat.le_of_mul_le_mul_left _ pos
      rw [Nat.mul_left_comm u 2, ← Nat.mul_assoc u u]
      rw [Nat.mul_assoc 4, ← Nat.mul_assoc t t] at j
      omega
    have here : u * min m (cut N P (i+1)) ≤ t*N :=
      Nat.le_trans (Nat.mul_le_mul_left u (Nat.min_le_right _ _)) (cut_upper root)
    rw [extra, Nat.mul_add, Nat.mul_left_comm u 2]
    omega

/-- Round *up* at every step, including the infinite remainder. -/
def price : Nat → Nat → Nat → Nat
  | 0, t, u => (200000*t+u-1)/u
  | j+1, t, u => (100000*t+u-1)/u + 2*price j (t*t) (u*u)

theorem scaled {t u x N : Nat} (pos : 0 < u) (h : u*x ≤ t*N) :
    100000*x ≤ ((100000*t+u-1)/u)*N := by
  have a : 100000*t ≤ (100000*t+u-1)/u*u := by
    have h' := (Nat.div_lt_iff_lt_mul pos).mp
      (Nat.lt_succ_self ((100000*t+u-1)/u))
    rw [Nat.succ_mul ((100000*t+u-1)/u) u] at h'
    omega
  apply Nat.le_of_mul_le_mul_left _ pos
  rw [Nat.mul_left_comm u 100000, ← Nat.mul_assoc u ((100000*t+u-1)/u), Nat.mul_comm u ((100000*t+u-1)/u)]
  exact Nat.le_trans (Nat.mul_le_mul_left 100000 h) (by
      rw [← Nat.mul_assoc]; exact Nat.mul_le_mul_right N a)


theorem price_bound {N P m i r t u : Nat} (pos : 0 < u)
    (root : u^(2^i) ≤ t^(2^i)*2^P)
    (tiny : 4*t^(2^r) ≤ u^(2^r)) :
    100000 * extra N P m i ≤ price r t u * N := by
  induction r generalizing i t u with
  | zero =>
    simp only [Nat.pow_zero,Nat.pow_one] at tiny
    have b := tail (N := N) (m := m) pos root tiny
    rw [← Nat.mul_assoc] at b
    have h := scaled pos b
    rw [← Nat.mul_assoc 100000 2] at h
    exact h
  | succ r ih =>
    cases i with
    | zero => simp [extra]
    | succ i =>
      have h : 4*(t*t)^(2^r) ≤ (u*u)^(2^r) := by
        rw [Nat.pow_succ 2 r, Nat.mul_comm (2^r), Nat.pow_mul t, Nat.pow_mul u] at tiny
        simpa only [Nat.pow_two] using tiny
      have rem := ih (Nat.mul_pos pos pos) (smaller root) h
      have jump : u * min m (cut N P (i+1)) ≤ t*N :=
        Nat.le_trans (Nat.mul_le_mul_left u (Nat.min_le_right _ _)) (cut_upper root)
      have here := scaled pos jump
      rw [extra,price,Nat.mul_add,Nat.mul_left_comm 100000 2,Nat.add_mul,
        Nat.mul_assoc 2 (price r (t*t) (u*u))]
      omega

private def checkBin (q t : Nat) : Prop :=
  4*t^(2^4) ≤ 10000^(2^4) ∧
  10000^256 ≤ t^256 * 2^q ∧
  (q+1)*(50000+price 4 t 10000) ≤ 178900*256

private instance (q t : Nat) : Decidable (checkBin q t) := by
  unfold checkBin
  infer_instance

private def checkList (q : Nat) : List Nat → Bool
  | [] => true
  | t::ts => decide (checkBin q t) && checkList (q+1) ts

private theorem checked {q i : Nat} {ts : List Nat}
    (h : checkList q ts = true) (lo : q ≤ i) (hi : i < q + ts.length) :
    ∃ t, checkBin i t := by
  induction ts generalizing q with
  | nil => simp at hi; omega
  | cons t ts ih =>
    simp only [checkList,Bool.and_eq_true,decide_eq_true_eq] at h
    by_cases eq : q = i
    · exact ⟨t,eq ▸ h.1⟩
    simp only [List.length_cons] at hi
    exact ih h.2 (by omega) (by omega)


/-- Candidates for upper bounds on 10000 * 2^(-q/256), q in [256,512).
They may be generated by ceil(10000 * 2**(-q/256)). Only the exact
integer checks below are trusted. -/
private def witnesses : List Nat := [
  5000, 4987, 4973, 4960, 4947, 4933, 4920, 4907, 4893, 4880, 4867, 4854, 4841, 4828, 4815, 4801,
  4789, 4776, 4763, 4750, 4737, 4724, 4711, 4699, 4686, 4673, 4661, 4648, 4635, 4623, 4610, 4598,
  4586, 4573, 4561, 4548, 4536, 4524, 4512, 4499, 4487, 4475, 4463, 4451, 4439, 4427, 4415, 4403,
  4391, 4379, 4367, 4356, 4344, 4332, 4320, 4309, 4297, 4285, 4274, 4262, 4251, 4239, 4228, 4216,
  4205, 4194, 4182, 4171, 4160, 4148, 4137, 4126, 4115, 4104, 4093, 4082, 4071, 4060, 4049, 4038,
  4027, 4016, 4005, 3994, 3983, 3973, 3962, 3951, 3940, 3930, 3919, 3909, 3898, 3887, 3877, 3866,
  3856, 3846, 3835, 3825, 3814, 3804, 3794, 3784, 3773, 3763, 3753, 3743, 3733, 3723, 3713, 3703,
  3693, 3683, 3673, 3663, 3653, 3643, 3633, 3623, 3613, 3604, 3594, 3584, 3575, 3565, 3555, 3546,
  3536, 3526, 3517, 3507, 3498, 3488, 3479, 3470, 3460, 3451, 3442, 3432, 3423, 3414, 3405, 3395,
  3386, 3377, 3368, 3359, 3350, 3341, 3332, 3323, 3314, 3305, 3296, 3287, 3278, 3269, 3260, 3251,
  3243, 3234, 3225, 3216, 3208, 3199, 3190, 3182, 3173, 3165, 3156, 3147, 3139, 3130, 3122, 3114,
  3105, 3097, 3088, 3080, 3072, 3063, 3055, 3047, 3039, 3030, 3022, 3014, 3006, 2998, 2990, 2982,
  2974, 2965, 2957, 2949, 2941, 2934, 2926, 2918, 2910, 2902, 2894, 2886, 2878, 2871, 2863, 2855,
  2847, 2840, 2832, 2824, 2817, 2809, 2802, 2794, 2786, 2779, 2771, 2764, 2756, 2749, 2742, 2734,
  2727, 2719, 2712, 2705, 2697, 2690, 2683, 2676, 2668, 2661, 2654, 2647, 2640, 2632, 2625, 2618,
  2611, 2604, 2597, 2590, 2583, 2576, 2569, 2562, 2555, 2548, 2541, 2535, 2528, 2521, 2514, 2507]

set_option maxRecDepth 4096 in
set_option maxHeartbeats 4000000 in
private theorem grid : checkList 256 witnesses = true := by decide +kernel

private theorem binFound (q : Nat) (lo : 256 ≤ q) (hi : q < 512) :
    ∃ t, checkBin q t := by
  have ell : witnesses.length = 256 := by decide +kernel
  exact checked grid lo (by omega)

private theorem roots {u t q P e : Nat}
    (h : u^256 ≤ t^256 * 2^q) (low : q * 2^e ≤ 256 * P) :
    u^(2^e) ≤ t^(2^e) * 2^P := by
  have lift := Nat.pow_le_pow_left h (2^e)
  rw [Nat.mul_pow, ← Nat.pow_mul u, ← Nat.pow_mul t, ← Nat.pow_mul 2] at lift
  have cert := Nat.le_trans lift (Nat.mul_le_mul_left _
    (Nat.pow_le_pow_right (by decide : 0 < (2:Nat)) low))
  apply Nat.le_of_not_lt
  intro bad
  have v := Nat.pow_lt_pow_left bad (by decide : (256:Nat) ≠ 0)
  rw [Nat.mul_pow, ← Nat.pow_mul u, ← Nat.pow_mul t, ← Nat.pow_mul 2,
      Nat.mul_comm (2^e) 256, Nat.mul_comm P 256] at v
  exact (Nat.not_lt_of_ge cert) v

private theorem phase_bin {P e : Nat}
    (a : 2^e ≤ P) (b : P < 2^(e+1)) :
    ∃ t q : Nat, checkBin q t ∧
      10000^(2^e) ≤ t^(2^e) * 2^P ∧
      256 * P ≤ (q+1) * 2^e := by
  let q := (256 * P) / (2^e)
  have pos : 0 < (2:Nat)^e := Nat.pow_pos (by decide)
  have lo : 256 ≤ q := (Nat.le_div_iff_mul_le pos).mpr (Nat.mul_le_mul_left 256 a)
  have hi : q < 512 := by
    apply (Nat.div_lt_iff_lt_mul pos).mpr
    have bound := Nat.mul_lt_mul_of_pos_left b (by decide : (0:Nat) < 256)
    rw [Nat.pow_succ 2 e, Nat.mul_comm (2^e) 2, ← Nat.mul_assoc] at bound
    exact bound
  obtain ⟨t,h⟩ := binFound q lo hi
  have low : q * 2^e ≤ 256 * P := Nat.div_mul_le_self _ _
  exact ⟨t,q,h,roots h.2.1 low,
    Nat.le_of_lt ((Nat.div_lt_iff_lt_mul pos).mp (Nat.lt_succ_self q))⟩

/-- No real-valued estimate of the staircase integral is needed. -/
theorem wallet_bound {N P e x : Nat}
    (a : 2^e ≤ P) (b : P < 2^(e+1)) (minority : 2*x ≤ N) :
    1000 * P * wallet N P e x ≤ 1789 * 2^e * N := by
  obtain ⟨t,q,cert,root,up⟩ := phase_bin a b
  have tailcost := price_bound (N := N) (m := x) (by decide : 0 < 10000) root cert.1
  have w : 100000 * wallet N P e x ≤ (50000 + price 4 t 10000) * N := by
    unfold wallet
    rw [Nat.add_mul]
    omega
  apply Nat.le_of_mul_le_mul_left _ (by decide : (0:Nat) < 25600)
  calc
    25600 * (1000 * P * wallet N P e x)
        = 256 * P * (100000 * wallet N P e x) := by
          rw [← Nat.mul_assoc, ← Nat.mul_assoc, Nat.mul_left_comm (256 * P) 100000,
              ← Nat.mul_assoc 100000, ← Nat.mul_assoc 100000]
    _ ≤ ((q+1) * 2^e) * ((50000 + price 4 t 10000) * N) := Nat.mul_le_mul up w
    _ = (q+1) * (50000 + price 4 t 10000) * (2^e * N) := by ac_rfl
    _ ≤ 178900 * 256 * (2^e * N) := Nat.mul_le_mul_right _ cert.2.2
    _ = 25600 * (1789 * 2^e * N) := by
          rw [← Nat.mul_assoc 25600, ← Nat.mul_assoc 25600, ← Nat.mul_assoc]

def W (P s : Nat) := 1000 * P * (s*s)
def A (s : Nat) := 1789 * (s*s+s+1)

theorem batch_cost {N P e s x c z : Nat}
    (a : 2^e ≤ P) (b : P < 2^(e+1)) (minority : 2*x ≤ N)
    (seq : Batches N P e s x c z) : W P s * c ≤ A s * N := by
  have h := amortize seq (by omega)
  have h' := Nat.le_trans (Nat.le_add_right _ _) h
  have h'' := wallet_bound a b minority
  apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (by decide) : 0 < (2:Nat)^e)
  unfold W A
  calc
    _ = 1000 * P * (2^e * (s*s) * c) := by ac_rfl
    _ ≤ 1000 * P * ((s*s+s+1) * wallet N P e x) := Nat.mul_le_mul_left _ h'
    _ = (s*s+s+1) * (1000 * P * wallet N P e x) := by ac_rfl
    _ ≤ (s*s+s+1) * (1789 * 2^e * N) := Nat.mul_le_mul_left _ h''
    _ = _ := by ac_rfl

/-! ## Finite accounting for all lanes and all leaves -/

/-- Traverse f bit positions of N, starting with the highest. The output
pair records the total number of sites covered and the cost in turns. -/
def background : Nat → Nat → Nat × Nat
  | 0, _ => (0, 0)
  | j+1, N =>
    if 2^j ≤ N then
      let t := background j (N-2^j)
      (2^j + t.1, j+2+t.2)
    else background j N

theorem background_spec {j N : Nat} (cap : N < 2^j) :
    (background j N).1 = N ∧ (background j N).2 ≤ j*(j+1) := by
  induction j generalizing N with
  | zero => simp [background]; omega
  | succ j ih =>
    rw [Nat.pow_succ] at cap
    rw [background, Nat.succ_mul, Nat.mul_succ j (j+1)]
    split
    · have := ih (N := N-2^j) (by omega)
      simp only
      omega
    · have := ih (N := N) (by omega)
      omega

def ceilDiv (x y : Nat) := (x+y-1)/y

theorem margin_cost {N L m : Nat} (pos : 0 < L)
    (left : m ≤ 4 * ceilDiv N (L^4) + 2) :
    L^2 * m ≤ 4*N + 6*L^2 := by
  let k := ceilDiv N (L^4)
  have compare : L^2 ≤ L^4 := Nat.pow_le_pow_right pos (by decide)
  have cap : L^2 * k ≤ N + L^2 := by
    by_cases at0 : k = 0
    · simp [at0]
    have h : k * L^4 ≤ N+L^4-1 := Nat.div_mul_le_self _ _
    have h' := Nat.mul_le_mul_left (k-1) compare
    rw [Nat.sub_mul, Nat.sub_mul, Nat.one_mul, Nat.one_mul, Nat.mul_comm k (L^2)] at h'
    omega
  have v := Nat.mul_le_mul_left (L^2) left
  rw [Nat.mul_add,Nat.mul_left_comm (L^2) 4] at v
  unfold k at cap
  omega

/-- A successful lane account. The last site may be clipped, and only
minority sites in the margins need correction. The residual z is charged
exactly. The last condition excludes an early search failure. -/
inductive Lane (L P e s n : Nat) : (turns : Nat) → Prop
  | run {N m x c z : Nat} (size : N ≤ n) (clip : n ≤ N+1)
      (minority : 2*x ≤ N) (edge : m ≤ 4 * ceilDiv N (L^4) + 2)
      (batches : Batches N P e s x c z) (stop : L^2 * z ≤ N) :
      Lane L P e s n (c + z + m + (n-N) + (background (L+1) N).2)

def Q (L P s : Nat) := W P s * L^2
def R (L P s : Nat) := L^2 * A s + 5 * W P s
def D (L P s : Nat) := Q L P s * ((L+1)*(L+2)+7)

theorem lane_cost {n L P e s turns : Nat}
    (pos : 0 < L) (cap : n < 2^(L+1)) (a : 2^e ≤ P) (b : P < 2^(e+1))
    (lane : Lane L P e s n turns) :
    Q L P s * turns ≤ R L P s * n + D L P s := by
  cases lane with
  | @run N m x c z size clip minority edge batches stop =>
    have bc := Nat.mul_le_mul_left (L^2) (Nat.le_trans
      (batch_cost a b minority batches) (Nat.mul_le_mul_left (A s) size))
    have bg := (background_spec (Nat.lt_of_le_of_lt size cap)).2
    change (background (L+1) N).2 ≤ (L+1)*(L+2) at bg
    have mg := margin_cost pos edge
    have singles : L^2 * (z + m + (n-N) + (background (L+1) N).2)
          ≤ 5*n + L^2 * ((L+1)*(L+2)+7) := by
      have h : (n-N) + (background (L+1) N).2 ≤ (L+1)*(L+2)+1 := by omega
      have j := Nat.mul_le_mul_left (L^2) h
      rw [Nat.mul_add,Nat.mul_add] at j
      rw [Nat.mul_add, Nat.mul_add (L^2), Nat.mul_add (L^2), Nat.mul_add (L^2) _ 7]
      omega
    have sc := Nat.mul_le_mul_left (W P s) singles
    rw [Nat.mul_add (W P s), ←Nat.mul_assoc (W P s) (L^2),
      ←Nat.mul_assoc (W P s) (L^2), Nat.mul_left_comm (W P s) 5] at sc
    rw [← Nat.mul_assoc, Nat.mul_comm (L^2) (W P s), ← Nat.mul_assoc] at bc
    unfold R D Q
    simp only [Nat.add_mul,Nat.mul_add,Nat.mul_assoc] at sc bc ⊢
    omega

/-- Recursion at m leaves the 0 and 1 mod 3 subproblems. The two
nonrecursive lane sizes count 2 and 5 mod 6 in the interval [1,m]. -/
inductive Plan (L P e s : Nat) : (b n turns : Nat) → Prop
  | done (n : Nat) : Plan L P e s 0 n n
  | step {b n a c j k : Nat}
      (two : Lane L P e s ((n+4)/6) a) (five : Lane L P e s ((n+1)/6) c)
      (zero : Plan L P e s b (n/3) j) (one : Plan L P e s b ((n+2)/3) k) :
      Plan L P e s (b+1) n (a+c+j+k)

def leaves : Nat → Nat → Nat
  | 0, n => n
  | b+1, n => leaves b (n/3) + leaves b ((n+2)/3)

theorem leaves_bound (b n : Nat) :
    3^b * leaves b n + 2^b ≤ 2^b * n + 3^b * 2^b := by
  induction b generalizing n with
  | zero => simp [leaves]
  | succ b ih =>
    have h := ih (n/3)
    have j := ih ((n+2)/3)
    have round := Nat.mul_le_mul_left (2^b) (show 3*(n/3 + (n+2)/3) ≤ 2*n+2 by omega)
    rw [Nat.mul_left_comm (2^b) 3, Nat.mul_add (2^b), Nat.mul_add (2^b),
      Nat.mul_left_comm (2^b) 2] at round
    rw [leaves, Nat.pow_succ 3 b, Nat.pow_succ 2 b,
        (show 3^b * 3 * (2^b * 2) = 3^b * 2^b * 3 * 2 by ac_rfl),
        Nat.mul_right_comm (3^b) 3, Nat.mul_right_comm (2^b) 2,
        Nat.mul_add (3^b)]
    omega

theorem leaves_stop {L b : Nat} (n : Nat) (stop : L^2 * 2^b ≤ 3^b) :
    L^2 * leaves b n ≤ n + L^2 * 2^b := by
  have h := Nat.mul_le_mul_left (L^2) (leaves_bound b n)
  rw [Nat.mul_add,Nat.mul_add,Nat.mul_left_comm (L^2) (3^b),
    Nat.mul_left_comm (L^2) (3^b), ← Nat.mul_assoc (L^2) (2^b)] at h
  have j := Nat.mul_le_mul_right n stop
  apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (by decide) : 0 < (3:Nat)^b)
  rw [Nat.mul_add]
  omega

theorem tree_cost {n L P e s turns b : Nat}
    (pos : 0 < L) (cap : n < 2^(L+1)) (a : 2^e ≤ P) (h : P < 2^(e+1))
    (plan : Plan L P e s b n turns) :
    Q L P s * turns + 2 * D L P s ≤
      R L P s * n + 2^b * (2 * D L P s) + Q L P s * leaves b n := by
  induction plan with
  | done => simp [leaves]; omega
  | @step b n a' c j k two five zero one ih ij =>
    have l2 := lane_cost pos (by omega) a h two
    have l5 := lane_cost pos (by omega) a h five
    have z := ih (by omega)
    have o := ij (by omega)
    have parts := congrArg (fun x => R L P s * x)
      (show (n+4)/6 + (n+1)/6 + n/3 + (n+2)/3 = n by omega)
    simp only [Nat.mul_add] at parts
    rw [Nat.pow_succ, Nat.mul_right_comm (2^b) 2, leaves]
    simp only [Nat.mul_add]
    omega

/-- Conditional finite global theorem. The hypotheses simply bound
the input size, bracket P, set the recursion depth and supply successful
lane data. This includes all leaf, clipping, margin and background costs.
It does not assume that every target has such a plan. -/
theorem global_cost {n L P e s turns b : Nat}
    (pos : 0 < L) (cap : n < 2^(L+1)) (a : 2^e ≤ P) (h : P < 2^(e+1))
    (stop : L^2 * 2^b ≤ 3^b) (plan : Plan L P e s b n turns) :
    Q L P s * turns ≤
      (L^2 * A s + 6 * W P s) * n +
      2^b * Q L P s * (2*((L+1)*(L+2)+7)+1) := by
  have cost := tree_cost pos cap a h plan
  have rem := Nat.mul_le_mul_left (W P s) (leaves_stop n stop)
  rw [Nat.mul_add, ← Nat.mul_assoc, ← Nat.mul_assoc] at rem
  change Q L P s * leaves b n ≤ W P s * n + Q L P s * 2^b at rem
  rw [Nat.mul_comm (Q L P s) (2^b)] at rem
  unfold R D at cost
  rw [Nat.add_mul (L^2*A s), Nat.mul_assoc 5, Nat.mul_left_comm (2^b) 2,
    ←Nat.mul_assoc (2^b)] at cost
  rw [Nat.add_mul, Nat.mul_assoc 6, Nat.mul_add (2^b * Q L P s),
    Nat.mul_left_comm (2^b * Q L P s) 2]
  omega

/-! ## A finite version of the asymptotic bound -/

/-- At the first stopping depth the leaf count is polynomial in L.
The estimate uses (3/2)^2 ≥ 2. -/
theorem level_size {L b : Nat} (pos : 0 < L)
    (first : ∀ j < b, 3^j < L^2 * 2^j) : 2^b ≤ 2 * L^4 := by
  cases b with
  | zero =>
    have := Nat.pow_pos (n := 4) pos
    simp only [Nat.pow_zero]
    omega
  | succ j =>
    have h := Nat.pow_le_pow_left (Nat.le_of_lt (first j (by omega))) 2
    rw [Nat.mul_pow, ← Nat.pow_mul L, Nat.pow_right_comm 3, Nat.pow_right_comm 2] at h
    have grow : 2^j * (2^2)^j ≤ (3^2)^j := by
      rw [← Nat.mul_pow]
      exact Nat.pow_le_pow_left (by decide) j
    have bound := Nat.le_of_mul_le_mul_right (Nat.le_trans grow h)
      (Nat.pow_pos (by decide) : 0 < ((2:Nat)^2)^j)
    rw [Nat.pow_succ 2 j, Nat.mul_comm 2]
    exact Nat.mul_le_mul_right 2 bound

theorem polynomial {L : Nat} (large : 100 ≤ L) : 32 * L^8 ≤ 2^L := by
  induction L with
  | zero => omega
  | succ L before =>
    by_cases h : 100 ≤ L
    case neg =>
      have eq : L = 99 := by omega
      subst L
      decide +kernel
    have ih := before h
    have small := Nat.pow_le_pow_left (show 64*(L+1) ≤ 65*L by omega) 8
    rw [Nat.mul_pow,Nat.mul_pow] at small
    have near : 64^8 * (L+1)^8 ≤ 64^8 * (L^8 * 2) := by
      apply Nat.le_trans small
      rw [Nat.mul_comm (L^8) 2, ←Nat.mul_assoc]
      exact Nat.mul_le_mul_right _ (by decide)
    have twice := Nat.le_of_mul_le_mul_left near (by decide : (0:Nat) < 64^8)
    rw [Nat.pow_succ 2 L]
    exact Nat.le_trans (Nat.mul_le_mul_left 32 twice)
      (by rw [←Nat.mul_assoc]; exact Nat.mul_le_mul_right 2 ih)

theorem affine_cost {n L b k : Nat} (large : 100 ≤ L) (lo : 2^L ≤ n)
    (first : ∀ j < b, 3^j < L^2 * 2^j) (kl : k ≤ L) :
    k * L * 2^b * (2*((L+1)*(L+2)+7)+1) ≤ n := by
  have h := level_size (by omega : 0 < L) first
  have prod := Nat.mul_le_mul (by omega : L+1 ≤ 2*L) (by omega : L+2 ≤ 2*L)
  rw [Nat.mul_mul_mul_comm 2 L 2 L, ← Nat.pow_two L] at prod
  have square := Nat.pow_le_pow_left large 2
  have d : 2*((L+1)*(L+2)+7)+1 ≤ 16*L^2 := by omega
  apply Nat.le_trans (Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul_right L kl) h) d)
  apply Nat.le_trans _ (Nat.le_trans (polynomial large) lo)
  rw [(by decide : (8:Nat) = 2+4+2), Nat.pow_add, Nat.pow_add,
    ← Nat.pow_two L, (by decide : (32:Nat) = 2*16)]
  exact Nat.le_of_eq (by ac_rfl)

theorem ratio {k L P s : Nat} (base : 2 ≤ k) (ks : k ≤ s) (choose : P = L-L/k) :
    k*L*(s*s+s+1) ≤ (k+6)*(P*(s*s)) := by
  have gap := Nat.div_mul_le_self L k
  rw [Nat.mul_comm] at gap
  have first : k * L ≤ (k+2) * P := by
    have half := Nat.mul_le_mul_right (L/k) base
    have le : L/k ≤ L := by omega
    rw [Nat.add_mul, choose, Nat.mul_sub, Nat.mul_sub]
    omega
  have second : k * (s*s+s+1) ≤ (k+2) * (s*s) := by
    have u := Nat.mul_le_mul_right s ks
    have v := Nat.mul_le_mul (by omega : 1 ≤ s) ks
    rw [Nat.one_mul] at v
    rw [Nat.mul_add, Nat.mul_add, Nat.add_mul]
    omega
  have sq : (k+2) * (k+2) ≤ k * (k+6) := by
    rw [Nat.add_mul, Nat.mul_add, Nat.mul_add, Nat.mul_add]
    omega
  apply Nat.le_of_mul_le_mul_left _ (show 0 < k by omega)
  calc
    _ = k * L * (k * (s*s+s+1)) := by ac_rfl
    _ ≤ (k+2) * P * ((k+2) * (s*s)) := Nat.mul_le_mul first second
    _ = (k+2) * (k+2) * (P * (s*s)) := by ac_rfl
    _ ≤ k * (k+6) * (P * (s*s)) := Nat.mul_le_mul_right _ sq
    _ = _ := by ac_rfl

private theorem main_term {k L P s n : Nat} (base : 2 ≤ k) (ks : k ≤ s)
    (choose : P = L-L/k) :
    1000 * k * L * (L^2 * A s * n) ≤ (1789*(k+6)) * (Q L P s * n) := by
  unfold A Q W
  calc
    _ = (1000*1789*L^2*n) * (k*L*(s*s+s+1)) := by ac_rfl
    _ ≤ (1000*1789*L^2*n) * ((k+6)*(P*(s*s))) :=
      Nat.mul_le_mul_left _ (ratio base ks choose)
    _ = _ := by ac_rfl

private theorem single_term {k L P s n : Nat} (kl : k ≤ L) :
    1000 * k * L * (6 * W P s * n) ≤ 6000 * (Q L P s * n) := by
  unfold Q
  calc
    _ = (1000 * 6 * W P s * n) * (k*L) := by ac_rfl
    _ ≤ (1000 * 6 * W P s * n) * (L*L) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul_right L kl)
    _ = _ := by rw [Nat.pow_two, (by decide : (6000:Nat) = 1000 * 6)]; ac_rfl

private theorem node_term {k L P s b n : Nat} (large : 100 ≤ L) (lo : 2^L ≤ n)
    (first : ∀ j < b, 3^j < L^2 * 2^j) (kl : k ≤ L) :
    1000 * k * L * (2^b * Q L P s * (2*((L+1)*(L+2)+7)+1)) ≤
      1000 * (Q L P s * n) := by
  have h := Nat.mul_le_mul_left (1000*Q L P s) (affine_cost large lo first kl)
  rw [Nat.mul_assoc 1000 (Q L P s) n] at h
  exact Nat.le_trans (Nat.le_of_eq (by ac_rfl)) h

/-- The manuscript takes L=floor(log₂ n), s=floor(log₂ L)+1,
k=floor(sqrt(s)), P=L-L/k, e=floor(log₂ P), and the first b meeting
stop. For these choices k diverges. The finite statement gives the
coefficient 1.789 + 17.734/k whenever a successful plan is supplied. -/
theorem coefficient {n L P e s k turns b : Nat}
    (large : 100 ≤ L) (lo : 2^L ≤ n) (cap : n < 2^(L+1))
    (log : 2^(s-1) ≤ L) (base : 2 ≤ k) (sq : k^2 ≤ s) (choose : P = L-L/k)
    (a : 2^e ≤ P) (h : P < 2^(e+1))
    (first : ∀ j < b, 3^j < L^2 * 2^j) (stop : L^2 * 2^b ≤ 3^b)
    (plan : Plan L P e s b n turns) :
    1000 * k * L * turns ≤ (1789*k + 17734) * n := by
  have ks : k ≤ s := Nat.le_trans
    (by simpa using Nat.pow_le_pow_right (by omega : 0 < k) (by decide : 1 ≤ 2)) sq
  have kl : k ≤ L := by
    have t : s-1 < 2^(s-1) := Nat.lt_two_pow_self
    omega
  have pos : 0 < Q L P s := by
    have p := Nat.lt_of_lt_of_le (Nat.pow_pos (by decide) : 0 < (2:Nat)^e) a
    exact Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (by decide) p)
      (Nat.mul_pos (by omega) (by omega))) (Nat.pow_pos (by omega))
  apply Nat.le_of_mul_le_mul_left _ pos
  have g := global_cost (by omega) cap a h stop plan
  rw [Nat.add_mul (L^2 * A s)] at g
  have total := Nat.mul_le_mul_left (1000*k*L) g
  rw [Nat.mul_add, Nat.mul_add (1000*k*L)] at total
  have one := main_term (n := n) base ks choose
  have two := single_term (P := P) (s := s) (n := n) kl
  have three := node_term (P := P) (s := s) large lo first kl
  rw [Nat.mul_left_comm (Q L P s) (1000*k*L),
      Nat.mul_left_comm (Q L P s) (1789*k+17734), Nat.add_mul]
  rw [Nat.mul_add, Nat.add_mul] at one
  omega

end AllCost

#print axioms AllCost.coefficient
#print axioms AllCost.global_cost
#print axioms AllCost.amortize
