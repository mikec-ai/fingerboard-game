import FairTensor

/-!
Reduction of every fair block channel to its average bit-pair table.
No symmetry, memorylessness or independence of the output is assumed.
-/
open Finset Real
noncomputable section
namespace Crease.Law.Fair
open Pool

def marginal (q : ℝ) (b : Bool) := if b then q else 1-q

def pairMass (q t : ℝ) (a b : Bool) :=
  (marginal q b + if a = b then t else -t) / 2

def posterior (q t : ℝ) (a b : Bool) :=
  if a = b then (1+t/marginal q b)/2 else (1-t/marginal q b)/2

def tableLog (q t : ℝ) :=
  pairMass q t true true * log (posterior q t true true) +
  pairMass q t true false * log (posterior q t true false) +
  pairMass q t false true * log (posterior q t false true) +
  pairMass q t false false * log (posterior q t false false)

variable {e q t : ℝ}

lemma marginal_pos (he : 0 < e) (h : feasible e q t) (b : Bool) :
    0 < marginal q b := by
  cases b
  · exact he.trans_le (h.1.trans h.2.2)
  · exact he.trans_le (h.1.trans h.2.1)

lemma pairMass_nn (he : 0 < e) (h : feasible e q t) (a b : Bool) :
    0 ≤ pairMass q t a b := by
  have ht := he.trans_le h.1
  have hp : t ≤ marginal q b := by cases b; exact h.2.2; exact h.2.1
  unfold pairMass
  split <;> linarith

lemma posterior_mass (he : 0 < e) (h : feasible e q t) (a b : Bool) :
    pairMass q t a b = marginal q b * posterior q t a b := by
  have hp := marginal_pos he h b
  unfold pairMass posterior
  split <;> field_simp <;> ring

lemma posterior_sum (q t : ℝ) (b : Bool) :
    posterior q t true b + posterior q t false b = 1 := by
  cases b <;> simp [posterior] <;> ring

lemma info_table (he : 0 < e) (h : feasible e q t) :
    Fair.info q t = 1 + tableLog q t / log 2 := by
  have hl := log_pos_two.ne'
  unfold Fair.info term deficit tableLog
  simp only [posterior_mass he h,posterior,marginal,binEntropy,log_inv,
    Bool.false_eq_true, Bool.true_eq_false, ↓reduceIte]
  rw [show 1 - (1 + t/q)/2 = (1-t/q)/2 by ring,
      show 1 - (1 + t/(1-q))/2 = (1-t/(1-q))/2 by ring]
  field_simp
  ring

variable {k : ℕ}

private lemma reduce_data (J : Joint (fair k)) (hk : 0 < k)
    (hd : distortion J ≤ k * (1/2 - e))
    (hq : (k : ℝ) * q = load J.out) (ht : (k : ℝ) * t = k/2 - distortion J) :
    feasible e q t ∧ ∀ a b, cells J a b = k * pairMass q t a b := by
  have hp : (0:ℝ) < k := by exact_mod_cast hk
  have h₁ := cells_input J
  rw [fair_load] at h₁
  have h₂ := cells_output J
  have h₃ := cells_error J
  have h₄ := cells_total J
  have hmass (a b : Bool) : cells J a b = k * pairMass q t a b := by
    cases a <;> cases b <;> simp [pairMass,marginal] <;> linarith
  have hf : feasible e q t := by
    have h₀ := cells_nn J false true
    have h₅ := cells_nn J true false
    refine ⟨?_,?_,?_⟩ <;> apply le_of_mul_le_mul_left _ hp <;> linarith
  exact ⟨hf,hmass⟩

theorem reduce_fair (J : Joint (fair k)) (hk : 0 < k) (he : 0 < e)
    (hd : distortion J ≤ k * (1/2 - e)) :
    feasible e (load J.out/k) (1/2 - distortion J/k) ∧
      Fair.info (load J.out/k) (1/2 - distortion J/k) ≤ Pool.info J/k := by
  let q := load J.out/k
  let t := 1/2 - distortion J/k
  have hp : (0:ℝ) < k := by exact_mod_cast hk
  have hq : k * q = load J.out := mul_div_cancel₀ _ hp.ne'
  have ht : k * t = k/2 - distortion J := by
    unfold t
    rw [mul_sub,mul_div_cancel₀ _ hp.ne']; ring
  obtain ⟨hf,hm⟩ := reduce_data J hk hd hq ht
  have hn (a b : Bool) : 0 ≤ posterior q t a b := by
    apply nonneg_of_mul_nonneg_right _ (marginal_pos he hf b)
    rw [← posterior_mass he hf]
    exact pairMass_nn he hf a b
  have live (a b : Bool) (h : 0 < cells J a b) : 0 < posterior q t a b := by
    rw [hm,posterior_mass he hf] at h
    exact pos_of_mul_pos_right (pos_of_mul_pos_right h hp.le) (marginal_pos he hf b).le
  have hi := tensor J (posterior q t) hn (posterior_sum q t) live
  rw [fair_entropy, dot J (fun a b => log (posterior q t a b))] at hi
  simp only [hm] at hi
  refine ⟨hf, (le_div_iff₀ hp).mpr ?_⟩
  change Fair.info q t * k ≤ Pool.info J
  rw [info_table he hf]
  unfold tableLog
  apply le_trans _ hi
  exact le_of_eq (by ring)

end Crease.Law.Fair
