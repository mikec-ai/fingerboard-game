import Law

/-!
An integer proof of the one-scale weighted shift inequality (Study 018, p. 5).
The hypothetical law is a list *with multiplicity*. We work with arbitrary
nonnegative integer weights, padded at both ends of a finite interval.
-/

namespace Crease.Credits.Avg

/-- All ordered draws with replacement. Keeping the diagonal matters. -/
abbrev law := Law.radii

/-- Charge both endpoints, including the coincident case. No clamping. -/
def atRadius (N : Nat) (f : Nat → Nat) (c r : Nat) : Nat :=
  if r ≤ c ∧ c + r < N then f (c-r) * f (c+r) else 0

private def total (xs : List Nat) (f : Nat → Nat) : Nat :=
  (xs.map f).sum

private theorem total_cons (x : Nat) (xs : List Nat) (f : Nat → Nat) :
    total (x::xs) f = f x + total xs f := by
  simp only [total, List.map_cons, List.sum_cons]

private theorem total_congr {xs : List Nat} {f g : Nat → Nat}
    (h : ∀ x ∈ xs, f x = g x) : total xs f = total xs g := by
  rw [total, total, List.map_congr_left h]

private theorem total_append (xs ys : List Nat) (f : Nat → Nat) :
    total (xs ++ ys) f = total xs f + total ys f := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih => rw [List.cons_append, total_cons, total_cons, ih, Nat.add_assoc]

private theorem total_add (xs : List Nat) (f g : Nat → Nat) :
    total xs (fun x => f x + g x) = total xs f + total xs g := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [total_cons, total_cons, total_cons, ih]
    ac_rfl

private theorem total_mul (xs : List Nat) (f : Nat → Nat) (c : Nat) :
    total xs (fun x => f x * c) = total xs f * c := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih => rw [total_cons, total_cons, ih, Nat.add_mul]

private theorem mul_total (xs : List Nat) (f : Nat → Nat) (c : Nat) :
    total xs (fun x => c * f x) = c * total xs f := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih => rw [total_cons, total_cons, ih, Nat.mul_add]

private theorem total_const (xs : List Nat) (c : Nat) :
    total xs (fun _ => c) = xs.length * c := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih =>
    rw [total_cons, ih, List.length_cons, Nat.succ_mul, Nat.add_comm]

theorem law_length (W : Nat) : (law W).length = W^2 := by
  rw [Nat.pow_two, law, Law.radii_length]

private theorem total_mono {xs : List Nat} {f g : Nat → Nat}
    (h : ∀ x, f x ≤ g x) : total xs f ≤ total xs g := by
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih => rw [total_cons,total_cons]; exact Nat.add_le_add (h x) ih

private theorem exchange (xs ys : List Nat) (f : Nat → Nat → Nat) :
    total xs (fun x => total ys (f x)) = total ys (fun y => total xs (fun x => f x y)) := by
  induction xs with
  | nil => simp only [show ∀ g, total [] g = 0 from fun _ => rfl, total_const, Nat.mul_zero]
  | cons x xs ih =>
    simp only [total_cons, total_add, ih]

private theorem quadratic (x y : Nat) : x*y + x*y ≤ x*x + y*y := by
  have ordered (u v : Nat) (hv : u ≤ v) : u*v + u*v ≤ u*u + v*v := by
    have aux := Nat.mul_le_mul_right (v-u) hv
    rw [Nat.mul_sub, Nat.mul_sub, Nat.mul_comm v u] at aux
    have h₁ := Nat.mul_le_mul_left u hv
    have h₂ := Nat.mul_le_mul_right v hv
    omega
  rcases Nat.le_total x y with h|h
  · exact ordered _ _ h
  · rw [Nat.mul_comm x y, Nat.add_comm (x*x)]; exact ordered _ _ h

private theorem square_sum (xs : List Nat) (f : Nat → Nat) :
    total xs (fun x => total xs (fun y => f x * f y)) = (total xs f)^2 := by
  simp only [mul_total, total_mul, Nat.pow_two]

