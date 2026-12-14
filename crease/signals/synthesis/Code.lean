import Cover

/-!
A finite transfer from Hamming covers to approximate synthesis.

The theorem `strict_from_writer` requires a writer for representatives on
the long strip. The theorem `stored` is unconditional given a cover and a
size condition, but has a different output interface. The strip stores
short indices and a separate fixed local decoder reads the answer.
-/

namespace Crease.Code
open Crease.Reset Crease.Credits Crease.Lossy

abbrev Word := List Bool

/-- Fixed coordinate rearrangement of the long word. Only the indicated
length matters. Allowing an arbitrary Hamming isometry also permits a
fixed pattern of complementations. In `straight` no rearrangement occurs. -/
structure Layout (k m b : Nat) where
  scatter : Word → Word
  keeps : ∀ y, y.length = m*k+b → (scatter y).length = m*k+b
  onto : ∀ x : Word, x.length = m*k+b → ∃ y : Word, y.length = m*k+b ∧ scatter y = x
  isometry : ∀ x y : Word, x.length = m*k+b → y.length = m*k+b →
    distance (scatter x) (scatter y) = distance x y

def straight (k m b : Nat) : Layout k m b :=
  ⟨id, fun _ h => h, fun x h => ⟨x,h,rfl⟩, fun _ _ _ _ => rfl⟩

/-- A sequence of m representatives followed by b arbitrary exact bits. -/
inductive InBook (book : List Word) (b : Nat) : Nat → Word → Prop where
  | tail {a : Word} (len : a.length=b) : InBook book b 0 a
  | join {m : Nat} {y ys : Word} (mem : y ∈ book) (rest : InBook book b m ys) :
      InBook book b (m+1) (y++ys)

/-- Fixed-width little-endian addresses. No bits of the source word are
available to the decoder except those in the short table itself. -/
def address : Word → Nat
  | [] => 0
  | x::xs => 2 * address xs + if x then 1 else 0

theorem address_exists {i d : Nat} (hi : i < 2^d) :
    ∃ z : Word, z.length=d ∧ address z = i := by
  induction d generalizing i with
  | zero =>
    exact ⟨[], rfl, by simp at hi; simp [address,hi]⟩
  | succ d ih =>
    rw [Nat.pow_succ] at hi
    obtain ⟨z,sz,hz⟩ := ih (i:=i/2) (by omega)
    refine ⟨decide (i%2=1)::z,by simp [sz],?_⟩
    simp [address,hz]
    split <;> omega

def unpack (book : List Word) (d : Nat) : Nat → Word → Word
  | 0, z => z
  | m+1, z =>
    book[address (z.take d)]?.getD [] ++ unpack book d m (z.drop d)

variable {k m b d r : Nat} {book : List Word}

theorem pack (short : book.length ≤ 2^d) {y : Word} (mem : InBook book b m y) :
    ∃ z : Word, z.length=m*d+b ∧ unpack book d m z=y := by
  induction mem with
  | @tail a len => exact ⟨a,by simp [len],rfl⟩
  | @join m a ys inBook rest ih =>
    obtain ⟨z,sz,hz⟩ := ih
    obtain ⟨i,hi,eq⟩ := List.getElem_of_mem inBook
    obtain ⟨addr,len,value⟩ := address_exists (Nat.lt_of_lt_of_le hi short)
    have take : (addr++z).take d = addr := len ▸ List.take_left
    have drop : (addr++z).drop d = z := len ▸ List.drop_left
    refine ⟨addr++z,by rw [List.length_append,len,sz,Nat.succ_mul]; omega,?_⟩
    simp [unpack,take,drop,value,List.getElem?_eq_getElem hi,eq,hz]

theorem dist_append {u v : Word} (h : u.length = v.length) (x y : Word) :
    distance (u++x) (v++y) = distance u v + distance x y := by
  induction u generalizing v with
  | nil => cases v <;> simp_all [distance]
  | cons a u ih =>
    cases v with
    | nil => simp at h
    | cons c v =>
      simp only [List.length_cons,Nat.succ.injEq] at h
      simp only [List.cons_append,distance,ih h,Nat.add_assoc]

theorem dist_self (x : Word) : distance x x = 0 := by
  induction x <;> simp_all [distance]

