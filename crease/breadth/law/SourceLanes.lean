import SourceJoin

/-!
Relate the finite join deletion count to the exact projection of tuples of
equal-length words. The masks and the lane boundaries can be disconnected.
-/

namespace Crease.Entropy.Breadth
open Law.Join (whole view skipped wt Prints Lanes)
open Finset
noncomputable section

variable {d n : ℕ}

/-- Concatenation in lane order, with no separators. -/
def assembled (v : Fin d → Word n) : List Bool :=
  (List.ofFn fun i => List.ofFn (v i)).flatten

namespace Lane
def mark (keep : Fin d → Bool) (v : Fin d → Word n) : Lanes :=
  List.ofFn fun i => (keep i, List.ofFn (v i))

theorem mark_whole (keep : Fin d → Bool) (v : Fin d → Word n) :
    whole (mark keep v) = assembled v := by
  induction d with
  | zero => simp [whole,mark,assembled]
  | succ d ih =>
    unfold mark assembled
    rw [List.ofFn_succ,List.ofFn_succ,whole,List.flatten_cons]
    exact congrArg (List.ofFn (v 0) ++ ·) (ih (fun i => keep i.succ) (fun i => v i.succ))

theorem length (v : Fin d → Word n) : (assembled v).length = d*n := by
  induction d with
  | zero => simp [assembled]
  | succ d ih =>
    unfold assembled
    rw [List.ofFn_succ,List.flatten_cons,List.length_append,List.length_ofFn]
    rw [Nat.succ_mul,Nat.add_comm (d*n)]
    exact congrArg (n+·) (ih (fun i => v i.succ))

theorem skip (keep : Fin d → Bool) (v : Fin d → Word n) :
    skipped (mark keep v) = ∑ i, if keep i then 0 else wt (List.ofFn (v i)) := by
  induction d with
  | zero => simp [mark,skipped]
  | succ d ih =>
    unfold mark
    rw [List.ofFn_succ,skipped,Fin.sum_univ_succ]
    exact congrArg (_ + ·) (ih (fun i => keep i.succ) (fun i => v i.succ))

theorem kept (keep : Fin d → Bool) (v w : Fin d → Word n) :
    view (mark keep v) = view (mark keep w) ↔ ∀ i, keep i → v i = w i := by
  induction d with
  | zero => simp [mark]
  | succ d ih =>
    unfold mark
    rw [List.ofFn_succ,List.ofFn_succ,view,view,Fin.forall_fin_succ]
    have tail := ih (fun i => keep i.succ) (fun i => v i.succ) (fun i => w i.succ)
    unfold mark at tail
    cases h : keep 0 with
    | false => simpa using tail
    | true =>
      simp only [if_true]
      constructor
      · intro e
        obtain ⟨first,last⟩ := List.append_inj e (by simp)
        exact ⟨fun _ => List.ofFn_injective first,tail.mp last⟩
      · rintro ⟨a,b⟩
        rw [a trivial,tail.mpr b]

variable (G : Finset (Fin d))

def omitted (G : Finset (Fin d)) (v : Fin d → Word n) :=
  ∑ i ∈ univ \ G, wt (List.ofFn (v i))

theorem skip_mask (v : Fin d → Word n) :
    skipped (mark (fun i => decide (i ∈ G)) v) = omitted G v := by
  rw [skip,omitted,show univ \ G = univ.filter (fun i => i ∉ G) by ext; simp,sum_filter]
  simp

theorem omitted_bound (v : Fin d → Word n) : omitted G v ≤ d*n := by
  have h := sum_le_card_nsmul (univ \ G) (fun i => wt (List.ofFn (v i))) n fun i _ =>
    by simpa using (List.count_le_length (a:=true) (l:=List.ofFn (v i)))
  rw [smul_eq_mul] at h
  exact h.trans (Nat.mul_le_mul_right n (by simpa using card_le_univ (univ \ G)))

def read (G : Finset (Fin d)) (v : G → Word n) : List Bool :=
  view (mark (fun i => decide (i ∈ G)) (fun i => if hi : i ∈ G then v ⟨i,hi⟩ else fun _ => false))

theorem read_inj : Function.Injective (read (n:=n) G) := by
  intro v w eq
  funext i
  have h := (kept _ _ _).mp eq i (by simp)
  simpa using h

theorem read_view (v : Fin d → Word n) :
    view (mark (fun i => decide (i ∈ G)) v) = read G (fun i => v i) := by
  apply (kept _ _ _).mpr
  intro i hi
  simp [of_decide_eq_true hi]

theorem count {B g K : ℕ} (hb : 1 ≤ B) (D : Finset (G → Word n))
    (valid : ∀ w ∈ D, ∃ v : Fin d → Word n, K ≤ omitted G v ∧
      Prints B g (assembled v) ∧ (fun i : G => v i) = w) :
    D.card ≤ Law.Join.size (Law.Join.reduced B g d K) * (d*n+1)^d := by
  let keep := fun i => decide (i ∈ G)
  let mask := List.ofFn keep
  have every (w) (hw : w ∈ D.image (read G)) :
      ∃ u : Lanes, u.map Prod.fst = mask ∧ (whole u).length ≤ d*n ∧
      K ≤ skipped u ∧ Prints B g (whole u) ∧ view u = w := by
    obtain ⟨y,hy,rfl⟩ := mem_image.mp hw
    obtain ⟨v,skip,pr,rfl⟩ := valid y hy
    refine ⟨mark keep v,?_,?_,?_,?_,read_view G v⟩
    · rw [mark,List.map_ofFn]; rfl
    · rw [mark_whole,length]
    · exact (skip_mask G v).symm ▸ skip
    · rwa [mark_whole]
  have h := Law.Join.projection_count hb mask _ every
  rwa [card_image_of_injective _ (read_inj G),show mask.length = d by simp [mask]] at h

end Lane
end
end Crease.Entropy.Breadth