/-- Cauchy for finite lists, by summing the two-point square inequality. -/
theorem cauchy (xs : List Nat) (f : Nat → Nat) :
    (xs.map f).sum^2 ≤ xs.length * (xs.map fun x => f x ^ 2).sum := by
  have h : total xs (fun x => total xs (fun y => f x*f y + f x*f y)) ≤
      total xs (fun x => total xs (fun y => f x*f x + f y*f y)) :=
    total_mono fun x => total_mono fun y => quadratic (f x) (f y)
  simp only [total_add, square_sum, total_const, mul_total, total_mul] at h
  simp only [Nat.pow_two, total] at h ⊢
  omega

private theorem extend (f : Int → Nat) (N P : Nat) (k : Int)
    (start : 0 ≤ k) (stop : k ≤ (P:Int))
    (supp : ∀ x, x < 0 ∨ (N:Int) ≤ x → f x = 0) :
    total (List.range (N+P)) (fun j => f ((j:Int)-k)) =
      total (List.range N) (fun c => f c) := by
  have split : List.range (N+P) =
      List.range k.toNat ++ (List.range N).map (fun x => k.toNat+x) ++
        (List.range (P-k.toNat)).map (fun x => k.toNat+N+x) := by
    rw [← List.range_add, ← List.range_add]
    congr 1
    omega
  have first : total (List.range k.toNat) (fun j => f ((j:Int)-k)) = 0 := by
    refine Eq.trans (b := total (List.range k.toNat) (fun _ => 0)) ?_ ?_
    · apply total_congr; intro j hj; rw [List.mem_range] at hj
      apply supp; omega
    · rw [total_const, Nat.mul_zero]
  have last : total ((List.range (P-k.toNat)).map (fun x => k.toNat+N+x))
      (fun j => f ((j:Int)-k)) = 0 := by
    rw [total,List.map_map,← total]
    refine Eq.trans (b := total (List.range (P-k.toNat)) (fun _ => 0)) ?_ ?_
    · apply total_congr; intro j _
      simp only [Function.comp_apply]
      apply supp; omega
    · rw [total_const, Nat.mul_zero]
  rw [split, total_append, total_append, first, last, Nat.zero_add, Nat.add_zero]
  rw [total,List.map_map,← total]
  apply total_congr; intro j _
  simp only [Function.comp_apply]
  congr 1; omega

private def pad (N : Nat) (f : Nat → Nat) (i : Int) : Nat :=
  if 0 ≤ i ∧ i < (N:Int) then f i.toNat else 0

private theorem pad_zero (N : Nat) (f : Nat → Nat) (x : Int)
    (out : x < 0 ∨ (N:Int) ≤ x) : pad N f x = 0 := by
  rw [pad, if_neg (by omega)]

private def cross (N : Nat) (f : Nat → Nat) (u v : Nat) (x : Int) : Nat :=
  pad N f (x + u - v) * pad N f (x + v - u)

private theorem cross_zero (N : Nat) (f : Nat → Nat) (u v : Nat) (x : Int)
    (out : x < 0 ∨ (N:Int) ≤ x) : cross N f u v x = 0 := by
  unfold cross
  by_cases h : x+u-v < 0 ∨ (N:Int) ≤ x+u-v
  · rw [pad_zero N f _ h, Nat.zero_mul]
  · rw [pad_zero N f (x+v-u) (by omega), Nat.mul_zero]

private theorem cross_pair (N : Nat) (f : Nat → Nat) (u v c : Nat) :
    cross N f u v c = atRadius N f c (u-v+(v-u)) := by
  unfold cross atRadius pad
  split
  · rename_i h
    split
    · rename_i h'
      rw [if_pos (by omega)]
      rcases Nat.le_total u v with huv|huv
      · congr 2 <;> omega
      · rw [Nat.mul_comm]; congr 2 <;> omega
    · rename_i h'
      rw [if_neg (by omega),Nat.mul_zero]
  · rename_i h
    rw [Nat.zero_mul,if_neg (by omega)]

/-- We shift by -2W to keep every index of the outer finite sum nonnegative. -/
def stripe (N W : Nat) (f : Nat → Nat) (y u : Nat) : Nat :=
  pad N f ((y:Int) - 2*W + 2*u)