theorem choose_blocks
    (lens : ∀ y ∈ book, y.length=k)
    (cover : ∀ x : Word, x.length=k → ∃ y ∈ book, distance x y ≤ r)
    {x : Word} (len : x.length=m*k+b) :
    ∃ y : Word, InBook book b m y ∧ y.length=m*k+b ∧ distance x y ≤ m*r := by
  induction m generalizing x with
  | zero =>
    simp only [Nat.zero_mul,Nat.zero_add] at len
    exact ⟨x,.tail len,by simpa using len,by simp [dist_self]⟩
  | succ m ih =>
    rw [Nat.succ_mul] at len
    have size := List.length_take_of_le (l:=x) (i:=k) (by omega)
    obtain ⟨head,mem,near⟩ := cover (x.take k) size
    obtain ⟨ys,valid,sy,bound⟩ := ih (x:=x.drop k) (by rw [List.length_drop]; omega)
    refine ⟨head++ys,.join mem valid,?_,?_⟩
    · rw [List.length_append,lens _ mem,sy,Nat.succ_mul]
      omega
    · have eq := dist_append (size.trans (lens _ mem).symm) (x.drop k) ys
      rw [List.take_append_drop] at eq
      rw [eq,Nat.succ_mul]
      omega

/-- The exact obligation for any target engine. The predicate P may
include a size bound or a witness with further legality conditions. -/
theorem transfer (L : Layout k m b)
    (lens : ∀ y ∈ book, y.length=k)
    (cover : ∀ x : Word, x.length=k → ∃ y ∈ book, distance x y ≤ r)
    {P : Word → Prop} (writer : ∀ y, InBook book b m y → P (L.scatter y))
    {x : Word} (len : x.length=m*k+b) :
    ∃ y : Word, y.length=m*k+b ∧ distance x y ≤ m*r ∧ P y := by
  obtain ⟨u,hu,rfl⟩ := L.onto x len
  obtain ⟨v,valid,hv,near⟩ := choose_blocks lens cover hu
  exact ⟨L.scatter v,L.keeps _ hv,by rw [L.isometry u v hu hv]; exact near,writer _ valid⟩

theorem reduce (L : Layout k m b) (short : book.length ≤ 2^d)
    (lens : ∀ y ∈ book, y.length=k)
    (cover : ∀ x : Word, x.length=k → ∃ y ∈ book, distance x y ≤ r)
    {x : Word} (len : x.length=m*k+b) :
    ∃ z : Word, z.length=m*d+b ∧ (L.scatter (unpack book d m z)).length=m*k+b ∧
      distance x (L.scatter (unpack book d m z)) ≤ m*r := by
  obtain ⟨u,hu,rfl⟩ := L.onto x len
  obtain ⟨v,valid,hv,near⟩ := choose_blocks lens cover hu
  obtain ⟨z,size,eq⟩ := pack short valid
  refine ⟨z,size,?_⟩
  rw [eq,L.isometry u v hu hv]
  exact ⟨L.keeps _ hv,near⟩

theorem stored (L : Layout k m b) (short : book.length ≤ 2^d)
    (lens : ∀ y ∈ book, y.length=k)
    (cover : ∀ x : Word, x.length=k → ∃ y ∈ book, distance x y ≤ r)
    {e : Nat} (he : 2 ≤ e) (big : sufficient e ≤ m*d+b)
    {x : Word} (len : x.length=m*k+b) :
    ∃ (z : Word) (p : Program), z.length=m*d+b ∧ Certified (m*d+b) p ∧
      Complete (m*d+b) p (Lower.decode z) ∧ e*(m*d+b).log2*cost p ≤ (e+1)*(m*d+b) ∧
      (L.scatter (unpack book d m z)).length=m*k+b ∧
      distance x (L.scatter (unpack book d m z)) ≤ m*r := by
  obtain ⟨z,size,near⟩ := reduce L short lens cover len
  obtain ⟨p,ok,done,fee⟩ := (sharp e he _ big).1 (Lower.decode z)
  exact ⟨z,p,size,ok,done,fee,near⟩

/-- Conditional bridge to actual strict writes on the FULL strip.
Here T must include every turn, including the b residual bits. -/
theorem strict_from_writer (L : Layout k m b)
    (lens : ∀ y ∈ book, y.length=k)
    (cover : ∀ x : Word, x.length=k → ∃ y ∈ book, distance x y ≤ r)
    {T : Nat}
    (writer : ∀ y, InBook book b m y → ∃ p : Program, Certified (m*k+b) p ∧
       Complete (m*k+b) p (Lower.decode (L.scatter y)) ∧ cost p ≤ T)
    {x : Word} (len : x.length=m*k+b) :
    ∃ (y : Word) (p : Program), y.length=m*k+b ∧ distance x y ≤ m*r ∧
      Certified (m*k+b) p ∧ Complete (m*k+b) p (Lower.decode y) ∧ cost p ≤ T := by
  obtain ⟨y,sz,near,p,ok,done,fee⟩ := transfer (P:=fun w =>
    ∃ p : Program, Certified (m*k+b) p ∧ Complete (m*k+b) p (Lower.decode w) ∧ cost p ≤ T)
    L lens cover writer len
  exact ⟨y,p,sz,near,ok,done,fee⟩

