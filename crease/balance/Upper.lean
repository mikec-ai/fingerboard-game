import Anywhere
import Split
import IterateCover
import Jensen

/-! Every real set missing a target by at least one fourteenth of
the spacing has Hausdorff dimension at most log 2 / log (10/3). -/
namespace Crease.Balance
open Set MeasureTheory
open scoped ENNReal

private theorem restrict_cell {S : Set ℝ} (h : IsCompact S) {u x : ℝ} (pos : 0 ≤ u)
    (small : u ≤ Metric.diam S / 2) :
    let T := S ∩ Icc x (x+u)
    (T ⊆ S ∧ IsCompact T ∧ Metric.diam T ≤ Metric.diam S / 2) ∧
      Metric.diam T ^ critical ≤ u ^ critical := by
  have bound : Metric.diam (S ∩ Icc x (x+u)) ≤ u := by
    have b := Metric.diam_mono (inter_subset_right (s:=S) (t:=Icc x (x+u)))
      isCompact_Icc.isBounded
    rwa [Real.diam_Icc (by linarith),add_sub_cancel_left] at b
  exact ⟨⟨inter_subset_left,h.inter_right isClosed_Icc,bound.trans small⟩,
    Real.rpow_le_rpow Metric.diam_nonneg bound critical_pos.le⟩

theorem cover_rule : coverStep critical := by
  intro S h safe
  obtain ⟨a,b,c,e,u,v,w,t,sub,hu,hv,hw,ht,su,sv,sw,st,cost⟩ := split S h safe
  have A := restrict_cell (x:=a) h hu su
  have B := restrict_cell (x:=b) h hv sv
  have C := restrict_cell (x:=c) h hw sw
  have E := restrict_cell (x:=e) h ht st
  let T : Fin 4 → Set ℝ := ![S ∩ Icc a (a+u), S ∩ Icc b (b+v),
    S ∩ Icc c (c+w), S ∩ Icc e (e+t)]
  refine ⟨T, ?_, ?_, ?_⟩
  · intro x hx
    apply mem_iUnion.mpr
    rcases sub hx with ((h'|h')|h')|h'
    · exact ⟨0,hx,h'⟩
    · exact ⟨1,hx,h'⟩
    · exact ⟨2,hx,h'⟩
    · exact ⟨3,hx,h'⟩
  · intro i
    have cases : ∀ i : Fin 4, i=0 ∨ i=1 ∨ i=2 ∨ i=3 := by decide
    rcases cases i with rfl|rfl|rfl|rfl
    · exact A.1
    · exact B.1
    · exact C.1
    · exact E.1
  · rw [Fin.sum_univ_four]
    refine (add_le_add (add_le_add (add_le_add A.2 B.2) C.2) E.2).trans ?_
    rcases cost with ⟨two,eq,eq'⟩|four
    · rw [eq,eq',Real.zero_rpow critical_pos.ne',add_zero,add_zero]
      exact two_widths hu hv two
    exact four_widths hu hv hw ht four

theorem universal_upper (S : Set ℝ) (safe : avoidsAt S (1/14)) :
    dimH S ≤ ENNReal.ofReal critical := by
  refine globalize _ (fun U h test => ?_) S safe
  let d : NNReal := ⟨critical,critical_pos.le⟩
  have cost := measure_of_step critical_pos cover_rule U h test
  exact (dimH_le_of_hausdorffMeasure_ne_top (d:=d) (s:=U)
    (cost.trans_lt ENNReal.ofReal_lt_top).ne).trans_eq (ENNReal.coe_nnreal_eq d)

#print axioms cover_rule
#print axioms universal_upper
end Crease.Balance