private theorem fixed (N W : Nat) (f : Nat → Nat) (u v : Nat)
    (hu : u < W) (hv : v < W) :
    total (List.range (N+2*W)) (fun y => stripe N W f y u * stripe N W f y v) =
    total (List.range N) (fun x => atRadius N f x (u-v+(v-u))) := by
  let k : Int := 2*W - u - v
  have hk : 0 ≤ k := by unfold k; omega
  have hk' : k ≤ ((2*W:Nat):Int) := by unfold k; omega
  refine Eq.trans ?_ (Eq.trans (extend (cross N f u v) N (2*W) k hk hk' (cross_zero N f u v)) ?_)
  · apply total_congr; intro y _
    unfold cross stripe k
    congr 2 <;> omega
  · apply total_congr; intro x _
    exact cross_pair N f u v x

private theorem sum_stripe (N W : Nat) (f : Nat → Nat) (u : Nat) (hu : u < W) :
    total (List.range (N+2*W)) (fun y => stripe N W f y u) = total (List.range N) f := by
  let k : Int := 2*W - 2*u
  have hk : 0 ≤ k := by unfold k; omega
  have hk' : k ≤ ((2*W:Nat):Int) := by unfold k; omega
  refine Eq.trans ?_ (Eq.trans (extend (pad N f) N (2*W) k hk hk' (pad_zero N f)) ?_)
  · apply total_congr; intro y _
    unfold stripe k
    congr 1; omega
  · apply total_congr; intro x hx
    rw [List.mem_range] at hx
    simp only [pad, if_pos (show 0 ≤ (x:Int) ∧ (x:Int)< N from by omega)]
    rfl

private theorem split_law (S : List Nat) (W : Nat) (F : Nat → Nat) :
    total (S.flatMap fun u => (List.range W).map fun v => (u-v)+(v-u)) F =
    total S (fun u => total (List.range W) (fun v => F (u-v+(v-u)))) := by
  induction S with
  | nil => rfl
  | cons u S ih =>
    rw [List.flatMap_cons,total_append,total_cons,ih]
    simp only [total,List.map_map,Function.comp_def]

private theorem pair_exchange (xs ys : List Nat) (F : Nat → Nat → Nat → Nat) :
    total xs (fun x => total ys (fun y => total ys (F x y))) =
    total ys (fun y => total ys (fun z => total xs (fun x => F x y z))) := by
  rw [exchange xs ys (fun x y => total ys (F x y))]
  apply total_congr
  intro y _
  exact exchange xs ys (fun x z => F x y z)

/-- Exact finite autocorrelation identity, with no factor lost to parity. -/
theorem identity (N W : Nat) (f : Nat → Nat) :
    ((List.range (N+2*W)).map (fun y => ((List.range W).map (stripe N W f y)).sum ^ 2)).sum =
    ((List.range N).map fun c => ((law W).map (atRadius N f c)).sum).sum := by
  change total (List.range (N+2*W)) (fun y => (total (List.range W) (stripe N W f y))^2) =
    total (List.range N) (fun c => total (law W) (atRadius N f c))
  simp only [← square_sum, law, Law.radii, split_law]
  rw [pair_exchange (List.range (N+2*W)) (List.range W)
      (fun y u v => stripe N W f y u * stripe N W f y v)]
  rw [pair_exchange (List.range N) (List.range W)
      (fun c u v => atRadius N f c (u-v+(v-u)))]
  apply total_congr
  intro u hu
  apply total_congr
  intro v hv
  exact fixed N W f u v (List.mem_range.mp hu) (List.mem_range.mp hv)

/-- Total weighted mass over ordered pairs for one scale. -/
theorem weighted (N W : Nat) (f : Nat → Nat) :
    ((List.range N).map f).sum ^ 2 * W ^ 2 ≤
    (N+2*W) * ((List.range N).map fun c => ((law W).map (atRadius N f c)).sum).sum := by
  have count : total (List.range (N+2*W)) (fun y => total (List.range W) (stripe N W f y)) =
      W * total (List.range N) f := by
    rw [exchange]
    refine Eq.trans (b := total (List.range W) (fun _ => total (List.range N) f)) ?_ ?_
    · apply total_congr
      intro u hu
      exact sum_stripe N W f u (List.mem_range.mp hu)
    · rw [total_const, List.length_range]
  rw [← identity, Nat.mul_comm _ (W^2), ← Nat.mul_pow]
  unfold total at count
  rw [← count]
  simpa only [List.length_range] using cauchy (List.range (N+2*W))
    (fun y => ((List.range W).map (stripe N W f y)).sum)

#print axioms law_length
#print axioms cauchy
#print axioms identity
#print axioms weighted

end Crease.Credits.Avg
