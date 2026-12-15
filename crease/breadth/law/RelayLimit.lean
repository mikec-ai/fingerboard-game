import RelayPartition
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Convert the charged deterministic bound to a uniform statement
    at every large integer size, not just perfect dyadic alignments. -/
namespace Crease.Law.Relay
open Finset Filter Topology
noncomputable section
variable {m k W : ℕ} {c d e : ℝ}

def width (m : ℕ) : ℝ := Real.logb 2 m
def quota (c : ℝ) (m : ℕ) := ⌊c * width m⌋₊

theorem width_top : Tendsto width atTop atTop :=
  (Real.tendsto_logb_atTop (by norm_num : (1:ℝ)<2)).comp tendsto_natCast_atTop_atTop

theorem quota_top (hc : 0 < c) : Tendsto (quota c) atTop atTop :=
  tendsto_nat_floor_atTop.comp (width_top.const_mul_atTop hc)

theorem quota_ratio (hc : 0 < c) :
    Tendsto (fun m => (quota c m:ℝ) / width m) atTop (𝓝 c) :=
  (tendsto_nat_floor_mul_div_atTop hc.le).comp width_top

theorem quota_safe (hc : 0 < c) (hd : 0 < d) (hd' : d < 1) :
    ∀ᶠ m : ℕ in atTop, c * quota d m ≤ (quota c m : ℝ) := by
  have small := ((quota_ratio hd).const_mul c).eventually_lt (quota_ratio hc)
    (mul_lt_of_lt_one_right hc hd')
  filter_upwards [small,width_top.eventually (eventually_gt_atTop 0)] with m h hl
  rw [← mul_div_assoc] at h
  exact ((div_lt_div_iff_of_pos_right hl).mp h).le

private theorem effective (W : ℕ) (hd : 0 < d) :
    Tendsto (fun m => width m / ((quota d m - W + 1 : ℕ) : ℝ)) atTop (𝓝 (1/d)) := by
  have hl : Tendsto (fun m => (quota d m:ℝ) / width m + (1-(W:ℝ))/width m)
      atTop (𝓝 (d+0)) := (quota_ratio hd).add (width_top.const_div_atTop _)
  rw [add_zero] at hl
  refine (tendsto_const_nhds.div hl hd.ne').congr' ?_
  filter_upwards [(quota_top hd).eventually (eventually_ge_atTop W)] with m hm
  simp only [Pi.div_apply,Nat.cast_add,Nat.cast_one,Nat.cast_sub hm]
  rw [← add_div,one_div,inv_div]
  congr 1
  ring

private theorem useful (c d : ℝ) (k : ℕ) (hd : d < 1) :
    Tendsto (fun m : ℕ =>
      (1 + (k:ℝ)*4)*width m/m + (2*c)*(width m)^2/(m:ℝ)^(1-d))
      atTop (𝓝 0) := by
  have h1 : Tendsto (fun m : ℕ => Real.log m/m) atTop (𝓝 0) :=
    (isLittleO_log_rpow_atTop (by norm_num : (0:ℝ)<1)).tendsto_div_nhds_zero.comp
      tendsto_natCast_atTop_atTop |>.congr (fun _ => by simp)
  have h2 : Tendsto (fun m : ℕ => (Real.log m)^2 / (m:ℝ)^(1-d)) atTop (𝓝 0) :=
    ((isLittleO_log_rpow_rpow_atTop (2:ℝ) (sub_pos.mpr hd)).tendsto_div_nhds_zero.comp
      tendsto_natCast_atTop_atTop).congr (fun _ => by simp [Function.comp_def,Real.rpow_two])
  have h := (h1.const_mul ((1+(k:ℝ)*4) / Real.log 2)).add
    (h2.const_mul (2*c/(Real.log 2)^2))
  simp only [mul_zero,zero_add] at h
  refine h.congr (fun m => ?_)
  unfold width Real.logb
  simp only [div_eq_mul_inv,mul_pow]
  ring

private theorem pow_bound (hm : 0 < (m:ℝ)) (hd : 0 < d) (hw : 0 < width m) :
    ((2 ^ (quota d m + 1) - 1 : ℕ) : ℝ) ≤ 2*(m:ℝ)^d := by
  calc
    _ ≤ ((2 ^ (quota d m + 1) : ℕ) : ℝ) := by exact_mod_cast Nat.sub_le _ 1
    _ = 2 * (2:ℝ)^(quota d m:ℝ) := by
      rw [Real.rpow_natCast]
      push_cast
      rw [pow_succ, mul_comm]
    _ ≤ 2 * (2:ℝ)^(d*width m) := mul_le_mul_of_nonneg_left
      (Real.rpow_le_rpow_of_exponent_le (by norm_num) (Nat.floor_le (mul_pos hd hw).le)) (by norm_num)
    _ = 2 * (m:ℝ)^d := by
      rw [mul_comm d,Real.rpow_mul (by norm_num : (0:ℝ)≤2),
        show (2:ℝ)^width m = m from Real.rpow_logb (by norm_num) (by norm_num) hm]

private theorem overhead (k : ℕ) (hc : 0 < c) (hd : 0 < d) (hd' : d < 1) (he : 0 < e) :
    ∀ᶠ m : ℕ in atTop,
      ((m + m*(2^(quota d m+1)-1)*quota c m + m*(2*(k-1))*2:ℕ):ℝ) * width m/(m:ℝ)^2 < e := by
  filter_upwards [(useful c d k hd').eventually (gt_mem_nhds he),
      width_top.eventually (eventually_gt_atTop 0),eventually_gt_atTop 0] with m bound hw hm
  have pos : 0 < (m:ℝ) := by exact_mod_cast hm
  have q : (quota c m:ℝ) ≤ c*width m := Nat.floor_le (mul_pos hc hw).le
  have s : ((k-1 : ℕ):ℝ) ≤ (k:ℝ) := by exact_mod_cast Nat.sub_le k 1
  apply lt_of_le_of_lt _ bound
  calc
    _ ≤ ((m:ℝ) + m*(2*(m:ℝ)^d)*(c*width m) + m*(2*(k:ℝ))*2)*width m/(m:ℝ)^2 := by
      simp only [Nat.cast_add,Nat.cast_mul,Nat.cast_ofNat]
      have y := pow_bound pos hd hw
      gcongr
    _ = _ := by
      rw [Real.rpow_sub pos,Real.rpow_one]
      have z := Real.rpow_pos_of_pos pos d
      field_simp
      ring

/-- Uniform construction at the actual physical quota floor(c log₂ m).
Any fee sum below b pins-per-log-unit eventually gives any larger budget
a, at every size, including offsets chosen after reading the target. -/
theorem normalized_partition_on {a b : ℝ} (hc : 0 < c) (hb : 0 ≤ b) (ab : b < a)
    (hk : 0 < k) (f : Tile k → ℕ) (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : (∑ x, 2^(W - f x)) ≤ (2:ℕ)^W) (budget : ∀ x, (x.card:ℝ) ≤ c*f x) :
    ∀ᶠ m : ℕ in atTop, ∀ (X : Matrix m) (off : Fin m → Fin m) (g : Finset (Fin m)),
      (∀ i a, (i,a) ∈ X → i ∈ g) →
      (∀ i, (off i).val < k) →
      (↑(∑ i ∈ g, mass f (aligned k X off i)) : ℝ) ≤ b * (m:ℝ)^2 →
      ∃ p : Plan m, legal (quota c m) p ∧ (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧
        output p = X ∧ area p = X.card ∧ (price p:ℝ)*width m/(m:ℝ)^2 < a := by
  have ha := hb.trans_lt ab
  obtain ⟨d,db,dl⟩ := exists_between ((div_lt_one ha).mpr ab)
  have hd := (div_nonneg hb ha.le).trans_lt db
  have hav : b*(1/d) < a := by
    rw [← mul_div_assoc,mul_one,div_lt_iff₀ hd,mul_comm]
    exact (div_lt_iff₀ ha).mp db
  obtain ⟨b',lt,lt'⟩ := exists_between hav
  filter_upwards [(quota_top hd).eventually (eventually_ge_atTop W),
      quota_safe hc hd dl,(quota_top hd).eventually (eventually_gt_atTop 0),
      (quota_top hc).eventually (eventually_gt_atTop 0),
      (tendsto_order.mp ((effective W hd).const_mul b)).2 b' lt,
      overhead k hc hd dl (sub_pos.mpr lt'),width_top.eventually (eventually_gt_atTop 0),
      eventually_gt_atTop 0] with m ws safe ps pb asym tail wh hm
  intro X off g active small cost
  have bg (x : Tile k) : quota d m * x.card ≤ quota c m * f x := by
    have h : (quota d m:ℝ) * x.card ≤ quota c m * (f x:ℝ) := calc
      _ ≤ (quota d m:ℝ) * (c * f x) := by gcongr; exact budget x
      _ = c*quota d m * (f x:ℝ) := by ring
      _ ≤ _ := by gcongr
    exact_mod_cast h
  obtain ⟨p,ok,nz,out,seen,fp⟩ := partition_on X off g active hk small f hf bound kraft bg ps pb ws
  refine ⟨p,ok,nz,out,seen,?_⟩
  let y := (∑ i ∈ g, mass f (aligned k X off i))
  let E := quota d m - W + 1
  let Q := m + m*(2^(quota d m+1)-1)*quota c m + m*(2*(k-1))*2
  have hp : price p ≤ y / E + Q := by simpa [y,E,Q,add_assoc] using fp
  have pm : 0 < (m:ℝ) := by exact_mod_cast hm
  have pe : 0 < (E:ℝ) := by unfold E; positivity
  calc
    _ ≤ ((↑(y/E):ℝ)+Q)*width m/(m:ℝ)^2 := by
      have hz : (price p:ℝ) ≤ ↑(y/E)+(Q:ℝ) := by exact_mod_cast hp
      gcongr
    _ = (↑(y/E):ℝ)*width m/(m:ℝ)^2 + (Q:ℝ)*width m/(m:ℝ)^2 := by ring
    _ < b'+(a-b') := by
      apply add_lt_add _ tail
      refine lt_of_le_of_lt ?_ asym
      calc
        _ ≤ (b * (m:ℝ)^2 / E)*width m/(m:ℝ)^2 := by
          have hx : (↑(y/E):ℝ) ≤ b * (m:ℝ)^2 / E :=
            Nat.cast_div_le.trans (div_le_div_of_nonneg_right cost pe.le)
          gcongr
        _ = b*(width m / (E:ℝ)) := by field_simp; ring
    _ = a := by ring


theorem normalized_partition {a b : ℝ} (hc : 0 < c) (hb : 0 ≤ b) (ab : b < a)
    (hk : 0 < k) (f : Tile k → ℕ) (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : (∑ x, 2^(W - f x)) ≤ (2:ℕ)^W) (budget : ∀ x, (x.card:ℝ) ≤ c*f x) :
    ∀ᶠ m : ℕ in atTop, ∀ (X : Matrix m) (off : Fin m → Fin m),
      (∀ i, (off i).val < k) →
      (↑(∑ i, mass f (aligned k X off i)) : ℝ) ≤ b * (m:ℝ)^2 →
      ∃ p : Plan m, legal (quota c m) p ∧ (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧
        output p = X ∧ area p = X.card ∧ (price p:ℝ)*width m/(m:ℝ)^2 < a := by
  filter_upwards [normalized_partition_on hc hb ab hk f hf bound kraft budget] with m h X off
  exact h X off univ (fun _ _ _ => mem_univ _)

end
end Crease.Law.Relay
