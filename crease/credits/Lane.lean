import Prefix
import AvgColors
import LawTriangle

/-!
A lane is an actual coloring of [0,N). This is the entry point for the dense
selection theorem. The algorithm computes unrestricted scores by summing at
one scale at a time. It never materializes the cross-scale multiplicities.
-/
namespace Crease.Credits.Lane
open Law
open Colors (pair count num den)
abbrev Color := Nat → Option Bool
abbrev Result := List Draw × List Nat

def game (f : Color) (N J j t : Nat) (ws : List Nat) : Game Draw where
  J := J
  j := j
  K := 8*J*J
  a := num f N J
  d := den f N J
  moves := candidates (ws.mergeSort (· ≤ ·))
  valid := allowed t
  hits c x := pair f N c x.2

theorem compressed_exact (ws : List Nat) (F : Nat → Nat) :
    triangularScore ws (mass ws) F = total (sample (repeats ws) ws) (fun x => F x.2) :=
  (triangular_sample ws (repeats ws) F).symm

def eligible (f : Color) (N J : Nat) (ws : List Nat) : List Nat :=
  let a := num f N J
  let d := den f N J
  (List.range N).filter fun c => decide
    ((J+1)*(ws.length * denominator ws)*d^2 ≤
      J*triangularScore ws (denominator ws) (fun r => gain a d (pair f N c r)))

def select (f : Color) (N J j t : Nat) (ws : List Nat) : Result :=
  (game f N J j t ws).solve (eligible f N J ws)

variable {f : Color} {N J j t : Nat} {ws : List Nat}

theorem eligible_exact (f : Color) (N J j t : Nat) (ws : List Nat) :
    eligible f N J ws =
    (List.range N).filter ((game f N J j t ws).good (sample (repeats ws) ws)) := by
  unfold Game.good
  simp only [eligible, game, ← lcm_threshold, compressed_exact, sample_length (equal ws)]

theorem enough (hJ : 0 < J) (hN : 0 < N) (dense : N ≤ den f N J)
    (small : ∀ w ∈ ws, 2*w*(J*J+2*J) ≤ N)
    (positive : 0 < (sample (repeats ws) ws).length) :
    N ≤ 4*J^3*(eligible f N J ws).length := by
  have mn := Colors.num_lower f N J
  have mx := Colors.num_upper hJ dense
  have e := Avg.good (f:=fun x => Colors.weight (num f N J) (den f N J) (f x))
    hJ hN (Nat.lt_of_lt_of_le hN dense) (fun x _ => Colors.max_weight (f x) mn)
    mx (Colors.mass f N J) small positive
  simpa only [eligible, ← lcm_threshold, compressed_exact, total, Colors.pair_gain, sample_length (equal ws)] using e

theorem playable (hJ : 257 ≤ J) (ht : t = J^7) (hN : 0 < N)
    (dense : N ≤ den f N J) (cnt : ws.length = t) (nd : ws.Nodup)
    (wide : ∀ w ∈ ws, t ≤ w) :
    (game f N J j t ws).Ready (sample (repeats ws) ws) := by
  have hp : 0 < J := by omega
  have tp : 0 < t := ht ▸ Nat.pow_pos hp
  have pos : ∀ w ∈ ws, 0 < w := fun w h => Nat.lt_of_lt_of_le tp (wide w h)
  refine ⟨hp,Nat.lt_of_lt_of_le hN dense,Colors.num_lower f N J,Colors.num_upper hp dense,?_,
    fun x hx => by
      change x ∈ candidates (ws.mergeSort (· ≤ ·))
      simpa only [candidate_mem, List.mem_mergeSort] using (support (repeats_pos pos) x).mp hx,fun c x h => Colors.two f N c x.2 h,?_⟩
  · rw [sample_length (equal ws),cnt]
    exact Nat.mul_pos tp (mass_pos pos)
  · exact budget hJ ht rfl cnt nd wide (equal ws)

theorem legal_of_plays {hist xs : List Draw}
    (h : (game f N J j t ws).plays hist xs) :
    legal t (candidates ws) hist xs := by
  induction xs generalizing hist with
  | nil => trivial
  | cons x xs ih =>
    rw [Game.plays] at h
    have m : x ∈ candidates (ws.mergeSort (· ≤ ·)) := h.1
    exact ⟨by simpa only [candidate_mem, List.mem_mergeSort] using m,h.2.1,ih h.2.2⟩

/-- No dependence on a game state in this specification. Every chosen
    endpoint is in range, has a color and contributes its actual bit. -/
def covers (f : Color) (N c j : Nat) (xs : List Draw) : Prop :=
  (∀ x ∈ xs, x.2 ≤ c ∧ c+x.2 < N ∧
      (f (c-x.2)).isSome ∧ (f (c+x.2)).isSome) ∧
  let b := total xs (fun x => ((f (c-x.2)) == some true).toNat +
                               ((f (c+x.2)) == some true).toNat)
  j ≤ b ∧ b ≤ j+1

