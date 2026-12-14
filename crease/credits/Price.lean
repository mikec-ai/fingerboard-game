import Std

/-!
Integer accounting for Study 018. The two arguments of paths count available
and charged positions separately. In ordinary notation paths a m is the
binomial coefficient C(a + m, m).
-/
namespace Crease.Credits.Price

def paths : Nat → Nat → Nat
  | 0, _ => 1
  | _+1, 0 => 1
  | a+1, m+1 => paths a (m+1) + paths (a+1) m

def fac : Nat → Nat
  | 0 => 1
  | n+1 => fac n * (n+1)

theorem fac_pos (n : Nat) : 0 < fac n := by
  induction n with
  | zero => exact Nat.zero_lt_one
  | succ i ih => exact Nat.mul_pos ih (Nat.succ_pos i)

theorem cancel (a m : Nat) : paths a m * fac a * fac m = fac (a+m) := by
  induction a generalizing m with
  | zero => simp [paths, fac]
  | succ a ih =>
    induction m with
    | zero => simp [paths, fac]
    | succ m im =>
      calc
        _ = paths a (m+1) * fac a * fac (m+1) * (a+1) +
            paths (a+1) m * fac (a+1) * fac m * (m+1) := by
              rw [paths, Nat.add_mul, Nat.add_mul]
              simp only [fac]; ac_rfl
        _ = fac (a+1+m) * ((a+1)+(m+1)) := by
              rw [ih, im, show a+(m+1)=a+1+m by omega, ← Nat.mul_add]
        _ = _ := by rw [← Nat.add_assoc, fac]

theorem rank (a i : Nat) :
    paths a (i+1) * (i+1) = paths a i * (a+i+1) := by
  apply Nat.mul_right_cancel (Nat.mul_pos (fac_pos a) (fac_pos i))
  calc
    _ = paths a (i+1) * fac a * fac (i+1) := by rw [fac]; ac_rfl
    _ = paths a i * fac a * fac i * (a+i+1) := by rw [cancel, cancel, ←Nat.add_assoc, fac]
    _ = _ := by ac_rfl

theorem weighted (a m x : Nat) :
    paths a m * x^a ≤ (x+1)^(a+m) := by
  induction a generalizing m with
  | zero => simpa [paths] using Nat.pow_pos (n:=m) (Nat.succ_pos x)
  | succ a ih =>
    induction m with
    | zero => simpa [paths] using Nat.pow_le_pow_left (Nat.le_succ x) (a+1)
    | succ m im =>
      calc
        _ = paths a (m+1) * x^a * x + paths (a+1) m * x^(a+1) := by
              rw [paths, Nat.add_mul, Nat.pow_succ x, Nat.mul_assoc]
        _ ≤ (x+1)^(a+(m+1))*x + (x+1)^(a+1+m) :=
              Nat.add_le_add (Nat.mul_le_mul_right _ (ih _)) im
        _ = _ := by rw [show a+(m+1)=a+1+m by omega, ← Nat.add_assoc, Nat.pow_succ, Nat.mul_succ]

theorem entropy (a m : Nat) : paths a m ≤ 2^(a+m) := by
  simpa using weighted a m 1

theorem pos (a m : Nat) : 1 ≤ paths a m := by
  have h := fac_pos (a+m)
  rw [← cancel a m] at h
  by_cases hx : 1 ≤ paths a m
  · exact hx
  have hz : paths a m = 0 := by omega
  simp [hz] at h

private theorem budget (x t k : Nat) (h : k*t ≤ x) :
    (x+t)^k * (x - k*t) ≤ x^(k+1) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Nat.succ_mul] at h
    rw [Nat.succ_mul, Nat.pow_succ (x+t), Nat.mul_assoc]
    have step : (x+t) * (x - (k*t + t)) ≤ (x - k*t) * x := by
      rw [Nat.add_mul]
      calc
        _ ≤ x * (x-(k*t+t)) + t*x := Nat.add_le_add_left (Nat.mul_le_mul_left t (Nat.sub_le _ _)) _
        _ = _ := by
          rw [Nat.mul_comm x, ← Nat.add_mul]
          congr 1; omega
    calc
      _ ≤ (x+t)^k * ((x-k*t)*x) := Nat.mul_le_mul_left _ step
      _ ≤ _ := by
        rw [← Nat.mul_assoc, Nat.pow_succ x (k+1)]
        exact Nat.mul_le_mul_right _ (ih (by omega))

