import Code
import Grid

/-!
An unconditional error tradeoff without a table decoder. Paint one
constant background cheaply and solve an exact prefix with Study 019.
All marks, including the allowed errors, are present on the full strip.
-/
namespace Crease.Approx
open Crease.Credits Crease.Reset Crease.Lossy Crease.Code

variable {n L : Nat}

/-- The existing lane initializer, with a price independent of lane size
once L bounds the binary length. -/
private theorem lane {a : Int} {N : Nat} (face : Bool) (fc : a%3=2)
    (first : 1 ≤ a) (last : a + 6*((N:Int)-1)+4 ≤ (n:Int))
    (lim : N < 2^(L+1)) :
    ∃ p, Certified n p ∧ cost p ≤ (L+1)*(L+2) ∧ Paints p a (List.range N) face := by
  obtain ⟨p,ok,fee,writes⟩ := init_script face fc first last lim
  obtain ⟨_,dec,bound⟩ := Price.init N L lim
  refine ⟨p,ok,?_,writes⟩
  rw [fee]
  exact Price.init_bound (L:=L+1) dec (fun e he => Nat.lt_succ_of_le (bound e he))

/-- Fix residue two, including the edge where the lane constructor may
lack room. The remaining residues may be marked arbitrarily. -/
theorem first_layer (face : Bool) (lim : n < 2^(L+1)) :
    ∃ p, Certified n p ∧ cost p + 1 ≤ 2*Price.fixed L + 1 ∧
      ∀ u : Memory, ∀ z : Int, 1 ≤ z → z ≤ (n:Int) → z%3=2 →
        play p u z = some face := by
  by_cases small : n<4
  · obtain ⟨p,ok,fee,done⟩ := terminal n (fun _ => face)
    exact ⟨p,ok,by unfold Price.fixed; omega,fun u z lo hi _ => done u z lo hi⟩
  obtain ⟨p,ok,fee,write⟩ := lane (a:=2) (N:=n/6) (n:=n) (L:=L)
    face (by decide) (by decide) (by omega) (by omega)
  obtain ⟨q,oq,charge,put⟩ := lane (a:=5) (N:=(n-3)/6) (n:=n) (L:=L)
    face (by decide) (by decide) (by omega) (by omega)
  let xs : List Int := [n,n-1,n-2,n-3]
  let f : Int → Bool := fun _ => face
  have edge : Certified n (direct xs f) := direct_certified _ _ _ (by
    intros x hx
    simp [xs] at hx
    omega)
  refine ⟨(p++q)++direct xs f,(ok.append oq).append edge,?_,?_⟩
  · rw [cost_append,cost_append,direct_cost,show xs.length=4 by rfl]
    unfold Price.fixed
    omega
  intro u z lo hi hz
  rw [play_append,direct_play,play_append]
  split
  · rfl
  rename_i outside
  simp [xs] at outside
  have room : z+4 ≤ n := by omega
  by_cases odd : z%6=5
  · apply (put _ _ hz).1
    exact ⟨(z/6).toNat,List.mem_range.mpr (by omega),by omega⟩
  rw [(put _ _ hz).2 (by rintro ⟨i,_,eq⟩; omega)]
  apply (write _ _ hz).1
  exact ⟨(z/6).toNat,List.mem_range.mpr (by omega),by omega⟩

