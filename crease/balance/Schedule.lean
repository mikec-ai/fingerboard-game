import Decay

/-! A single mask schedule from a collection of good finite masks.
No bound on the jumps between admissible bases is needed. -/

namespace Crease.Balance
open Filter Topology
noncomputable section

private theorem mask_base (m : Mask) : 1 < (m.M:ℝ) :=
  Nat.one_lt_cast.mpr m.base

/-- Multiplier of the budget N / P^d when refining by m. -/
private noncomputable def gainAt (m : Mask) (d : ℝ) : ℝ := (m.K:ℝ) / (m.M:ℝ)^d

private theorem gainAt_pos (m : Mask) (d : ℝ) : 0 < gainAt m d :=
  div_pos (Nat.cast_pos.mpr m.nonempty)
    (Real.rpow_pos_of_pos (zero_lt_one.trans (mask_base m)) d)

/-- Repeating a mask increases the budget for the next stage geometrically.
The first stage is a warm-up and has no initial budget requirement. -/
private theorem budget_schedule {t : ℕ → ℝ} (inc : StrictMono t) (m : ℕ → Mask)
    (room : ∀ k, ((m k).M:ℝ) ^ t (k+1) < (m k).K) :
    ∃ (j : ℕ → ℕ) (B : ℕ → ℝ → ℝ), Tendsto j atTop atTop ∧
      (∀ d, B 0 d = 1) ∧
      (∀ n d, B (n+1) d = B n d * gainAt (m (j n)) d) ∧
      ∀ n, 0 < j n → ((m (j n)).M:ℝ)^t (j n) ≤ B n (t (j n)) := by
  let next (k : ℕ) (b : ℝ → ℝ) := fun d => b d * gainAt (m k) d
  let ready (k : ℕ) (b : ℝ → ℝ) :=
    ((m (k+1)).M:ℝ)^t (k+1) ≤ next k b (t (k+1))
  classical
  let step (x : ℕ × (ℝ → ℝ)) :=
    (if ready x.1 x.2 then x.1+1 else x.1, next x.1 x.2)
  let plan : ℕ → ℕ × (ℝ → ℝ) := Nat.rec (0, fun _ => 1) (fun _ => step)
  let j (n : ℕ) := (plan n).1
  let B (n : ℕ) := (plan n).2
  have jb (n : ℕ) : j (n+1) = if ready (j n) (B n) then j n + 1 else j n := rfl
  have bb (n : ℕ) (d : ℝ) : B (n+1) d = B n d * gainAt (m (j n)) d := rfl
  have pos (n : ℕ) (d : ℝ) : 0 < B n d := by
    induction n with
    | zero => exact zero_lt_one
    | succ n ih => rw [bb]; exact mul_pos ih (gainAt_pos _ _)
  have improve (k : ℕ) (d : ℝ) (hd : d ≤ t (k+1)) : 1 < gainAt (m k) d :=
    (one_lt_div (Real.rpow_pos_of_pos (zero_lt_one.trans (mask_base (m k))) d)).mpr
      ((Real.rpow_le_rpow_of_exponent_le (mask_base (m k)).le hd).trans_lt (room k))
  refine ⟨j,B,?_,fun _ => rfl,bb,?_⟩
  · have mono : Monotone j := monotone_nat_of_le_succ (fun n => by
      rw [jb]; split <;> omega)
    apply mono.tendsto_atTop_atTop
    intro k
    induction k with
    | zero => exact ⟨0, Nat.zero_le _⟩
    | succ k ih =>
      obtain ⟨n, hn⟩ := ih
      by_contra! stuck
      have const (l : ℕ) : j (n+l) = k :=
        le_antisymm (Nat.le_of_lt_succ (stuck (n+l))) (hn.trans (mono (Nat.le_add_right _ _)))
      let d := t (k+1)
      have grows (l : ℕ) : B (n+l) d = B n d * gainAt (m k) d ^ l := by
        induction l with
        | zero => simp
        | succ l ih => rw [← Nat.add_assoc, bb, ih, const, pow_succ, mul_assoc]
      obtain ⟨l,hl⟩ := pow_unbounded_of_one_lt
        (((m (k+1)).M:ℝ)^d / B n d) (improve k d le_rfl)
      have paid : ((m (k+1)).M:ℝ)^d ≤ B (n+l+1) d := by
        rw [Nat.add_assoc, grows]
        have h := (div_lt_iff₀ (pos n d)).mp hl
        rw [mul_comm] at h
        exact h.le.trans (mul_le_mul_of_nonneg_left
          (pow_le_pow_right₀ (improve k d le_rfl).le (Nat.le_succ l)) (pos n d).le)
      have r : ready (j (n+l)) (B (n+l)) := by
        unfold ready
        rw [const]
        rw [bb, const] at paid
        exact paid
      have h := jb (n+l)
      rw [if_pos r, const] at h
      exact (stuck (n+l+1)).ne h
  · intro n
    induction n with
    | zero => exact fun h => (Nat.lt_irrefl 0 h).elim
    | succ n ih =>
      rw [jb]
      split
      · intro _
        assumption
      · intro h
        rw [bb]
        exact (ih h).trans (le_mul_of_one_le_right (pos n _).le
          (improve _ _ (inc (Nat.lt_succ_self _)).le).le)