private theorem block (x t k : Nat) (h : 2*(k*t) ≤ x) (posx : 0 < x) :
    (x+t)^k ≤ 2*x^k := by
  apply Nat.le_of_mul_le_mul_right _ (show 0 < x-k*t by omega)
  calc
    _ ≤ x^(k+1) := budget x t k (by omega)
    _ ≤ _ := by
      rw [Nat.pow_succ, Nat.mul_comm 2, Nat.mul_assoc]
      exact Nat.mul_le_mul_left _ (by omega)

private theorem block_estimate (x t k n m : Nat)
    (posx : 0 < x) (h : 2*(k*t) ≤ x) (limit : n ≤ k*m) :
    (x+t)^n ≤ 2^m*x^n := by
  let e := k*m-n
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=e) posx)
  calc
    _ ≤ (x+t)^n * (x+t)^e :=
          Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (by omega) _)
    _ = ((x+t)^k)^m := by
          rw [←Nat.pow_add, show n+e=k*m by unfold e; omega, Nat.pow_mul]
    _ ≤ (2*x^k)^m := Nat.pow_le_pow_left (block x t k h posx) _
    _ = _ := by
      rw [Nat.mul_pow, ←Nat.pow_mul, Nat.mul_assoc, ←Nat.pow_add,
        show n+e=k*m by unfold e; omega]

theorem sparse_entropy (N J : Nat) (hJ : 0 < J) :
    paths N (N/J) ≤ (16*J)^(N/J) := by
  let l := N/J
  by_cases hz : l=0
  · change paths N l ≤ (16*J)^l
    rw [hz]
    cases N <;> simp [paths]
  have hm : N+l ≤ J*(3*l) := by
    have h : N < (l+1)*J := (Nat.div_lt_iff_lt_mul hJ).mp (Nat.lt_succ_self _)
    have hx : l ≤ l*J := Nat.le_mul_of_pos_right _ hJ
    have hy : J ≤ l*J := Nat.le_mul_of_pos_left _ (show 0 < l from Nat.pos_of_ne_zero hz)
    rw [Nat.succ_mul] at h
    rw [Nat.mul_comm J, Nat.mul_assoc]
    omega
  have hw := block_estimate (2*J) 1 J (N+l) (3*l) (by omega) (by omega) hm
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=N) (show 0 < 2*J by omega))
  calc
    _ ≤ (2*J+1)^(N+l) := weighted _ _ _
    _ ≤ _ := hw
    _ = (16*J)^l*(2*J)^N := by
      rw [Nat.pow_mul, Nat.pow_add, show 16*J=2^3*(2*J) by omega, Nat.mul_pow (2^3) (2*J)]
      ac_rfl

theorem mono (a : Nat) {i j : Nat} (h : i ≤ j) : paths a i ≤ paths a j := by
  induction h with
  | refl => exact Nat.le_refl _
  | @step j _ ih =>
    apply Nat.le_trans ih
    apply Nat.le_of_mul_le_mul_right _ (Nat.succ_pos j)
    rw [rank]
    apply Nat.mul_le_mul_left
    omega

/-- A block of b corrections at a common price. Correction ranks descend.
Even if the block straddles a threshold, the price at its *start* fits. -/
theorem ranks (a m i b : Nat) (hm : i+b ≤ m) :
    (a+m)^b * paths a i ≤ m^b * paths a (i+b) := by
  induction b with
  | zero => simp
  | succ b ih =>
    have h : (a+m)*paths a (i+b) ≤ m*paths a (i+b+1) := by
      apply Nat.le_of_mul_le_mul_right _ (show 0 < i+b+1 by omega)
      rw [Nat.mul_assoc m, rank]
      calc
        _ = ((a+m)*(i+b+1))*paths a (i+b) := by ac_rfl
        _ ≤ (m*(a+(i+b)+1))*paths a (i+b) := by
          apply Nat.mul_le_mul_right
          rw [Nat.add_mul, Nat.add_assoc a, Nat.mul_add m a, Nat.mul_comm m a]
          exact Nat.add_le_add_right (Nat.mul_le_mul_left _ (by omega)) _
        _ = _ := by ac_rfl
    rw [Nat.pow_succ, Nat.pow_succ, Nat.add_succ]
    calc
      _ = (a+m)*((a+m)^b*paths a i) := by ac_rfl
      _ ≤ (a+m)*(m^b*paths a (i+b)) := Nat.mul_le_mul_left _ (ih (by omega))
      _ = m^b*((a+m)*paths a (i+b)) := by ac_rfl
      _ ≤ _ := by rw [Nat.mul_assoc (m^b) m]; exact Nat.mul_le_mul_left _ h

