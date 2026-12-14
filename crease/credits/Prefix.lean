import Selector
import Bridge

namespace Crease.Credits.Game
variable {A : Type} (g : Game A)

/-- The current choice was allowed in the history preceding it. -/
def plays (hist : List A) : List A → Prop
  | [] => True
  | x::xs => x ∈ g.moves ∧ g.valid hist x = true ∧ plays (x::hist) xs

/-- A word ends at the FIRST successful prefix. No endpoint along the
    trajectory is missing, no earlier prefix would have been enough. -/
def first (c : Nat) (b : Nat) : List A → Prop
  | [] => g.j ≤ b ∧ b ≤ g.j + 1
  | x::xs => b < g.j ∧ ∃ h, g.hits c x = some h ∧ first c (b+h) xs

structure Contract (hist : List A) (b : Tally) (cs : List Nat) (n : Nat)
    (out : List A × List Nat) : Prop where
  legal : g.plays hist out.1
  len : out.1.length ≤ n
  distinct : out.2.Nodup
  reached : ∀ c ∈ out.2, c ∈ cs ∧ g.first c (b c) out.1
  paid : g.score hist.length b cs ≤ n * (g.a^(g.j+1)*g.K) * out.2.length

variable {g} {D : List A}

theorem winCap (r : g.Ready D) (i : Nat) (b : Tally) (cs : List Nat) (x : A)
    (ok : ∀ c ∈ cs, b c < g.j ∧ g.good D c = true) :
    g.score (i+1) (g.update b x) (g.won cs b x) ≤
    g.a^(g.j+1)*g.K * (g.won cs b x).length := by
  unfold score
  rw [Nat.mul_comm _ (List.length _), ← tconst]
  apply tmono
  intro c hc
  obtain ⟨hc,hp⟩ := List.mem_filter.mp hc
  have small := (ok c hc).1
  have bound : g.update b x c ≤ g.j+1 := by
    unfold update
    cases e : g.hits c x with
    | none => simp; omega
    | some h => have w := r.two c x h e; simp; omega
  unfold value pay
  apply Nat.mul_le_mul _ (by omega)
  calc
    _ ≤ g.a^(g.update b x c) * g.a^(g.j+1-g.update b x c) :=
        Nat.mul_le_mul_left _ (Nat.pow_le_pow_left r.low _)
    _ = _ := by rw [← Nat.pow_add, Nat.add_sub_of_le bound]

theorem run_contract (r : g.Ready D) (n : Nat) (hist : List A) (b : Tally) (cs : List Nat)
    (clock : hist.length + n = g.K) (nd : cs.Nodup)
    (ok : ∀ c ∈ cs, b c < g.j ∧ g.good D c = true) :
    g.Contract hist b cs n (g.run n hist b cs) := by
  induction n generalizing hist b cs with
  | zero =>
    simp only [run]
    refine ⟨trivial, Nat.le_refl _, List.nodup_nil, by simp, ?_⟩
    simp [score,value,pay,←clock,tconst]
  | succ n ih =>
    have early : hist.length < g.K := by omega
    obtain ⟨x,he,scoreLe⟩ := common r hist b cs early ok
    have mem : x ∈ g.moves ∧ g.valid hist x = true := by
      have hw := picked (g.worth hist.length b cs) (g.moves.filter (g.valid hist))
      unfold choose at he
      rw [he] at hw
      exact List.mem_filter.mp hw.1
    let b' := g.update b x
    let w := g.won cs b x
    let l := g.live cs b x
    let tail := g.run n (x::hist) b' l
    have pre : ∀ c ∈ l, b' c < g.j ∧ g.good D c = true := by
      intro c hc
      obtain ⟨mem,pass⟩ := List.mem_filter.mp hc
      exact ⟨of_decide_eq_true (Bool.and_eq_true_iff.mp pass).2, (ok c mem).2⟩
    have recStep : g.Contract (x::hist) b' l n tail :=
      ih (x::hist) b' l (by simp; omega) (keepDistinct nd _) pre
    let cap := g.a^(g.j+1)*g.K
    have combined : g.score hist.length b cs ≤ cap*w.length + n*cap*tail.2.length := by
      rw [splitWorth] at scoreLe
      exact Nat.le_trans scoreLe (Nat.add_le_add (winCap r _ b cs x ok) recStep.paid)
    have price : ∀ m, w.length ≤ m → tail.2.length ≤ m →
        g.score hist.length b cs ≤ (n+1)*cap*m := by
      intro m wa ta
      rw [Nat.succ_mul, Nat.add_mul, Nat.add_comm (n*cap*m)]
      exact Nat.le_trans combined (Nat.add_le_add (Nat.mul_le_mul_left cap wa)
        (Nat.mul_le_mul_left (n*cap) ta))
    simp only [run, he]
    change g.Contract hist b cs (n+1)
      (if tail.2.length ≤ w.length then ([x],w) else (x::tail.1,tail.2))
    split
    · rename_i sooner
      refine ⟨⟨mem.1,mem.2,trivial⟩,by simp,keepDistinct nd _,?_,price w.length (Nat.le_refl _) sooner⟩
      intro c hc
      obtain ⟨memc,pass⟩ := List.mem_filter.mp hc
      have bs := (ok c memc).1
      have someHit := (Bool.and_eq_true_iff.mp pass).1
      have big : g.j ≤ g.update b x c := of_decide_eq_true (Bool.and_eq_true_iff.mp pass).2
      obtain ⟨h,hh⟩ := Option.isSome_iff_exists.mp someHit
      have small := r.two c x h hh
      simp [update,hh] at big
      exact ⟨memc,bs,h,hh,big,by omega⟩
    · rename_i later
      have nt := recStep.len
      refine ⟨⟨mem.1,mem.2,recStep.legal⟩,by simp; omega,recStep.distinct,?_,
        price tail.2.length (by omega) (Nat.le_refl _)⟩
      intro c hc
      obtain ⟨hl,done⟩ := recStep.reached c hc
      obtain ⟨memc,pass⟩ := List.mem_filter.mp hl
      obtain ⟨h,hh⟩ := Option.isSome_iff_exists.mp (Bool.and_eq_true_iff.mp pass).1
      refine ⟨memc,(ok c memc).1,h,hh,?_⟩
      simpa [b',update,hh] using done

theorem solve_contract (r : g.Ready D) (jpos : 0 < g.j) (cs : List Nat)
    (nd : cs.Nodup) (good : ∀ c ∈ cs, g.good D c = true) :
    g.Contract [] (fun _ => 0) cs g.K (g.solve cs) :=
  run_contract r g.K [] (fun _ => 0) cs (by simp) nd (fun c hc => ⟨jpos,good c hc⟩)

theorem solve_bound (r : g.Ready D) (jpos : 0 < g.j) (cs : List Nat)
    (nd : cs.Nodup) (good : ∀ c ∈ cs, g.good D c = true) :
    cs.length * (g.K-2*g.J*g.j) * g.d^(g.j+1) ≤
      g.K * (g.a^(g.j+1)*g.K) * (g.solve cs).2.length := by
  have h := (solve_contract r jpos cs nd good).paid
  simp only [score,value,pay,Nat.pow_zero,Nat.sub_zero,Nat.one_mul,List.length_nil,tconst] at h
  rw [Nat.mul_assoc, Nat.mul_comm (g.K-2*g.J*g.j)]
  exact h

#print axioms run_contract
#print axioms solve_bound
end Crease.Credits.Game
