import Common
import Mass

/-!
The shortest interval with a fixed quota of bases. Positions are absolute
coordinates. A signed difference is encoded in the interval [0,M+w).
The lower endpoints are kept even when the dense group lies on the right.
-/
namespace Crease.Credits
namespace Pairs

def inside (a w x : Nat) := decide (a ≤ x ∧ x < a+w)

def window (xs : List Nat) (a w : Nat) := xs.filter (inside a w)

variable {xs ys : List Nat} {a l w k M C : Nat}

theorem mem {x : Nat} :
    x ∈ window xs a w ↔ x ∈ xs ∧ a ≤ x ∧ x < a+w := by
  simp [window, inside]

private theorem inject {f : Nat → Nat} (nd : xs.Nodup)
    (inj : ∀ x ∈ xs, ∀ y ∈ xs, f x = f y → x = y) :
    (xs.map f).Nodup :=
  List.pairwise_map.mpr (List.Pairwise.imp_of_mem
    (fun a b ne h => ne (inj _ a _ b h)) nd)

theorem size (nd : xs.Nodup) (bound : ∀ x ∈ xs, l ≤ x ∧ x < l+M) :
    xs.length ≤ M := by
  have map := inject (f := fun x => x-l) nd (by
    intro x hx y hy h
    have := bound x hx
    have := bound y hy
    dsimp at h
    omega)
  have cap := card_le (b:=List.range M) map (by
    intro z hz
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hz
    have := bound x hx
    exact List.mem_range.mpr (by omega))
  simpa using cap

private theorem append (xs : List Nat) (a w v : Nat) :
    (window xs a (w+v)).length =
      (window xs a w).length + (window xs (a+w) v).length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [window, List.filter_cons, inside, decide_eq_true_eq] at *
    split <;> split <;> split <;> (try simp only [List.length_cons]) <;> omega

private theorem disjoint (xs : List Nat) (p : Nat → Bool) :
    (xs.filter p).length + (xs.filter fun x => !p x).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases h : p x <;> simp [List.filter_cons,h] <;> omega

private theorem tile (cap : ∀ b, (window xs b w).length ≤ k) (b c : Nat) :
    (window xs b (c*w)).length ≤ c*k := by
  induction c with
  | zero => simp [Nat.zero_mul,window,inside]
  | succ c ih =>
    rw [Nat.succ_mul, Nat.succ_mul c k, append]
    exact Nat.add_le_add ih (cap _)

private theorem least (P : Nat → Prop) (x : Nat) (h : P x) :
    ∃ y, y ≤ x ∧ P y ∧ (∀ z, z < y → ¬ P z) := by
  induction x using Nat.strongRecOn with
  | ind x ih =>
    by_cases ex : ∃ z, z < x ∧ P z
    · obtain ⟨z,zx,pz⟩ := ex
      obtain ⟨y,yz,py,f⟩ := ih z zx pz
      exact ⟨y,by omega,py,f⟩
    · exact ⟨x, Nat.le_refl _, h, fun z lt p => ex ⟨z,lt,p⟩⟩