/-- At depth h, at most 2^h subproblems survive. Charging an extra
unit per node absorbs rounding in the recursive sizes. -/
private theorem join_price {h f a b w u v : Nat}
    (left : 3^h*(u+f) ≤ 2^h*(a+3^h*f))
    (right : 3^h*(v+f) ≤ 2^h*(b+3^h*f))
    (near : 3*(a+b) ≤ 2*n+1) (fee : w+1 ≤ f) :
    3^(h+1)*(w+u+v+f) ≤ 2^(h+1)*(n+3^(h+1)*f) := by
  have room : 2^h ≤ 3^h := Nat.pow_le_pow_left (by decide) _
  have size := Nat.mul_le_mul_left (2^h) near
  have price := Nat.mul_le_mul_left (3^h) fee
  rw [Nat.mul_left_comm (2^h) 3,Nat.mul_add (2^h) (2*n),Nat.mul_one,Nat.mul_left_comm (2^h) 2] at size
  rw [Nat.pow_succ',Nat.pow_succ',Nat.mul_assoc,Nat.mul_assoc 2,
    Nat.mul_assoc 3 (3^h) f,Nat.mul_add (2^h),Nat.mul_left_comm (2^h) 3]
  simp only [Nat.mul_add,Nat.mul_one] at *
  have both := Nat.add_le_add left right
  have both3 := Nat.mul_le_mul_left 3 both
  have add := Nat.add_le_add both3 size
  have final := Nat.add_le_add add (Nat.mul_le_mul_left 3 price)
  have strong : 2^h ≤ 3*3^h := by omega
  clear room size near price both both3 left right add fee
  omega

theorem background (face : Bool) (lim : n < 2^(L+1)) (h : Nat) :
    let f := 2*Price.fixed L+1
    ∃ p, Certified n p ∧ Complete n p (fun _ => face) ∧
      3^h*(cost p+f) ≤ 2^h*(n+3^h*f) := by
  dsimp only
  induction h generalizing n with
  | zero =>
    obtain ⟨p,ok,fee,done⟩ := terminal n (fun _ => face)
    exact ⟨p,ok,done,by simp [fee]⟩
  | succ h ih =>
    obtain ⟨p,ok,fee,paints⟩ := first_layer face lim
    obtain ⟨p₀,ok₀,done₀,cost₀⟩ := ih (n:=n/3) (by omega)
    obtain ⟨p₁,ok₁,done₁,cost₁⟩ := ih (n:=(n+2)/3) (by omega)
    obtain ⟨q₀,qok₀,charge₀,write₀,keep₀⟩ :=
      lift (n:=n) (target:=fun _ => face) (a:=0) ok₀ done₀ (by decide) (by omega)
    obtain ⟨q₁,qok₁,charge₁,write₁,keep₁⟩ :=
      lift (n:=n) (target:=fun _ => face) (a:=-2) ok₁ done₁ (by decide) (by omega)
    refine ⟨(p ++ q₀) ++ q₁,(ok.append qok₀).append qok₁,?_,?_⟩
    · intro u z lo hi
      rw [play_append,play_append]
      by_cases right : ∃ i : Int, 1 ≤ i ∧ i ≤ (((n+2)/3:Nat):Int) ∧ z = 3*i+(-2)
      · obtain ⟨i,a,b,rfl⟩ := right
        exact write₁ _ i a b
      rw [keep₁ _ _ right]
      by_cases left : ∃ i : Int, 1 ≤ i ∧ i ≤ ((n/3:Nat):Int) ∧ z = 3*i+0
      · obtain ⟨i,a,b,rfl⟩ := left
        exact write₀ _ i a b
      rw [keep₀ _ _ left]
      apply paints u z lo hi
      have nz : z%3 ≠ 0 := by
        intro eq
        exact left ⟨z/3,by omega,by omega,by omega⟩
      have no : z%3 ≠ 1 := by
        intro eq
        exact right ⟨(z+2)/3,by omega,by omega,by omega⟩
      omega
    · rw [cost_append,cost_append,charge₀,charge₁]
      exact join_price cost₀ cost₁ (by omega) fee

variable {m : Nat}

private theorem suffix_unchanged {p : Program} (ok : Legal m p) (u : Memory)
    (z : Int) (hz : (m:Int)<z) : play p u z=u z := by
  induction p generalizing u with
  | nil => rfl
  | cons ts p ih =>
    have empty : (phase ts).ink z=none := by
      apply Classical.byContradiction
      intro hit
      have := ok ts (by simp) z hit
      omega
    rw [play, ih (fun vs h => ok vs (List.mem_cons_of_mem _ h))]
    simp [overlay,empty]

