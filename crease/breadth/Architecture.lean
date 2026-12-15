import Converse

/-!
Lift the dictionary converse of Study 020 to arbitrary sets of cheap words.
An ergodic source sees no sufficiently long cheap prefixes almost surely.
A model need not support prepending anything and may work only at sparse
lengths. Padding happens inside the proof dictionary, never on the machine.
-/
namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset Tile
noncomputable section

/-- Prefix a dictionary with all m-bit headers if they fit this header
length's share of the budget. -/
private def slice (D : Book) (b : ℝ) (n m : ℕ) : Finset (Word n) :=
  if (2:ℝ)^m * (D (n-m)).card * (n+1 : ℝ) ≤ exp (b*n) then
    (univ ×ˢ D (n-m)).image fun p : Bits m × Bits (n-m) => join p.1 p.2
  else ∅

private def padded (D : Book) (b : ℝ) : Book :=
  fun n => (range (n+1)).biUnion (slice D b n)

private theorem within_budget (D : Book) (b : ℝ) (n : ℕ) :
    ((padded D b n).card : ℝ) ≤ exp (b*n) := by
  have part (m : ℕ) : ((slice D b n m).card : ℝ) ≤ exp (b*n) / (n+1 : ℝ) := by
    unfold slice
    split
    · next h =>
      apply le_trans _ ((le_div_iff₀ (by positivity : 0 < (n+1:ℝ))).mpr h)
      have hcard : (univ : Finset (Bits m)).card = 2^m := by
        simp [Bits,Fintype.card_fun]
      have cap : ((univ ×ˢ D (n-m)).image
          (fun p : Bits m × Bits (n-m) => (join p.1 p.2 : Word n))).card ≤
          2^m * (D (n-m)).card := by
        exact card_image_le.trans (by rw [card_product,hcard])
      exact_mod_cast cap
    · simp only [card_empty,Nat.cast_zero]
      positivity
  have size : (padded D b n).card ≤ ∑ m ∈ range (n+1), (slice D b n m).card :=
    card_biUnion_le
  apply (Nat.cast_le.mpr size : ((padded D b n).card : ℝ) ≤ _).trans
  rw [Nat.cast_sum]
  apply (sum_le_sum (s:=range (n+1)) (fun i _ => part i)).trans
  rw [sum_const,card_range,nsmul_eq_mul,Nat.cast_add,Nat.cast_one,
    mul_div_cancel₀ _ (by positivity)]

private theorem slack (d : ℝ) (hd : 0 < d) (m : ℕ) :
    ∀ᶠ n : ℕ in atTop, (2:ℝ)^m * ((n:ℝ)+m+1) ≤ exp (d*n) := by
  obtain ⟨N,hN⟩ := exists_nat_gt (4*(2:ℝ)^m / d^2)
  filter_upwards [eventually_ge_atTop N,eventually_ge_atTop (m+1)] with n hn hm
  have line := (div_le_iff₀ (by positivity : 0 < d^2)).mp
    (hN.le.trans (Nat.cast_le.mpr hn))
  calc
    _ ≤ 2^m * ((n:ℝ)+n) := by
      have left : (m:ℝ)+1 ≤ n := by exact_mod_cast hm
      exact mul_le_mul_of_nonneg_left (by linarith) (by positivity)
    _ ≤ (d*n)^2 / 2 := by
      linarith [mul_le_mul_of_nonneg_right line (by positivity : 0 ≤ (n:ℝ))]
    _ ≤ exp (d*n) := by
      have pos : 0 ≤ d*n := by positivity
      linarith [Real.quadratic_le_exp_of_nonneg pos]

private theorem eventually_fits (D : Book) {a b : ℝ} (ha : 0 ≤ a) (delta : a < b)
    (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) (m : ℕ) :
    ∀ᶠ n in atTop, (2:ℝ)^m * (D n).card * (((n+m:ℕ):ℝ)+1) ≤ exp (b*((n+m:ℕ):ℝ)) := by
  filter_upwards [hc,slack _ (sub_pos.mpr delta) m] with n h bound
  rw [Nat.cast_add]
  calc
    _ = (2:ℝ)^m * ((n:ℝ)+m+1) * (D n).card := by ring
    _ ≤ exp ((b-a)*n) * exp (a*n) := mul_le_mul bound h (by positivity) (by positivity)
    _ ≤ exp (b*((n:ℝ)+m)) := by
      rw [← exp_add, Real.exp_le_exp]
      have pos : 0 ≤ b*m := mul_nonneg (ha.trans delta.le) (by positivity)
      linarith

private def hitsOften (D : Book) : Set Ω :=
  {x | ∀ M : ℕ, ∃ n : ℕ, M ≤ n ∧ pref n x ∈ D n}

private theorem measurable_hits (D : Book) : MeasurableSet (hitsOften D) := by
  have eq : hitsOften D = ⋂ M : ℕ, ⋃ n : ℕ, ⋃ _ : M ≤ n, (pref n) ⁻¹' (D n : Set (Word n)) := by
    ext x
    simp [hitsOften]
  rw [eq]
  exact MeasurableSet.iInter fun _ => MeasurableSet.iUnion fun n =>
    MeasurableSet.iUnion fun _ => (measurable_pref n) (D n).countable_toSet.measurableSet

