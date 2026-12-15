import FairAttain

/-! The two-parameter fair-bit optimization equals the infimum over
channels on entire blocks, including correlated reconstructions.
Both separable infima use the very same distortion constraint. -/
open Filter Topology Real
noncomputable section
namespace Crease.Law.Fair
open Pool

def coin : Lanes 1 := fun m _ => fair (m+1)

def bid (F : ℝ → ℝ → ℝ) (e : ℝ) (m : ℕ)
    (A : Feasible (coin m) (1/2-e)) :=
  F (bits A.val 0) (quota (1/e) A.val 0)

def full (F : ℝ → ℝ → ℝ) (e : ℝ) := best (fun m => best (bid F e m))

def separate (e : ℝ) :=
  max (full (fun i _ => i) e) (full (fun _ b => b) e)

variable {e : ℝ}

private theorem normalized {m : ℕ} (A : Feasible (coin m) (1/2-e)) :
    quota (1/e) A.val 0 = e * (load (A.val 0).out / (↑(m+1:ℕ) : ℝ)) := by
  unfold quota
  simp [div_eq_mul_inv, mul_comm,mul_left_comm,mul_assoc]

theorem full_eq (he : 0 < e) (hu : e ≤ 1/2) (F : ℝ → ℝ → ℝ)
    (hn : ∀ i b, 0 ≤ i → 0 ≤ b → 0 ≤ F i b)
    (mono : ∀ i j b, i ≤ j → F i b ≤ F j b) :
    full F e = sInf (costs e (fun q t => F (info q t) (e*q))) := by
  have hD : 0 ≤ 1/2-e := sub_nonneg.mpr hu
  have nonneg (m : ℕ) (A : Feasible (coin m) (1/2-e)) : 0 ≤ bid F e m A := by
    unfold bid
    rw [normalized]
    apply hn
    · exact div_nonneg (info_nn _) (by positivity)
    · exact mul_nonneg he.le (div_nonneg (load_nn _) (by positivity))
  have low (m : ℕ) : 0 ≤ best (bid F e m) := le_best (feasible_exists _ hD) (nonneg m)
  apply le_antisymm
  · apply le_csInf
    · exact ⟨_,1/2,e,⟨le_rfl,hu,by linarith⟩,rfl⟩
    rintro _ ⟨q,t,h,rfl⟩
    obtain ⟨J,loadJ,errJ,infoJ⟩ := attain_fair he h
    have lossJ : loss (P:=coin 0) (fun _ => J) ≤ 1/2-e := by
      simpa [loss,avg,errJ] using (sub_le_sub_left h.1 (1/2:ℝ))
    let A : Feasible (coin 0) (1/2-e) := ⟨fun _ => J,lossJ⟩
    refine (best_le low 0).trans ((best_le (nonneg 0) A).trans (le_of_eq ?_))
    unfold bid
    rw [normalized]
    change F (Pool.info J / (↑(0+1:ℕ) : ℝ)) (e * (load J.out / _)) = _
    simp [infoJ,loadJ]
  · apply le_best (inferInstance : Nonempty ℕ)
    intro m
    apply le_best (feasible_exists _ hD)
    intro A
    have err := A.property
    simp only [loss,avg,Fin.sum_univ_one,Nat.cast_one,div_one] at err
    have hd := (div_le_iff₀' (by positivity : (0:ℝ) < ↑(m+1:ℕ))).mp err
    obtain ⟨feas,bd⟩ := reduce_fair (A.val 0) (by omega) he hd
    unfold bid
    rw [normalized]
    refine le_trans ?_ (mono _ _ _ bd)
    apply csInf_le
    · refine ⟨0,?_⟩
      rintro _ ⟨q,t,h,rfl⟩
      apply hn
      · exact le_trans (by positivity) (info_lower he h)
      · exact mul_nonneg he.le (he.le.trans (h.1.trans h.2.1))
    · exact ⟨_,_,feas,rfl⟩

theorem rates (he : 0 < e) (hu : e ≤ 1/2) :
    rateA coin (1/e) (1/2-e) = joint e ∧
    rateC coin (1/e) (1/2-e) = joint e ∧ separate e = apart e := by
  have a := full_eq he hu max (fun _ _ h _ => le_max_of_le_left h)
    (fun _ _ _ h => max_le_max h le_rfl)
  have i := full_eq he hu (fun i _ => i) (fun _ _ h _ => h) (fun _ _ _ h => h)
  have b := full_eq he hu (fun _ b => b) (fun _ _ _ h => h) (fun _ _ _ _ => le_rfl)
  unfold separate
  rw [i,b]
  refine ⟨?_,?_,rfl⟩
  · simp [rateA,blockA,localCost,avg]; rw [← one_div]; exact a
  · simp [rateC,blockC,poolCost,avg]; rw [← one_div]; exact a

theorem block_penalty :
    Tendsto (fun e : ℝ => rateA coin (1/e) (1/2-e) / separate e) (𝓝[>] (0:ℝ)) atTop := by
  apply unbounded_penalty.congr'
  filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (show (0:ℝ) < 1/2 by norm_num))]
    with e he hu
  obtain ⟨ha,_,hs⟩ := rates he (le_of_lt hu)
  rw [ha,hs]

#print axioms rates
#print axioms block_penalty
end Crease.Law.Fair
