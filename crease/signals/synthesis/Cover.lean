import Lossy

/-!
Finite covering by double counting. The relation is arbitrary and can be
asymmetric. A lower bound on every demand's number of acceptable choices
suffices, even after an arbitrary subset of the demands has been served.
We then instantiate it with the binary Hamming cube at every length/radius.
-/

namespace Crease.Cover
open Crease.Lossy Crease.Credits.Lower

variable {α β : Type} {targets : List α} {choices : List β}
    {accept : α → β → Bool} {v : Nat}

private theorem total (xs : List α) (ys : List β) (ok : α → β → Bool) :
    (ys.map (fun y => xs.countP (fun x => ok x y))).sum =
      (xs.map (fun x => ys.countP (ok x))).sum := by
  induction xs with
  | nil => simp [List.map_const',List.sum_replicate_nat]
  | cons x xs ih =>
    rw [List.map_cons, List.sum_cons, ← ih]
    clear ih
    induction ys with
    | nil => simp
    | cons y ys step =>
      simp only [List.map_cons, List.sum_cons] at *
      rw [step, List.countP_cons, List.countP_cons (a:=y)]
      omega

private theorem lower_sum (l : List α) (f : α → Nat) (bound : ∀ x ∈ l, v ≤ f x) :
    v * l.length ≤ (l.map f).sum := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.forall_mem_cons] at bound
    rw [List.length_cons,Nat.mul_succ,List.map_cons,List.sum_cons]
    have := ih bound.2
    omega

private theorem averaging (l : List α) (f : α → Nat) (ne : 0 < l.length) :
    ∃ x ∈ l, (l.map f).sum ≤ l.length * f x := by
  induction l with
  | nil => simp at ne
  | cons x xs ih =>
    by_cases gt : 0 < xs.length
    · obtain ⟨y,hy,h⟩ := ih gt
      rw [List.map_cons,List.sum_cons,List.length_cons]
      by_cases xy : f x ≤ f y
      · exact ⟨y,List.mem_cons_of_mem _ hy,by rw [Nat.succ_mul]; omega⟩
      · refine ⟨x,by simp,?_⟩
        have := Nat.mul_le_mul_left xs.length (show f y ≤ f x by omega)
        rw [Nat.succ_mul]
        omega
    · have : xs = [] := List.length_eq_zero_iff.mp (by omega)
      simp [this]

private theorem partition (xs : List α) (f : α → Bool) :
    xs.countP f + (xs.filter (fun x => !(f x))).length = xs.length := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    cases e : f x <;> simp [e, List.countP_cons] <;> omega

/-- Each of the t choices removes at least v / |choices| times the
number of targets still uncovered at the end of the t steps. -/
theorem prune (ne : 0 < choices.length)
    (inc : ∀ x ∈ targets, v ≤ choices.countP (accept x)) (t : Nat) :
    ∃ (book : List β) (left : List α), book.length = t ∧
    (∀ y ∈ book, y ∈ choices) ∧
    (∀ x ∈ left, x ∈ targets) ∧
    (∀ x ∈ targets, x ∈ left ∨ ∃ y ∈ book, accept x y = true) ∧
    left.length ≤ targets.length ∧
    (choices.length + t*v)*left.length ≤ choices.length * targets.length := by
  induction t generalizing targets with
  | zero =>
    refine ⟨[],targets,by simp,by simp,by simp,?_,Nat.le_refl _,by simp⟩
    intro x hx
    exact .inl hx
  | succ t ih =>
    obtain ⟨y,hy,h⟩ := averaging choices (fun y => targets.countP (fun x => accept x y)) ne
    have mass := lower_sum targets (fun x => choices.countP (accept x)) inc
    rw [total] at h
    let keep := fun x => !(accept x y)
    let rest := targets.filter keep
    have cut : targets.countP (fun x => accept x y) + rest.length = targets.length :=
      partition _ _
    have sub : ∀ x ∈ rest, x ∈ targets := fun x hx => (List.mem_filter.mp hx).1
    obtain ⟨book,left,len,allowed,smaller,solved,cap,save⟩ :=
      ih (targets:=rest) (fun x hx => inc x (sub x hx))
    refine ⟨y :: book,left,by simp [len],?_,fun x hx => sub _ (smaller x hx),?_,by omega,?_⟩
    · simpa only [List.forall_mem_cons] using And.intro hy allowed
    · intro x hx
      by_cases yes : accept x y = true
      · exact .inr ⟨y,by simp,yes⟩
      · rcases solved x (List.mem_filter.mpr ⟨hx,by simp [keep,yes]⟩) with hit|⟨z,hz,g⟩
        · exact .inl hit
        · exact .inr ⟨z,List.mem_cons_of_mem _ hz,g⟩
    · have atLeast := Nat.mul_le_mul_left v (show left.length ≤ targets.length by omega)
      have before := congrArg (choices.length * ·) cut
      dsimp at before
      rw [Nat.mul_add] at before
      rw [Nat.succ_mul,← Nat.add_assoc,Nat.add_mul]
      omega