private theorem extend {p : Program} (ok : Certified m p) (le : m≤n) : Certified n p := by
  refine ⟨fun ts h x hx => ⟨(ok.1 ts h x hx).1,?_⟩,ok.2⟩
  have := (ok.1 ts h x hx).2
  omega

theorem minority (xs : Word) : ∃ face : Bool,
    2*distance xs (List.replicate xs.length face) ≤ xs.length := by
  have split : distance xs (List.replicate xs.length true) +
      distance xs (List.replicate xs.length false) = xs.length := by
    induction xs with
    | nil => rfl
    | cons bit xs ih =>
      cases bit <;> simp [distance,List.replicate_succ] <;> omega
  by_cases h : 2*distance xs (List.replicate xs.length true) ≤ xs.length
  · exact ⟨true,h⟩
  exact ⟨false,by omega⟩

theorem tradeoff (e h : Nat) (he : 2 ≤ e) (lim : n < 2^(L+1))
    (le : m≤n) {x : Word} (len : x.length=n) :
    let f := 2*Price.fixed L+1
    ∃ (y : Word) (p : Program) (A B : Nat), y.length=n ∧
      2*distance x y ≤ n-m ∧ Certified n p ∧ Complete n p (Lower.decode y) ∧
      cost p=A+B ∧ A ≤ m ∧ (if sufficient e ≤ m then e*m.log2*A ≤ (e+1)*m else A=m) ∧
      3^h*(B+f) ≤ 2^h*(n+3^h*f) := by
  dsimp only
  have sz := List.length_take_of_le (l:=x) (i:=m) (by omega)
  obtain ⟨face,err⟩ := minority (x.drop m)
  rw [List.length_drop,len] at err
  let y := x.take m ++ List.replicate (n-m) face
  obtain ⟨p,ok,done,fee⟩ := background face lim h
  obtain ⟨q,oq,exactly,save,price⟩ : ∃ q, Certified m q ∧ Complete m q (Lower.decode y) ∧ cost q ≤ m ∧
      (if sufficient e ≤ m then e*m.log2*cost q ≤ (e+1)*m else cost q=m) := by
    obtain ⟨q,oq,price,exactly⟩ := terminal m (Lower.decode y)
    by_cases big : sufficient e ≤ m
    · obtain ⟨r,ok',done',bound'⟩ := (sharp e he m big).1 (Lower.decode y)
      by_cases small : cost r ≤ m
      · exact ⟨r,ok',done',small,by rw [if_pos big]; exact bound'⟩
      refine ⟨q,oq,exactly,Nat.le_of_eq price,?_⟩
      rw [if_pos big,price]
      exact Nat.le_trans (Nat.mul_le_mul_left _ (Nat.le_of_not_le small)) bound'
    exact ⟨q,oq,exactly,Nat.le_of_eq price,by rw [if_neg big]; exact price⟩
  refine ⟨y,p++q,cost q,cost p,?_,?_,ok.append (extend oq le),?_,?_,save,price,fee⟩
  · simp only [y,List.length_append,sz,List.length_replicate]
    omega
  · have eq := dist_append (u:=x.take m) (v:=x.take m) rfl (x.drop m) (List.replicate (n-m) face)
    rw [List.take_append_drop,dist_self,Nat.zero_add] at eq
    exact eq.symm ▸ err
  · intro u z lo hi
    rw [play_append]
    by_cases inside : z ≤ (m:Int)
    · exact exactly _ z lo inside
    rw [suffix_unchanged oq.1 _ _ (by omega),done u z lo hi]
    unfold Lower.decode y
    rw [List.getElem?_append_right (by omega),List.getElem?_replicate,if_pos (by omega)]
    rfl
  · rw [cost_append,Nat.add_comm]

