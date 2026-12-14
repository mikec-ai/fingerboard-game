import Threshold
import Benchmark
import Upper
import Padding
import Linearize
import Salem

/-! Fixed tolerance, exact suprema. The finite cell exponent and
the all-history cyclic exponent both agree with the universal bound.
One probability per mask works at every subcritical Fourier exponent. -/
namespace Crease.Balance
open MeasureTheory Set
open scoped ENNReal

theorem fourteen (m : Mask) : uniformGap m (1/14) ↔ rating m 7 := by
  simpa only [show (2:ℝ)*7=14 by norm_num] using threshold m 7 (by norm_num)

theorem eighteen_threshold (ε : ℝ) :
    uniformGap eighteenMask ε ↔ ε ≤ 1/30 := by
  constructor
  · intro h
    by_contra! big
    have pos : 0 < ε := by linarith
    have small := uniform_lt_half eighteenMask (by decide) h
    have bound : 1 ≤ 1 / (2*ε) := (one_le_div (by positivity)).mpr (by linarith)
    have id : 1 / (2*(1/(2*ε))) = ε := by field_simp
    have t := eighteen_min _ ((threshold eighteenMask _ bound).mp (by rwa [id]))
    linarith [(le_div_iff₀ (by positivity : 0 < 2*ε)).mp t]
  · intro le
    have safe : uniformGap eighteenMask (1/30) := by
      simpa only [show (2:ℝ)*15=30 by norm_num] using gap_of_rating eighteenMask 15 (by norm_num) eighteen_rating
    intro a start step b r hr
    obtain ⟨i,miss⟩ := safe a start step b r hr
    exact ⟨i,fun u hu => (mul_le_mul_of_nonneg_right le hr.le).trans (miss u hu)⟩

/-- The dimension is realized by an actual compact set and a single
full-support probability with every indicated power of decay. -/
def supported (d : ℝ) : Prop :=
  0 ≤ d ∧ ∃ (S : Set ℝ) (μ : Measure ℝ), IsCompact S ∧ S ⊆ Icc (0:ℝ) 1 ∧
    Carries S μ ∧ avoidsAt S (1/14) ∧ dimH S = ENNReal.ofReal d ∧
    ∀ t : ℝ, 0 ≤ t → 2*t < d → PowerDecay μ t

theorem at_fourteen (m : Mask) (hk : 1 < m.K) (cost : rating m 7) :
    supported (exponent m) := by
  have h := (fourteen m).mpr cost
  have ok := (decide_gap m).mpr ⟨_,by norm_num,h⟩
  have pass := (universal_iff_delayed m).mp ((decide_universal m).mp ok)
  obtain ⟨a,start,step,c,u,law,dim,_,_,_,decay⟩ := fixed_salem m hk pass
  exact ⟨(exponent_range m hk).1.le,_,_,c,u,law,h a start step,dim,decay⟩

theorem beat_half :
    (1:ℝ)/2 < Real.log 64 / Real.log 4073 ∧ supported (Real.log 64 / Real.log 4073) := by
  constructor
  · have h := Real.log_lt_log (by norm_num : (0:ℝ) < 4073)
      (by norm_num : (4073:ℝ) < 64*64)
    rw [Real.log_mul (by norm_num) (by norm_num)] at h
    exact (lt_div_iff₀ (Real.log_pos (by norm_num : (1:ℝ) < 4073))).mpr (by linarith)
  obtain ⟨m,k,b,h⟩ := crossing
  have t := at_fourteen m (by omega) h
  simpa [exponent,k,b] using t

theorem near_critical (s : ℝ) (hs : s < critical) :
    ∃ m : Mask, 1 < m.K ∧ 4 < m.M ∧ uniformGap m (1/14) ∧ s < exponent m ∧
      supported (exponent m) := by
  obtain ⟨n,hn,large⟩ := growth s hs
  obtain ⟨m,k,b,h⟩ := copies n hn
  have hk : 1 < m.K := k.symm ▸ one_lt_pow₀ (by decide) hn.ne'
  have hb : 4 < m.M := by
    cases n with
    | zero => omega
    | succ n =>
      have := (bridge_space (spanSize n)).1
      have := (bridge_space (spanSize (n+1))).1
      rw [b,spanSize]
      rw [spanSize] at this
      omega
  exact ⟨m,hk,hb,(fourteen _).mpr h,by unfold exponent; rwa [k,b],at_fourteen m hk h⟩

theorem supported_le {d : ℝ} (h : supported d) : d ≤ critical := by
  obtain ⟨_,S,_,_,_,_,safe,dim,_⟩ := h
  exact (ENNReal.ofReal_le_ofReal_iff critical_pos.le).mp
    (dim.symm.le.trans (universal_upper S safe))

theorem decay_sup : IsLUB {d : ℝ | supported d} critical := by
  refine ⟨fun _ h => supported_le h, fun b high => le_of_forall_lt fun s hs => ?_⟩
  obtain ⟨m,_,_,_,better,realized⟩ := near_critical s hs
  exact better.trans_le (high (a:=exponent m) realized)

theorem cyclic_sup : IsLUB {d : ℝ | ∃ m : Mask, 1 < m.K ∧ uniformGap m (1/14) ∧
    d = exponent m} critical := by
  constructor
  · rintro _ ⟨m,k,h,rfl⟩
    exact supported_le (at_fourteen m k ((fourteen m).mp h))
  intro b high
  apply le_of_forall_lt
  intro s hs
  obtain ⟨m,k,_,h,better,_⟩ := near_critical s hs
  exact better.trans_le (high ⟨m,k,h,rfl⟩)

/-- The 1D open-window instance of the ordinary unit-cell exponent.
There is no wraparound requirement on the finite input. -/
theorem plain_sup : IsLUB {d : ℝ | ∃ (K M : ℕ) (f : Fin K ↪ ℕ),
    0 < K ∧ 2 ≤ M ∧ (∀ i, f i < M) ∧ plain f ∧ d = Real.log K / Real.log M} critical := by
  constructor
  · rintro _ ⟨K,M,f,hk,hm,bound,h,rfl⟩
    by_cases many : 1 < K
    · apply le_of_forall_lt
      intro s hs
      obtain ⟨m,k,safe,better⟩ := pad many hm f bound h s hs
      exact better.trans_le (supported_le (at_fourteen m k safe))
    have eq : K = 1 := by omega
    simpa [eq] using critical_pos.le
  intro b high
  apply le_of_forall_lt
  intro s hs
  obtain ⟨m,k,big,ok,better,_⟩ := near_critical s hs
  obtain ⟨f,hf⟩ := linearize m big ((fourteen m).mp ok)
  exact better.trans_le (high ⟨m.K,m.M,f,m.nonempty,m.base,
    fun i => by have := hf.1 i; omega, (plain_iff f _ hf.1).mpr hf,rfl⟩)

#print axioms eighteen_threshold
#print axioms beat_half
#print axioms near_critical
#print axioms decay_sup
#print axioms cyclic_sup
#print axioms plain_sup
end Crease.Balance