private theorem charge {a m i b T L : Nat} (hm : 0 < m) (hb : i+b=m)
    (h : 2^T*m^(b*L) ≤ (a+m)^(b*L)) :
    2^T*(paths a i)^L ≤ (paths a m)^L := by
  have hr := Nat.pow_le_pow_left (ranks a m i b (by omega)) L
  rw [hb, Nat.mul_pow, Nat.mul_pow, ←Nat.pow_mul, ←Nat.pow_mul] at hr
  apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (n:=b*L) hm)
  calc
    _ = (2^T*m^(b*L))*(paths a i)^L := by ac_rfl
    _ ≤ (a+m)^(b*L)*(paths a i)^L := Nat.mul_le_mul_right _ h
    _ ≤ _ := hr

private theorem extend {x y k l z : Nat} (xy : x ≤ y) (kl : k ≤ l)
    (h : z*x^k ≤ y^k) : z*x^l ≤ y^l := by
  have h' := Nat.mul_le_mul h (Nat.pow_le_pow_left xy (l-k))
  rw [Nat.mul_assoc, ←Nat.pow_add, ←Nat.pow_add, Nat.add_sub_of_le kl] at h'
  exact h'

/-- Exact integer failures at the next size or the next binary depth. -/
def Maximal (P J N a m d j : Nat) : Prop :=
  let top := J*(a+m)+N
  let bot := J*m
  let Q := 256*J^6
  if j+1 < 2*J then
    2^P*(bot^(j+1))^(2^d) < (Q*top^(j+1))^(2^d)
  else
    2^P*(bot^J)^(2^(d+1)) < (Q*top^J)^(2^(d+1))

private theorem max_lemma {P J N a m d j B : Nat}
    (jhi : j < 2*J) (lb : 256*J^6 ≤ 2^B) (fail : Maximal P J N a m d j) :
    2^P*((J*m)^(j+1))^(2^d) ≤
    (2^(2*B)*(J*(a+m)+N)^(j+1))^(2^d) := by
  unfold Maximal at fail
  dsimp only at fail
  split at fail
  · refine Nat.le_trans (Nat.le_of_lt fail) (Nat.pow_le_pow_left (Nat.mul_le_mul_right _ ?_) _)
    exact Nat.le_trans lb (Nat.pow_le_pow_right (by decide) (by omega))
  · have he : j+1 = 2*J := by omega
    rw [he]
    rw [Nat.pow_succ' (m:=2) (n:=d), Nat.pow_mul _ 2, Nat.pow_mul _ 2, Nat.mul_pow _ _ 2,
        ←Nat.pow_mul (J*m), ←Nat.pow_mul (J*(a+m)+N), Nat.mul_comm J 2] at fail
    refine Nat.le_trans (Nat.le_of_lt fail) (Nat.pow_le_pow_left (Nat.mul_le_mul_right _ ?_) _)
    rw [Nat.mul_comm 2 B, Nat.pow_mul]
    exact Nat.pow_le_pow_left lb 2