/-- The same sequence of good masks pays every subcritical exponent.
The lag by one level matches the hypothesis of the Fourier decay theorem. -/
theorem schedule_masks (Good : Mask → Prop) {D : ℝ} (hD : 0 < D)
    (avail : ∀ d : ℝ, 0 < d → d < D → ∃ m : Mask, Good m ∧ (m.M:ℝ)^d < m.K) :
    ∃ masks : ℕ → Mask, (∀ n, Good (masks n)) ∧
      ∀ a : ℕ → Level, a 0 = root →
        (∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) →
        ∀ d : ℝ, 0 < d → d < D → ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N := by
  obtain ⟨t, inc, ht, lim⟩ := exists_seq_strictMono_tendsto' hD
  choose m hm room using fun k : ℕ => avail (t (k+1)) (ht (k+1)).1 (ht (k+1)).2
  obtain ⟨j,B,top,init,update,paid⟩ := budget_schedule inc m room
  refine ⟨fun n => m (j n), fun n => hm (j n), ?_⟩
  intro a start step d _ hd
  have account (n : ℕ) (s : ℝ) : B n s = ((a n).N:ℝ) / ((a n).P:ℝ)^s := by
    induction n with
    | zero => simp [init, start, root]
    | succ n ih =>
      obtain ⟨f,hf⟩ := step n
      rw [update, ih, hf]
      simp only [refineLevel, Nat.cast_mul, Real.mul_rpow (Nat.cast_nonneg _) (Nat.cast_nonneg _),
        gainAt, div_mul_div_comm]
  filter_upwards [top.eventually (eventually_gt_atTop 0),
    (lim.comp top).eventually (lt_mem_nhds hd)] with n hn hi
  have le : d ≤ t (j n) := le_of_lt hi
  have hp : 1 ≤ ((a (n+1)).P:ℝ) := by
    exact_mod_cast (a (n+1)).nonempty.trans_le (a (n+1)).size
  refine (Real.rpow_le_rpow_of_exponent_le hp le).trans ?_
  have h := paid n hn
  rw [account] at h
  have p : 0 < ((a n).P:ℝ) := Nat.cast_pos.mpr ((a n).nonempty.trans_le (a n).size)
  obtain ⟨f,hf⟩ := step n
  rw [hf]
  change (((a n).P * (m (j n)).M:ℕ):ℝ)^t (j n) ≤ (a n).N
  rw [Nat.cast_mul, Real.mul_rpow p.le (Nat.cast_nonneg _), mul_comm]
  exact (le_div_iff₀ (Real.rpow_pos_of_pos p _)).mp h

#print axioms schedule_masks

end
end Crease.Balance
