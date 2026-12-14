import Std

/-!
Study 018. A multiplicative proof of the mass bound in sections 3–4
of all-words.tex at 345f0e3. All arithmetic is over natural numbers.

M is the current interval width, m the surviving count and r the
number of pairings still required. T is a floor on the surviving count.
The ratio good/bad discounts each squaring for loss and rounding.
The budget is M · ((good/bad) · m/M)^(2^r) ≥ T · C^r, cross multiplied.
-/

namespace Crease.Referee.Mass

def Budget (C good bad T r M m : Nat) : Prop :=
  T * C^r * (bad*M)^(2^r) ≤ M * (good*m)^(2^r)

variable {C good bad T r M m V u p : Nat}

private theorem cmp_mass (x y M V p : Nat)
    (h : x^2 * V ≤ y^2 * M) (hp : 0 < p) (hv : V ≤ M) (hV : 0 < V) :
    M * ((x*V)^2)^p ≤ V * ((y*M)^2)^p := by
  have base : M * (x*V)^2 ≤ V * (y*M)^2 := by
    calc
      _ = x^2 * V * (V*M) := by simp only [Nat.mul_pow, Nat.pow_two]; ac_rfl
      _ ≤ y^2 * M * (V*M) := Nat.mul_le_mul_right _ h
      _ = _ := by simp only [Nat.mul_pow, Nat.pow_two]; ac_rfl
  have d : (x*V)^2 ≤ (y*M)^2 := by
    apply Nat.le_of_mul_le_mul_left _ hV
    exact Nat.le_trans (Nat.mul_le_mul_right _ hv) base
  obtain ⟨q, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hp)
  rw [Nat.pow_succ' (m:=(x*V)^2), Nat.pow_succ' (m:=(y*M)^2),
      ← Nat.mul_assoc, ← Nat.mul_assoc]
  exact Nat.mul_le_mul base (Nat.pow_le_pow_left d q)

theorem concentrate (hV : 0 < V) (hv : V ≤ M) (b : 0 < bad)
    (rate : m^2 * V ≤ u^2 * M)
    (old : Budget C good bad T (r+1) M m) :
    Budget C good bad T (r+1) V u := by
  unfold Budget at *
  rw [Nat.pow_succ' (m:=2), Nat.pow_mul, Nat.pow_mul] at old ⊢
  have step := cmp_mass m u M V (2^r) rate (Nat.two_pow_pos r) hv hV
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=2*(2^r)) (Nat.mul_pos b (Nat.lt_of_lt_of_le hV hv)))
  calc
    _ = T * C^(r+1) * ((bad*M)^2)^(2^r) * (bad*V)^(2*(2^r)) := by
      simp only [Nat.pow_mul]; ac_rfl
    _ ≤ M * ((good*m)^2)^(2^r) * (bad*V)^(2*(2^r)) :=
        Nat.mul_le_mul_right _ old
    _ = M * ((m*V)^2)^(2^r) * (good*bad)^(2*(2^r)) := by
      simp only [Nat.pow_mul, Nat.mul_pow]; ac_rfl
    _ ≤ V * ((u*M)^2)^(2^r) * (good*bad)^(2*(2^r)) :=
        Nat.mul_le_mul_right _ step
    _ = _ := by simp only [Nat.pow_mul, Nat.mul_pow]; ac_rfl