set_option maxHeartbeats 600000 in
private theorem dense_step {P J N a m d j B : Nat}
    (jhi : j < 2*J) (lb : 256*J^6 ≤ 2^B) (fail : Maximal P J N a m d j)
    (hj : 8 ≤ J) (ha : N ≤ 2*a) (hma : m ≤ a) :
    2^P * m^((j+1+2*B+16)*2^d) ≤ (a+m)^((j+1+2*B+16)*2^d) := by
  have boost : (J*(a+m)+N)^(j+1) ≤ 2^16*(J*(a+m))^(j+1) := by
    have b := block_estimate J 2 (J/4) (j+1) 16 (by omega) (by omega) (by omega)
    calc
      _ ≤ ((J+2)*(a+m))^(j+1) := by
        apply Nat.pow_le_pow_left
        rw [Nat.add_mul]
        omega
      _ ≤ _ := by
        rw [Nat.mul_pow, Nat.mul_pow J, ←Nat.mul_assoc]
        exact Nat.mul_le_mul_right _ b
  have h := max_lemma jhi lb fail
  have short : 2^P*(m^(j+1))^(2^d) ≤
      (2^(2*B+16)*(a+m)^(j+1))^(2^d) := by
    apply Nat.le_of_mul_le_mul_right _
      (Nat.pow_pos (n:=2^d) (Nat.pow_pos (n:=j+1) (show 0 < J by omega)))
    rw [Nat.mul_assoc, ←Nat.mul_pow, ←Nat.mul_pow, Nat.mul_comm m J, ←Nat.mul_pow]
    refine Nat.le_trans h (Nat.pow_le_pow_left ?_ _)
    rw [Nat.pow_add 2 (2*B) 16, Nat.mul_assoc, ← Nat.mul_pow, Nat.mul_comm (a+m) J, Nat.mul_assoc]
    exact Nat.mul_le_mul_left _ boost
  have op : 2^(2*B+16)*m^(2*B+16) ≤ (a+m)^(2*B+16) := by
    rw [←Nat.mul_pow]; exact Nat.pow_le_pow_left (by omega) _
  have final := Nat.mul_le_mul_right ((m^(2*B+16))^(2^d)) short
  rw [Nat.mul_assoc, ←Nat.mul_pow, ←Nat.pow_add, ←Nat.pow_mul, ←Nat.add_assoc, ←Nat.mul_pow] at final
  refine Nat.le_trans final ?_
  rw [Nat.pow_mul (a+m)]
  apply Nat.pow_le_pow_left
  rw [Nat.add_assoc (j+1), Nat.pow_add (a+m) (j+1)]
  rw [Nat.mul_comm _ ((a+m)^(j+1)), Nat.mul_assoc]
  exact Nat.mul_le_mul_left _ op


private theorem charge_extend {a m i b T L W f : Nat} (hm : 0 < m) (hb : i+b=m)
    (h : 2^T*m^L ≤ (a+m)^L) (cover : L*f ≤ b*W) :
    2^(T*f)*(paths a i)^W ≤ (paths a m)^W := by
  apply charge hm hb
  have h' := Nat.pow_le_pow_left h f
  rw [Nat.mul_pow, ←Nat.pow_mul, ←Nat.pow_mul, ←Nat.pow_mul] at h'
  exact extend (Nat.le_add_left _ _) cover h'

theorem dense {P J N a m d j B i b h : Nat}
    (jlo : J ≤ j) (jhi : j < 2*J) (lb : 256*J^6 ≤ 2^B)
    (fail : Maximal P J N a m d j)
    (hj : 8 ≤ J) (ha : N ≤ 2*a) (hma : m ≤ a) (hm : 0 < m) (hb : i+b=m)
    (fresh : h*j*2^d ≤ b) :
    2^(P*(J*h))*(paths a i)^(J+2*B+17) ≤ (paths a m)^(J+2*B+17) := by
  have price := dense_step jhi lb fail hj ha hma
  apply charge_extend hm hb price
  have normalized : (j+1+2*B+16)*J ≤ j*(J+2*B+17) := by
    rw [show j+1+2*B+16=j+(2*B+17) by omega, Nat.add_mul, Nat.add_assoc J,
      Nat.mul_add, Nat.mul_comm (2*B+17)]
    exact Nat.add_le_add_left (Nat.mul_le_mul_right _ jlo) _
  calc
    _ = (j+1+2*B+16)*J*(h*2^d) := by ac_rfl
    _ ≤ j*(J+2*B+17)*(h*2^d) := Nat.mul_le_mul_right _ normalized
    _ = h*j*2^d*(J+2*B+17) := by ac_rfl
    _ ≤ _ := Nat.mul_le_mul_right _ fresh

theorem sparse {P J N m d i b h : Nat}
    (fail : 2^P*m^(2^(d+1)) < N^(2^(d+1)))
    (hm : 0 < m) (hb : i+b=m) (fresh : h*2^d ≤ b) :
    2^(P*(J*h))*(paths N i)^(2*J) ≤ (paths N m)^(2*J) := by
  have price : 2^P*m^(2^(d+1)) ≤ (N+m)^(2^(d+1)) :=
    Nat.le_trans (Nat.le_of_lt fail) (Nat.pow_le_pow_left (by omega) _)
  apply charge_extend hm hb price
  calc
    _ = h*2^d*(2*J) := by rw [Nat.pow_succ]; ac_rfl
    _ ≤ _ := Nat.mul_le_mul_right _ fresh

