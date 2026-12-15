import JoinEncoding
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.List.OfFn

/-!
Explicit finite coding of projected outputs. No decoder is available to a
join machine. Decoding is used only to bound the number of possible words.
-/
namespace Crease.Law.Join
noncomputable section

abbrev Code (g : Nat) :=
  Fin (g+1) × (Fin (2*g+1) → Bool) × (Fin (g+1) → Fin (g+2))

def decode {g : Nat} (c : Code g) : Word :=
  eval ((List.ofFn c.2.1).take (2*c.1.val+1))
    (((List.ofFn c.2.2).take (c.1.val+1)).map Fin.val) letters []

def size (g : Nat) := (g+1) * (2^(2*g+1) * (g+2)^(g+1))

theorem code_count (g : Nat) : Fintype.card (Code g) = size g := by
  simp [Code,size,Fintype.card_prod,Fintype.card_fun]

private theorem pad {α : Type} [Inhabited α] {n m : Nat} (l : List α)
    (le : m ≤ n) (len : l.length = m) :
    ∃ f : Fin n → α, (List.ofFn f).take m = l := by
  let f (i : Fin n) := l.getD i.val default
  refine ⟨f,List.ext_getElem (by simp [len,le]) ?_⟩
  intro i _ j
  rw [List.getElem_take,List.getElem_ofFn]
  simp [f,List.getD_eq_getElem?_getD,j]

private theorem pad_nat {n m b : Nat} (l : List Nat) (le : m ≤ n) (len : l.length = m)
    (pos : 0 < b) (sm : ∀ i ∈ l, i < b) :
    ∃ f : Fin n → Fin b, ((List.ofFn f).take m).map Fin.val = l := by
  let f (i : Fin n) : Fin b :=
    if h : i.val < l.length then ⟨l[i.val],sm _ (List.getElem_mem h)⟩ else ⟨0,pos⟩
  refine ⟨f,List.ext_getElem (by simp [le,len]) ?_⟩
  intro i _ j
  rw [List.getElem_map,List.getElem_take,List.getElem_ofFn]
  simp [f,j]

theorem encode {B g : Nat} {x : Word} (h : Prints B g x) : ∃ c : Code g, decode c = x := by
  obtain ⟨k,le,f,r,lf,lr,s,e⟩ := transcript h
  obtain ⟨a,hf⟩ := pad (n:=2*g+1) f (by omega) lf
  obtain ⟨b,hr⟩ := pad_nat (n:=g+1) r (by omega) lr (by omega) s
  exact ⟨(⟨k,by omega⟩,a,b),by simpa only [decode,hf,hr] using e⟩

theorem output_count {B g : Nat} (words : Finset Word) (out : ∀ w ∈ words, Prints B g w) :
    words.card ≤ size g := by
  have sub : words ⊆ (Finset.univ : Finset (Code g)).image decode := by
    intro w m
    obtain ⟨c,e⟩ := encode (out _ m)
    exact Finset.mem_image.mpr ⟨c,Finset.mem_univ _,e⟩
  refine (Finset.card_le_card sub).trans (Finset.card_image_le.trans ?_)
  rw [Finset.card_univ, code_count]

def reduced (B g d K : Nat) : Nat := min g ((g * B + d*(2*B) - K) / B)

abbrev Plan (n d f : Nat) := Code f × (Fin d → Fin (n+1))

def project {n f : Nat} (mask : List Bool) (p : Plan n mask.length f) : Word :=
  select mask ((List.ofFn p.2).map Fin.val) (decode p.1)

private theorem small_sum (a : Nat) (l : List Nat) (h : a ∈ l) : a ≤ l.sum := by
  induction l with
  | nil => contradiction
  | cons x t ih =>
    rw [List.sum_cons]
    rcases List.mem_cons.mp h with rfl|b
    · omega
    · have := ih b; omega

theorem projection_code {n B g K : Nat} (hb : 1 ≤ B) (mask : List Bool) (u : Lanes)
    (shape : u.map Prod.fst = mask) (len : (whole u).length ≤ n)
    (high : K ≤ skipped u) (real : Prints B g (whole u)) :
    ∃ p : Plan n mask.length (reduced B g mask.length K), project mask p = view u := by
  have count : mask.length = u.length := by rw [← shape,List.length_map]
  by_cases live : view u ≠ []
  · obtain ⟨f,v,ls,out,le,l,sz,obs,pay⟩ := erase_lanes hb u real live
    have price : f ≤ reduced B g mask.length K := by
      rw [count]
      exact le_min le ((Nat.le_div_iff_mul_le hb).mpr (by omega))
    have low : Prints B (reduced B g mask.length K) v := by
      obtain ⟨n,p,h,r,room,a⟩ := out
      exact ⟨n,p,h,r,room.trans price,a⟩
    obtain ⟨code,read⟩ := encode low
    obtain ⟨b,h⟩ := pad_nat (n:=mask.length) (m:=mask.length) (b:=n+1)
      ls le_rfl (l.trans count.symm) (by omega)
      (fun i hi => Nat.lt_succ_of_le ((small_sum i ls hi).trans (sz.trans len)))
    have sizes : (List.ofFn b).map Fin.val = ls := by
      rw [List.take_of_length_le (by simp)] at h
      exact h
    rw [shape] at obs
    exact ⟨(code,b),by simpa [project,sizes,read] using obs⟩
  · have empty : ∀ (mask : List Bool) (w : Word),
        select mask (List.replicate mask.length 0) w = [] := by
      intro mask
      induction mask with
      | nil => intro w; rfl
      | cons x t ih =>
        intro w
        simp [List.replicate_succ,select,ih]
    let p : Plan n mask.length (reduced B g mask.length K) := (default,fun _ => 0)
    refine ⟨p,?_⟩
    have e : (List.ofFn p.2).map Fin.val = List.replicate mask.length 0 := by
      apply List.ext_getElem
      · simp
      · intro i _ _
        rw [List.getElem_map,List.getElem_ofFn,List.getElem_replicate]
        rfl
    exact (congrArg (fun l => select mask l (decode p.1)) e).trans
          ((empty _ _).trans (not_ne_iff.mp live).symm)

/-- Page 5. Arbitrary distinct projected answers, regardless of the
alignment or number of disconnected kept regions. K is a lower bound on
the number of ones outside those regions in the actual produced words. -/
theorem projection_count {n B g K : Nat} (hb : 1 ≤ B) (mask : List Bool)
    (words : Finset Word)
    (reachable : ∀ w ∈ words, ∃ u : Lanes, u.map Prod.fst = mask ∧
      (whole u).length ≤ n ∧ K ≤ skipped u ∧ Prints B g (whole u) ∧ view u = w) :
    words.card ≤ size (reduced B g mask.length K) * (n+1)^mask.length := by
  let P := Plan n mask.length (reduced B g mask.length K)
  have sub : words ⊆ (Finset.univ : Finset P).image (project mask) := by
    intro w m
    obtain ⟨u,shape,len,high,real,rfl⟩ := reachable w m
    obtain ⟨p,r⟩ := projection_code hb mask u shape len high real
    exact Finset.mem_image.mpr ⟨p,Finset.mem_univ _,r⟩
  refine (Finset.card_le_card sub).trans (Finset.card_image_le.trans ?_)
  rw [Finset.card_univ]
  simp [P,Plan,Fintype.card_prod,Fintype.card_fun,size]

#print axioms projection_count

end
end Crease.Law.Join
