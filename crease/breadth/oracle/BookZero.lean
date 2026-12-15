import CoverLimit

/-!
Zero distortion with independent budgets. Every sufficiently typical word
is itself a codeword. Count each empirical type and pay the number of
types only once. Null rows are allowed.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real Filter Topology
open scoped Classical
noncomputable section
variable {k M : ℕ} {P : Pool.Source k}

private def countClass {I A : Type} [Fintype I] [Fintype A] (x : I → A) := card (Words x)

private lemma count_pos {I A : Type} [Fintype I] [Fintype A] (x : I → A) : 0 < countClass x := words_pos x

private theorem entropy_units (x : Fin M → Pool.Word k) (hm : 0 < M) :
    entropy x = Pool.entropy (empirical x hm) * log 2 := by
  have hf (a : Pool.Word k) : (freq x a : ℝ) = Pool.Count.count x a := by
    unfold freq Pool.Count.count
    rw [card_subtype]
  unfold entropy Pool.entropy
  rw [div_mul_cancel₀ _ Pool.log_two_pos.ne']
  simp only [empirical,hf,card_fin,Finset.sum_neg_distrib]

private theorem cardinality (x : Fin M → Pool.Word k) (hm : 0 < M) :
    log (countClass x) ≤ M * (Pool.entropy (empirical x hm) * log 2) +
      listOverhead (Fin M) (Pool.Word k) (Pool.Word k) k := by
  have h := (abs_le.mp (words_error x (by simpa using hm))).2
  rw [entropy_units x hm,card_fin] at h
  unfold listOverhead
  rw [card_fin]
  have hl := Pool.log_two_pos
  have hp : 0 ≤ log (2 + M*k*log 2) :=
    log_nonneg (le_trans (by norm_num : (1:ℝ) ≤ 2) (le_add_of_nonneg_right (by positivity)))
  have hs : 0 ≤ log (M + 1 : ℝ) := log_nonneg (by simp)
  have bound : 1 + (card (Pool.Word k) : ℝ) ≤
      3 + card (Pool.Word k) + card (Pool.Word k) + card (Pool.Word k)*card (Pool.Word k) := by
    nlinarith [Nat.cast_nonneg (α:=ℝ) (card (Pool.Word k))]
  have hstep := mul_le_mul_of_nonneg_right bound (add_nonneg zero_le_one hs)
  exact (sub_le_iff_le_add'.mp h).trans
    (add_le_add_left (hstep.trans (le_add_of_nonneg_right hp)) _)

private def indexOf {I A : Type} [Fintype I] (x : I → A) (a : A) : Fin (card I+1) :=
  ⟨freq x a,Nat.lt_succ_of_le (card_subtype_le _)⟩

private theorem by_type {I A : Type} [Fintype I] [Fintype A] (D : Finset (I → A)) (n : ℕ)
    (bound : ∀ x ∈ D, countClass x ≤ n) : D.card ≤ (card I+1)^card A * n := by
  let T := (Finset.univ : Finset (A → Fin (card I+1)))
  have h (p : A → Fin (card I+1)) (_ : p ∈ T) :
      (D.filter (fun x => indexOf x = p)).card ≤ n := by
    by_cases ex : ∃ x ∈ D, indexOf x = p
    · obtain ⟨x,hx,rfl⟩ := ex
      apply le_trans _ (bound x hx)
      unfold countClass Words
      rw [card_subtype]
      apply Finset.card_le_card
      intro u hu
      have eq := (Finset.mem_filter.mp hu).2
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,fun a =>
        congrArg Fin.val (congrFun eq a)⟩
    · have hz : (D.filter (fun x => indexOf x = p)) = ∅ := by
        rw [← Finset.not_nonempty_iff_eq_empty]
        rintro ⟨x,hx⟩
        exact ex ⟨x,Finset.mem_filter.mp hx⟩
      simp [hz]
  rw [Finset.card_eq_sum_card_fiberwise (f:=indexOf) (t:=T) (fun _ _ => Finset.mem_univ _)]
  apply (Finset.sum_le_sum h).trans
  simp only [T,Finset.sum_const,Finset.card_univ,card_fun,card_fin,Nat.nsmul_eq_mul,le_refl]


/-- Uniform zero-error supply over all nearby disjoint input types. -/
theorem exact_disjoint {i c : ℝ} (hc : 0 < c) (hi : Pool.entropy P < i)
    (hw : Pool.load P < c*i) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ᶠ M : ℕ in atTop,
      ∃ C : Finset (Pool.Word (M*k)), C.card ≤ 2^⌈M*i⌉₊ ∧
        (∀ v ∈ C, Pool.weight v ≤ c*⌈M*i⌉₊) ∧
        ∀ x : Fin M → Pool.Word k, Near P δ x →
          ∃ v ∈ C, Pool.hamming (flatten x) v ≤ (0:ℝ)*(M*k : ℕ) := by
  obtain ⟨s,hs,si⟩ := exists_between hi
  have nn : 0 ≤ Pool.entropy P := by simpa using Pool.info_nn (Pool.diagonal P)
  have ps := nn.trans_lt hs
  obtain ⟨ε,hε,gap⟩ := exists_between (lt_min (sub_pos.mpr hs) (sub_pos.mpr hw))
  obtain ⟨a,b⟩ := lt_min_iff.mp gap
  obtain ⟨δ,hδ,modulus⟩ := stable (Pool.diagonal P) hε
  refine ⟨δ,hδ,?_⟩
  have scale := list_small k (mul_pos (show 0 < s - (Pool.entropy P + ε) by linarith)
    Pool.log_two_pos)
  filter_upwards [scale,combine_small (card (Pool.Word k)) ps si,eventually_gt_atTop 0]
    with M rate count hm
  let T := Finset.univ.filter (fun x : Fin M → Pool.Word k => Near P δ x)
  have close (x : Fin M → Pool.Word k) (hx : x ∈ T) :
      Pool.entropy (empirical x hm) ≤ Pool.entropy P + ε ∧
      Pool.load (empirical x hm) ≤ Pool.load P + ε := by
    have h := modulus (Pool.diagonal (empirical x hm)) (by
      intro a b
      by_cases ab : b = a
      · simpa only [Pool.diagonal,if_pos ab,empirical] using (Finset.mem_filter.mp hx).2 a
      · simp [Pool.diagonal,ab,hδ])
    simpa only [Pool.diagonal_info,Pool.diagonal_out] using And.intro h.1 h.2.1
  have one (x : Fin M → Pool.Word k) (hx : x ∈ T) :
      countClass x ≤ 2^⌈M*s⌉₊ := by
    have bound : log (countClass x) ≤ (⌈M*s⌉₊:ℝ) * log 2 := by
      have hi' := mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_right (close x hx).1 Pool.log_two_pos.le) (Nat.cast_nonneg (α:=ℝ) M)
      linarith only [hi',rate,cardinality x hm,
        mul_le_mul_of_nonneg_right (Nat.le_ceil ((M:ℝ)*s)) Pool.log_two_pos.le]
    have v := (log_le_iff_le_exp (Nat.cast_pos.mpr (count_pos x))).mp bound
    rw [exp_nat_mul,exp_log (by norm_num : (0:ℝ)<2)] at v
    exact_mod_cast v
  have hT := by_type T _ one
  rw [card_fin] at hT
  refine ⟨T.image flatten, Finset.card_image_le.trans (hT.trans count),?_,?_⟩
  · intro v hv
    obtain ⟨x,hx,rfl⟩ := Finset.mem_image.mp hv
    have h := (measured_realizes x x hm).weight ⟨x,fun _ => rfl⟩
    have diag : measured x x hm = Pool.diagonal (empirical x hm) := by
      apply (Pool.exact_iff _).mp
      have e := (measured_realizes x x hm).cost Pool.hamming
      simp only [Pool.hamming_self,Finset.sum_const_zero,card_fin] at e
      exact (mul_eq_zero.mp e.symm).resolve_left (by positivity)
    rw [diag,Pool.diagonal_out] at h
    apply h.trans_le
    have small : Pool.load (empirical x hm) ≤ c*i := by linarith [(close x hx).2]
    linarith only [mul_le_mul_of_nonneg_left small (Nat.cast_nonneg (α:=ℝ) M),
      mul_le_mul_of_nonneg_left (Nat.le_ceil ((M:ℝ)*i)) hc.le]
  · intro x hx
    exact ⟨flatten x,Finset.mem_image_of_mem _ (Finset.mem_filter.mpr
      ⟨Finset.mem_univ _,hx⟩),by simp⟩

end
end Crease.Entropy.Breadth.Cover