/-- A batch with m still to write, b new corrections, h offsets, k radii
and binary depth d. Reuse sites do not count toward b. -/
inductive Batch (P J N a m b h k d : Nat) : Prop where
  | colored (j : Nat) (jlo : J ≤ j) (jhi : j < 2*J)
      (fail : Maximal P J N a m d j) (fresh : h*j*2^d ≤ b) :
      Batch P J N a m b h k d
  | binary (tail : m*J ≤ N) (fail : 2^P*m^(2^(d+1)) < N^(2^(d+1)))
      (fresh : h*2^d ≤ b) : Batch P J N a m b h k d

/-- Run P J s N a r m H T reduces m pending sites to r, using H offsets
and T total turns. Here a=N−q where q is the initial minority count.
The r remaining sites are charged as singletons in Lane. -/
inductive Run (P J s N a r : Nat) : Nat → Nat → Nat → Prop where
  | done : Run P J s N a r r 0 0
  | next {m i b h k d H T} (hm : 0 < m) (hb : i+b=m)
      (hlo : s^2 ≤ h) (khi : k ≤ 8*J^2) (dhi : d ≤ s)
      (localCost : Batch P J N a m b h k d)
      (rest : Run P J s N a r i H T) :
      Run P J s N a r m (h+H) ((1+k+d+h)+T)

def reserve (J N a B m : Nat) : Nat :=
  (paths a m)^(J+2*B+17) * (paths N (min m (N/J)))^(2*J)

variable {P J s N a m d B D H T i b h k r : Nat}

theorem spend (hj : 8 ≤ J) (lb : 256*J^6 ≤ 2^B) (ha : N ≤ 2*a)
    (hma : m ≤ a) (hm : 0 < m) (hb : i+b=m) (t : Batch P J N a m b h k d) :
    2^(P*(J*h))*reserve J N a B i ≤ reserve J N a B m := by
  unfold reserve
  cases t with
  | colored j jlo jhi fail fresh =>
    rw [← Nat.mul_assoc]
    apply Nat.mul_le_mul (dense jlo jhi lb fail hj ha hma hm hb fresh)
    apply Nat.pow_le_pow_left
    apply mono
    omega
  | binary tail fail fresh =>
    have cap : m ≤ N / J := (Nat.le_div_iff_mul_le (by omega)).mpr tail
    rw [Nat.min_eq_left (Nat.le_trans (by omega : i ≤ m) cap),
      Nat.min_eq_left cap, Nat.mul_left_comm]
    exact Nat.mul_le_mul (Nat.pow_le_pow_left (mono a (by omega : i ≤ m)) _)
      (sparse fail hm hb fresh)

theorem cumulative (hj : 8 ≤ J) (lb : 256*J^6 ≤ 2^B) (ha : N ≤ 2*a)
    (hma : m ≤ a) (run : Run P J s N a r m H T) :
    2^(P*(J*H)) ≤ reserve J N a B m := by
  induction run with
  | done =>
    simp only [Nat.mul_zero, Nat.pow_zero]
    exact Nat.mul_pos (Nat.pow_pos (pos a r)) (Nat.pow_pos (pos N _))
  | @next m i b h k d H T hm hb _ _ _ t _ ih =>
    rw [Nat.mul_add J, Nat.mul_add P, Nat.pow_add]
    exact Nat.le_trans (Nat.mul_le_mul_left _ (ih (by omega))) (spend hj lb ha hma hm hb t)

theorem overhead (run : Run P J s N a r m H T) :
    s^2*T ≤ (s^2+1+8*J^2+s)*H := by
  induction run with
  | done => simp
  | @next m i b h k d H T hm hb hlo khi dhi _ _ ih =>
    rw [Nat.mul_add, Nat.mul_add (s^2+1+8*J^2+s)]
    apply Nat.add_le_add _ ih
    rw [Nat.mul_add, Nat.mul_comm (s^2) (1+k+d),
      show s^2+1+8*J^2+s=(1+8*J^2+s)+s^2 by omega, Nat.add_mul (1+8*J^2+s)]
    exact Nat.add_le_add_right (Nat.mul_le_mul (show 1+k+d ≤ 1+8*J^2+s by omega) hlo) (s^2*h)