/-- One book depends only on k, r and the chosen bit width. -/
theorem find_book (enough : 2 * (k+1) * 2^k ≤ 2^d * volume k r) :
    ∃ C : List Word, C.length ≤ 2^d ∧ (∀ y ∈ C, y.length=k) ∧
      ∀ x : Word, x.length=k → ∃ y ∈ C, distance x y ≤ r := by
  obtain ⟨C,le,sz,hit⟩ := Cover.exists_cover k r
  exact ⟨C,Nat.le_of_mul_le_mul_right (Nat.le_trans le enough)
    (Cover.volume_limits k r).1,sz,hit⟩

/-- Universal codebook BEFORE the input. The short-table program is allowed
to depend on the input. The decoding rule is fixed. -/
theorem universal (enough : 2 * (k+1) * 2^k ≤ 2^d * volume k r) :
    ∃ C : List Word, C.length ≤ 2^d ∧ (∀ y ∈ C, y.length=k) ∧
      ∀ m b, ∀ L : Layout k m b, ∀ e, 2 ≤ e → sufficient e ≤ m*d+b →
        ∀ x : Word, x.length=m*k+b → ∃ (z : Word) (p : Program),
          z.length=m*d+b ∧ Certified (m*d+b) p ∧ Complete (m*d+b) p (Lower.decode z) ∧
          e*(m*d+b).log2*cost p ≤ (e+1)*(m*d+b) ∧
          (L.scatter (unpack C d m z)).length=m*k+b ∧
          distance x (L.scatter (unpack C d m z)) ≤ m*r := by
  obtain ⟨C,small,sz,hit⟩ := find_book enough
  exact ⟨C,small,sz,fun _ _ L _ he big _ len => stored L small sz hit he big len⟩

/-- Hamming(7,4). The data positions are 3, 5, 6 and 7. -/
def parity : Word → Word
  | [a,b,c,d] => [a ^^ b ^^ d,a ^^ c ^^ d,a,b ^^ c ^^ d,b,c,d]
  | _ => []

def seven : List Word := (Lower.words 4).map parity

theorem seven_len : seven.length = 16 := by decide

theorem seven_shape : ∀ y ∈ seven, y.length=7 := by
  have h : seven.all (fun y => y.length == 7) = true := by decide
  simpa using h

set_option maxRecDepth 8000 in
set_option maxHeartbeats 2000000 in
theorem seven_cover : ∀ x : Word, x.length=7 → ∃ y ∈ seven, distance x y ≤ 1 := by
  have h : (Lower.words 7).all (fun x =>
    seven.any (fun y => decide (distance x y ≤ 1))) = true := by decide
  intro x len
  have ok := List.all_eq_true.mp h x (by rw [←len]; exact Cover.all_words x)
  simpa using ok

/-- Removing one representative destroys the covering guarantee. -/
theorem seven_tight {C : List Word} (sz : ∀ y ∈ C, y.length=7)
    (hit : ∀ x : Word, x.length=7 → ∃ y ∈ C, distance x y ≤ 1) :
    16 ≤ C.length := by
  have lim : (Lower.words 7).length ≤ C.length * volume 7 1 := by
    refine Nat.le_trans (Lower.size (Lower.words_distinct 7) ?_) (cover_size C 7 1)
    intro x hx
    obtain ⟨y,hy,close⟩ := hit x (Lower.binary_length hx)
    refine List.mem_flatMap.mpr ⟨y,hy,?_⟩
    rw [grow,if_pos (sz _ hy)]
    exact inside ((Lower.binary_length hx).trans (sz _ hy).symm) close
  rw [Lower.words_size,show volume 7 1 = 8 by decide] at lim
  omega

theorem seven_stored {e : Nat} (he : 2 ≤ e) (big : sufficient e ≤ m*4+b)
    {x : Word} (len : x.length=m*7+b) :
    ∃ (z : Word) (p : Program), z.length=m*4+b ∧ Certified (m*4+b) p ∧
      Complete (m*4+b) p (Lower.decode z) ∧ e*(m*4+b).log2*cost p ≤ (e+1)*(m*4+b) ∧
      (unpack seven 4 m z).length=m*7+b ∧ distance x (unpack seven 4 m z) ≤ m := by
  simpa [straight] using
    (stored (straight 7 m b) (d:=4) (by rw [seven_len]; decide)
      seven_shape seven_cover he big len)

#print axioms reduce
#print axioms stored
#print axioms transfer
#print axioms strict_from_writer
#print axioms universal
#print axioms seven_cover
#print axioms seven_tight
#print axioms seven_stored

end Crease.Code
