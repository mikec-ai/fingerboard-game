import SourceLanes
import SourcePooling

/-!
Projection price for actual assemblies. Deleting a lane with many ones
forces discarded joins, even when a shared part straddles the boundary.
The absolute loss for these boundary pieces and their location metadata is
at most (4d+3) log(dn) nats, in addition to three nats per join.
-/

namespace Crease.Entropy.Breadth.Lane
open Law.Join (whole skipped wt Prints reduced)
open MeasureTheory Filter Finset Real
noncomputable section
variable {d n B g K : ℕ}

private theorem missed (u : Law.Join.Lanes) : skipped u ≤ wt (whole u) := by
  induction u with
  | nil => simp [whole,skipped,wt]
  | cons a t ih =>
    rcases a with ⟨b,w⟩
    simp only [skipped,whole,Law.Join.wt_append]
    split <;> omega

private theorem removed {q : ℝ} (hq : 0 < q) (cap : (B:ℝ)*q ≤ log ((d:ℝ)*n))
    (hb : 1 ≤ B) (hd : 1 ≤ d) (hn : 2 ≤ n) (hk : K ≤ (g+1)*B) :
    (reduced B g d K : ℝ) * log n + q*K ≤ ((g:ℝ)+2*d)*log ((d:ℝ)*n) := by
  let f := reduced B g d K
  have hfg : f ≤ g := min_le_left _ _
  have used : f * B + K ≤ g * B + d*(2*B) := by
    have x : f * B ≤ g * B + d*(2*B) - K :=
      (Nat.le_div_iff_mul_le hb).mp (min_le_right _ _)
    have ok : (g+1)*B ≤ g*B + d*(2*B) := by nlinarith
    omega
  have paid : (K:ℝ) ≤ (g+2*(d:ℝ)-f)*B := by
    have h : (f:ℝ)*B + K ≤ (g:ℝ)*B + d*(2*(B:ℝ)) := by exact_mod_cast used
    linarith
  have lo : log n ≤ log ((d:ℝ)*n) := log_le_log (by positivity)
    (le_mul_of_one_le_left (by positivity) (by exact_mod_cast hd))
  have pos : 0 ≤ (g:ℝ) + 2*d - f := by
    have : (f:ℝ) ≤ g := by exact_mod_cast hfg
    linarith
  change (f:ℝ)*log n + _ ≤ _
  linarith [mul_le_mul_of_nonneg_left paid hq.le,mul_le_mul_of_nonneg_left cap pos,
    mul_le_mul_of_nonneg_left lo (Nat.cast_nonneg (α:=ℝ) f)]

def lengthFee (d n : ℕ) := log ((d:ℝ)*n)
#print equations lengthFee

def code (d n g K : ℕ) (u A q : ℝ) :=
  g*(u*lengthFee d n+A) + (4*d+3)*lengthFee d n - q*K

/-- Native projection count in exponential form at the actual weight
limit. A negative log budget excludes all corresponding words. -/
theorem count_exp {q : ℝ} (hq : 0 < q) (cap : (B:ℝ)*q ≤ lengthFee d n)
    (hb : 1 ≤ B) (hd : 1 ≤ d) (hn : 2 ≤ n)
    (G : Finset (Fin d)) (D : Finset (G → Word n))
    (valid : ∀ w ∈ D, g+2 ≤ n ∧ ∃ v : Fin d → Word n, K ≤ omitted G v ∧
      Prints B g (assembled v) ∧ (fun i : G => v i) = w) :
    (D.card:ℝ) ≤ exp (code d n g K 1 3 q) := by
  rcases D.eq_empty_or_nonempty with rfl|⟨w,hw⟩
  · simp only [card_empty,Nat.cast_zero]; exact (exp_pos _).le
  obtain ⟨room,v,more,p,_⟩ := valid w hw
  have hK : K ≤ (g+1)*B := by
    apply more.trans
    rw [← skip_mask]
    apply (missed _).trans
    rw [mark_whole]
    exact Law.Join.capacity hb p
  let f := reduced B g d K
  have hfg : f ≤ g := min_le_left _ _
  have low := removed hq cap hb hd hn hK
  have high := assembly_count (g:=f) (n:=n) (by omega)
  apply (Nat.cast_le.mpr (count G hb D (fun y m => (valid y m).2))).trans
  push_cast
  apply (mul_le_mul_of_nonneg_right high (by positivity)).trans
  have pd : (1:ℝ) ≤ d := by exact_mod_cast hd
  have np : (2:ℝ) ≤ n := by exact_mod_cast hn
  have dx : (n:ℝ) ≤ (d:ℝ)*n := le_mul_of_one_le_left (by positivity) pd
  have nn := log_le_log (by positivity) dx
  have meta : log ((d:ℝ)*n+1) ≤ 2*log ((d:ℝ)*n) := by
    have step : log ((d:ℝ)*n+1) ≤ log (((d:ℝ)*n)^2) :=
      log_le_log (by positivity) (by nlinarith)
    rw [log_pow] at step
    simpa using step
  apply (log_le_iff_le_exp (by positivity)).mp
  rw [log_mul (by positivity) (by positivity),log_exp,log_pow]
  unfold code lengthFee
  change (f:ℝ)*log n + _ ≤ _ at low
  linarith [mul_le_mul_of_nonneg_left meta (Nat.cast_nonneg (α:=ℝ) d),
    (Nat.cast_le.mpr hfg : (f:ℝ) ≤ g)]