theorem pair (b : 0 < bad) (c : 0 < C) (hM : 0 < M)
    (count : good * m^2 ≤ bad * u * M * C)
    (rate : good * m^2 * V ≤ bad * u * M^2)
    (old : Budget C good bad T (r+1) M m) :
    Budget C good bad T r V u := by
  have first : M * (good*m^2*V) ≤ V*C * (bad*u*M^2) := by
    calc
      _ = good*m^2*(M*V) := by ac_rfl
      _ ≤ bad*u*M*C*(M*V) := Nat.mul_le_mul_right _ count
      _ = _ := by rw [Nat.pow_two]; ac_rfl
  have weighted : M * (good*m^2*V)^(2^r) ≤ V*C * (bad*u*M^2)^(2^r) := by
    obtain ⟨k, hk⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt (Nat.two_pow_pos r))
    rw [hk, Nat.pow_succ' (m:=good*m^2*V), Nat.pow_succ' (m:=bad*u*M^2),
        ← Nat.mul_assoc M (good*m^2*V), ← Nat.mul_assoc (V*C) (bad*u*M^2)]
    exact Nat.mul_le_mul first (Nat.pow_le_pow_left rate k)
  unfold Budget at *
  rw [Nat.pow_succ' (m:=2), Nat.pow_mul, Nat.pow_mul] at old
  apply Nat.le_of_mul_le_mul_right _
    (Nat.mul_pos (Nat.pow_pos (n:=2^r) (Nat.mul_pos b (Nat.pow_pos (n:=2) hM))) c)
  calc
    _ = T * C^(r+1) * ((bad*M)^2)^(2^r) * V^(2^r) := by
      rw [Nat.pow_succ C]; simp only [Nat.mul_pow, Nat.pow_two]; ac_rfl
    _ ≤ M * ((good*m)^2)^(2^r) * V^(2^r) := Nat.mul_le_mul_right _ old
    _ = M * (good*m^2*V)^(2^r) * good^(2^r) := by
      simp only [Nat.mul_pow, Nat.pow_two]; ac_rfl
    _ ≤ V*C * (bad*u*M^2)^(2^r) * good^(2^r) :=
      Nat.mul_le_mul_right _ weighted
    _ = _ := by simp only [Nat.mul_pow]; ac_rfl

theorem floor (b : 0 < bad) (c : 0 < C) (hM : 0 < M)
    (gb : good ≤ bad) (valid : m ≤ M) (bal : Budget C good bad T r M m) :
    T ≤ m := by
  unfold Budget at bal
  have le : good*m ≤ bad*M := Nat.mul_le_mul gb valid
  have adj : T ≤ T * C^r := Nat.le_mul_of_pos_right _ (Nat.pow_pos c)
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=2^r) (Nat.mul_pos b hM))
  have mid : T * (bad*M)^(2^r) ≤ M * (good*m)^(2^r) :=
    Nat.le_trans (Nat.mul_le_mul_right _ adj) bal
  obtain ⟨q, hq⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt (Nat.two_pow_pos r))
  rw [hq, Nat.pow_succ (good*m)] at mid
  calc
    _ = T * (bad*M)^q.succ := by rw [hq]
    _ ≤ _ := mid
    _ ≤ M * ((bad*M)^q * (bad*m)) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul (Nat.pow_le_pow_left le _) (Nat.mul_le_mul_right m gb))
    _ = _ := by rw [hq, Nat.pow_succ (bad*M)]; ac_rfl

/- The two alternatives take only those input inequalities that come
from the heaviest cell and the signed-difference averaging argument.
The choice of cell, matching shift and actual endpoints is external. -/
def Action (s C r m M q u V : Nat) : Prop :=
  (q = r+1 ∧ m ≤ u*(19*s)) ∨
  (q = r ∧ ∃ v, m ≤ v*C ∧ v*(s-1)*m ≤ s*(M+V)*u)

structure Step (s C r M m q V u : Nat) : Prop where
  active : r > 0
  lower : M ≤ V*C
  upper : V*C ≤ M+C
  valid : u ≤ V
  action : Action s C (r-1) m M q u V

def gain (s : Nat) : Nat := s*(s-1)
def loss (s : Nat) : Nat := (s+1)^2

variable {s q : Nat}

