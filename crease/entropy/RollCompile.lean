import BlockPrepare
import Roll

/-!
Compile a guarded list of geometric setup axes and a contiguous sign
block to a single carried phase, retaining the exact cost and support.
-/

namespace Crease.Entropy.Block
open Crease.Reset Crease.Credits.Lower Crease.Credits.Peaks

variable {a A : Int} {k N : Nat} {ys : List Nat} {fee : Nat}
  {axes : List Int} {centers : AllPacket.Sites} {top : Int}

private theorem prepare {P : AllPacket.Sites} {ts : List Turn}
    (live : Productive ts) (ink : ∀ z, (phase ts).ink z ≠ none → P z)
    (ok : legal (check P) (phase ts).pos axes) :
    ∃ ps : List Turn, Productive ps ∧ ps.length = ts.length + axes.length ∧
      (phase ps).pos = applyAxes (phase ts).pos axes ∧
      ∀ z, (phase ps).ink z ≠ none → P z := by
  induction axes generalizing ts with
  | nil => exact ⟨ts,live,rfl,rfl,ink⟩
  | cons h hs ih =>
    obtain ⟨⟨⟨x,hit⟩,clear⟩,guard,rest⟩ := ok
    let next := ts ++ [⟨h,false,false⟩]
    have pos : (phase next).pos = AllPacket.turn (phase ts).pos h := by
      unfold next
      rw [Roll.phase_snoc]
      funext z
      simp [turn,bend,AllPacket.turn]
      split <;> omega
    have prod : Productive next :=
      Roll.productive_snoc live ⟨x,decide_eq_true ⟨hit,clear x hit⟩⟩
    have mem : ∀ z, (phase next).ink z ≠ none → P z := by
      intro z hz
      by_cases contact : (phase ts).pos z = h
      · exact guard z contact
      apply ink z
      simpa [next,Roll.phase_snoc,turn,crosses,contact] using hz
    obtain ⟨ps,live',size,eq,marks⟩ := ih prod mem (by rw [pos];exact rest)
    refine ⟨ps,live',?_,?_,marks⟩
    · simp only [next,List.length_append,List.length_cons,List.length_nil] at size ⊢
      omega
    · rw [eq,pos]
      rfl

theorem Ready.writes (ready : Ready a A k N ys fee axes centers top) :
    Writes a A k N ys fee := by
  intro bit
  obtain ⟨ts,live,size,positions,marks⟩ := prepare (ts:=[]) (P:=pending a A k N)
    (by simp [Productive]) (fun _ hz => (hz rfl).elim) ready.valid
  change (phase ts).pos = applyAxes id axes at positions
  have band : AllPacket.profile (phase ts).pos centers top k := positions.symm ▸ ready.band
  have cap : ∀ x, (phase ts).pos x ≤ top := by rw [positions];exact ready.cap
  refine ⟨ts ++ Roll.turns top bit k, Roll.productive cap band ready.live live bit,
    by simp [size,ready.fee_eq], ?_, ?_⟩
  · intro i hi j lo bound
    exact Roll.right cap band (ready.selected i hi) lo bound bit
  intro z hz
  by_cases hit : Roll.Hit centers k z
  · obtain ⟨t,lo,hi,h|h⟩ := hit
    · obtain ⟨l,r,m,p,q⟩ := ready.guard _ h
      exact ⟨by omega,by omega,.inl ⟨m,by omega,by omega⟩⟩
    · obtain ⟨l,r,_⟩ := ready.guard _ h
      refine ⟨by omega,by omega,?_⟩
      rcases ready.cover _ h with ⟨i,hi',eq⟩ | ⟨m,eq⟩
      · exact .inr ⟨i,hi',t.toNat,by omega,by omega,by omega⟩
      · exact .inl ⟨m,by omega,by omega⟩
  · rw [Roll.keep cap band hit bit] at hz
    obtain ⟨l,r,m,p,q⟩ := marks _ hz
    exact ⟨by omega,by omega,.inl ⟨m,by omega,q⟩⟩

#print axioms Ready.writes

end Crease.Entropy.Block