theorem lane_price (hj : 8 ≤ J) (lb : 256*J^6 ≤ 2^B) (ld : 16*J ≤ 2^D)
    (hma : m ≤ a) (hn : a+m=N) (run : Run P J s N a r m H T) :
    P*(J*H) ≤ N*(J+2*B+17+2*D) := by
  apply (Nat.pow_le_pow_iff_right (a:=2) (by decide)).mp
  apply Nat.le_trans (cumulative hj lb (by omega) hma run)
  unfold reserve
  rw [Nat.mul_add N (J+2*B+17), Nat.pow_add 2]
  apply Nat.mul_le_mul
  · rw [Nat.pow_mul]
    apply Nat.pow_le_pow_left
    rw [←hn]
    exact entropy a m
  · have sx : paths N (min m (N/J)) ≤ (2^D)^(N/J) := by
      calc
        _ ≤ paths N (N/J) := mono N (by omega)
        _ ≤ (16*J)^(N/J) := sparse_entropy N J (by omega)
        _ ≤ _ := Nat.pow_le_pow_left ld _
    calc
      _ ≤ ((2^D)^(N/J))^(2*J) := Nat.pow_le_pow_left sx _
      _ = 2^((N/J*J)*(2*D)) := by rw [←Nat.pow_mul, ←Nat.pow_mul]; congr 1; ac_rfl
      _ ≤ _ := Nat.pow_le_pow_right (by decide) (Nat.mul_le_mul_right _ (Nat.div_mul_le_self N J))

/-- End-to-end bound for all charges in a lane. No separate factor per
batch and no fixed batch size. -/
theorem lane (hj : 8 ≤ J) (lb : 256*J^6 ≤ 2^B) (ld : 16*J ≤ 2^D)
    (hma : m ≤ a) (hn : a+m=N) (run : Run P J s N a r m H T) :
    (s^2*J*P)*T ≤ ((s^2+1+8*J^2+s)*(J+2*B+17+2*D))*N := by
  calc
    _ = P*(J*(s^2*T)) := by ac_rfl
    _ ≤ P*(J*((s^2+1+8*J^2+s)*H)) :=
          Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ (overhead run))
    _ = (s^2+1+8*J^2+s)*(P*(J*H)) := by ac_rfl
    _ ≤ (s^2+1+8*J^2+s)*(N*(J+2*B+17+2*D)) :=
          Nat.mul_le_mul_left _ (lane_price hj lb ld hma hn run)
    _ = _ := by ac_rfl


/-- The non-batch costs in one lane. Lane sizes count only non-clipped
sites. The background has ≤ L+1 binary blocks of ≤ L+2 turns. Edge repairs
use one clipped mark and at most 4 ceil(N/L^4) + 2 interior marks. -/
structure Lane (P J s L : Nat) where
  N : Nat
  q : Nat
  minority : 2*q ≤ N
  H : Nat
  T : Nat
  singles : Nat
  run : Run P J s N (N-q) singles q H T
  small : singles*L^2 ≤ N
  blocks : List Nat
  cover : (blocks.map (2^·)).sum = N
  decreasing : blocks.Pairwise (· > ·)
  height : ∀ e ∈ blocks, e ≤ L
  clip : Nat
  endpoint : clip ≤ 1
  repairs : Nat
  edge : repairs ≤ 4*((N+L^4-1)/L^4) + 2

variable {L n : Nat}

def price (s J B D : Nat) := (s^2+1+8*J^2+s)*(J+2*B+17+2*D)

def scale (s J P : Nat) := s^2*J*P

def fixed (L : Nat) := (L+1)*(L+2) + 7

def Lane.other (x : Lane P J s L) :=
  (x.blocks.map (·+2)).sum + x.clip + x.repairs

theorem init_bound {xs : List Nat} (desc : xs.Pairwise (· > ·))
    (height : ∀ e ∈ xs, e < L) : (xs.map (·+2)).sum ≤ L*(L+1) := by
  induction xs generalizing L with
  | nil => simp
  | cons e es ih =>
    obtain ⟨smaller, dec⟩ := List.pairwise_cons.mp desc
    have rest := ih (L:=e) dec smaller
    have lt := height e (by simp)
    rw [List.map_cons,List.sum_cons]
    calc
      _ ≤ (e+1)*(e+1+1) := by rw [Nat.succ_mul,Nat.mul_succ]; omega
      _ ≤ _ := Nat.mul_le_mul lt (by omega)