theorem shortest (nd : xs.Nodup) (bound : ∀ x ∈ xs, l ≤ x ∧ x < l+M)
    (cp : 0 < C) (pos : C ≤ xs.length) :
    ∃ k w a, 0 < k ∧ 0 < w ∧ xs.length ≤ k*C ∧ k*C ≤ xs.length+C ∧
      w*C < M+C ∧ (window xs a w).length = k ∧
      (∀ b, (window xs b w).length ≤ k) := by
  let z := (xs.length-1)/C
  let k := z+1
  let W := (M-1)/C+1
  have qm := Nat.div_add_mod (xs.length-1) C
  have qr := Nat.mod_lt (xs.length-1) cp
  have mm := Nat.div_add_mod (M-1) C
  have mr := Nat.mod_lt (M-1) cp
  have fit := size nd bound
  have kg : C*z < xs.length := by unfold z; omega
  have ck : xs.length ≤ k*C ∧ k*C ≤ xs.length+C := by
    unfold k z
    rw [Nat.succ_mul, Nat.mul_comm ((xs.length-1)/C)]
    omega
  have wc : M ≤ C*W ∧ C*W < M+C := by unfold W; rw [Nat.mul_succ]; omega
  let P := fun s => ∃ b, k ≤ (window xs b s).length
  have seed : P W := by
    by_cases ex : P W
    · exact ex
    have cap : ∀ b, (window xs b W).length ≤ z := by
      intro b
      have lt : ¬k ≤ (window xs b W).length := fun e => ex ⟨b,e⟩
      exact Nat.le_of_lt_succ (Nat.lt_of_not_ge lt)
    have full : window xs l (C*W) = xs := by
      apply List.filter_eq_self.mpr
      intro x h
      have hx := bound x h
      simp [inside]; omega
    have h := tile cap l C
    rw [full] at h
    omega
  obtain ⟨w, ww, ⟨a, h⟩, small⟩ := least P W seed
  have wp : 0 < w := by
    by_cases h0 : w = 0
    · rw [h0] at h
      have zc : (window xs a 0).length ≤ 0 := size (l := a) (keepDistinct nd _) (fun _ hx => (mem.mp hx).2)
      exact False.elim (Nat.not_succ_le_zero z (Nat.le_trans h zc))
    · omega
  have cap : ∀ b, (window xs b w).length ≤ k := by
    intro b
    have lo : ¬k ≤ (window xs b (w-1)).length :=
      fun x => small (w-1) (by omega) ⟨b,x⟩
    have last : (window xs (b+(w-1)) 1).length ≤ 1 :=
      size (l := b+(w-1)) (keepDistinct nd _)
        (fun _ hx => (mem.mp hx).2)
    have part := append xs b (w-1) 1
    rw [Nat.sub_add_cancel wp] at part
    omega
  have incl := Nat.mul_le_mul_left C ww
  exact ⟨k,w,a,Nat.succ_pos _,wp,ck.1,ck.2,by rw [Nat.mul_comm]; omega,
    Nat.le_antisymm (cap a) h,cap⟩

private def hit (ys : List Nat) (a w l x t : Nat) :=
  ys.any fun y => decide (x+t+l = y+a+w)

private theorem counts (p : Nat → Bool) (xs : List Nat) :
    total xs (fun x => if p x then 1 else 0) = (xs.filter p).length := by
  rw [←tfilt xs p (fun _ => 1), tconst, Nat.mul_one]

/-- For each x the encoded offsets for distinct y are distinct.
The symmetric case is included, so no factor two is lost. -/
private theorem offsets (nd : ys.Nodup)
    (bound : ∀ y ∈ ys, l ≤ y ∧ y < l+M)
    {x : Nat} (hx : a ≤ x ∧ x < a+w) :
    ys.length ≤ ((List.range (M+w)).filter (hit ys a w l x)).length := by
  let enc := fun y => y+a+w-l-x
  have mapped := inject (f := enc) nd (by
    intro y hy z hz e
    have := bound y hy
    have := bound z hz
    unfold enc at e
    omega)
  rw [← List.length_map (f := enc)]
  apply card_le mapped
  intro t ht
  obtain ⟨y,hy,rfl⟩ := List.mem_map.mp ht
  have := bound y hy
  simp only [List.mem_filter,hit,List.mem_range,List.any_eq_true,decide_eq_true_eq, enc]
  exact ⟨by omega,y,hy,by omega⟩

