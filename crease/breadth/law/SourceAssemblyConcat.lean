import SourceAssemblyLaw
import SourceLanes
import JoinCat

/-!
Concatenate arbitrary independent lane plans. Scaling the allowance
from log n to log (d n) only enlarges the allowed library. The price
of the final d-1 joins vanishes for a fixed finite number d of lanes.
-/
namespace Crease.Entropy.Breadth
open Law.Join (Prints)
open MeasureTheory Filter Real Finset
open scoped Topology
noncomputable section
variable {d : ℕ} {c : ℝ}

theorem assemblyMin_prints (B : ℕ) {x : List Bool} (ne : x ≠ []) :
    Prints B (assemblyMin B x) x := by
  have atom (z : Bool) : Prints B 0 [z] :=
    ⟨0,_,_,.start,le_rfl,Or.inl (Law.Join.Library.start (B:=B) |>.lit z)⟩
  apply Nat.sInf_mem (s:={g : ℕ | Prints B g x})
  induction x with
  | nil => contradiction
  | cons z xs ih =>
    rcases eq_or_ne xs [] with rfl|h
    · exact ⟨0,atom z⟩
    obtain ⟨g,ok⟩ := ih h
    exact ⟨_,(atom z).cat ok⟩

private def planSize (c : ℝ) (x : Fin d → Ω) (n : ℕ) : ℕ :=
  (∑ i, assemblyMin (assemblyCap c n) (List.ofFn (pref n (x i)))) + (d-1)

private theorem planSize_legal (hd : 1 ≤ d) (hc : 0 < c) (x : Fin d → Ω)
    {n : ℕ} (hn : 1 ≤ n) :
    Prints (assemblyCap c (d*n)) (planSize c x n) (assembled (fun i => pref n (x i))) := by
  have larger : assemblyCap c n ≤ assemblyCap c (d*n) := by
    have le : (n:ℝ) ≤ ↑(d*n) := by exact_mod_cast Nat.le_mul_of_pos_left _ hd
    exact Nat.floor_mono (mul_le_mul_of_nonneg_left
      (div_le_div_of_nonneg_right (log_le_log (by positivity) le)
        (log_nonneg (by norm_num : (1:ℝ) ≤ 2))) hc.le)
  apply Prints.all hd (f:=fun i => assemblyMin (assemblyCap c n) (List.ofFn (pref n (x i))))
  exact fun i => (assemblyMin_prints _ (by simp [Nat.ne_of_gt hn])).inc larger

private theorem rescale (hd : 1 ≤ d) (g : ℕ → ℕ) {r : ℝ}
    (h : Tendsto (fun n : ℕ => (g n:ℝ)*logb 2 n/n) atTop (𝓝 r)) :
    Tendsto (fun n : ℕ => (g n:ℝ)*log ((d:ℝ)*n)/n) atTop (𝓝 (r*log 2)) := by
  have t := ((tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R:=ℝ))).const_div_atTop
    (log d)).add_const 1
  have limit := (h.mul_const (log 2)).mul t
  rw [zero_add,mul_one] at limit
  apply limit.congr'
  filter_upwards [eventually_ge_atTop 2] with n hn
  have ln := log_pos (show (1:ℝ)<n by exact_mod_cast hn)
  have lt := log_pos (by norm_num : (1:ℝ)<2)
  simp only [Function.comp_apply,logb,log_mul (by positivity : (d:ℝ)≠0) (by positivity : (n:ℝ)≠0)]
  field_simp
  ring

private theorem plus_end (hd : 1 ≤ d) (g : ℕ → ℕ) {r : ℝ}
    (h : Tendsto (fun n : ℕ => (g n:ℝ)*log ((d:ℝ)*n)/n) atTop (𝓝 r)) :
    Tendsto (fun n : ℕ => ((g n+(d-1):ℕ):ℝ)*log ((d:ℝ)*n)/n) atTop (𝓝 r) := by
  have small : Tendsto (fun n : ℕ => (((d-1:ℕ):ℝ)*logb 2 n)/n) atTop (𝓝 0) := by
    have s : Tendsto (fun n : ℕ => log n / (n:ℝ)) atTop (𝓝 0) := by
      simpa [Function.comp_def] using (tendsto_pow_log_div_mul_add_atTop 1 0 1 one_ne_zero).comp
        tendsto_natCast_atTop_atTop
    simpa only [Real.logb, ← div_right_comm _ (log 2),mul_div_assoc,zero_div,mul_zero] using
      ((s.div_const (log 2)).const_mul ((d-1:ℕ):ℝ))
  have limit := h.add (rescale hd (fun _ => d-1) small)
  rw [zero_mul,add_zero] at limit
  exact limit.congr fun n => by simp only [Nat.cast_add,add_mul,add_div]

theorem assembly_lanes_upper (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) :
    ∀ᵐ x ∂Measure.pi μ, ∀ b : ℝ, (∑ i, max (rate (μ i)) ((log 2/c)*density (μ i))) < b →
      ∀ᶠ n : ℕ in atTop, ∃ g : ℕ,
      Prints (assemblyCap c (d*n)) g (assembled (fun i => pref n (x i))) ∧
      (g:ℝ)*log ((d:ℝ)*n) < b*n := by
  have lim := eventually_all.mpr fun i => (Measure.tendsto_eval_ae_ae (μ:=μ) (i:=i)).eventually
    (assembly_limit (μ i) (hμ i) hc)
  filter_upwards [lim] with x point b high
  let R := fun i => max (rate (μ i) / log 2) (density (μ i)/c)
  let f := fun i n => assemblyMin (assemblyCap c n) (List.ofFn (pref n (x i)))
  have s : Tendsto (fun n : ℕ => ((∑ i, f i n : ℕ):ℝ)*logb 2 n/n)
      atTop (𝓝 (∑ i, R i)) := by
    simp only [Nat.cast_sum,sum_mul,sum_div]
    exact tendsto_finset_sum _ fun i _ => point i
  have pos := log_pos (by norm_num : (1:ℝ)<2)
  have lt : (∑ i, R i)*log 2 < b := by
    rw [sum_mul]
    apply lt_of_eq_of_lt _ high
    refine sum_congr rfl fun i _ => ?_
    unfold R
    rw [max_mul_of_nonneg _ _ pos.le,div_mul_cancel₀ _ pos.ne']
    ring_nf
  have total := plus_end hd _ (rescale hd (fun n => ∑ i, f i n) s)
  filter_upwards [total.eventually_lt_const lt,eventually_ge_atTop 1] with n cheap hn
  exact ⟨_,planSize_legal hd hc x hn,(div_lt_iff₀ (by positivity : (0:ℝ)<n)).mp cheap⟩

#print axioms assembly_lanes_upper

end
end Crease.Entropy.Breadth
