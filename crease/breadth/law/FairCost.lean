import FairCurve
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! Exact binary fair channel optimization. The output load is ε times
the mass q of output one. t is the improvement over half error. -/
open Set Real Filter Topology
noncomputable section
namespace Crease.Law.Fair

def K : ℝ := √(1/(2*log 2))

theorem log_pos_two : 0 < log 2 := log_pos (by norm_num)

theorem K_pos : 0 < K := by
  have := log_pos_two
  unfold K
  positivity

theorem K_sq : K^2 = 1/(2*log 2) := by
  have := log_pos_two
  exact sq_sqrt (by positivity)

def feasible (e q t : ℝ) : Prop := e ≤ t ∧ t ≤ q ∧ t ≤ 1 - q

def term (q t : ℝ) := q * deficit (t/q) / log 2

def info (q t : ℝ) := term q t + term (1-q) t

def costs (e : ℝ) (f : ℝ → ℝ → ℝ) : Set ℝ := {v | ∃ q t, feasible e q t ∧ v = f q t}

def joint (e : ℝ) := sInf (costs e (fun q t => max (info q t) (e*q)))

def apart (e : ℝ) := max (sInf (costs e info)) (sInf (costs e (fun q _ => e*q)))

theorem term_lower {q t : ℝ} (ht : 0 < t) (hq : t ≤ q) :
    K^2 * t^2/q ≤ term q t := by
  have hp := ht.trans_le hq
  have h := curve_lower (div_nonneg ht.le hp.le) ((div_le_one hp).mpr hq)
  have hl := log_pos_two
  unfold term
  rw [K_sq]
  refine le_trans (b := q * ((t/q)^2/2) / log 2) (le_of_eq ?_)
    (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left h hp.le) hl.le)
  field_simp
  ring

theorem term_upper {q t : ℝ} (ht : 0 < t) (hq : t < q) :
    term q t ≤ (K^2*t^2/q)/(1-(t/q)^2) := by
  have hp := ht.trans hq
  have h := curve_upper (div_nonneg ht.le hp.le) ((div_lt_one hp).mpr hq)
  have hl := log_pos_two
  unfold term
  refine le_trans (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left h hp.le) hl.le)
    (le_of_eq ?_)
  rw [K_sq]
  have hu : 1 - (t/q)^2 ≠ 0 := by nlinarith [div_pos ht hp, (div_lt_one hp).mpr hq]
  generalize 1 - (t/q)^2 = u at hu ⊢
  field_simp
  ring

private theorem t_sq {e t : ℝ} (he : 0 < e) (h : e ≤ t) :
    K^2*e^2 ≤ K^2*t^2 := by
  exact mul_le_mul_of_nonneg_left (by nlinarith) (sq_nonneg _)

theorem info_lower {e q t : ℝ} (he : 0 < e) (h : feasible e q t) :
    4*K^2*e^2 ≤ info q t := by
  obtain ⟨et,tq,tr⟩ := h
  have ht := he.trans_le et
  have hq := ht.trans_le tq
  have hr := ht.trans_le tr
  have u := t_sq he et
  have a := (div_le_div_of_nonneg_right u hq.le).trans (term_lower ht tq)
  have b := (div_le_div_of_nonneg_right u hr.le).trans (term_lower ht tr)
  refine le_trans ?_ (add_le_add a b)
  rw [div_add_div _ _ hq.ne' hr.ne', le_div_iff₀ (mul_pos hq hr)]
  nlinarith only [mul_nonneg (show 0 ≤ K^2*e^2 by positivity) (sq_nonneg (2*q-1))]

theorem joint_lower {e q t : ℝ} (he : 0 < e) (h : feasible e q t) :
    K*(e*√e) ≤ max (info q t) (e*q) := by
  obtain ⟨et,tq,tr⟩ := h
  have ht := he.trans_le et
  have hq := ht.trans_le tq
  have hr := ht.trans_le tr
  rcases le_total (K*√e) q with big|small
  · exact le_max_of_le_right (by rw [← mul_left_comm]; gcongr)
  apply le_max_of_le_left
  have p := (div_le_div_of_nonneg_right (t_sq he et) hq.le).trans (term_lower ht tq)
  have b := le_trans (by positivity : 0 ≤ K^2*t^2/(1-q)) (term_lower ht tr)
  refine le_trans ?_ (p.trans (le_add_of_nonneg_right b))
  apply (le_div_iff₀ hq).mpr
  have := K_pos
  refine (mul_le_mul_of_nonneg_left small (by positivity : 0 ≤ K*(e*√e))).trans (le_of_eq ?_)
  calc
    _ = K^2 * e * (√e)^2 := by ring
    _ = _ := by rw [sq_sqrt he.le]; ring

theorem joint_ge {e : ℝ} (he : 0 < e) (hu : e ≤ 1/2) : K*(e*√e) ≤ joint e := by
  apply le_csInf
  · exact ⟨_, 1/2, e, ⟨le_rfl,hu,by linarith⟩, rfl⟩
  · rintro _ ⟨q,t,h,rfl⟩
    exact joint_lower he h

theorem joint_le {e q t : ℝ} (he : 0 < e) (h : feasible e q t) :
    joint e ≤ max (info q t) (e*q) := by
  apply csInf_le _ (show _ ∈ costs e (fun q t => max (info q t) (e*q)) from ⟨q,t,h,rfl⟩)
  refine ⟨K*(e*√e), ?_⟩
  rintro _ ⟨q',t',h',rfl⟩
  exact joint_lower he h'

theorem apart_ge {e : ℝ} (he : 0 < e) (hu : e ≤ 1/2) : 4*K^2*e^2 ≤ apart e := by
  apply le_max_of_le_left
  apply le_csInf
  · exact ⟨_, 1/2, e, ⟨le_rfl,hu,by linarith⟩, rfl⟩
  · rintro _ ⟨q,t,h,rfl⟩
    exact info_lower he h

theorem apart_le {e : ℝ} (he : 0 < e) (hu : e < 1/2) :
    apart e ≤ max ((4*K^2*e^2)/(1-(2*e)^2)) (e^2) := by
  have h : feasible e (1/2) e := ⟨le_rfl,hu.le,by linarith⟩
  apply max_le_max
  · have le : sInf (costs e info) ≤ info (1/2) e := by
      apply csInf_le _ (show _ ∈ costs e info from ⟨1/2,e,h,rfl⟩)
      refine ⟨4*K^2*e^2, ?_⟩
      rintro _ ⟨q,t,h',rfl⟩
      exact info_lower he h'
    refine le.trans ?_
    unfold info
    rw [show (1:ℝ) - 1/2 = 1/2 by norm_num]
    refine (add_le_add (term_upper he hu) (term_upper he hu)).trans (le_of_eq ?_)
    rw [show e/(1/2) = 2*e by ring]
    ring
  · apply csInf_le
    · refine ⟨0,?_⟩
      rintro _ ⟨q,t,⟨het,htq,_⟩,rfl⟩
      exact mul_nonneg he.le ((he.le.trans het).trans htq)
    · exact ⟨e,e,⟨le_rfl,le_rfl,by linarith⟩,pow_two e⟩

end Crease.Law.Fair