private theorem rate_pair (w1 : V*C*s ≤ M*(s+1)) (w2 : V*s ≤ M)
    (rule : ∃ v, m ≤ v*C ∧ v*(s-1)*m ≤ s*(M+V)*u) :
    gain s * m^2 * V ≤ loss s * u * M^2 := by
  obtain ⟨v,hv,h⟩ := rule
  have hw : s*(M+V) ≤ M*(s+1) := by
    rw [Nat.mul_comm s, Nat.add_mul, Nat.mul_add M s 1, Nat.mul_one]; omega
  calc
    _ = s*(s-1)*m*m*V := by unfold gain; rw [Nat.pow_two]; ac_rfl
    _ ≤ s*(s-1)*m*(v*C)*V := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ hv)
    _ = V*C*s * (v*(s-1)*m) := by ac_rfl
    _ ≤ M*(s+1) * (M*(s+1)*u) :=
      Nat.mul_le_mul w1 (Nat.le_trans h (Nat.mul_le_mul_right _ hw))
    _ = _ := by unfold loss; simp only [Nat.pow_two]; ac_rfl

private theorem rate_conc (width : V * (19*s)^2 ≤ M) (cut : m ≤ u*(19*s)) :
    m^2 * V ≤ u^2 * M := by
  calc
    _ ≤ (u*(19*s))^2 * V := Nat.mul_le_mul_right _ (Nat.pow_le_pow_left cut _)
    _ = u^2 * (V * (19*s)^2) := by rw [Nat.mul_pow]; ac_rfl
    _ ≤ _ := Nat.mul_le_mul_left _ width

structure Bounds (s C T : Nat) : Prop where
  large : 2 ≤ s
  wide : 2 * (19*s)^2 ≤ C
  guard : s*C ≤ T

theorem Bounds.params (a : Bounds s C T) :
    0 < C ∧ 2*s ≤ C ∧ 0 < loss s ∧ gain s ≤ loss s := by
  have w := a.wide
  have h := a.large
  have k := Nat.pow_le_pow_right (n:=19*s) (by omega) (i:=1) (j:=2) (by decide)
  rw [Nat.pow_one] at k
  unfold gain loss
  exact ⟨by omega, by omega, Nat.pow_pos (by omega),
    by rw [Nat.pow_two]; exact Nat.mul_le_mul (by omega) (by omega)⟩

def Safe (s C T r M m : Nat) : Prop :=
  0 < M ∧ m ≤ M ∧ Budget C (gain s) (loss s) T r M m

theorem Safe.floor (a : Bounds s C T) (h : Safe s C T r M m) :
    T ≤ m := by
  obtain ⟨c,_,b,gb⟩ := a.params
  exact Crease.Referee.Mass.floor b c h.1 gb h.2.1 h.2.2

theorem advance (a : Bounds s C T) (h : Safe s C T r M m)
    (step : Step s C r M m q V u) :
    V < M ∧ Safe s C T q V u := by
  obtain ⟨c,sc,b,_⟩ := a.params
  have hm := Safe.floor a h
  have hM := h.1
  have g := a.guard
  have valid := h.2.1
  have s2 := a.large
  have hC := Nat.le_mul_of_pos_left C (show 0 < s by omega)
  have vs : 0 < V := by
    apply Nat.pos_of_ne_zero
    intro hv
    have lo := step.lower
    rw [hv, Nat.zero_mul] at lo
    omega
  have upper := step.upper
  have w1 : V*C*s ≤ M*(s+1) := by
    have hw := Nat.mul_le_mul_right s upper
    rw [Nat.add_mul, Nat.mul_comm C s] at hw
    rw [Nat.mul_add, Nat.mul_one]
    omega
  have w2 : V*s ≤ M := by
    have hw := Nat.mul_le_mul_left V sc
    rw [← Nat.mul_assoc, Nat.mul_comm V 2, Nat.mul_assoc] at hw
    omega
  have w3 : V*(19*s)^2 ≤ M := by
    have hw := Nat.mul_le_mul_left V a.wide
    rw [← Nat.mul_assoc, Nat.mul_comm V 2, Nat.mul_assoc] at hw
    omega
  have smaller : V < M := by
    have hw := Nat.mul_le_mul_left V s2
    omega
  refine ⟨smaller, vs, step.valid, ?_⟩
  have active := step.active
  cases r with
  | zero => omega
  | succ j =>
    rcases step.action with ⟨eq,small⟩ | ⟨eq,far⟩
    · subst q
      exact concentrate vs (Nat.le_of_lt smaller) b (rate_conc w3 small) h.2.2
    · subst q
      have rate := rate_pair w1 w2 far
      have count : gain s * m^2 ≤ loss s * u * M * C := by
        apply Nat.le_of_mul_le_mul_right _ hM
        calc
          _ ≤ gain s * m^2 * (V*C) := Nat.mul_le_mul_left _ step.lower
          _ = gain s * m^2 * V * C := by ac_rfl
          _ ≤ loss s * u * M^2 * C := Nat.mul_le_mul_right _ rate
          _ = _ := by rw [Nat.pow_two]; ac_rfl
      exact pair b c hM count rate h.2.2

