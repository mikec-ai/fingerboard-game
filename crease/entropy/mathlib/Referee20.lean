import Primitive20
import Statement20

/-!
An independent formulation of the carried source law.

Read `expanded` with `straddles`, `tick`, `one`, `run`, `inside`, `good`
and `active`. Every phase starts flat, keeping the previous signs.
The simulator follows each material site z with integer coordinates.
Its two neighbors must straddle the hinge to receive ink at z.
A selected side is reflected by taking the absolute distance to the
hinge. A backward crossing reverses the sign. Old tips retain their ink.

`equivalent` compares this simulator to the original semantics on every
program. The limit proof is reused from `source_law`. The resulting
statement expands cylinder probabilities and sums in bits and produces
a minimizing program for each n almost surely. Competing programs may
include idle turns. The minimizing program can avoid them.
-/

namespace Crease.Entropy.Referee
open Crease.Reset Filter MeasureTheory
open scoped BigOperators Topology

abbrev M := Int → Option Bool
abbrev State := (Int → Int) × M

def straddles (s : Int → Int) (z : Int) (h : Int) : Bool :=
  decide ((s (z-1) < h ∧ h < s (z+1)) ∨ (s (z+1) < h ∧ h < s (z-1)))

def tick (r : State) (t : Turn) : State :=
  (fun z => if t.moveLeft then t.h + (r.1 z - t.h).natAbs else t.h - (r.1 z - t.h).natAbs,
   fun z => if straddles r.1 z t.h then
     some (if r.1 (z-1) < t.h then t.sense else !t.sense)
   else r.2 z)

def one (u : M) (ts : List Turn) := ts.foldl tick (id,u)
def run (p : List (List Turn)) := p.foldl (fun u ts => (one u ts).2) (fun _ => none)

/-- No straight crossing outside the target, even at an intermediate step. -/
def inside (n : Nat) (p : List (List Turn)) : Prop :=
  ∀ ts ∈ p, ∀ pre t rest, ts = pre ++ t::rest → ∀ z,
    straddles (one (fun _ => none) pre).1 z t.h → 1 ≤ z ∧ z ≤ (n:Int)

def good (n : Nat) (x : Nat → Bool) (p : List (List Turn)) :=
  inside n p ∧ ∀ i : Nat, i<n → run p (i+1) = some (x i)

theorem crossing_eq (ts : List Turn) (t : Turn) (z : Int) :
    straddles (phase ts).pos z t.h = crosses (phase ts) t z := by
  have a := unit_edges ts (z-1)
  have b := unit_edges ts z
  rw [show z-1+1=z by omega] at a
  apply Bool.eq_iff_iff.mpr
  simp only [straddles,crosses, decide_eq_true_eq]
  omega

theorem one_correct (u : M) (ts : List Turn) :
    one u ts = ((phase ts).pos,overlay (phase ts).ink u) := by
  rw [←List.reverse_reverse ts]
  generalize ts.reverse = vs
  induction vs with
  | nil => rfl
  | cons t vs ih =>
    rw [List.reverse_cons,Roll.phase_snoc]
    have step : one u (vs.reverse ++ [t]) = tick (one u vs.reverse) t := by
      simp only [one,List.foldl_append,List.foldl_cons,List.foldl_nil]
    rw [step,ih]
    apply Prod.ext
    · funext z
      simp only [tick,turn,bend]
      cases e : t.moveLeft <;> simp only [e, if_true,Bool.false_eq_true,if_false]
      all_goals split <;> omega
    · funext z
      simp only [tick,turn,crossing_eq,overlay]
      by_cases hit : crosses (phase vs.reverse) t z
      · rcases transverse hit with f | b
        · simp [hit,f.1,f.2,show t.h - 1 < t.h by omega,show t.h - 1 < t.h + 1 by omega]
        · simp [hit,b.1,b.2,show ¬t.h + 1 < t.h by omega,show ¬ t.h+1<t.h-1 by omega]
      simp [hit]

theorem run_correct (p : List (List Turn)) :
    run p = play p blank := by
  suffices ∀ u : M, p.foldl (fun v ts => (one v ts).2) u = play p u from this blank
  induction p with
  | nil => intro u; rfl
  | cons ts p ih => intro u; rw [List.foldl_cons,one_correct,play,ih]

theorem anywhere (ts : List Turn) (z : Int) (h : (phase ts).ink z ≠ none) :
    ∃ pre t rest, ts = pre ++ t::rest ∧ crosses (phase pre) t z := by
  rw [←List.reverse_reverse ts] at h ⊢
  generalize ts.reverse = vs at *
  induction vs with
  | nil => exact (h rfl).elim
  | cons t vs ih =>
    rw [List.reverse_cons,Roll.phase_snoc] at h
    rw [List.reverse_cons]
    by_cases a : crosses (phase vs.reverse) t z
    · exact ⟨vs.reverse,t,[],rfl,a⟩
    obtain ⟨pre,q,rest,eq,hit⟩ := ih (by simpa only [turn,a,if_false] using h)
    exact ⟨pre,q,rest++[t],by rw [eq,List.append_assoc,List.cons_append],hit⟩

/-- Full agreement on legal programs and requested signs. -/
theorem equivalent (n : Nat) (x : Nat → Bool) (p : List (List Turn)) :
    good n x p ↔ Legal n p ∧
      (sites n).map (play p blank) = (List.ofFn (fun i : Fin n => x i.val)).map some := by
  unfold good inside
  simp only [one_correct,crossing_eq,run_correct]
  apply and_congr
  · constructor
    · intro h ts hit z mark
      obtain ⟨pre,q,rest,eq,t⟩ := anywhere ts z mark
      exact h ts hit pre q rest eq z t
    · intro ok ts hit pre t rest eq z a
      subst ts
      exact crossing_inside (ok _ hit) a
  constructor
  · intro h
    apply List.ext_getElem
    · simp [sites]
    intro i hi _
    simp only [sites,List.length_map,List.length_range] at hi
    simpa [sites] using h i hi
  · intro h i hi
    have a := congrArg (fun ys => ys[i]?) h
    simpa [sites,List.getElem?_eq_getElem,hi] using a

