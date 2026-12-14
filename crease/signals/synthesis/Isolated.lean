import Engine

/-!
One correct answer in every pair of consecutive sites. Block boundaries
carry one guard (the last answer is correct). No Hamming approximation
assumption or stochastic source. The readout is fixed externally.
-/
namespace Crease.Isolated
open Crease.Engine Crease.Credits.Lower Crease.Cover Crease.Code

/-- The state prev is true iff the preceding position was wrong. -/
def safe (tight : Bool) : Bool → Word → Word → Bool
  | prev, [], [] => !(tight && prev)
  | prev, x::xs, y::ys => if x = y then safe tight false xs ys
                          else if prev then false else safe tight true xs ys
  | _, _, _ => false

def numbers (tight : Bool) : Nat → Nat × Nat
  | 0 => (1, if tight then 0 else 1)
  | k+1 => let p := numbers tight k; (p.1+p.2,p.1)

def ways (tight prev : Bool) (k : Nat) :=
  if prev then (numbers tight k).2 else (numbers tight k).1

theorem incidence_safe (tight prev : Bool) (x : Word) :
    (words x.length).countP (safe tight prev x) = ways tight prev x.length := by
  induction x generalizing prev with
  | nil => cases tight <;> cases prev <;> rfl
  | cons a x ih =>
    rw [List.length_cons,words,List.countP_append,List.countP_map,List.countP_map]
    have h₀ := ih false
    have h₁ := ih true
    cases a <;> cases prev <;>
      simp [Function.comp_def,safe,ways,numbers,Nat.add_comm] at h₀ h₁ ⊢ <;> simp [h₀,h₁,Nat.add_comm]

theorem symmetric (tight prev : Bool) (x y : Word) :
    safe tight prev x y = safe tight prev y x := by
  induction x generalizing y prev with
  | nil => cases y <;> rfl
  | cons a x ih =>
    cases y with
    | nil => rfl
    | cons b y => cases a <;> cases b <;> cases prev <;> simp [safe,ih]

theorem join {prev : Bool} {x y a b : Word}
    (head : safe true prev x y = true) (tail : safe false false a b = true) :
    safe false prev (x++a) (y++b) = true := by
  induction x generalizing y prev with
  | nil =>
    cases y with
    | nil => cases prev <;> simp_all [safe]
    | cons => simp [safe] at head
  | cons u x ih =>
    cases y with
    | nil => simp [safe] at head
    | cons v y =>
      cases u <;> cases v <;> cases prev <;> simp [safe] at head ⊢ <;> exact ih head

theorem reflex (x : Word) : safe false false x x = true := by
  induction x <;> simp_all [safe]

variable {n k d m b t e : Nat} {W : Device}

theorem isolated_book (enough : 2^k ≤ t * ways true false k)
    (room : (k+1)*t ≤ 2^d) :
    ∃ C : List Word, C.length ≤ 2^d ∧ (∀ y ∈ C, y.length=k) ∧
      ∀ x : Word, x.length=k → ∃ y ∈ C, safe true false x y = true := by
  have pos : 0 < (words k).length := by rw [words_size]; exact Nat.two_pow_pos _
  have inc : ∀ x ∈ words k, ways true false k ≤ (words k).countP (safe true false x) := by
    intro x hx; rw [← binary_length hx, incidence_safe]; exact Nat.le_refl _
  have few : (words k).length < 2^(k+1) := by rw [words_size,Nat.pow_succ]; have := Nat.two_pow_pos k; omega
  obtain ⟨C,len,ok,cov⟩ := regular_cover pos inc few (by rw [words_size]; exact enough : (words k).length ≤ t * ways true false k)
  refine ⟨C,len ▸ room,fun y hy => binary_length (ok _ hy),?_⟩
  intro x hx
  exact cov x (by rw [←hx]; exact all_words x)

