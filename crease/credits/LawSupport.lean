import Law

/-!
Study 019. Distinguish the weighted law used for scoring from the small
list of candidate radii used at the choice step.
-/
namespace Crease.Credits.Law

def candidates (widths : List Nat) : List Draw :=
  widths.flatMap fun w => (List.range w).map fun r => (w,r)

def legal (t : Nat) (D hist : List Draw) : List Draw → Prop
  | [] => True
  | x::xs => x ∈ D ∧ allowed t hist x = true ∧ legal t D (x::hist) xs

def scales (N t : Nat) : List Nat :=
  (List.range t).map fun i => N / t^(2*(i+1))

def mass : List Nat → Nat
  | [] => 1
  | w::ws => w*w*mass ws

def repeats (widths : List Nat) (w : Nat) : Nat :=
  mass widths / (w*w)

theorem radius_mem {w r : Nat} : r ∈ radii w ↔ r < w := by
  simp only [radii, List.mem_flatMap, List.mem_map, List.mem_range]
  constructor
  · rintro ⟨a, ha, b, hb, rfl⟩
    omega
  intro h
  exact ⟨r, h, 0, by omega, by omega⟩

theorem candidate_mem {widths : List Nat} {x : Draw} :
    x ∈ candidates widths ↔ x.1 ∈ widths ∧ x.2 < x.1 := by
  simp only [candidates, List.mem_flatMap, List.mem_map, List.mem_range]
  constructor
  · rintro ⟨w, hw, y, hy, rfl⟩
    exact ⟨hw, hy⟩
  rintro ⟨hw, hy⟩
  exact ⟨_, hw, _, hy, rfl⟩

theorem support {copies : Nat → Nat} {widths : List Nat}
    (pos : ∀ w ∈ widths, 0 < copies w) (r : Draw) :
    r ∈ sample copies widths ↔ r ∈ candidates widths := by
  rw [candidate_mem]
  simp only [sample, block, List.mem_flatMap, List.mem_range, List.mem_map, radius_mem]
  constructor
  · rintro ⟨w, hw, _, _, y, hy, rfl⟩
    exact ⟨hw, hy⟩
  rintro ⟨hw, hy⟩
  exact ⟨_, hw, 0, pos _ hw, _, hy, rfl⟩

theorem mass_pos {ws : List Nat} (positive : ∀ w ∈ ws, 0 < w) :
    0 < mass ws := by
  induction ws with
  | nil => exact Nat.zero_lt_one
  | cons w ws ih =>
    have hw := positive w (by simp)
    exact Nat.mul_pos (Nat.mul_pos hw hw) (ih fun v hv => positive v (by simp [hv]))

theorem equal (ws : List Nat) : ∀ w ∈ ws, repeats ws w * (w*w) = mass ws := by
  intro w hw
  unfold repeats
  apply Nat.div_mul_cancel
  induction ws with
  | nil => simp at hw
  | cons v vs ih =>
    rcases List.mem_cons.mp hw with rfl | hv
    · exact Nat.dvd_mul_right _ _
    · exact Nat.dvd_mul_left_of_dvd (ih hv) _

theorem repeats_pos {ws : List Nat} (positive : ∀ w ∈ ws, 0 < w) :
    ∀ w ∈ ws, 0 < repeats ws w := by
  intro w hw
  have h := equal ws w hw
  have hM := mass_pos positive
  by_cases hn : 0 < repeats ws w
  · exact hn
  have hz : repeats ws w = 0 := by omega
  rw [hz, Nat.zero_mul] at h
  omega

theorem scale_count (N t : Nat) : (scales N t).length = t := by
  simp [scales]

variable {J N t : Nat}

