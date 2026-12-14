import ClassOffer20
import Offset20
import Cover20

/-!
Sweep both row parities of one column before moving to the next column
on its left. An offer can overwrite unfinished marks, but it cannot harm
a completed mark because all such marks lie outside its spill region.
-/
namespace Crease.Entropy
open Crease.Credits Crease.Reset

def targetOf (x : Ω) (z : Int) := x (z-1).toNat
def window (k : Nat) (x : Ω) (i : Nat) : Word k := fun j => x (i+j.val)
def start (o k L c u : Nat) := o+k*(c+3*L^2*u)

variable {n e W k L N C o c u m scale : Nat} {x : Ω}
  {labels : List (Word k)} {ℓ : Word k → Nat}

theorem window_read (x : Ω) (a A k N : Nat) :
    Reads a A k N (targetOf x) (fun i => window k x (a+6*A*i)) := by
  intro i _ j hj le
  unfold window targetOf
  apply congrArg x
  rw [show 6*(A:Int)*i = ↑(6*A*i:Nat) by simp]
  simp only [Fin.val_mk]
  omega

private theorem room_for (hk : 0 < k) (hl : 2 ≤ L) (ho : o < k)
    (lo : 6 ≤ c) (hi : c < 3*L^2) (hu : u < 2)
    (size : N = n/(6*(k*L^2))-1) (pos : 0 < N) :
    Room n (start o k L c u) (↑(k*L^2:Nat)) k N := by
  have up : c+3*L^2*u < 6*L^2 := by
    have := Nat.mul_le_mul_left (3*L^2) (show u ≤ 1 by omega)
    rw [Nat.mul_one] at this
    omega
  have large : 3*k ≤ k*L^2 := by
    have t := Nat.pow_le_pow_left hl 2
    rw [Nat.mul_comm 3]
    exact Nat.mul_le_mul_left _ (by omega)
  have low := Nat.mul_le_mul_left k (show 6 ≤ c+3*L^2*u by omega)
  have high := Nat.mul_le_mul_left k (show c+3*L^2*u+1 ≤ 6*L^2 by omega)
  rw [Nat.mul_succ,Nat.mul_left_comm k 6] at high
  have cut : 6*(k*L^2)*(N+1) ≤ n :=
    Nat.le_trans (Nat.mul_le_mul_left _ (show N+1 ≤ n/(6*(k*L^2)) by omega))
      (Nat.mul_div_le n _)
  rw [Nat.mul_succ] at cut
  have small : k ≤ k*L^2 := by omega
  constructor
  · unfold start
    omega
  · omega
  · rw [Int.mul_sub,Int.mul_one,show 6*↑(k*L^2:Nat) = (↑(6*(k*L^2):Nat) : Int) by simp, ← Int.natCast_mul (6*(k*L^2)) N]
    unfold start
    omega

def column (o k L N C c : Nat) (z : Int) : Prop :=
  ∃ u : Nat, u < 2 ∧ AtLane (start o k L c u) (↑(k*L^2:Nat)) k N C z

def spill (o k L c : Nat) (z : Int) : Prop :=
  ∃ u : Nat, Junk (start o k L c u) (↑(k*L^2:Nat)) k z

theorem separated_from_spill {c' : Nat} {z : Int} (lo : 6 ≤ c) (le : c ≤ c')
    (hi : c' < 3*L^2) (spot : column o k L N C c' z) :
    ¬spill o k L c z := by
  obtain ⟨v,_,i,_,j,hj,bj,rfl⟩ := spot
  rintro ⟨u,r,hit⟩
  apply offset_separation (o:=o) (u:=u) (u':=v) (i:=i) lo le hi hj bj r
  simpa only [start,Int.natCast_add,Int.natCast_mul] using hit

def columnFee (n e W k L o size : Nat) (len : Nat → Nat) (c : Nat) :=
  let N := n/(6*(k*L^2))-1
  total (List.range 2) (fun u => laneFee e W k L N size
    (total (List.range N) (fun i => len (start o k L c u + 6*(k*L^2)*i))))

theorem one_column (bs : BatchScale e W k L N C) (code : Code k W labels ℓ)
    (make : ∀ {a : Int}, Room n a (↑(k*L^2:Nat)) k N →
      Slice n e W k L N C a (k*L^2) (targetOf x))
    (hk : 0 < k) (ho : o < k) (size : N = n/(6*(k*L^2))-1)
    (lo : 6 ≤ c) (hi : c < 3*L^2) :
    Offer n (e*L^2*2^W)
      (columnFee n e W k L o labels.length (fun i => ℓ (window k x i)) c)
      (targetOf x) (column o k L N C c) (spill o k L c) := by
  subst N
  unfold columnFee
  refine (Offer.sum (List.range 2) _
    (fun u => AtLane (start o k L c u) (↑(k*L^2:Nat)) k (n/(6*(k*L^2))-1) C) ?_).trim ?_
      (fun _ => id) (Nat.le_refl _)
  · intro u hu
    have room := room_for hk bs.width ho lo hi (List.mem_range.mp hu) rfl bs.nonempty
    have deal := offer_lane code (window_read x _ _ _ _) (make room)
    exact deal.trim (fun _ => id) (fun _ h => ⟨u,h⟩) (Nat.le_refl _)
  · rintro z ⟨u,hu,spot⟩
    exact ⟨u,List.mem_range.mpr hu,spot⟩

/-- A program for columns [6,m) that also preserves any correctly written
sites in [m,3L²). The induction prepends column m to the previous program. -/
theorem sweep {f : Nat → Nat} {target : Int → Bool}
    (make : ∀ c, 6 ≤ c → c < 3*L^2 →
      Offer n scale (f c) target (column o k L N C c) (spill o k L c))
    (limit : m ≤ 3*L^2) :
    ∃ p, Legal n p ∧ (∀ ts ∈ p, Lower.Productive ts) ∧
      scale * cost p ≤ total (List.range m) f ∧
      ∀ u z c, 6 ≤ c → c < 3*L^2 → column o k L N C c z →
        c < m ∨ u z = some (target z) → play p u z = some (target z) := by
  induction m with
  | zero =>
    exact ⟨[],by simp [Legal],by simp,by simp [cost],
      fun _ _ _ _ _ _ h => h.resolve_left (Nat.not_lt_zero _)⟩
  | succ m ih =>
    obtain ⟨p,lp,live,fee,done⟩ := ih (by omega)
    rw [List.range_succ,append_total,tc,tn,Nat.add_zero]
    by_cases lo : 6 ≤ m
    · obtain ⟨q,⟨lq,lq',write⟩,fq⟩ := make m lo limit
      refine ⟨q++p,fun ts h => (List.mem_append.mp h).elim (lq ts) (lp ts),
        fun ts h => (List.mem_append.mp h).elim (lq' ts) (live ts),?_,?_⟩
      · rw [cost_append,Nat.mul_add]; omega
      intro u z c hc hi hit old
      rw [play_append]
      apply done _ z c hc hi hit
      by_cases le : m ≤ c
      · right
        apply write u z (separated_from_spill lo le hi hit)
        rcases old with lt|eq
        · have : c=m := by omega
          exact .inl (this ▸ hit)
        exact .inr eq
      exact .inl (by omega)
    exact ⟨p,lp,live,by omega,fun u z c hc hi hit old =>
      done u z c hc hi hit (.inr (old.resolve_left (by omega)))⟩

#print axioms one_column
#print axioms sweep
end Crease.Entropy