private theorem popular (nd : ys.Nodup)
    (bound : ∀ y ∈ ys, l ≤ y ∧ y < l+M)
    (xbound : ∀ x ∈ xs, a ≤ x ∧ x < a+w) (wp : 0 < w) :
    ∃ t, xs.length*ys.length ≤
      (xs.filter (fun x => hit ys a w l x t)).length*(M+w) := by
  let freq := fun t => (xs.filter (fun x => hit ys a w l x t)).length
  let domain := List.range (M+w)
  have arg := picked freq domain
  cases e : pick freq domain with
  | none =>
    rw [e] at arg
    change domain = [] at arg
    have pd : domain.length = M+w := List.length_range
    rw [arg,List.length_nil] at pd
    omega
  | some u =>
    rw [e] at arg
    change u ∈ domain ∧ ∀ t ∈ domain, freq t ≤ freq u at arg
    refine ⟨u,?_⟩
    let cost := fun x t => if hit ys a w l x t then 1 else 0
    calc
      _ = total xs (fun _ => ys.length) := (tconst _ _).symm
      _ ≤ total xs (fun x => total domain (cost x)) := tmono (by
        intro x hx
        unfold cost
        rw [counts (hit ys a w l x)]
        exact offsets nd bound (xbound x hx))
      _ = total domain (fun t => total xs (fun x => cost x t)) := tswap xs domain cost
      _ ≤ total domain (fun _ => freq u) := tmono (by
        intro t ht
        unfold cost
        rw [counts (fun x => hit ys a w l x t)]
        exact arg.2 t ht)
      _ = _ := by unfold domain freq; rw [tconst,List.length_range,Nat.mul_comm]

/-- A most frequent signed shift gives many lower endpoints in
one window. Truncation at coordinate zero is harmless. -/
private theorem translate {t : Nat}
    (nd : ys.Nodup) (pos : 0 < ys.length)
    (paired : ∀ x ∈ ys, x ∈ xs ∧ a ≤ x ∧ x < a+w ∧
      ∃ y ∈ xs, x+t+l = y+a+w ∧ (x+8*w ≤ y ∨ y+8*w ≤ x)) :
    ∃ b h zs, 8*w ≤ h ∧ (zs : List Nat).Nodup ∧ zs.length = ys.length ∧
      (∀ z ∈ zs, b ≤ z ∧ z < b+w) ∧ (∀ z ∈ zs, z ∈ xs ∧ z+h ∈ xs) := by
  let s := a+w-(t+l)
  let h := s + (t+l-(a+w))
  have le : ∀ x ∈ ys, s ≤ x := by
    intro x hx
    obtain ⟨_,_,_,y,_,eq,_⟩ := paired x hx
    unfold s
    omega
  have big : 8*w ≤ h := by
    obtain ⟨x,hx⟩ := List.length_pos_iff_exists_mem.mp pos
    obtain ⟨_,_,_,y,_,eq,d⟩ := paired x hx
    unfold h s
    omega
  refine ⟨a-s,h,ys.map fun x => x-s,big,inject nd ?_,List.length_map _,?_,?_⟩
  · intro x hx z hz e
    have := le x hx
    have := le z hz
    omega
  · intro z hz
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hz
    obtain ⟨_,lo,hi,_⟩ := paired x hx
    have := le x hx
    omega
  · intro z hz
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hz
    obtain ⟨xx,_,_,y,yy,eq,_⟩ := paired x hx
    by_cases neg : t+l ≤ a+w
    · have es : x-s = y ∧ x-s+h = x := by unfold h s; omega
      rw [es.2,es.1]
      exact ⟨yy,xx⟩
    · have es : x-s = x ∧ x-s+h = y := by unfold h s; omega
      rw [es.2,es.1]
      exact ⟨xx,yy⟩

open Crease.Referee.Mass

