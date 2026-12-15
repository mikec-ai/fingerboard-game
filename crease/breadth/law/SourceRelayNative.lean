import SourceRelayAggregate
import SourceRelayLossy

/-! Native meaning of the relay price. Only physical, nonempty
rectangles are needed. The error set is the symmetric difference between
the delivered matrix and the requested matrix. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {d r m : ℕ} {c D : ℝ}

def disagreements (X Y : Matrix m) : Matrix m :=
  univ.filter (fun z => decide (z ∈ X) ≠ decide (z ∈ Y))

theorem errors_eq (X Y : Matrix m) : errors X Y = (disagreements X Y).card := by
  rw [disagreements,card_filter,Nat.cast_sum,Fintype.sum_prod_type]
  simp [errors,Pool.hamming,bits]

theorem restore (Y : Matrix (d*r)) : display (fun i => capture i Y) = Y := by
  ext ⟨a,b⟩
  simp [display,capture,bits]

theorem display_errors (u v : Fin d → Word (r*(d*r))) :
    errors (display u) (display v) = ∑ i, Pool.hamming (u i) (v i) := by
  unfold errors
  rw [← Equiv.sum_comp finProdFinEquiv,Fintype.sum_prod_type]
  apply sum_congr rfl
  intro i _
  unfold Pool.hamming
  conv_rhs => rw [← Equiv.sum_comp finProdFinEquiv,Fintype.sum_prod_type]
  simp [bits,display,show ∀ i : Fin d, ∀ j : Fin r, finProdFinEquiv (i,j) = bandRow i j
    from fun _ _ => rfl]

def properCosts (once : Bool) (B : ℕ) (D : ℝ) (X : Matrix m) : Set ℕ :=
  {g | ∃ p : Plan m,
    (∀ z ∈ p, z.1.Nonempty ∧ z.2.Nonempty ∧ z.2.card ≤ B) ∧
    (once → p.Pairwise (fun z w => Disjoint (z.1 ×ˢ z.2) (w.1 ×ˢ w.2))) ∧
    ((disagreements X (output p)).card:ℝ) ≤ D*(m:ℝ)^2 ∧ price p = g}

private theorem size_id (D : ℝ) (d r : ℕ) :
    D*d*↑(r*(d*r)) = D*(↑(d*r):ℝ)^2 := by push_cast; ring

theorem proper_subset (once : Bool) (x : Fin d → Ω) :
    properCosts once (quota c (d*r)) D (target r x) ⊆ lossyCosts once c D x r := by
  rintro g ⟨p,ok,one,err,fee⟩
  let y := fun i => capture i (output p)
  refine ⟨p,y,fun z hz => (ok z hz).2.2,(restore _).symm,
    fun h => (once_iff p).mpr (one h),?_,fee⟩
  rw [← display_errors, size_id]
  change errors (target r x) (display y) ≤ _
  rw [show display y = output p from restore _,errors_eq]
  exact err

theorem remove_empty (once : Bool) (x : Fin d → Ω) {g : ℕ}
    (h : g ∈ lossyCosts once c D x r) :
    ∃ t ∈ properCosts once (quota c (d*r)) D (target r x), t ≤ g := by
  obtain ⟨p,y,leg,out,dis,err,rfl⟩ := h
  obtain ⟨q,nz,ok,oq,aq,pq⟩ := trim leg
  refine ⟨price q,⟨q,fun z hz => ⟨(nz z hz).1,(nz z hz).2,ok z hz⟩,?_,?_,rfl⟩,pq⟩
  · intro h
    rw [← once_iff,aq,oq]
    exact dis h
  · rw [← errors_eq,oq,out,target,display_errors,← size_id]
    exact err

/-- The minimum used by the information-theoretic proof is realized by
a plan with both ends populated, counted directly on the matrix. -/
theorem native_minimum (once : Bool) (x : Fin d → Ω)
    (h : (lossyCosts once c D x r).Nonempty) :
    sInf (lossyCosts once c D x r) ∈ properCosts once (quota c (d*r)) D (target r x) ∧
    sInf (properCosts once (quota c (d*r)) D (target r x)) = sInf (lossyCosts once c D x r) := by
  obtain ⟨t,ht,bound⟩ := remove_empty once x (Nat.sInf_mem h)
  have min := Nat.sInf_le (proper_subset once x ht)
  obtain rfl := le_antisymm min bound
  exact ⟨ht,le_antisymm (Nat.sInf_le ht) (Nat.sInf_le
    (proper_subset once x (Nat.sInf_mem ⟨_,ht⟩)))⟩

/-- Physical formulation, all fixed d ≥ 1, both relay conventions, full
global error range. Every price counts both client and record pins. -/
theorem native_limit (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ once : Bool,
      (∀ᶠ r in atTop, (properCosts once (quota c (d*r)) D (target r x)).Nonempty) ∧
      Tendsto (fun r : ℕ =>
        ((sInf (properCosts once (quota c (d*r)) D (target r x)) : ℕ) : ℝ) *
          width (d*r) / (↑(d*r):ℝ)^2) atTop
          (𝓝 (Pool.rateA (fun t => streams μ (t+1)) c D)) := by
  filter_upwards [relay_lossy_limit μ hμ hd hc hD] with x hx once
  obtain ⟨live,lim⟩ := hx once
  refine ⟨live.mono fun r h => ⟨_,(native_minimum once x h).1⟩,lim.congr' ?_⟩
  filter_upwards [live] with r h
  rw [(native_minimum once x h).2]
  rfl

#print axioms native_limit
end
end Crease.Law.Relay