theorem scales_wide (ht : 0 < t) (hN : t^(2*t+1) ≤ N) :
    ∀ w ∈ scales N t, t ≤ w := by
  intro w hw
  obtain ⟨i, hi, rfl⟩ := List.mem_map.mp hw
  have hil := List.mem_range.mp hi
  apply (Nat.le_div_iff_mul_le (Nat.pow_pos ht)).mpr
  rw [← Nat.pow_succ']
  exact Nat.le_trans (Nat.pow_le_pow_right ht (by omega)) hN

theorem scales_upper (hJ : 257 ≤ J) (ht : t = J^7) :
    ∀ w ∈ scales N t, 2*w*(J*J+2*J) ≤ N := by
  intro w hw
  obtain ⟨i, _, rfl⟩ := List.mem_map.mp hw
  have Jpos : 0 < J := by omega
  have tpos : 0 < t := ht ▸ Nat.pow_pos Jpos
  have p : 2*(J*J+2*J) ≤ t^(2*(i+1)) := by
    have h2 : 2*J ≤ J*J := Nat.mul_le_mul_right J (by omega)
    have h3 : 4*(J*J) ≤ J*(J*J) := Nat.mul_le_mul_right _ (by omega)
    have h4 : 2*(J*J+2*J) ≤ J*(J*J) := by omega
    rw [← Nat.pow_two, ← Nat.pow_succ'] at h4
    have h5 : J^3 ≤ t := ht ▸ Nat.pow_le_pow_right Jpos (by decide : 3 ≤ 7)
    have h6 : t^1 ≤ t^(2*(i+1)) := Nat.pow_le_pow_right tpos (by omega)
    rw [Nat.pow_one] at h6
    rw [← Nat.pow_two]
    exact Nat.le_trans (Nat.le_trans h4 h5) h6
  rw [Nat.mul_comm 2, Nat.mul_assoc]
  exact Nat.le_trans (Nat.mul_le_mul_left _ p) (Nat.div_mul_le_self _ _)

private theorem gap (N i j : Nat) (lt : i < j) (ht : 0 < t) :
    t*t*(N / t^(2*(j+1))) ≤ N / t^(2*(i+1)) := by
  have hpow : t^(2*(i+1)+2) ≤ t^(2*(j+1)) :=
    Nat.pow_le_pow_right ht (by omega)
  have smaller := Nat.div_le_div_left (a:=N) hpow (Nat.pow_pos ht)
  rw [Nat.pow_add, Nat.pow_two, ← Nat.div_div_eq_div_mul] at smaller
  exact Nat.le_trans (Nat.mul_le_mul_left _ smaller) (Nat.mul_div_le _ _)

theorem scales_nodup (ht : 2 ≤ t) (hN : t^(2*t+1) ≤ N) : (scales N t).Nodup := by
  have hp : 0 < t := by omega
  apply List.pairwise_map.mpr
  apply List.Pairwise.imp_of_mem _ List.pairwise_lt_range
  intro i j _ hj lt
  have h₁ := gap N i j lt hp
  have h₂ : t ≤ N / t^(2*(j+1)) := scales_wide hp hN _ (List.mem_map_of_mem hj)
  have h₃ := Nat.mul_lt_mul_of_pos_right
    (show 1 < t*t from Nat.lt_of_lt_of_le (by decide : 1 < 2*2) (Nat.mul_le_mul ht ht))
    (Nat.lt_of_lt_of_le hp h₂)
  rw [Nat.one_mul] at h₃
  exact Nat.ne_of_gt (Nat.lt_of_lt_of_le h₃ h₁)

theorem scales_gap (ht : 0 < t) {a b : Nat} (ha : a ∈ scales N t)
    (hb : b ∈ scales N t) (ne : a ≠ b) :
    t*t*a ≤ b ∨ t*t*b ≤ a := by
  obtain ⟨i, _, rfl⟩ := List.mem_map.mp ha
  obtain ⟨j, _, rfl⟩ := List.mem_map.mp hb
  have ij : i ≠ j := by rintro rfl; exact ne rfl
  cases Nat.lt_or_gt_of_ne ij with
  | inl h => exact Or.inr (gap N i j h ht)
  | inr h => exact Or.inl (gap N j i h ht)

theorem legal_mem {hist xs : List Draw} {widths : List Nat}
    (h : legal t (candidates widths) hist xs) :
    ∀ x ∈ xs, x.1 ∈ widths ∧ x.2 < x.1 ∧ x.1 ≤ x.2*t ∧ x.1 ∉ hist.map Prod.fst := by
  induction xs generalizing hist with
  | nil => simp
  | cons x xs ih =>
    obtain ⟨h₁,h₂,h₃⟩ := h
    obtain ⟨hx,hy⟩ := candidate_mem.mp h₁
    have ha : x.1 ∉ hist.map Prod.fst ∧ x.1 ≤ x.2*t := of_decide_eq_true h₂
    intro y hmem
    rcases List.mem_cons.mp hmem with rfl | tail
    · exact ⟨hx,hy,ha.2,ha.1⟩
    · obtain ⟨aa,bb,cc,dd⟩ := ih h₃ y tail
      exact ⟨aa,bb,cc, fun hy => dd (by simp [hy])⟩

private theorem apart {x y : Draw} (ht : 0 < t) (small : x.2 < x.1)
    (large : y.1 ≤ y.2*t) (gap : t*t*x.1 ≤ y.1) :
    t*x.2 < y.2 := by
  apply Nat.lt_of_mul_lt_mul_left (a := t)
  rw [← Nat.mul_assoc, Nat.mul_comm t y.2]
  exact Nat.lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_left small (Nat.mul_pos ht ht))
    (Nat.le_trans gap large)

theorem separated (hs : 8 ≤ t) (_hN : t^(2*t+1) ≤ N) {hist xs : List Draw}
    (h : legal t (candidates (scales N t)) hist xs) :
    xs.Pairwise (fun x y => t*x.2 < y.2 ∨ t*y.2 < x.2) := by
  have ht : 0 < t := by omega
  induction xs generalizing hist with
  | nil => exact List.Pairwise.nil
  | cons x xs ih =>
    obtain ⟨xw,xr,xt,_⟩ := legal_mem h x (by simp)
    apply List.pairwise_cons.mpr
    refine ⟨?_, ih h.2.2⟩
    intro y yt
    obtain ⟨yw,yr,yt,ne⟩ := legal_mem h.2.2 y yt
    have diff : x.1 ≠ y.1 := by intro e; exact ne (by simp [e])
    rcases scales_gap ht xw yw diff with hxy | hyx
    · exact Or.inl (apart ht xr yt hxy)
    · exact Or.inr (apart ht yr xt hyx)

theorem radius_lower (ht : 0 < t) {hist xs : List Draw}
    (h : legal t (candidates (scales N t)) hist xs) :
    ∀ x ∈ xs, N / t^(2*t+1) ≤ x.2 := by
  intro x hx
  obtain ⟨mem,_,h₁,_⟩ := legal_mem h x hx
  obtain ⟨i, hi, eq⟩ := List.mem_map.mp mem
  have idx := List.mem_range.mp hi
  rw [← eq] at h₁
  have smaller : N / t^(2*t) ≤ x.2 * t := Nat.le_trans
    (Nat.div_le_div_left (Nat.pow_le_pow_right ht (by omega)) (Nat.pow_pos ht)) h₁
  rw [Nat.pow_succ, ← Nat.div_div_eq_div_mul]
  exact (Nat.div_le_iff_le_mul ht).mpr (by omega)

theorem positive_radius (ht : 0 < t) (hN : t^(2*t+1) ≤ N) {hist xs : List Draw}
    (h : legal t (candidates (scales N t)) hist xs) :
    ∀ x ∈ xs, 0 < x.2 := fun x hx =>
  Nat.lt_of_lt_of_le (Nat.div_pos hN (Nat.pow_pos ht)) (radius_lower ht h x hx)

/-- A sufficient gap to the smallest radius. The expression on the left
covers the binary setup and tail after the physical six-fold scaling. -/
theorem clearance {C : Nat} (ht : 0 < t) (hN : t^(2*t+1) ≤ N) (hC : 2*t^(2*t+1) ≤ C)
    {hist xs : List Draw} (h : legal t (candidates (scales N t)) hist xs) :
    ∀ x ∈ xs, 9*((N+C-1)/C-1)+2 < 6*x.2 := by
  have hp := Nat.pow_pos (n:=2*t+1) ht
  have cpos : 0 < C := by omega
  have ceil : (N+C-1)/C ≤ N/C+1 := by
    apply (Nat.div_le_iff_le_mul cpos).mpr
    have h₁ := Nat.mod_add_div N C
    have h₂ := Nat.mod_lt N cpos
    rw [Nat.succ_mul, Nat.mul_comm (N/C) C]
    omega
  have twice : 2*(N/C) ≤ N/t^(2*t+1) := by
    apply (Nat.le_div_iff_mul_le hp).mpr
    rw [Nat.mul_comm 2, Nat.mul_assoc]
    exact Nat.le_trans (Nat.mul_le_mul_left _ hC) (Nat.div_mul_le_self _ _)
  intro x hx
  have pos := positive_radius ht hN h x hx
  have enough := radius_lower ht h x hx
  omega

#print axioms radius_mem
#print axioms candidate_mem
#print axioms support
#print axioms mass_pos
#print axioms equal
#print axioms repeats_pos
#print axioms scale_count
#print axioms scales_wide
#print axioms scales_upper
#print axioms scales_nodup
#print axioms scales_gap
#print axioms legal_mem
#print axioms separated
#print axioms radius_lower
#print axioms positive_radius
#print axioms clearance

end Crease.Credits.Law