theorem step (r : Nat) (nd : xs.Nodup)
    (bound : ∀ x ∈ xs, l ≤ x ∧ x < l+M)
    (c : 64 ≤ C) (pos : C ≤ xs.length) :
    ∃ b w h ys, 8*w ≤ h ∧ (ys : List Nat).Nodup ∧
      (∀ y ∈ ys, b ≤ y ∧ y < b+w) ∧ (∀ y ∈ ys, y ∈ xs ∧ y+h ∈ xs) ∧
      w ≤ (M+C-1)/C ∧ MovingStep C (r+1) M xs.length r w ys.length := by
  obtain ⟨k,w,a,kp,wp,kl,ku,wc,sz,cap⟩ := shortest nd bound (by omega) pos
  let away := fun y => !inside (a-8*w) (17*w) y
  let near := window xs a w
  let far := xs.filter away
  have cnt : xs.length-17*k ≤ far.length := by
    have cut := disjoint xs (inside (a-8*w) (17*w))
    change (window xs (a-8*w) (17*w)).length + far.length = xs.length at cut
    have := tile cap (a-8*w) 17
    omega
  have hlo : ∀ y ∈ far, l ≤ y ∧ y < l+M :=
    fun y hy => bound y (List.mem_filter.mp hy).1
  have hhi : ∀ x ∈ near, a ≤ x ∧ x < a+w := fun _ hx => (mem.mp hx).2
  obtain ⟨t,freq⟩ := popular (keepDistinct nd away) hlo hhi wp
  let matchesAt := fun x => hit far a w l x t
  let keep := near.filter matchesAt
  have many : k*(xs.length-17*k) ≤ keep.length*(M+w) := by
    change near.length = k at sz
    rw [sz] at freq
    exact Nat.le_trans (Nat.mul_le_mul_left _ cnt) freq
  have keepPos : 0 < keep.length := by
    have := Nat.mul_le_mul_left k c
    have rem : 0 < xs.length-17*k := by omega
    exact Nat.pos_of_mul_pos_right (Nat.lt_of_lt_of_le (Nat.mul_pos kp rem) many)
  have paired : ∀ x ∈ keep, x ∈ xs ∧ a ≤ x ∧ x < a+w ∧
      ∃ y ∈ xs, x+t+l = y+a+w ∧ (x+8*w ≤ y ∨ y+8*w ≤ x) := by
    intro x hx
    obtain ⟨hn,hf⟩ := List.mem_filter.mp hx
    obtain ⟨xx,lo,hi⟩ := mem.mp hn
    simp only [matchesAt,hit,List.any_eq_true,decide_eq_true_eq] at hf
    obtain ⟨y,hy,e⟩ := hf
    obtain ⟨yy,dist⟩ := List.mem_filter.mp hy
    simp [away,inside] at dist
    exact ⟨xx,lo,hi,y,yy,e,by omega⟩
  have nd' : keep.Nodup := keepDistinct (keepDistinct nd _) _
  obtain ⟨b,h,ys,big,d,eq,bounds,pairs⟩ := translate nd' keepPos paired
  rw [←eq] at many
  have small : w ≤ (M+C-1)/C :=
    (Nat.le_div_iff_mul_le (by omega)).mpr (by omega)
  exact ⟨b,w,h,ys,big,d,bounds,pairs,small,rfl,wp,size d bounds,
    fun _ _ => ⟨k,kl,ku,Nat.le_of_lt wc,many⟩⟩

/-- All later translates fit in a window at least eight times smaller
than the current gap. The window is common to every final base. -/
inductive Separated (ys : List Nat) : List Nat → Prop where
  | nil : Separated ys []
  | step {w h : Nat} {hs : List Nat} (positive : 0 < w) (gap : 8*w ≤ h)
      (span : ∀ y ∈ ys, ∀ z ∈ ys, y+hs.sum < z+w) (rest : Separated ys hs) :
      Separated ys (h::hs)

theorem sublist_sum {s hs : List Nat} (inc : s.Sublist hs) : s.sum ≤ hs.sum := by
  induction inc with
  | slnil => exact Nat.le_refl _
  | cons _ _ ih | cons₂ _ _ ih => simp only [List.sum_cons]; omega

/-- A translated point uniquely determines both the base and the subset. -/
theorem decode {hs : List Nat} (sep : Separated ys hs)
    {y z : Nat} (hy : y ∈ ys) (hz : z ∈ ys) {s t : List Nat}
    (si : s.Sublist hs) (ti : t.Sublist hs) (eq : y+s.sum = z+t.sum) :
    y = z ∧ s = t := by
  induction sep generalizing s t with
  | nil => cases si; cases ti; simp_all
  | step pos gap span _ ih =>
    cases si with
    | cons _ si =>
      cases ti with
      | cons _ ti => exact ih si ti eq
      | cons₂ _ _ =>
        have := span y hy z hz
        have := sublist_sum si
        rw [List.sum_cons] at eq
        omega
    | cons₂ _ si =>
      cases ti with
      | cons _ ti =>
        have := span z hz y hy
        have := sublist_sum ti
        rw [List.sum_cons] at eq
        omega
      | cons₂ _ ti =>
        simp only [List.sum_cons] at eq
        obtain ⟨rfl,rfl⟩ := ih si ti (by omega)
        exact ⟨rfl,rfl⟩