/-- The guide's three hinges. After the first two turns sites 1, 3, 5
coincide. Only 1 and 5 take signs at the last hinge. The old mark at 3
stays true even though the last sense is false. -/
theorem contact :
    let ts : List Turn := [⟨3,false,true⟩,⟨2,false,true⟩]
    let r := one (fun _ => none) ts
    let t : Turn := ⟨1,false,false⟩
    ([0,1,2,3,4,5,6].map r.1 = [0,1,2,1,2,1,0]) ∧
    [1,3,5].map (fun z => straddles r.1 z 1) = [true,false,true] ∧
    r.2 3 = some true ∧
    [1,3,5].map (tick r t).2 = [some false,some true,some true] := by decide

/-- Each cylinder uses the first k coordinates of the given process. -/
theorem cylinder (μ : Measure (ℕ → Bool)) (k : ℕ) :
    blockH μ k / (k : ℝ) / Real.log 2 =
      (∑ w : Fin k → Bool,
        let p := (μ {y | ∀ i : Fin k, y i.val = w i}).toReal;
        -p * Real.logb 2 p) / (k : ℝ) := by
  rw [div_right_comm,blockH,Finset.sum_div]
  refine congrArg (fun z : ℝ => z / (k:ℝ)) (Finset.sum_congr rfl ?_)
  intro w _
  have same : {y : ℕ → Bool | pref k y = w} = {y | ∀ i : Fin k, y i.val = w i} := by
    ext y
    exact ⟨fun h i => congrFun h i,fun h => funext h⟩
  simp only [Real.logb,prob,same,Measure.real_def,mul_div_assoc]

/-- Each turn has a crossing somewhere. -/
def active (p : List (List Turn)) : Prop :=
  ∀ ts ∈ p, ∀ pre t rest, ts = pre ++ t::rest →
    ∃ z, straddles (one (fun _ => none) pre).1 z t.h

theorem pick (n : ℕ) (x : ℕ → Bool) (T : ℕ)
    (budget : ∀ b : ℕ, T ≤ b ↔
      ∃ p : Program, Legal n p ∧ cost p ≤ b ∧
        (sites n).map (play p blank) =
          (List.ofFn (fun i : Fin n => x i.val)).map some) :
    ∃ p : List (List Turn), active p ∧ good n x p ∧
      (p.map List.length).sum = T ∧
      ∀ q, good n x q → (p.map List.length).sum ≤ (q.map List.length).sum := by
  obtain ⟨q,hq,fee,written⟩ := (budget _).mp (le_refl T)
  obtain ⟨p,live,cheap,same,valid⟩ := productive_program q
  have inside := (valid n).mpr hq
  have full := (equivalent n x p).mpr ⟨inside,by rw [same,written]⟩
  have bottom : ∀ q, good n x q → T ≤ cost q := by
    intro q ok
    obtain ⟨valid,marks⟩ := (equivalent n x q).mp ok
    exact (budget _).mpr ⟨q,valid,le_refl _,marks⟩
  have equality : cost p = T := le_antisymm (cheap.trans fee) (bottom p full)
  have paid (p : Program) : (p.map List.length).sum = cost p := Independent.paid_eq p
  refine ⟨p,?_,full,(paid p).trans equality,?_⟩
  · intro ts h pre t rest eq
    obtain ⟨z,hz⟩ := live ts h pre t rest eq
    refine ⟨z,?_⟩
    rw [one_correct]
    exact (crossing_eq pre t z).trans hz
  · intro q ok
    rw [paid,paid,equality]
    exact bottom q ok

/-- The entropy and minimum normalized turn count have the same limit. -/
theorem expanded (μ : Measure (ℕ → Bool)) [IsProbabilityMeasure μ]
    (stationary_and_ergodic : Ergodic (fun (x : ℕ → Bool) (i : ℕ) => x (i+1)) μ) :
    ∃ h : ℝ,
      Tendsto (fun k : ℕ =>
        (∑ w : Fin k → Bool,
          let p := (μ {y | ∀ i : Fin k, y i.val = w i}).toReal;
          -p * Real.logb 2 p) / (k : ℝ)) atTop (𝓝 h) ∧
      ∀ᵐ x ∂μ, ∃ P : ℕ → List (List Turn),
        (∀ n, active (P n) ∧ good n x (P n) ∧
            ∀ q, good n x q → ((P n).map List.length).sum ≤ (q.map List.length).sum) ∧
        Tendsto (fun n : ℕ =>
          (((P n).map List.length).sum : ℝ) * Real.logb 2 n / n) atTop (𝓝 h) := by
  obtain ⟨h,entropy,law⟩ := source_law μ stationary_and_ergodic
  refine ⟨h,entropy.congr' (Eventually.of_forall (cylinder μ)),?_⟩
  filter_upwards [law] with x hx
  obtain ⟨T,budget,lim⟩ := hx
  let fact := fun n => pick n x (T n) (budget n)
  let P := fun n => Classical.choose (fact n)
  have spec := fun n => Classical.choose_spec (fact n)
  refine ⟨P,fun n => ⟨(spec n).1,(spec n).2.1,(spec n).2.2.2⟩,?_⟩
  refine lim.congr' (Eventually.of_forall ?_)
  intro n
  have pay : ((P n).map List.length).sum = T n := (spec n).2.2.1
  rw [←pay]

#print axioms expanded
end Crease.Entropy.Referee
