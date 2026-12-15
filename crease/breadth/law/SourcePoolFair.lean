import SourceStationary
import PoolSharp

/-! Uniform finite prefix laws force ergodicity. Finite bit flips preserve
the law. A shift-invariant event is unchanged by every such flip, so the
restriction of the law to that event is again uniform on every prefix. -/
namespace Crease.Entropy.Breadth
open Crease.Law Set Filter MeasureTheory
open scoped ENNReal
noncomputable section
namespace Coin
variable {k l : ℕ}

def cyl (a : Word k) : Set Ω := {x | pref k x = a}

private def base : Set (Set Ω) := {s | ∃ k, ∃ a : Word k, s = cyl a}

private lemma prefix_sub {a : Word k} {b : Word l} (h : k ≤ l)
    (inter : (cyl a ∩ cyl b).Nonempty) : cyl b ⊆ cyl a := by
  obtain ⟨x,ha,hb⟩ := inter
  intro y hy
  change pref k x = a at ha
  change pref l x = b at hb
  change pref l y = b at hy
  change pref k y = a
  rw [← ha]
  funext i
  exact congrFun (hy.trans hb.symm) (Fin.castLE h i)

private lemma closed : IsPiSystem base := by
  rintro _ ⟨k,a,rfl⟩ _ ⟨l,b,rfl⟩ hit
  rcases le_total k l with h|h
  · exact ⟨l,b,inter_eq_right.mpr (prefix_sub h hit)⟩
  rw [inter_comm] at hit
  exact ⟨k,a,inter_eq_left.mpr (prefix_sub h hit)⟩

private lemma generates :
    (inferInstance : MeasurableSpace Ω) = MeasurableSpace.generateFrom base := by
  apply le_antisymm
  · letI : MeasurableSpace Ω := MeasurableSpace.generateFrom base
    have m (n : ℕ) : Measurable (pref n) :=
      measurable_to_countable' (fun w => MeasurableSpace.measurableSet_generateFrom ⟨n,w,rfl⟩)
    apply iSup_le
    intro n
    apply measurable_iff_comap_le.mp
    exact (measurable_pi_apply (⟨n,Nat.lt_succ_self n⟩ : Fin (n+1))).comp (m (n+1))
  apply MeasurableSpace.generateFrom_le
  rintro _ ⟨n,w,rfl⟩
  exact measurable_cylinder n w

lemma ext {μ ν : Measure Ω} [IsFiniteMeasure μ]
    (h : ∀ k (w : Word k), μ (cyl w) = ν (cyl w)) : μ = ν := by
  have h0 : univ ∈ base := ⟨0,fun _ => false,by ext x; exact iff_of_true (mem_univ _) (funext fun i => Fin.elim0 i)⟩
  apply Measure.ext_of_generateFrom_of_iUnion base (fun _ => univ) generates closed
    (by ext x; exact iff_of_true (mem_iUnion.mpr ⟨0,mem_univ _⟩) (mem_univ _)) (fun _ => h0) (fun _ => measure_ne_top _ _)
  rintro _ ⟨n,w,rfl⟩
  exact h n w

def Balanced (μ : Measure Ω) := ∀ k, ∀ a b : Word k, μ (cyl a) = μ (cyl b)

private lemma balanced_total (μ : Measure Ω) [IsFiniteMeasure μ] (h : Balanced μ) (a : Word k) :
    μ.real univ = (Fintype.card (Word k):ℝ) * μ.real (cyl a) := by
  have hd : (↑(Finset.univ : Finset (Word k)) : Set (Word k)).PairwiseDisjoint cyl := by
    intro b _ c _ hbc
    refine disjoint_left.mpr ?_
    intro x hb hc
    exact hbc ((show pref k x = b from hb).symm.trans hc)
  have all : (⋃ b ∈ (Finset.univ : Finset (Word k)), cyl b) = univ := by
    ext x
    exact iff_of_true (mem_iUnion₂.mpr ⟨pref k x,Finset.mem_univ _,rfl⟩) (mem_univ _)
  rw [← all, measureReal_biUnion_finset hd (fun b _ => measurable_cylinder _ b)]
  have e (b : Word k) : μ.real (cyl b) = μ.real (cyl a) :=
    congrArg ENNReal.toReal (h k b a)
  simp_rw [e]
  rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul]