/-- No conditional local count hypotheses remain. At each depth choose an
actual shortest interval, charge its ordered pairs and recurse on the lower
endpoints. All translations, including the empty subset, stay in xs. -/
theorem moving_span {T r : Nat} (nd : xs.Nodup)
    (bound : ∀ x ∈ xs, l ≤ x ∧ x < l+M)
    (c : 64 ≤ C) (target : C^2 ≤ T)
    (bal : Budget C (C-37) C T r M xs.length) (mp : 0 < M) :
    ∃ ys hs : List Nat, hs.length = r ∧ ys.Nodup ∧ T ≤ ys.length ∧
      Separated ys hs ∧ (∀ y ∈ ys, ∀ sub : List Nat, sub.Sublist hs → y+sub.sum ∈ xs) ∧
      (r ≠ 0 → ∀ y ∈ ys, ∀ z ∈ ys, y < z + ((M+C-1)/C)) := by
  induction r generalizing l M xs with
  | zero =>
    refine ⟨xs,[],rfl,nd,floor (by omega) (by omega) mp (by omega) (size nd bound) bal,
      .nil,?_,fun nonzero => (nonzero rfl).elim⟩
    intro y hy sub inc
    cases inc
    simpa using hy
  | succ r ih =>
    have cp : 0 < C := by omega
    have fit := size nd bound
    have rem := floor cp cp mp (by omega) fit bal
    have cle : C ≤ C^2 := by
      rw [Nat.pow_two]
      exact Nat.le_mul_of_pos_right C cp
    obtain ⟨b,w,h,zs,big,zn,zb,pairs,width,localStep⟩ := step r nd bound c (by omega)
    have next := moving_advance c target ⟨mp,fit,bal⟩ localStep
    obtain ⟨ys,hs,depth,yn,num,sep,all,_⟩ := ih zn zb next.2.2 next.1
    have span : ∀ y ∈ ys, ∀ z ∈ ys, y+hs.sum < z+w := by
      intro y hy z hz
      have := zb _ (all y hy hs (.refl _))
      have low := zb _ (all z hz [] (List.nil_sublist _))
      simp only [List.sum_nil,Nat.add_zero] at low
      omega
    have guard : ∀ y ∈ ys, ∀ z ∈ ys, y < z + ((M+C-1)/C) := by
      intro y hy z hz
      have := span y hy z hz
      omega
    refine ⟨ys,h::hs,by simp [depth],yn,num,.step localStep.positive big span sep,?_,fun _ => guard⟩
    intro y hy sub inc
    cases inc with
    | cons _ skip => exact (pairs _ (all y hy _ skip)).1
    | cons₂ _ keep =>
      rw [List.sum_cons, Nat.add_comm h, ← Nat.add_assoc]
      exact (pairs _ (all y hy _ keep)).2

theorem moving {T r : Nat} (nd : xs.Nodup)
    (bound : ∀ x ∈ xs, l ≤ x ∧ x < l+M)
    (c : 64 ≤ C) (target : C^2 ≤ T)
    (bal : Budget C (C-37) C T r M xs.length) (mp : 0 < M) :
    ∃ ys hs : List Nat, hs.length = r ∧ ys.Nodup ∧ T ≤ ys.length ∧
      Separated ys hs ∧ (∀ y ∈ ys, ∀ sub : List Nat, sub.Sublist hs → y+sub.sum ∈ xs) := by
  obtain ⟨ys,hs,depth,yn,num,sep,all,_⟩ := moving_span nd bound c target bal mp
  exact ⟨ys,hs,depth,yn,num,sep,all⟩

#print axioms moving_span
#print axioms decode

end Pairs
end Crease.Credits