/-- The first inequality is the manuscript's exact depth choice. The
second is an explicit floor test independent of minority locations. -/
theorem start {P : Nat}
    (depth : M^(2^r) ≤ 2^P * m^(2^r))
    (reserve : T * C^r * 2^P * bad^(2^r) ≤ M * good^(2^r)) :
    Budget C good bad T r M m := by
  unfold Budget
  rw [Nat.mul_pow, Nat.mul_pow]
  calc
    _ ≤ T * C^r * (bad^(2^r) * (2^P * m^(2^r))) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ depth)
    _ = T * C^r * 2^P * bad^(2^r) * m^(2^r) := by ac_rfl
    _ ≤ M * good^(2^r) * m^(2^r) := Nat.mul_le_mul_right _ reserve
    _ = _ := by ac_rfl

abbrev Relation := Nat → Nat → Nat → Nat → Nat → Nat → Prop

/-- A finite prefix. Each call records the remaining depth, width and
count before and after a single operation. -/
inductive Path (R : Relation) (r M m : Nat) : Nat → Nat → Nat → Prop
  | start : Path R r M m r M m
  | more {j W v q V u} :
      Path R r M m j W v → R j W v q V u → Path R r M m q V u

/-- All inputs stay above the guard, without assuming that future
operations will satisfy the estimates below the guard. -/
theorem no_drop (a : Bounds s C T) (h : Safe s C T r M m)
    (path : Path (Step s C) r M m q V u) :
    Safe s C T q V u ∧ T ≤ u := by
  have bound : Safe s C T q V u := by
    induction path with
    | start => exact h
    | more _ step ih => exact (advance a ih step).2
  exact ⟨bound, Safe.floor a bound⟩

/-- Conditional completion. A local existence proof is needed only
at counts at least T. Width strictly decreases even on concentration. -/
theorem finish (a : Bounds s C T) (h : Safe s C T r M m)
    (localStep : ∀ j W v, 0 < j → T ≤ v → v ≤ W →
      ∃ k U w, Step s C j W v k U w) :
    ∃ U w, Path (Step s C) r M m 0 U w ∧ T ≤ w := by
  suffices more : ∀ W j v, Path (Step s C) r M m j W v →
      ∃ U w, Path (Step s C) r M m 0 U w ∧ T ≤ w from
    more M r m .start
  intro W
  induction W using Nat.strongRecOn with
  | ind W ih =>
    intro j v prev
    obtain ⟨safe,low⟩ := no_drop a h prev
    by_cases hz : j = 0
    · subst j
      exact ⟨W,v,prev,low⟩
    obtain ⟨k,U,w,step⟩ := localStep j W v (by omega) low safe.2.1
    exact ih U (advance a safe step).1 k w (.more prev step)

/-- A pair-only alternative with variable successor width. A single
local count estimate and a single local density estimate suffice.
The transition may assume its input count reaches T. -/
structure Variable (C good bad T r M m q V u : Nat) : Prop where
  depth : r = q+1
  positive : 0 < V
  valid : u ≤ V
  count : T ≤ m → good * m^2 ≤ bad * u * M * C
  rate : T ≤ m → good * m^2 * V ≤ bad * u * M^2

def Solvent (C good bad T r M m : Nat) : Prop :=
  0 < M ∧ m ≤ M ∧ Budget C good bad T r M m