theorem Lane.overhead (x : Lane P J s L) (hl : 0 < L) :
    x.other ≤ (L+1)*(L+2) + 7 + 4*(x.N/L^4) := by
  have init := init_bound (L:=L+1) x.decreasing (fun e he => Nat.lt_succ_of_le (x.height e he))
  have ceil : (x.N+L^4-1)/L^4 ≤ x.N/L^4+1 := by
    rw [← Nat.add_div_right x.N (Nat.pow_pos hl)]
    exact (Nat.le_div_iff_mul_le (Nat.pow_pos hl)).mpr
      (Nat.le_trans (Nat.div_mul_le_self _ _) (Nat.sub_le _ _))
  change (x.blocks.map (·+2)).sum ≤ (L+1)*(L+2) at init
  have := x.endpoint
  have := x.edge
  unfold Lane.other
  omega

def Lane.cost (x : Lane P J s L) := x.T + x.singles + x.other

theorem lane_all (hj : 8 ≤ J) (hl : 0 < L) (lb : 256*J^6 ≤ 2^B)
    (ld : 16*J ≤ 2^D) (x : Lane P J s L) :
    (scale s J P*L^2)*x.cost ≤
      (price s J B D*L^2+5*scale s J P)*x.N +
      (scale s J P*L^2)*fixed L := by
  have hv : scale s J P*x.T ≤ price s J B D*x.N := by
    have h := x.minority
    exact lane hj lb ld (by omega) (by omega) x.run
  have ho : x.other*L^2 ≤ fixed L*L^2 + 4*x.N := by
    apply Nat.le_trans (Nat.mul_le_mul_right _ (x.overhead hl))
    unfold fixed
    rw [Nat.add_mul, Nat.mul_assoc 4]
    apply Nat.add_le_add_left
    apply Nat.mul_le_mul_left
    exact Nat.le_trans (Nat.mul_le_mul_left _ (Nat.pow_le_pow_right hl (by decide : 2 ≤ 4)))
      (Nat.div_mul_le_self _ _)
  have w := Nat.add_le_add (Nat.mul_le_mul_right (L^2) hv)
    (Nat.mul_le_mul_left (scale s J P) (Nat.add_le_add x.small ho))
  calc
    _ = scale s J P*x.T*L^2 + scale s J P*(x.singles*L^2 + x.other*L^2) := by
          unfold Lane.cost
          simp only [Nat.mul_add, Nat.add_mul]; ac_rfl
    _ ≤ _ := w
    _ = _ := by
      rw [Nat.mul_add, Nat.mul_add _ (fixed L*L^2), Nat.add_mul, Nat.mul_left_comm _ 4]
      rw [show 5*scale s J P = scale s J P + 4*scale s J P by omega, Nat.add_mul _ (4*_)]
      ac_rfl

/-- Structural accounting of the ternary recursion. The first index is
the remaining depth. Other indices are size, number of turns charged at
internal nodes, and number of singleton turns charged at leaves. Children
of sizes floor(n/3), ceil(n/3) obey the split inequality, and the two
retained lanes fit the remaining size. -/
inductive Tree (P J s L : Nat) : Nat → Nat → Nat → Nat → Prop where
  | bottom (n) : Tree P J s L 0 n 0 n
  | short (b n) (small : n ≤ 1) : Tree P J s L b n 0 n
  | split {b n x y t₁ t₂ r₁ r₂ : Nat} (l r : Lane P J s L)
      (parts : l.N+r.N+x+y ≤ n)
      (shrink : 3*(x+y) ≤ 2*n+1)
      (left : Tree P J s L b x t₁ r₁) (right : Tree P J s L b y t₂ r₂) :
      Tree P J s L (b+1) n (l.cost+r.cost+t₁+t₂) (r₁+r₂)

theorem split_fits (n : Nat) :
    n/6 + (n-3)/6 + n/3 + (n+2)/3 ≤ n ∧
    3*(n/3+(n+2)/3) ≤ 2*n+1 := by omega

theorem leaves (tree : Tree P J s L b n T r) :
    3^b*r + 2^b ≤ 2^b*n + 3^b*2^b := by
  induction tree with
  | bottom n => simp
  | short b n small =>
    have h : n = 0 ∨ n = 1 := by omega
    have h₁ : 1 ≤ 3^b := Nat.pow_pos (by decide)
    have h₂ : 1 ≤ 2^b := Nat.two_pow_pos b
    rcases h with rfl | rfl
    · simpa using Nat.le_mul_of_pos_left (2^b) h₁
    · have w := Nat.le_mul_of_pos_right (3^b) h₂
      simp; omega
  | @split b n x y t₁ t₂ r₁ r₂ l r _ shrink _ _ ih₁ ih₂ =>
    have w := Nat.mul_le_mul_left (2^b) shrink
    rw [Nat.mul_left_comm, Nat.mul_add (2^b) (2*n), Nat.mul_left_comm (2^b) 2 n,
      Nat.mul_add, Nat.mul_one] at w
    rw [Nat.pow_succ' (m:=3), Nat.pow_succ' (m:=2), Nat.mul_assoc,
      Nat.mul_add, Nat.mul_assoc, Nat.mul_assoc, Nat.mul_left_comm (3^b)]
    omega

