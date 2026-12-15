import SourceWindows
import SourceTriple
import SourceHeightBound
import Mathlib.Data.Nat.Lattice

/-! Explicit layout separation, including a minimum over all legal reset
programs. In each hypothesis the cap is imposed on the infinite strip.
Both optima have witnesses, even for the expensive target. -/
namespace Crease.Law.Strip
open Crease.Reset Crease.Credits

def Regime := Nat → Program → Prop

def Between (R : Regime) :=
  (∀ n p, low n p → R n p) ∧ (∀ n p, R n p → capped n p)

theorem low_between : Between low := ⟨fun _ _ h => h,fun _ _ h => h.capped⟩
theorem cap_between : Between capped := ⟨fun _ _ h => h.capped,fun _ _ h => h⟩

def charges (R : Regime) (n : Nat) (w : Int → Bool) : Set Nat :=
  {m | ∃ p, R n p ∧ Complete n p w ∧ cost p = m}

noncomputable def opt (R : Regime) (n : Nat) (w : Int → Bool) : Nat :=
  sInf (charges R n w)

theorem direct_low (n : Nat) (w : Int → Bool) : n ∈ charges low n w := by
  refine ⟨direct (sites n) w,⟨direct_certified n _ _ (fun _ h => mem_sites.mp h),?_⟩,?_,?_⟩
  · intro ts ht
    obtain ⟨x,_,rfl⟩ := List.mem_map.mp ht
    exact short_height (by simp)
  · intro u z hz he
    rw [direct_play,if_pos (mem_sites.mpr ⟨hz,he⟩)]
  · simp [direct_cost,sites]

theorem optimum {R : Regime} (between : Between R) (n : Nat) (w : Int → Bool) :
    opt R n w ∈ charges R n w ∧ opt R n w ≤ n := by
  obtain ⟨p,h,e,c⟩ := direct_low n w
  have m : n ∈ charges R n w := ⟨p,between.1 _ _ h,e,c⟩
  exact ⟨Nat.sInf_mem ⟨_,m⟩,Nat.sInf_le m⟩

theorem middle_cost {l s : Nat} (h : 4*s ≤ l) (hs : 0 < s) (w : Int → Bool) :
    2*l ∈ charges low (3*l) (middle l s w) := by
  have opp : ∀ j ∈ sites l, middle l s w j = !middle l s w (j+2*l) := by
    intro j hj
    have := mem_sites.mp hj
    unfold middle insertAt
    rw [if_pos (by omega),if_neg (by omega),if_neg (by omega)]
    unfold alternating
    apply Bool.eq_iff_iff.mpr
    simp; omega
  obtain ⟨a,b,c,d⟩ := triples_spec l (by omega) _ opp
  exact ⟨_,⟨a,fun _ m => short_height (b _ m)⟩,c,d⟩

theorem low_exact {l s : Nat} (h : 4*s ≤ l) (hs : 0 < s) (w : Int → Bool) :
    opt low (3*l) (middle l s w) = 2*l := by
  have a := Nat.sInf_le (middle_cost h hs w)
  obtain ⟨p,hp,out,e⟩ := (optimum low_between (3*l) (middle l s w)).1
  have := hp.bound out
  exact Nat.le_antisymm a (by omega)

theorem placement {R : Regime} (between : Between R) {l s : Nat} (h : 4*s ≤ l)
    (hs : 0 < s) (w : Int → Bool) :
    opt R (3*l) (middle l s w) ≤ 2*l ∧
    3*l-4*s ≤ opt R (3*l) (late l s w) ∧
    ∀ k, k ≤ 2*s → ∀ pat : Fin k → Bool,
      occurrences (3*l) k (middle l s w) pat = occurrences (3*l) k (late l s w) pat := by
  obtain ⟨p,hp,out,e⟩ := middle_cost h hs w
  have m : 2*l ∈ charges R (3*l) (middle l s w) := ⟨p,between.1 _ _ hp,out,e⟩
  refine ⟨Nat.sInf_le m,?_,fun _ hk => same_windows h hk w⟩
  obtain ⟨u,hu,good,eq⟩ := (optimum between (3*l) (late l s w)).1
  rw [← eq]
  apply prefix_lower (by omega) (between.2 _ _ hu) good
  intro x _ hx
  unfold late insertAt
  rw [if_pos (by omega)]

theorem quarter {R : Regime} (between : Between R) {s : Nat} (hs : 0 < s)
    (w : Int → Bool) :
    5 * opt R (24*s) (middle (8*s) s w) ≤ 4 * opt R (24*s) (late (8*s) s w) := by
  obtain ⟨a,b,_⟩ := placement between (l:=8*s) (by omega) hs w
  rw [show 24*s = 3*(8*s) by omega]
  omega

#print axioms placement
#print axioms low_exact
#print axioms quarter
end Crease.Law.Strip