private def labels (d n : ℕ) := range (n+1) ×ˢ range (d*n+1)

private theorem small (d : ℕ) : SmallProfiles (T:=fun _ => ℕ × ℕ) (labels d) := by
  apply small_profiles_poly 3
  filter_upwards [eventually_ge_atTop d] with n dn
  rw [labels,card_product,card_range,card_range,pow_succ,mul_comm]
  exact Nat.mul_le_mul_right _ (by nlinarith)

open scoped Classical in
private def targets (R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop) (n : ℕ) (G : Finset (Fin d)) (t : ℕ × ℕ) : Finset (G → Word n) :=
  univ.filter fun w => t.1+2 ≤ n ∧ ∃ v : Fin d → Word n, t.2 ≤ omitted G v ∧
    R n t.1 v ∧ (fun i : G => v i) = w

/-- Common interface for grammars and rectangles. At unused sizes the
machine may simply have no executions. -/
def Count (R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop) (u A q : ℝ) : Prop :=
  ∀ G : Finset (Fin d), ∀ᶠ n in atTop, ∀ g K : ℕ, ∀ D : Finset (G → Word n),
    (∀ w ∈ D, g+2 ≤ n ∧ ∃ v : Fin d → Word n, K ≤ omitted G v ∧
      R n g v ∧ (fun i : G => v i) = w) →
    (D.card:ℝ) ≤ exp (g*(u*log ((d:ℝ)*n)+A) + (4*d+3)*log ((d:ℝ)*n) - q*K)

theorem price (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop)
    {u A q : ℝ} (hc : Count R u A q) (G : Finset (Fin d)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ g : ℕ, g+2 ≤ n →
      R n g (fun i => pref n (x i)) →
      (∑ i ∈ G, rate (μ i))*n + q*(omitted G (fun i => pref n (x i))) ≤
        g*(u*lengthFee d n+A) + (4*d+3)*lengthFee d n + δ*n := by
  classical
  let D (n : ℕ) := targets R n G
  let fee (n : ℕ) (t : ℕ × ℕ) := code d n t.1 t.2 u A q / n
  have cap : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ labels d n,
      ((D n t).card:ℝ) ≤ exp ((fee n t + ε)*n) := by
    intro ε pos
    filter_upwards [hc G,eventually_ge_atTop 2] with n ok hn t _
    apply (ok t.1 t.2 (D n t)
      (fun w hw => (mem_filter.mp hw).2)).trans
    apply exp_le_exp.mpr
    change code d n t.1 t.2 u A q ≤ _
    unfold fee
    rw [add_mul,div_mul_cancel₀ _ (by positivity : (n:ℝ) ≠ 0)]
    exact le_add_of_nonneg_right (by positivity)
  filter_upwards [profile_dictionary_lower μ hμ (small d) G D fee cap] with x all δ pos
  filter_upwards [all δ pos,eventually_ge_atTop 1] with n hn np g room out
  let v := fun i => pref n (x i)
  let K := omitted G v
  have ok : (g,K) ∈ labels d n := mem_product.mpr
    ⟨mem_range.mpr (by omega),mem_range.mpr (Nat.lt_succ_of_le (omitted_bound _ _))⟩
  have hit : (fun i : G => v i) ∈ D n (g,K) :=
    mem_filter.mpr ⟨mem_univ _,room,v,le_rfl,out,rfl⟩
  have step := mul_le_mul_of_nonneg_right (hn _ ok hit) (Nat.cast_nonneg (α:=ℝ) n)
  simp only [fee,add_mul,div_mul_cancel₀ _ (by positivity : (n:ℝ) ≠ 0)] at step
  dsimp [code,K,v] at step
  linarith

#print axioms price
end
end Crease.Entropy.Breadth.Lane