private theorem background_price {e h f B : Nat} (he : e≤L)
    (ratio : 2^h*L^2 ≤ 3^h) (small : e*L*2^h*f ≤ n)
    (bound : 3^h*(B+f) ≤ 2^h*(n+3^h*f)) : e*L*B ≤ 2*n := by
  have prod := Nat.mul_le_mul_right L he
  have main : e*L*2^h ≤ 3^h := by
    rw [Nat.mul_comm]
    exact Nat.le_trans (Nat.mul_le_mul_left _ (by rw [Nat.pow_two]; exact prod)) ratio
  have trunc : 3^h*B ≤ 2^h*(n+3^h*f) :=
    Nat.le_trans (Nat.mul_le_mul_left _ (Nat.le_add_right _ _)) bound
  apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (by decide : 0<3) (n:=h))
  rw [Nat.mul_left_comm]
  apply Nat.le_trans (Nat.mul_le_mul_left _ trunc)
  rw [←Nat.mul_assoc,Nat.mul_add,Nat.mul_left_comm _ (3^h),Nat.mul_comm 2,←Nat.mul_assoc (3^h) n]
  have a := Nat.mul_le_mul_right n main
  have b := Nat.mul_le_mul_left (3^h) small
  omega

private theorem prefix_price {e A : Nat} (he : 2 ≤ e)
    (ratio : e*L ≤ (e+1)*m.log2) (price : e*m.log2*A ≤ (e+1)*m) :
    e*L*A ≤ (e+3)*m := by
  apply Nat.le_of_mul_le_mul_left _ (show 0 < e by omega)
  apply Nat.le_trans (Nat.mul_le_mul_left e (Nat.mul_le_mul_right A ratio))
  rw [Nat.mul_assoc,Nat.mul_left_comm e (e+1),←Nat.mul_assoc e]
  apply Nat.le_trans (Nat.mul_le_mul_left (e+1) price)
  rw [←Nat.mul_assoc,←Nat.mul_assoc]
  apply Nat.mul_le_mul_right
  simp only [Nat.mul_add,Nat.add_mul,Nat.mul_one,Nat.one_mul,Nat.mul_comm e 3]
  omega

/-- The threshold is very conservative. It is uniform in the length m
of the exact prefix, so the distortion may vary with n. -/
def cutoff (e : Nat) := 2^(2^(80+e+threshold (7*e) (Limits.size (7*e))))

private theorem large_prefix {s e : Nat}
    (es : e≤s) (ks : threshold (7*e) (Limits.size (7*e)) + 2 ≤ s)
    (lo : 2^(s-1) ≤ L) (hi : L ≤ 2^s) (large : 2^L ≤ n)
    (good : 40*s^2 ≤ L) (big : n < e*L*m) :
    sufficient e ≤ m ∧ e*L ≤ (e+1)*m.log2 := by
  have room : e*L ≤ 2^(s+s) := by
    rw [Nat.pow_add]
    exact Nat.mul_le_mul (Nat.le_trans es (Nat.le_of_lt Nat.lt_two_pow_self)) hi
  have bound : 2^L < 2^(s+s+(m.log2+1)) := by
    rw [Nat.pow_add]
    exact Nat.lt_trans (Nat.lt_of_le_of_lt large big)
      (Nat.lt_of_le_of_lt (Nat.mul_le_mul_right _ room)
        (Nat.mul_lt_mul_of_pos_left Nat.lt_log2_self (Nat.pow_pos (by decide))))
  have logs : L ≤ s+s+m.log2 := by
    apply Nat.le_of_not_lt
    intro no
    have : s+s+(m.log2+1) ≤ L := by omega
    exact Nat.not_le_of_lt bound (Nat.pow_le_pow_right (by decide) this)
  have s2 : s ≤ s^2 := by
    rw [Nat.pow_two]
    exact Nat.le_mul_of_pos_left s (by omega)
  constructor
  · unfold sufficient
    have room' := Nat.le_trans (Nat.pow_le_pow_right (by decide : 0<2)
      (show threshold (7*e) (Limits.size (7*e))+1 ≤ s-1 by omega)) lo
    rw [Nat.pow_succ] at room'
    have nz : m≠0 := by intro h; simp [h] at big
    exact (Nat.le_log2 nz).mp (by omega)
  · have room' := Nat.mul_le_mul_left e logs
    rw [Nat.mul_add,Nat.mul_add] at room'
    have bound' : e*s ≤ s^2 := by rw [Nat.pow_two]; exact Nat.mul_le_mul_right _ es
    rw [Nat.add_mul,Nat.one_mul]
    omega