/-- Cover every demand in b rounds. The allowed choices can be reused.
No uniformity of ball sizes on the *choice* side is needed. -/
theorem regular_cover (ne : 0 < choices.length)
    (inc : ∀ x ∈ targets, v ≤ choices.countP (accept x))
    {b t : Nat} (few : targets.length < 2^b) (enough : choices.length ≤ t*v) :
    ∃ book : List β, book.length = b*t ∧ (∀ y ∈ book, y ∈ choices) ∧
      ∀ x ∈ targets, ∃ y ∈ book, accept x y = true := by
  induction b generalizing targets with
  | zero =>
    have emp : targets = [] := by simpa using few
    exact ⟨[],by simp,by simp,by simp [emp]⟩
  | succ b ih =>
    obtain ⟨first,left,len,allowed,sub,visit,_,bound⟩ := prune ne inc t
    have short : left.length < 2^b := by
      have fac := Nat.mul_le_mul_right left.length
        (Nat.add_le_add_left enough choices.length)
      have charge := Nat.le_trans fac bound
      rw [Nat.add_mul,← Nat.mul_add] at charge
      have half := Nat.le_of_mul_le_mul_left charge ne
      rw [Nat.pow_succ] at few
      omega
    obtain ⟨second,price,ok,done⟩ := ih (targets:=left) (fun x hx => inc x (sub x hx)) short
    refine ⟨first ++ second,?_,?_,?_⟩
    · rw [List.length_append,len,price,Nat.succ_mul,Nat.add_comm]
    · exact List.forall_mem_append.mpr ⟨allowed,ok⟩
    · intro x hx
      rcases visit x hx with rem|⟨y,hy,e⟩
      · obtain ⟨y,hy,e⟩ := done x rem
        exact ⟨y,List.mem_append_right _ hy,e⟩
      · exact ⟨y,List.mem_append_left _ hy,e⟩

def accepts (r : Nat) (x y : List Bool) : Bool := decide (distance x y ≤ r)

theorem incidence (x : List Bool) (r : Nat) :
    (words x.length).countP (accepts r x) = volume x.length r := by
  induction x generalizing r with
  | nil => simp [words,accepts,distance,volume,List.countP_cons]
  | cons a x ih =>
    rw [List.length_cons, words, List.countP_append,List.countP_map,List.countP_map]
    cases a <;> cases r with
    | zero =>
      simp [Function.comp_def,accepts,distance,volume]
      have h := ih 0
      unfold accepts at h
      simpa using h
    | succ r =>
      simp [Function.comp_def,accepts,distance,volume,Nat.add_comm 1]
      have p := ih r
      have q := ih (r+1)
      unfold accepts at p q
      rw [p,q] <;> omega

theorem volume_limits (k r : Nat) : 0 < volume k r ∧ volume k r ≤ 2^k := by
  induction k generalizing r with
  | zero => simp [volume]
  | succ k ih =>
    have one := ih r
    rw [Nat.pow_succ]
    cases r with
    | zero => rw [volume]; omega
    | succ r =>
      have two := ih r
      rw [volume]
      omega

theorem all_words (x : List Bool) : x ∈ words x.length := by
  induction x with
  | nil => simp [words]
  | cons a x ih => cases a <;> simp [words,ih]

/-- An unconditional Hamming covering theorem at all lengths and radii.
The factor 2(k+1) has logarithmic bit cost. -/
theorem exists_cover (k r : Nat) :
    ∃ book : List (List Bool), book.length * volume k r ≤ 2 * (k+1) * 2^k ∧
      (∀ y ∈ book, y.length = k) ∧
      (∀ x : List Bool, x.length = k → ∃ y ∈ book, distance x y ≤ r) := by
  let t := 2^k / volume k r + 1
  have ne : 0 < (words k).length := by rw [words_size]; exact Nat.two_pow_pos _
  have inc : ∀ x ∈ words k, volume k r ≤ (words k).countP (accepts r x) := by
    intro x hx
    rw [← binary_length hx, incidence]
    exact Nat.le_refl _
  have few : (words k).length < 2^(k+1) := by
    rw [words_size,Nat.pow_succ]
    have := Nat.two_pow_pos k
    omega
  obtain ⟨pos,small⟩ := volume_limits k r
  have enough : (words k).length ≤ t * volume k r := by
    rw [words_size]
    unfold t
    rw [Nat.add_mul,Nat.one_mul,Nat.mul_comm (2^k / volume k r)]
    have := Nat.mod_add_div (2^k) (volume k r)
    have := Nat.mod_lt (2^k) pos
    omega
  obtain ⟨book,len,ok,hit⟩ := regular_cover ne inc few enough
  refine ⟨book,?_,fun y hy => binary_length (ok _ hy),?_⟩
  · have lim : t*volume k r ≤ 2*2^k := by
      unfold t
      rw [Nat.add_mul,Nat.one_mul]
      have := Nat.div_mul_le_self (2^k) (volume k r)
      omega
    rw [len,Nat.mul_assoc,Nat.mul_assoc 2, Nat.mul_left_comm 2]
    exact Nat.mul_le_mul_left _ lim
  · intro x hx
    obtain ⟨y,hy,h⟩ := hit x (by rw [←hx]; exact all_words x)
    exact ⟨y,hy,of_decide_eq_true h⟩

#print axioms regular_cover
#print axioms incidence
#print axioms exists_cover

end Crease.Cover