theorem variable_no_drop (b : 0 < bad) (c : 0 < C) (gb : good ≤ bad)
    (h : Solvent C good bad T r M m)
    (path : Path (Variable C good bad T) r M m q V u) :
    Solvent C good bad T q V u ∧ T ≤ u := by
  induction path with
  | start => exact ⟨h, floor b c h.1 gb h.2.1 h.2.2⟩
  | more _ step ih =>
    have bal := ih.1.2.2
    rw [step.depth] at bal
    have next := pair b c ih.1.1 (step.count ih.2) (step.rate ih.2) bal
    exact ⟨⟨step.positive, step.valid, next⟩,
      floor b c step.positive gb step.valid next⟩

/-- Moving-window variant. At least k bases selected near each other,
excluding 17k partners in the forbidden band, and at most M+V
differences. The combinatorial selection itself is external. -/
structure Window (C M m k V u : Nat) : Prop where
  large : 64 ≤ C
  low : m ≤ k*C
  high : k*C ≤ 2*m
  width : V*C^2 ≤ M*(C+1)
  pigeon : k*(m-17*k) ≤ u*(M+V)

private theorem move_slack {x y z : Nat}
    (small : y ≤ C) (slack : y+x = z) :
    y*(C+x) ≤ z*C := by
  rw [← slack, Nat.mul_add, Nat.add_mul y x C]
  rw [Nat.mul_comm x C]
  exact Nat.add_le_add_left (Nat.mul_le_mul_right x small) _

private theorem discard {k : Nat} (a : Window C M m k V u) :
    (C-34)*m^2 ≤ u*(M+V)*C^2 := by
  have budget : (C-34)*m ≤ (m-17*k)*C := by
    rw [Nat.sub_mul, Nat.sub_mul, Nat.mul_comm C m, Nat.mul_assoc 17 k C]
    have h := a.high
    omega
  calc
    _ = (C-34)*m * m := by rw [Nat.pow_two]; ac_rfl
    _ ≤ (m-17*k)*C * (k*C) := Nat.mul_le_mul budget a.low
    _ = k*(m-17*k)*C^2 := by rw [Nat.pow_two]; ac_rfl
    _ ≤ _ := Nat.mul_le_mul_right _ a.pigeon

theorem window_count {k : Nat} (a : Window C M m k V u) (hM : 0 < M) :
    (C-36) * m^2 ≤ C * u * M * C := by
  have h := a.large
  have c : 0 < C := by omega
  have v : V*C ≤ 2*M := by
    apply Nat.le_of_mul_le_mul_right _ c
    calc
      _ = V*C^2 := by rw [Nat.pow_two]; ac_rfl
      _ ≤ _ := a.width
      _ ≤ M*(2*C) := Nat.mul_le_mul_left _ (by omega)
      _ = _ := by ac_rfl
  have loosen : (C-36)*(M+V) ≤ (C-34)*M := by
    apply Nat.le_of_mul_le_mul_right _ c
    have clip : (M+V)*C ≤ M*(C+2) := by
      rw [Nat.add_mul, Nat.mul_add, Nat.mul_comm M 2]; omega
    calc
      _ = (C-36)*((M+V)*C) := by ac_rfl
      _ ≤ (C-36)*(M*(C+2)) := Nat.mul_le_mul_left _ clip
      _ = (C-36)*(C+2)*M := by ac_rfl
      _ ≤ (C-34)*C*M := Nat.mul_le_mul_right _
        (move_slack (C:=C) (by omega) (by omega))
      _ = _ := by ac_rfl
  apply Nat.le_of_mul_le_mul_right _ (show 0 < M+V by omega)
  calc
    _ = (C-36)*(M+V)*m^2 := by ac_rfl
    _ ≤ (C-34)*M*m^2 := Nat.mul_le_mul_right _ loosen
    _ = (C-34)*m^2*M := by ac_rfl
    _ ≤ u*(M+V)*C^2*M := Nat.mul_le_mul_right _ (discard a)
    _ = _ := by rw [Nat.pow_two]; ac_rfl