lemma equal {μ ν : Measure Ω} [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (a : Balanced μ) (b : Balanced ν) (total : μ univ = ν univ) : μ = ν := by
  apply ext
  intro k w
  have t : μ.real univ = ν.real univ := congrArg ENNReal.toReal total
  rw [balanced_total _ a w,balanced_total _ b w] at t
  exact (ENNReal.toReal_eq_toReal (measure_ne_top μ _) (measure_ne_top ν _)).mp
    (mul_left_cancel₀ (by positivity : (Fintype.card (Word k):ℝ) ≠ 0) t)

def flipBits (u : Ω) (x : Ω) : Ω := fun i => x i ^^ u i

lemma measurable_flip (u : Ω) : Measurable (flipBits u) :=
  measurable_pi_lambda _ fun i => (measurable_of_countable (fun b => b ^^ u i)).comp
    (measurable_pi_apply i)

lemma preimage_flip (u : Ω) (w : Word k) :
    flipBits u ⁻¹' cyl w = cyl (fun i => w i ^^ u i) := by
  ext x
  change pref k (flipBits u x) = w ↔ pref k x = fun i => w i ^^ u i
  rw [funext_iff, funext_iff]
  apply forall_congr'
  intro i
  change (x i ^^ u i) = w i ↔ x i = (w i ^^ u i)
  cases x i <;> cases u i <;> cases w i <;> decide

lemma preserves (μ : Measure Ω) [IsProbabilityMeasure μ] (h : Balanced μ) (u : Ω) :
    μ.map (flipBits u) = μ := by
  apply ext
  intro n w
  rw [Measure.map_apply (measurable_flip u) (show MeasurableSet (cyl w) from measurable_cylinder n w),preimage_flip]
  exact h _ _ _

lemma match_words (a b : Word k) :
    ∃ u : Ω, flipBits u ⁻¹' cyl a = cyl b ∧ ∀ i, k ≤ i → u i = false := by
  let u := fun i : ℕ => if h : i < k then a ⟨i,h⟩ ^^ b ⟨i,h⟩ else false
  refine ⟨u,?_,fun i hi => dif_neg (not_lt_of_ge hi)⟩
  rw [preimage_flip]
  apply congrArg cyl
  funext i
  simp only [u,dif_pos i.isLt,Fin.eta]
  cases a i <;> cases b i <;> decide

lemma stationary (μ : Measure Ω) [IsProbabilityMeasure μ] (h : Balanced μ) :
    μ.map shift = μ := by
  apply equal _ h
  · rw [Measure.map_apply measurable_shift MeasurableSet.univ,preimage_univ]
  intro k a b
  obtain ⟨u,pre,_⟩ := match_words a b
  let v : Ω := fun i => u (i-1)
  have comm : shift ∘ flipBits v = flipBits u ∘ shift := by
    funext x i
    rfl
  have ma : MeasurableSet (cyl a) := measurable_cylinder k a
  have mb : MeasurableSet (cyl b) := measurable_cylinder k b
  rw [Measure.map_apply measurable_shift ma,Measure.map_apply measurable_shift mb]
  calc
    _ = μ.map (flipBits v) (shift ⁻¹' cyl a) := by rw [preserves μ h]
    _ = _ := by rw [Measure.map_apply (measurable_flip v) (measurable_shift ma),
      ← preimage_comp,comm,preimage_comp,pre]

lemma restricted (μ : Measure Ω) [IsProbabilityMeasure μ] (h : Balanced μ)
    {s : Set Ω} (hs : MeasurableSet s) (fixed : shift ⁻¹' s = s) :
    μ.restrict s = μ s • μ := by
  have rest : Balanced (μ.restrict s) := by
    intro n a b
    obtain ⟨u,pre,tail⟩ := match_words a b
    have it (j : ℕ) : shift^[j] ⁻¹' s = s := by
      induction j with
      | zero => rfl
      | succ j ih => rw [Function.iterate_succ,preimage_comp,ih,fixed]
    have comm : shift^[n] ∘ flipBits u = shift^[n] := by
      funext x i
      simp only [Function.comp_apply,orbit_index,flipBits,tail _ (Nat.le_add_right n i)]
      simp
    have inv : flipBits u ⁻¹' s = s := by
      calc
        _ = flipBits u ⁻¹' (shift^[n] ⁻¹' s) := by rw [it]
        _ = _ := by rw [← preimage_comp,comm,it]
    have ma : MeasurableSet (cyl a) := measurable_cylinder n a
    have mb : MeasurableSet (cyl b) := measurable_cylinder n b
    rw [Measure.restrict_apply ma,Measure.restrict_apply mb]
    calc
      _ = μ.map (flipBits u) (cyl a ∩ s) := by rw [preserves μ h]
      _ = _ := by rw [Measure.map_apply (measurable_flip u) (ma.inter hs),preimage_inter,pre,inv]
  haveI : IsFiniteMeasure (μ s • μ) := ⟨by
    rw [Measure.smul_apply,smul_eq_mul,measure_univ,mul_one]
    exact measure_lt_top _ _⟩
  apply equal rest
  · intro n a b
    rw [Measure.smul_apply,Measure.smul_apply,h n a b]
  rw [Measure.restrict_apply_univ, Measure.smul_apply,smul_eq_mul,measure_univ,mul_one]

end Coin

theorem fair_ergodic (μ : Measure Ω) [IsProbabilityMeasure μ]
    (fair : ∀ k, prefixLaw μ k = Pool.fair k) : Ergodic shift μ := by
  have bal : Coin.Balanced μ := by
    intro k a b
    apply (ENNReal.toReal_eq_toReal (measure_ne_top _ _) (measure_ne_top _ _)).mp
    change (prefixLaw μ k).p a = (prefixLaw μ k).p b
    rw [fair]
    rfl
  refine ⟨⟨measurable_shift,Coin.stationary μ bal⟩,⟨?_⟩⟩
  intro s hs fixed
  have eq := congrArg (fun ν : Measure Ω => ν sᶜ) (Coin.restricted μ bal hs fixed)
  simp only [Measure.restrict_apply hs.compl,compl_inter_self,measure_empty,
    Measure.smul_apply,smul_eq_mul] at eq
  rw [eventuallyConst_set,ae_iff,ae_iff]
  rcases mul_eq_zero.mp eq.symm with z|z
  · right; simpa using z
  left; exact z

#print axioms fair_ergodic
end
end Crease.Entropy.Breadth