def den (s J P L : Nat) := scale s J P * L^2

def rate (s J B D P L : Nat) := price s J B D*L^2 + 5*scale s J P

theorem nodes (hj : 8 ≤ J) (hl : 0 < L) (lb : 256*J^6 ≤ 2^B)
    (ld : 16*J ≤ 2^D) (tree : Tree P J s L b n T r) :
    den s J P L*T + 2*(den s J P L*fixed L) ≤
      rate s J B D P L*n + 2*(2^b*(den s J P L*fixed L)) := by
  induction tree with
  | bottom n => simp
  | short b n h =>
    rw [Nat.mul_zero, Nat.zero_add]
    have := Nat.le_mul_of_pos_left (den s J P L*fixed L) (Nat.two_pow_pos b)
    omega
  | @split b n x y t₁ t₂ r₁ r₂ l r parts _ _ _ ih₁ ih₂ =>
    have ll : den s J P L*l.cost ≤ rate s J B D P L*l.N + den s J P L*fixed L :=
      lane_all hj hl lb ld l
    have rr : den s J P L*r.cost ≤ rate s J B D P L*r.N + den s J P L*fixed L :=
      lane_all hj hl lb ld r
    have v := Nat.mul_le_mul_left (rate s J B D P L) parts
    simp only [Nat.mul_add] at v
    simp only [Nat.mul_add (den s J P L), Nat.pow_succ' (m:=2), Nat.mul_assoc 2]
    omega

theorem finish_leaves (cut : 2^b * L^2 ≤ 3^b) (tree : Tree P J s L b n T r) :
    L^2*r ≤ n + L^2 * 2^b := by
  apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (n:=b) (show 0 < 3 by decide))
  have h := leaves tree
  calc
    _ = L^2*(3^b*r) := by ac_rfl
    _ ≤ L^2*(2^b*n + 3^b*2^b) := Nat.mul_le_mul_left _ (Nat.le_trans (Nat.le_add_right _ _) h)
    _ = (2^b*L^2)*n + 3^b*(L^2*2^b) := by rw [Nat.mul_add]; ac_rfl
    _ ≤ _ := by rw [Nat.mul_add (3^b) n]; exact Nat.add_le_add_right (Nat.mul_le_mul_right _ cut) _

/-- With the stated integer hypotheses, this includes initializations,
singleton cleanup in each lane and the terminal subproblems. -/
theorem total (hj : 8 ≤ J) (hl : 0 < L) (lb : 256*J^6 ≤ 2^B)
    (ld : 16*J ≤ 2^D) (cut : 2^b*L^2 ≤ 3^b)
    (tree : Tree P J s L b n T r) :
    den s J P L * (T + r) ≤
      (price s J B D * L^2 + 6*scale s J P)*n +
        2^b * den s J P L * (2*fixed L + 1) := by
  have interior := nodes hj hl lb ld tree
  have single : den s J P L*r ≤ scale s J P*n + 2^b * den s J P L := by
    have h := Nat.mul_le_mul_left (scale s J P) (finish_leaves cut tree)
    rw [Nat.mul_add] at h
    unfold den
    rw [Nat.mul_assoc, Nat.mul_left_comm (2^b)]
    exact Nat.le_trans h (by rw [Nat.mul_comm (L^2) (2^b)]; exact Nat.le_refl _)
  rw [Nat.mul_add, Nat.mul_add _ (2*fixed L), Nat.mul_one,
      show price s J B D * L^2 + 6*scale s J P = rate s J B D P L + scale s J P by
        unfold rate; omega, Nat.add_mul (rate s J B D P L)]
  rw [show 2^b * den s J P L * (2*fixed L) = 2*(2^b*(den s J P L*fixed L)) by ac_rfl]
  omega

#print axioms cancel
#print axioms entropy
#print axioms sparse_entropy
#print axioms ranks
#print axioms dense
#print axioms sparse
#print axioms lane_price
#print axioms lane
#print axioms split_fits
#print axioms total

end Crease.Credits.Price