theorem first_covers {xs : List Draw} {c : Nat}
    (h : (game f N J j t ws).first c 0 xs) : covers f N c j xs := by
  let cost := fun x : Draw => ((f (c-x.2)) == some true).toNat +
                              ((f (c+x.2)) == some true).toNat
  suffices ∀ b, (game f N J j t ws).first c b xs →
    (∀ x ∈ xs, x.2 ≤ c ∧ c+x.2 < N ∧ (f (c-x.2)).isSome ∧ (f (c+x.2)).isSome) ∧
     j ≤ b+total xs cost ∧ b+total xs cost ≤ j+1 by
    simpa only [Nat.zero_add, covers, cost] using this 0 h
  clear h
  induction xs with
  | nil => intro b hb; simpa [Game.first, game] using hb
  | cons x xs ih =>
    intro b hb
    rw [Game.first] at hb
    obtain ⟨_,y,hy,hh⟩ := hb
    have spec : x.2 ≤ c ∧ c+x.2 < N ∧
        (f (c-x.2)).isSome ∧ (f (c+x.2)).isSome ∧ y=cost x := by
      change pair f N c x.2 = some y at hy
      unfold pair at hy
      split at hy
      next good =>
        refine ⟨good.1,good.2,?_⟩
        unfold cost
        cases e : f (c-x.2) <;> cases u : f (c+x.2) <;> simp [e,u] at hy ⊢
        rename_i l r
        cases l <;> cases r <;> simp_all
      next => contradiction
    obtain ⟨all,lo,hi⟩ := ih _ hh
    obtain ⟨l,r,a,d,rfl⟩ := spec
    refine ⟨?_,by rw [tc,←Nat.add_assoc]; assumption,by rw [tc,←Nat.add_assoc]; assumption⟩
    intro z hz
    rcases List.mem_cons.mp hz with rfl|hz
    · exact ⟨l,r,a,d⟩
    · exact all z hz

/-- A finite theorem for actual colors and actual scales. No premise
    asserts a single good center, legal choice or successful draw. -/
theorem selection (hJ : 257 ≤ J) (hj : J ≤ j) (hj' : j < 2*J)
    (ht : t = J^7) (hN : t^(2*t+1) ≤ N) (dense : N ≤ den f N J) :
    let out := select f N J j t (scales N t)
    legal t (candidates (scales N t)) [] out.1 ∧
    out.1.length ≤ 8*J*J ∧
    out.1.Pairwise (fun x y => t*x.2 < y.2 ∨ t*y.2 < x.2) ∧
    (∀ x ∈ out.1, N / t^(2*t+1) ≤ x.2) ∧
    out.2.Nodup ∧ (∀ c ∈ out.2, c < N ∧ covers f N c j out.1) ∧
    N * (den f N J)^j ≤ 128*J^6*(num f N J)^j*out.2.length := by
  have hp : 0 < J := by omega
  have tl : 8 ≤ t := by
    rw [ht]
    have u := Nat.pow_le_pow_left hJ 7
    exact Nat.le_trans (by decide) u
  have tp : 0 < t := by omega
  have np := Nat.lt_of_lt_of_le (Nat.pow_pos tp) hN
  let ws := scales N t
  let g := game f N J j t ws
  let cs := eligible f N J ws
  have ready : g.Ready (sample (repeats ws) ws) :=
    playable hJ ht np dense (scale_count ..) (scales_nodup (by omega) hN) (scales_wide tp hN)
  have eq : cs = (List.range N).filter (g.good (sample (repeats ws) ws)) :=
    eligible_exact ..
  have nd : cs.Nodup := by rw [eq]; exact keepDistinct List.nodup_range _
  have ok : ∀ c ∈ cs, g.good (sample (repeats ws) ws) c = true :=
    fun c hc => (List.mem_filter.mp (eq ▸ hc)).2
  have jp : 0 < g.j := Nat.lt_of_lt_of_le hp hj
  have sol := Game.solve_contract ready jp cs nd ok
  have legality := legal_of_plays sol.legal
  have pop := enough hp np dense (scales_upper hJ ht) ready.pos
  refine ⟨legality,sol.len,separated tl hN legality,radius_lower tp legality,
    sol.distinct,?_,?_⟩
  · intro c hc
    obtain ⟨inside,hits⟩ := sol.reached c hc
    rw [eq] at inside
    exact ⟨List.mem_range.mp (List.mem_filter.mp inside).1,first_covers hits⟩
  · exact prefix_density (by omega) rfl hj hj' ready.hd ready.low ready.high pop
      (Game.solve_bound ready jp cs nd ok)

#print axioms compressed_exact
#print axioms selection
end Crease.Credits.Lane