theorem choose {C : List Word} (lens : ∀ y ∈ C, y.length=k)
    (cover : ∀ x : Word, x.length=k → ∃ y ∈ C, safe true false x y = true)
    {x : Word} (len : x.length=m*k+b) :
    ∃ y : Word, InBook C b m y ∧ y.length=m*k+b ∧ safe false false x y = true := by
  induction m generalizing x with
  | zero =>
    simp only [Nat.zero_mul,Nat.zero_add] at len
    exact ⟨x,.tail len,by simpa using len,reflex x⟩
  | succ m ih =>
    rw [Nat.succ_mul] at len
    have size := List.length_take_of_le (l:=x) (i:=k) (by omega)
    obtain ⟨head,mem,near⟩ := cover (x.take k) size
    obtain ⟨ys,valid,sy,bound⟩ := ih (x:=x.drop k) (by rw [List.length_drop]; omega)
    refine ⟨head++ys,.join mem valid,?_,?_⟩
    · rw [List.length_append,lens _ mem,sy,Nat.succ_mul]; omega
    · simpa using join near bound

theorem stored_safe (all : Universal W) (he : 2 ≤ e)
    (enough : 2^k ≤ t * ways true false k) (room : (k+1)*t ≤ 2^d) :
    ∃ C : List Word, C.length ≤ 2^d ∧ ∃ M : Nat, ∀ m b : Nat, M ≤ m*d+b →
      ∀ x : Word, x.length=m*k+b → ∃ j : Nat, ∃ z : Word,
        z.length=m*d+b ∧ W z j ∧ e*(m*d+b).log2*j ≤ (e+1)*(m*d+b) ∧
        (unpack C d m z).length=m*k+b ∧ safe false false x (unpack C d m z) = true := by
  obtain ⟨C,small,lens,cov⟩ := isolated_book enough room
  obtain ⟨M,price⟩ := all e he
  refine ⟨C,small,M,?_⟩
  intro m b big x len
  obtain ⟨y,inC,ly,ok⟩ := choose lens cov len
  obtain ⟨z,lz,out⟩ := pack small inC
  obtain ⟨j,hj,cost⟩ := price z (by rw [lz]; exact big)
  rw [lz] at cost
  exact ⟨j,z,lz,hj,cost,by rw [out]; exact ly,by rw [out]; exact ok⟩

def near (n : Nat) (y : Word) :=
  if y.length=n then (words n).filter (safe false false y) else []

theorem safe_bound (small : Small W) (f : Word → Word)
    {xs : List Word} (nd : xs.Nodup)
    (ok : ∀ x ∈ xs, x.length=n ∧ ∃ z : Word, z.length=m ∧ (f z).length=n ∧
      safe false false x (f z) = true ∧ ∃ j, W z j ∧ j ≤ t) :
    xs.length ≤ count m t * ways false false n := by
  have bound (os : List Word) :
      (os.flatMap (near n)).length ≤ os.length * ways false false n := by
    induction os with
    | nil => simp
    | cons y ys ih =>
      rw [List.flatMap_cons,List.length_append,List.length_cons,Nat.succ_mul,Nat.add_comm]
      refine Nat.add_le_add ih ?_
      by_cases eq : y.length=n
      · rw [near,if_pos eq,←List.countP_eq_length_filter,←eq,incidence_safe]
        exact Nat.le_refl _
      · simp [near,eq]
  obtain ⟨os,sz,inc⟩ := small m t
  refine Nat.le_trans (size nd ?_) (Nat.le_trans (bound (os.map f))
    (Nat.mul_le_mul_right _ (by simpa using sz)))
  intro x hx
  obtain ⟨lx,z,lz,ly,h,j,hj,cost⟩ := ok x hx
  refine List.mem_flatMap.mpr ⟨f z,List.mem_map.mpr ⟨z,inc z lz j hj cost,rfl⟩,?_⟩
  rw [near,if_pos ly]
  exact List.mem_filter.mpr ⟨by rw [←lx]; exact all_words x,by rw [symmetric]; exact h⟩

-- An explicit nontrivial finite choice of readout parameters.
set_option maxRecDepth 4096 in
theorem guard256 :
    ∃ C : List Word, C.length ≤ 2^87 ∧ (∀ y ∈ C, y.length=256) ∧
      ∀ x : Word, x.length=256 → ∃ y ∈ C, safe true false x y = true :=
  isolated_book (t:=505056945543241991546787) (by decide) (by decide)

#print axioms guard256
#print axioms incidence_safe
#print axioms stored_safe
#print axioms safe_bound
end Crease.Isolated
