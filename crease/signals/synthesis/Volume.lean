import Cover

/-! Integer-only type bounds for rational distortion. Weight a one by a
and a zero by c. The maximal term at the mean controls the total from
above. On a lower tail the lightest weight is at the last included type. -/

namespace Crease.Cover
open Crease.Lossy

private def bin : Nat → Nat → Nat
  | 0, 0 => 1
  | 0, _+1 => 0
  | _+1, 0 => 1
  | n+1, j+1 => bin n j + bin n (j+1)

private theorem beyond {n j : Nat} (gt : n < j) : bin n j = 0 := by
  induction n generalizing j with
  | zero => cases j <;> first | omega | rfl
  | succ n ih =>
    cases j with
    | zero => omega
    | succ j => rw [bin,ih (by omega),ih (by omega)]

private theorem base (n : Nat) : bin n 0 = 1 := by cases n <;> rfl

private theorem consecutive {n j : Nat} (lt : j < n) :
    bin n j * (n-j) = bin n (j+1) * (j+1) := by
  induction n generalizing j with
  | zero => omega
  | succ n ih =>
    cases j with
    | zero =>
      rw [base,bin,base,Nat.sub_zero,Nat.one_mul,Nat.zero_add,Nat.mul_one]
      cases n with
      | zero => rfl
      | succ n =>
        have h := ih (j:=0) (by omega)
        rw [base,Nat.sub_zero,Nat.one_mul,Nat.zero_add,Nat.mul_one] at h
        omega
    | succ j =>
      have h := ih (j:=j) (by omega)
      have h' : bin n (j+1) * (n-(j+1)) = bin n (j+1+1) * (j+1+1) := by
        by_cases e : j+1<n
        · exact ih e
        · rw [beyond (n:=n) (j:=j+1+1) (by omega),
              show n-(j+1)=0 by omega,Nat.mul_zero,Nat.zero_mul]
      rw [bin,bin,Nat.succ_sub_succ,Nat.add_mul,Nat.add_mul,h,← h']
      have eq : bin n (j+1) * (n-j) = bin n (j+1) * (n-(j+1)) + bin n (j+1) := by
        rw [← Nat.mul_succ,Nat.succ_eq_add_one,show n-(j+1)+1 = n-j by omega]
      rw [eq,Nat.mul_succ (bin n (j+1)) (j+1)]
      omega

private def weight (a c n j : Nat) := a^j * c^(n-j)
private def mass (a c n j : Nat) := bin n j * weight a c n j
private def partialSum (a c n : Nat) : Nat → Nat
  | 0 => mass a c n 0
  | j+1 => partialSum a c n j + mass a c n (j+1)

private theorem extend (a c n j : Nat) : partialSum a c n (j+1) =
    partialSum a c n j + mass a c n (j+1) := rfl

private theorem first (a c n : Nat) : partialSum a c n 0 = c^n := by
  simp [partialSum,mass,weight,base]

private theorem mass_step (a c n j : Nat) :
    mass a c (n+1) (j+1) = a * mass a c n j + c * mass a c n (j+1) := by
  unfold mass weight
  rw [bin, Nat.succ_sub_succ, Nat.add_mul,Nat.pow_succ a j]
  congr 1
  · ac_rfl
  · by_cases h : j < n
    · rw [show n-j=n-(j+1)+1 by omega,Nat.pow_succ c]
      ac_rfl
    · rw [beyond (n:=n) (j:=j+1) (by omega),Nat.zero_mul,Nat.zero_mul,Nat.mul_zero]

private theorem partial_step (a c n j : Nat) :
    partialSum a c (n+1) (j+1) =
    a * partialSum a c n j + c * partialSum a c n (j+1) := by
  induction j with
  | zero =>
    rw [extend,first,extend a c n 0,first,mass_step,Nat.pow_succ',
      Nat.mul_add c,show mass a c n 0 = c^n from first a c n]
    omega
  | succ j ih =>
    rw [extend,ih,mass_step,extend a c n (j+1),Nat.mul_add c]
    have h := congrArg (fun x => a*x) (show partialSum a c n (j+1) =
      partialSum a c n j + mass a c n (j+1) from rfl)
    dsimp at h
    rw [Nat.mul_add] at h
    omega

private theorem total_mass (a c n : Nat) : partialSum a c n n = (a+c)^n := by
  induction n with
  | zero => rw [first,Nat.pow_zero,Nat.pow_zero]
  | succ n ih =>
    rw [partial_step,extend a c n n,ih,Nat.pow_succ',Nat.add_mul]
    simp [mass,beyond (show n < n+1 by omega)]

private theorem unweighted (n j : Nat) : partialSum 1 1 n j = volume n j := by
  induction n generalizing j with
  | zero =>
    induction j with
    | zero => rfl
    | succ j ih => rw [partialSum,ih]; simp [mass,bin,volume]
  | succ n ih =>
    cases j with
    | zero => rw [first,Nat.one_pow,volume,←ih,first,Nat.one_pow]
    | succ j => rw [partial_step,ih,ih,volume,Nat.one_mul,Nat.one_mul,Nat.add_comm]

private theorem monotone_weight {a c n j : Nat} (ac : a ≤ c) (lt : j < n) :
    weight a c n (j+1) ≤ weight a c n j := by
  unfold weight
  rw [Nat.pow_succ a,show n-j=n-(j+1)+1 by omega,Nat.pow_succ' (n:=n-(j+1))]
  rw [Nat.mul_assoc]
  exact Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ ac)

private theorem mass_ratio {a c n j : Nat} (lt : j < n) :
    mass a c n j * ((n-j)*a) = mass a c n (j+1)*((j+1)*c) := by
  have eq := consecutive lt
  unfold mass weight
  calc
    _ = (bin n j * (n-j)) * a^(j+1) * c^(n-j) := by rw [Nat.pow_succ]; ac_rfl
    _ = (bin n (j+1)*(j+1)) * a^(j+1) * (c^(n-(j+1))*c) := by
      rw [eq,←Nat.pow_succ, Nat.succ_eq_add_one,show n-(j+1)+1 = n-j by omega]
    _ = _ := by ac_rfl

private theorem modal {a c n r : Nat} (pos : 0 < c)
    (central : (n-r)*a = r*c) (rn : r ≤ n) (i : Nat) (small : i ≤ n) :
    mass a c n i ≤ mass a c n r := by
  have left {j : Nat} (jlt : j < r) : mass a c n j ≤ mass a c n (j+1) := by
    have h : (j+1)*c ≤ (n-j)*a := by
      have p := Nat.mul_le_mul_right c (show j+1≤r by omega)
      have q := Nat.mul_le_mul_right a (show n-r ≤ n-j by omega)
      omega
    exact Nat.le_of_mul_le_mul_right
      (Nat.le_trans (Nat.mul_le_mul_left _ h) (Nat.le_of_eq (mass_ratio (by omega))))
      (Nat.mul_pos (by omega) pos)
  have right {j : Nat} (jlt : j < n) (hi : r ≤ j) :
      mass a c n (j+1) ≤ mass a c n j := by
    have h : (n-j)*a ≤ (j+1)*c := by
      have p := Nat.mul_le_mul_right c (show r ≤ j+1 by omega)
      have q := Nat.mul_le_mul_right a (show n-j ≤ n-r by omega)
      omega
    exact Nat.le_of_mul_le_mul_right
      (Nat.le_trans (Nat.le_of_eq (mass_ratio jlt).symm) (Nat.mul_le_mul_left _ h))
      (Nat.mul_pos (by omega) pos)
  have inc : ∀ j, j ≤ r → i ≤ j → mass a c n i ≤ mass a c n j := by
    intro j
    induction j with
    | zero =>
      intro _ le
      rw [show i=0 by omega]
      exact Nat.le_refl _
    | succ j ih =>
      intro h hi
      by_cases e : i = j+1
      · rw [e]; exact Nat.le_refl _
      · exact Nat.le_trans (ih (by omega) (by omega)) (left (by omega))
  by_cases h : i ≤ r
  · exact inc r (Nat.le_refl _) h
  · clear inc
    induction i with
    | zero => omega
    | succ i ih =>
      by_cases e : i = r
      · rw [e]
        exact right (by omega) (Nat.le_refl _)
      · exact Nat.le_trans (right (by omega) (by omega)) (ih (by omega) (by omega))

private theorem upper_partial {a c n : Nat} (ac : a ≤ c) (r : Nat) (rn : r ≤ n) :
    volume n r * weight a c n r ≤ partialSum a c n r := by
  rw [←unweighted]
  induction r with
  | zero => simp [first,weight]
  | succ r ih =>
    rw [extend,extend a c n r,Nat.add_mul]
    apply Nat.add_le_add
    · exact Nat.le_trans (Nat.mul_le_mul_left _ (monotone_weight ac rn)) (ih (by omega))
    · simp [mass,weight]

private theorem partial_mono (a c n : Nat) {r j : Nat} (rn : r ≤ j) :
    partialSum a c n r ≤ partialSum a c n j := by
  induction j with
  | zero => rw [show r=0 by omega]; exact Nat.le_refl _
  | succ j ih =>
    by_cases eq : r=j+1
    · rw [eq]; exact Nat.le_refl _
    · rw [extend]
      exact Nat.le_trans (ih (by omega)) (Nat.le_add_right _ _)

private theorem total_bound {a c n w : Nat}
    (h : ∀ i, i ≤ n → mass a c n i ≤ w) : (a+c)^n ≤ (n+1)*w := by
  rw [←total_mass]
  suffices ∀ j, j ≤ n → partialSum a c n j ≤ (j+1)*w from this _ (Nat.le_refl _)
  intro j
  induction j with
  | zero =>
    intro _
    rw [partialSum, Nat.one_mul]
    exact h 0 (by omega)
  | succ j ih =>
    intro hj
    rw [extend,Nat.succ_mul (j+1)]
    exact Nat.add_le_add (ih (by omega)) (h _ hj)

theorem volume_scaled (a c n r : Nat) (pos : 0 < c) (small : a ≤ c)
    (central : (n-r)*a = r*c) (rn : r ≤ n) :
    (a+c)^n ≤ (n+1)*volume n r*a^r*c^(n-r) ∧
    volume n r*a^r*c^(n-r) ≤ (a+c)^n := by
  constructor
  · have lower : bin n r ≤ volume n r := by
      rw [←unweighted]
      cases r with
      | zero => simp [first,base]
      | succ r =>
        rw [extend]
        have eq : mass 1 1 n (r+1) = bin n (r+1) := by simp [mass,weight]
        omega
    have bound := total_bound (modal pos central rn)
    refine Nat.le_trans bound ?_
    unfold mass weight
    rw [Nat.mul_assoc (n+1),Nat.mul_assoc (n+1),Nat.mul_assoc (volume n r)]
    exact Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ lower)
  · rw [←total_mass, Nat.mul_assoc]
    exact Nat.le_trans (upper_partial small r rn) (partial_mono _ _ _ rn)

theorem volume_bounds (a b k : Nat) (ha : 0 < a) (hb : 2*a ≤ b) :
    b^(k*b) ≤ (k*b+1)*volume (k*b) (k*a)*a^(k*a)*(b-a)^(k*b-k*a) ∧
    volume (k*b) (k*a)*a^(k*a)*(b-a)^(k*b-k*a) ≤ b^(k*b) := by
  have central : (k*b-k*a)*a = k*a*(b-a) := by
    rw [←Nat.mul_sub, Nat.mul_right_comm]
  have h := volume_scaled a (b-a) (k*b) (k*a) (by omega) (by omega)
    central (Nat.mul_le_mul_left _ (by omega))
  rw [show a+(b-a)=b by omega] at h
  exact h


theorem volume_mono {n m r s : Nat} (nm : n ≤ m) (rs : r ≤ s) :
    volume n r ≤ volume m s := by
  have same : volume m r ≤ volume m s := by
    rw [← unweighted,← unweighted]
    exact partial_mono _ _ _ rs
  apply Nat.le_trans _ same
  clear same rs
  induction m with
  | zero => rw [show n=0 by omega]; exact Nat.le_refl _
  | succ m ih =>
    by_cases e : n = m+1
    · rw [e]; exact Nat.le_refl _
    · apply Nat.le_trans (ih (by omega))
      cases r with
      | zero => rw [volume]; exact Nat.le_refl _
      | succ r => rw [volume]; omega


theorem weighted_tail (a c n r : Nat) (ac : a ≤ c) (rn : r ≤ n) :
    volume n r*a^r*c^(n-r) ≤ (a+c)^n := by
  rw [← total_mass, Nat.mul_assoc]
  exact Nat.le_trans (upper_partial ac r rn) (partial_mono _ _ _ rn)

#print axioms volume_scaled
#print axioms volume_bounds
end Crease.Cover