theorem window_rate {k : Nat} (a : Window C M m k V u) (hM : 0 < M) :
    (C-37)*m^2*V ≤ C*u*M^2 := by
  have h := a.large
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=2) (show 0 < C by omega))
  calc
    _ = (C-37)*m^2*(V*C^2) := by ac_rfl
    _ ≤ (C-37)*m^2*(M*(C+1)) := Nat.mul_le_mul_left _ a.width
    _ = (C-37)*(C+1)*(m^2*M) := by ac_rfl
    _ ≤ (C-36)*C*(m^2*M) := Nat.mul_le_mul_right _
      (move_slack (C:=C) (by omega) (by omega))
    _ = (C-36)*m^2*(C*M) := by ac_rfl
    _ ≤ C*u*M*C*(C*M) := Nat.mul_le_mul_right _ (window_count a hM)
    _ = _ := by simp only [Nat.pow_two]; ac_rfl

/-- Given a width cap V ≤ ceil(M/C) and k = ceil(m/C), the
inequalities in "localData" hold if the difference count is available.
Nothing is assumed about that count below either size guard. -/
structure MovingStep (C r M m q V u : Nat) : Prop where
  depth : r = q+1
  positive : 0 < V
  valid : u ≤ V
  localData : C ≤ m → C^2 ≤ M →
    ∃ k, m ≤ k*C ∧ k*C ≤ m+C ∧ V*C ≤ M+C ∧ k*(m-17*k) ≤ u*(M+V)

theorem moving_advance (c : 64 ≤ C) (target : C^2 ≤ T)
    (h : Solvent C (C-37) C T r M m) (step : MovingStep C r M m q V u) :
    Solvent C (C-37) C T q V u := by
  have cp : 0 < C := by omega
  have floor' : T ≤ m := floor cp cp h.1 (by omega) h.2.1 h.2.2
  have cle : C ≤ C^2 := by
    rw [Nat.pow_two]; exact Nat.le_mul_of_pos_right C cp
  have fit := h.2.1
  obtain ⟨k,kl,kh,vw,pc⟩ := step.localData (by omega) (by omega)
  have width : V*C^2 ≤ M*(C+1) := by
    calc
      _ = V*C*C := by rw [Nat.pow_two]; ac_rfl
      _ ≤ (M+C)*C := Nat.mul_le_mul_right C vw
      _ ≤ _ := by rw [Nat.add_mul, Nat.mul_add, Nat.mul_one, ← Nat.pow_two]; omega
  have data : Window C M m k V u := ⟨c,kl,by omega,width,pc⟩
  have cnt : (C-37)*m^2 ≤ C*u*M*C :=
    Nat.le_trans (Nat.mul_le_mul_right (m^2) (by omega)) (window_count data h.1)
  have old := h.2.2
  rw [step.depth] at old
  exact ⟨step.positive, step.valid, pair cp cp h.1 cnt (window_rate data h.1) old⟩

theorem moving_floor {P : Nat} (c : 64 ≤ C) (target : C^2 ≤ T)
    (positive : 0 < M) (valid : m ≤ M)
    (depth : M^(2^r) ≤ 2^P * m^(2^r))
    (reserve : T * C^r * 2^P * C^(2^r) ≤ M * (C-37)^(2^r))
    (path : Path (MovingStep C) r M m q V u) :
    T ≤ u := by
  have bal : Solvent C (C-37) C T q V u := by
    induction path with
    | start => exact ⟨positive,valid,start depth reserve⟩
    | more _ step ih => exact moving_advance c target ih step
  have cp : 0 < C := by omega
  exact floor cp cp bal.1 (by omega) bal.2.1 bal.2.2

#print axioms start
#print axioms pair
#print axioms concentrate
#print axioms floor
#print axioms advance
#print axioms no_drop
#print axioms finish
#print axioms variable_no_drop
#print axioms window_count
#print axioms window_rate
#print axioms moving_advance
#print axioms moving_floor

end Crease.Referee.Mass
