import SourceRelayLanes
import SourceLaneCount

/-! All retained tuples at the reduced budget. The pin code works
for covers as well as partitions, and all choices of retained lanes. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {d r m g K : ℕ} {c : ℝ}

theorem log_side (d r : ℕ) :
    log ((d:ℝ)*↑(r*(d*r))) = log (d*r : ℕ) + log (d*r : ℕ) := by
  rw [← Nat.cast_mul,← Nat.mul_assoc,Nat.cast_mul]
  rcases eq_or_ne (d*r) 0 with h|h
  · simp [h]
  exact log_mul (by positivity) (by positivity)

private theorem reduced_exp {q : ℕ} (hc : 0 < c) (pm : 0 < m)
    (qg : q ≤ g) (drop : K ≤ q * quota c m) :
    ((↑((4*m+1)^(g-q) : ℕ)):ℝ) ≤ exp (g*(log m+5) - log 2/c*K) := by
  have gm : (1:ℝ) ≤ m := by exact_mod_cast pm
  have lm := log_nonneg gm
  have l := log_pos (by norm_num : (1:ℝ)<2)
  have sm : log (4*m+1 : ℝ) ≤ log m + 5 := calc
    _ ≤ log (5*m : ℝ) := log_le_log (by positivity) (by linarith)
    _ = log m + log 5 := by rw [log_mul (by norm_num) (by positivity), add_comm]
    _ ≤ _ := by linarith [log_le_sub_one_of_pos (by norm_num : (0:ℝ)<5)]
  have cap : (quota c m:ℝ) ≤ c*(log m/log 2) := Nat.floor_le (a:=c*(log m/log 2)) (mul_nonneg hc.le (div_nonneg lm l.le))
  have kg : log 2/c*K ≤ (q:ℝ)*log m := calc
    _ ≤ log 2/c*((q:ℝ)*quota c m) :=
      mul_le_mul_of_nonneg_left (by exact_mod_cast drop) (by positivity)
    _ ≤ log 2/c*((q:ℝ)*(c*(log m/log 2))) := by gcongr
    _ = _ := by field_simp; ring
  push_cast
  apply (log_le_iff_le_exp (by positivity)).mp
  rw [log_pow]
  apply (mul_le_mul_of_nonneg_left sm (Nat.cast_nonneg (g-q))).trans
  rw [Nat.cast_sub qg]
  linarith [Nat.cast_nonneg (α:=ℝ) q]

def prints (d : ℕ) (c : ℝ) (n g : ℕ) (v : Fin d → Word n) :=
  ∃ r : ℕ, ∃ eq : n = r*(d*r), ∃ p : Plan (d*r),
    legal (quota c (d*r)) p ∧ price p ≤ g ∧ output p = display (eq ▸ v)

theorem lane_count (hd : 0 < d) (hc : 0 < c) :
    Lane.Count (prints d c) (1/2) 5 (log 2/c) := by
  intro G
  refine Eventually.of_forall ?_
  intro n g K D valid
  rcases D.eq_empty_or_nonempty with rfl|⟨w,hw⟩
  · rw [card_empty,Nat.cast_zero]
    exact (exp_pos _).le
  obtain ⟨room,v,big,⟨r,rfl,p,ok,fee,out⟩,_⟩ := valid w hw
  have pm : 0 < d*r := Nat.pos_of_ne_zero (by intro eq; rw [eq,Nat.mul_zero] at room; omega)
  have k : K ≤ g * quota c (d*r) := by
    rw [← omitted_card,← out] at big
    exact big.trans ((card_filter_le _ _).trans ((serves_le p).trans
      ((total_weight ok).trans (Nat.mul_le_mul_right _ fee))))
  have ex : ∃ t, K ≤ t * quota c (d*r) := ⟨g,k⟩
  have step := projected_count (w:=K) (B:=quota c (d*r)) (t:=g) (q:=Nat.find ex)
    (D.image (view G)) (rows r G) (fun _ h => Nat.find_min' ex h) (by
      intro y hy
      obtain ⟨u,hu,rfl⟩ := mem_image.mp hy
      obtain ⟨_,z,hK,⟨s,eq,t,leg,ht,hz⟩,rfl⟩ := valid u hu
      have e : r = s := Nat.mul_self_inj.mp (Nat.eq_of_mul_eq_mul_left hd (by
        rw [Nat.mul_left_comm d r, Nat.mul_left_comm d s]; exact eq))
      subst s
      refine ⟨t,leg,ht,?_,?_⟩
      · rw [hz,omitted_card]; exact hK
      · rw [hz,display_view])
  rw [card_image_of_injective _ (view_inj G)] at step
  apply (Nat.cast_le.mpr step).trans
  apply (reduced_exp hc pm (Nat.find_min' ex k) (Nat.find_spec ex)).trans
  rw [exp_le_exp,log_side]
  have lm : 0 ≤ log (d*r:ℕ) := log_nonneg (by exact_mod_cast pm)
  linarith [mul_nonneg (show 0 ≤ (4:ℝ)*d+3 by positivity) (add_nonneg lm lm)]

end
end Crease.Law.Relay