private theorem transfer (D : Book) {a b : ℝ} (ha : 0 ≤ a) (delta : a < b)
    (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) (m : ℕ) (x : Ω)
    (low : shift^[m] x ∈ hitsOften D) : x ∈ hitsOften (padded D b) := by
  obtain ⟨q,hq⟩ := eventually_atTop.1 (eventually_fits D ha delta hc m)
  intro M
  obtain ⟨n,hn,mem⟩ := low (max M q)
  refine ⟨n+m,by omega,mem_biUnion.mpr ⟨m,mem_range.mpr (by omega),?_⟩⟩
  have tag := hq n (by omega)
  have eq : n+m-m = n := by omega
  unfold slice
  rw [if_pos (by rw [eq]; exact tag)]
  refine mem_image.mpr ⟨(first (pref (n+m) x) m (by omega),rest (pref (n+m) x) m),
    mem_product.mpr ⟨mem_univ _,?_⟩,join_first_rest (n:=n+m) (k:=m) (by omega) (pref (n+m) x)⟩
  have tail : rest (pref (n+m) x) m = pref (n+m-m) (shift^[m] x) :=
    funext fun i => (orbit_index x m i.val).symm
  change rest (pref (n+m) x) m ∈ D (n+m-m)
  rwa [tail,eq]

/-- For every eventually exponentially small dictionary, almost every stream
avoids it from some length onwards. Entropy and the count exponent are in
nats. Use the empty dictionary at lengths where a model is undefined. -/
theorem dictionary_lower (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (D : (n : ℕ) → Finset (Word n)) (a : ℝ) (ha : 0 ≤ a) (below : a < rate μ)
    (hc : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (a*n)) :
    ∀ᵐ x ∂μ, ∀ᶠ n in atTop, pref n x ∉ D n := by
  obtain ⟨b,lt,br⟩ := exists_between below
  let S : Set Ω := ⋃ m : ℕ, (shift^[m]) ⁻¹' hitsOften D
  have sm : MeasurableSet S := MeasurableSet.iUnion fun m =>
    (measurable_shift.iterate m) (measurable_hits D)
  have back : shift ⁻¹' S ⊆ S := by
    intro x hx
    obtain ⟨m,hm⟩ := Set.mem_iUnion.mp (show shift x ∈ S from hx)
    exact Set.mem_iUnion.mpr ⟨m+1,by simpa [Function.iterate_succ_apply] using hm⟩
  rcases hμ.ae_empty_or_univ_of_preimage_ae_le sm.nullMeasurableSet
      (Eventually.of_forall fun _ h => back h) with null|full
  · filter_upwards [null] with x hx
    have nogood : x ∉ hitsOften D := by
      intro low
      have here : x ∈ S := Set.mem_iUnion.mpr ⟨0,low⟩
      exact (show x ∈ (∅ : Set Ω) from Eq.mp hx here)
    change ¬∀ M : ℕ, ∃ n : ℕ, M ≤ n ∧ pref n x ∈ D n at nogood
    obtain ⟨M,no⟩ := not_forall.mp nogood
    exact eventually_atTop.2 ⟨M,fun n hn mem => no ⟨n,hn,mem⟩⟩
  · exfalso
    apply (not_le.mpr br)
    refine converse μ hμ (padded D b) b (ha.trans lt.le)
      (Eventually.of_forall (within_budget D b)) ?_
    filter_upwards [full] with x hx
    have here : x ∈ S := Eq.mpr hx (Set.mem_univ x)
    obtain ⟨m,low⟩ := Set.mem_iUnion.mp here
    exact transfer D ha lt hc m x low

/-- Each affordable output is given its own finite neighborhood of good
targets. These sets can overlap and need not be balls of any metric.
For exact synthesis take singleton neighborhoods. For lossy synthesis
they may be intersected with a typical set, with typicality proved separately. -/
theorem covering_lower (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {ι : ℕ → Type*} (plans : (n : ℕ) → Finset (ι n))
    (good : (n : ℕ) → ι n → Finset (Word n))
    {r d : ℝ} (hr : 0 ≤ r) (hd : 0 ≤ d) (below : r + d < rate μ)
    (hc : ∀ᶠ n in atTop, ((plans n).card : ℝ) ≤ exp (r*n))
    (hv : ∀ᶠ n in atTop, ∀ p ∈ plans n, ((good n p).card : ℝ) ≤ exp (d*n)) :
    ∀ᵐ x ∂μ, ∀ᶠ n in atTop, ∀ p ∈ plans n, pref n x ∉ good n p := by
  let D : Book := fun n => (plans n).biUnion (good n)
  have size : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp ((r+d)*n) := by
    filter_upwards [hc,hv] with n count volume
    have upper : (D n).card ≤ ∑ p ∈ plans n, (good n p).card := card_biUnion_le
    apply (Nat.cast_le.mpr upper : ((D n).card : ℝ) ≤ _).trans
    rw [Nat.cast_sum]
    apply (sum_le_sum volume).trans
    rw [sum_const,nsmul_eq_mul,add_mul,exp_add]
    exact mul_le_mul_of_nonneg_right count (exp_pos _).le
  filter_upwards [dictionary_lower μ hμ D _ (add_nonneg hr hd) below size] with x avoid
  filter_upwards [avoid] with n no
  exact fun p hp hw => no (mem_biUnion.mpr ⟨p,hp,hw⟩)

#print axioms dictionary_lower
#print axioms covering_lower
end
end Crease.Entropy.Breadth