/-- Uniform asymptotic upper bound. The choice m = n - 2*r permits
at most r errors and costs at most (1 - 2*r/n + 5/e) n / log₂ n
for every n ≥ cutoff e and 2*r ≤ n, with the binary logarithm floored. -/
theorem strict_upper {e : Nat} (he : 2 ≤ e) (huge : cutoff e ≤ n)
    (le : m≤n) {x : Word} (len : x.length=n) :
    ∃ (y : Word) (p : Program), y.length=n ∧
      2*distance x y ≤ n-m ∧ Certified n p ∧ Complete n p (Lower.decode y) ∧
      e*n.log2*cost p ≤ e*m+5*n := by
  unfold cutoff at huge
  let s := n.log2.log2+1
  obtain ⟨sz,low,high,large,lim⟩ := Limits.logs huge
  change _ ≤ s at sz
  have hs : 10 ≤ s := by omega
  have es : e ≤ s := by omega
  have lo : 2^(s-1) ≤ n.log2 := low
  have hi : n.log2 ≤ 2^s := Nat.le_of_lt high
  have room := Limits.scale hs lo
  have slack : 40*s^2 ≤ n.log2 := by
    have := Nat.mul_le_mul_right (s^2) (show 80 ≤ s by omega)
    omega
  have el : e ≤ n.log2 := by
    have bound : s ≤ s^2 := by rw [Nat.pow_two]; exact Nat.le_mul_of_pos_left s (by omega)
    omega
  obtain ⟨_,ratio,small⟩ := growth (P:=0) hs es hi large (by simpa using slack)
  obtain ⟨y,p,A,B,sy,near,ok,done,fee,save,pr,charge⟩ := tradeoff e (4*s) he lim le len
  have paint := background_price el ratio small charge
  refine ⟨y,p,sy,near,ok,done,?_⟩
  rw [fee,Nat.mul_add]
  by_cases tiny : e*n.log2*m ≤ n
  · have := Nat.le_trans (Nat.mul_le_mul_left (e*n.log2) save) tiny
    omega
  obtain ⟨enough,close⟩ := large_prefix es (by omega) lo hi large slack (Nat.lt_of_not_le tiny)
  rw [if_pos enough] at pr
  have := prefix_price he close pr
  rw [Nat.add_mul] at this
  omega

open Crease.Grid in
/-- The same unconditional guarantee at every original grid site, using
the existing cost-preserving integer classifier compiler. -/
theorem grid_lossy {e : Nat} (he : 2 ≤ e) (huge : cutoff e ≤ n)
    (le : m≤n) {x : Word} (len : x.length=n) :
    ∃ (y : Word) (net : Net), y.length=n ∧
      2*distance x y ≤ n-m ∧ e*n.log2*units net ≤ e*m+5*n ∧
      ∀ z : Int, 1 ≤ z → z ≤ (n:Int) →
        (if Lower.decode y z then 0 < raw net z else raw net z < 0) := by
  obtain ⟨y,p,sz,near,_,ok,fee⟩ := strict_upper he huge le len
  refine ⟨y,compile p 1,sz,near,by rwa [price],?_⟩
  intro z lo hi
  have out := score p blank z 0 1 (by decide) (by decide) rfl
  rw [ok blank z lo hi,Int.zero_add] at out
  cases h : Lower.decode y z <;> simp [h,agrees] at out ⊢ <;> exact out

#print axioms grid_lossy
#print axioms background
#print axioms tradeoff
#print axioms strict_upper

end Crease.Approx
