import Select

/-!
A tree of prescribed sites in a stride-six lane.

The center v is twice a lane index. Thus the material displacement
from v to child center u is 3*(v-u), and the other copy of that child
is translated by v-u whole lane indices. The extent s is measured in
material units and includes the final one-unit leaf turn.
-/
open Finset
namespace Midpoint

def copies (v u : ℤ) (B : Bag) : Bag :=
  B ∪ B.image (fun x => x + (v - u))

inductive Placed : ℕ → Bag → ℤ → ℤ → Prop where
  | leaf (x : ℤ) : Placed 0 {x} (2*x) 1
  | node {d : ℕ} {B C : Bag} {v u w s t : ℤ}
      (p : Placed d B u s) (q : Placed d C w t)
      (small : 8*s ≤ 3*(v-u)) (large : 8*t ≤ 3*(v-w))
      (apart : 4*(v-u) ≤ v-w) :
      Placed (d+1) (copies v u B ∪ copies v w C) v (3*(v-w) + t)

structure Certified (d : ℕ) (B : Bag) (v s : ℤ) : Prop where
  tree : Placed d B v s
  size : #B = 4^d
  symmetric : ∀ x ∈ B, v-x ∈ B
  ends : ∃ x ∈ B, ∃ y ∈ B, v = x+y ∧ s = 3*(y-x)+1 ∧ ∀ z ∈ B, x ≤ z ∧ z ≤ y

private def lefts (A : Bag) (n : ℕ) (v l r : ℤ) : Bag :=
  (fiber total (band A n l r) v).image Prod.fst

private lemma lefts_card (A : Bag) (n : ℕ) (v l r : ℤ) :
    #(lefts A n v l r) = #(fiber total (band A n l r) v) := by
  apply card_image_of_injOn
  rintro ⟨x,y⟩ hx ⟨z,w⟩ hz he
  simp only [mem_coe, fiber, mem_filter, total, Prod.mk.injEq] at *
  exact ⟨he, by omega⟩

private lemma from_left {A : Bag} {n : ℕ} {v l r x : ℤ}
    (hx : x ∈ lefts A n v l r) :
    x ∈ A ∧ v-x ∈ A ∧ l*n ≤ 100*(v-2*x) ∧ 100*(v-2*x) ≤ r*n := by
  obtain ⟨⟨a,b⟩, hh, rfl⟩ := mem_image.mp hx
  simp only [fiber, band, total, mem_product, mem_filter] at hh
  have eq : v-a = b := by omega
  have eq' : v-2*a = b-a := by omega
  rw [eq,eq']
  exact ⟨hh.1.1.1,hh.1.1.2,hh.1.2⟩

private lemma mem_copies {B : Bag} {u v x : ℤ} (hs : ∀ y ∈ B, u-y ∈ B) :
    x ∈ copies v u B ↔ x ∈ B ∨ v-x ∈ B := by
  simp only [copies, mem_union, mem_image]
  refine or_congr Iff.rfl ⟨?_,?_⟩
  · rintro ⟨y, hy, rfl⟩
    rw [show v-(y+(v-u)) = u-y by omega]
    exact hs _ hy
  · intro h
    exact ⟨_,hs _ h,by omega⟩

private lemma copies_card {B : Bag} {v u : ℤ}
    (hs : ∀ y ∈ B, u-y ∈ B) (h : ∀ y ∈ B, 2*y < v) :
    #(copies v u B) = #B + #B := by
  unfold copies
  have hj : Set.InjOn (fun x => x + (v-u)) B := by
    intro x _ y _ he
    exact add_right_cancel he
  rw [card_union_of_disjoint,card_image_of_injOn hj]
  rw [disjoint_left]
  intro y hy hq
  obtain ⟨z,hz,he⟩ := mem_image.mp hq
  have h₁ := h y hy
  have h₂ := h _ (hs z hz)
  omega

/-- The density exponent doubles at each step, up to additive loss 26. -/
def treeWidth (d a : ℕ) : ℕ := 16 + 2^29*(2^d - 1)*(a+26)

private lemma next_width (d a : ℕ) :
    treeWidth (d+1) a = treeWidth d (26+2*a) + 2^29*(a+26) := by
  unfold treeWidth
  have he : 2^(d+1)-1 = 2*(2^d-1)+1 := by
    rw [pow_succ]
    have h := Nat.two_pow_pos d
    omega
  rw [he]
  ring

private lemma lift_copy {A B : Bag} {n d : ℕ} {u v l r s : ℤ}
    (h : B ⊆ lefts A n v l r) (p : Certified d B u s) {x : ℤ}
    (hx : x ∈ copies v u B) :
    x ∈ A ∧ v-x ∈ copies v u B ∧
      ((l*n ≤ 100*(v-2*x) ∧ 100*(v-2*x) ≤ r*n) ∨
       (l*n ≤ 100*(2*x-v) ∧ 100*(2*x-v) ≤ r*n)) := by
  rw [mem_copies p.symmetric] at hx ⊢
  rcases hx with h₁|h₂
  · exact ⟨(from_left (h h₁)).1, Or.inr (by simpa using h₁),
      Or.inl (from_left (h h₁)).2.2⟩
  · have hh := from_left (h h₂)
    rw [show v-(v-x) = x by omega, show v-2*(v-x) = 2*x-v by omega] at hh
    exact ⟨hh.2.1, Or.inl h₂, Or.inr hh.2.2⟩

private lemma join {A B C : Bag} {n d : ℕ} {u v w s t : ℤ}
    (hn : 2^24 ≤ n)
    (h : B ⊆ lefts A n v 10 11) (k : C ⊆ lefts A n v 80 90)
    (p : Certified d B u s) (q : Certified d C w t) :
    ∃ R : Bag, ∃ c z : ℤ, R ⊆ A ∧ Certified (d+1) R c z := by
  obtain ⟨b,hb,b',hb',hu,hs,_⟩ := p.ends
  obtain ⟨c,hc,c',hc',hw,ht,he⟩ := q.ends
  have hb₁ := (from_left (h hb)).2.2
  have hb₂ := (from_left (h hb')).2.2
  have hc₁ := (from_left (k hc)).2.2
  have hc₂ := (from_left (k hc')).2.2
  have small : 8*s ≤ 3*(v-u) := by omega
  have large : 8*t ≤ 3*(v-w) := by omega
  have apart : 4*(v-u) ≤ v-w := by omega
  refine ⟨_, v, _, ?_, Placed.node p.tree q.tree small large apart, ?_, ?_, ?_⟩
  · intro x hx
    rcases mem_union.mp hx with h₁|h₂
    · exact (lift_copy h p h₁).1
    · exact (lift_copy k q h₂).1
  · have hd : Disjoint (copies v u B) (copies v w C) := by
      apply disjoint_left.mpr
      intro x hx hy
      have h₁ := (lift_copy h p hx).2.2
      have h₂ := (lift_copy k q hy).2.2
      omega
    have hp : ∀ y ∈ B, 2*y < v := by
      intro y hy
      have hh := (from_left (h hy)).2.2
      omega
    have hq : ∀ y ∈ C, 2*y < v := by
      intro y hy
      have hh := (from_left (k hy)).2.2
      omega
    rw [card_union_of_disjoint hd, copies_card p.symmetric hp,
      copies_card q.symmetric hq, p.size, q.size, pow_succ]
    omega
  · intro x hx
    rcases mem_union.mp hx with h₁|h₂
    · exact mem_union_left _ (lift_copy h p h₁).2.1
    · exact mem_union_right _ (lift_copy k q h₂).2.1
  · have h₁ : c ∈ copies v w C := (mem_copies q.symmetric).2 (.inl hc)
    have h₂ := (lift_copy k q h₁).2.1
    refine ⟨c, mem_union_right _ h₁, v-c, mem_union_right _ h₂, by omega, by omega, ?_⟩
    intro x hx
    rcases mem_union.mp hx with h₃|h₄
    · have ha := (lift_copy h p h₃).2.2
      omega
    · rcases (mem_copies q.symmetric).1 h₄ with h₅|h₆
      · have hd := he x h₅
        omega
      · have hd := he _ h₆
        omega

/-- Realize a complete symmetric placement of depth d, including the
separation guards required in the height construction. No model of
motion, layers, signs or resets enters this statement. -/
theorem place (A : Bag) (t : ℤ) (W a d : ℕ)
    (hA : ∀ x ∈ A, t ≤ x ∧ x < t + (W:ℤ))
    (hd : W ≤ 2^a * #A)
    (hw : 2 ^ treeWidth d a ≤ W) :
    ∃ B : Bag, ∃ v s : ℤ, B ⊆ A ∧ Certified d B v s := by
  induction d generalizing A t W a with
  | zero =>
    have h₁ : 0 < W := (Nat.two_pow_pos _).trans_le hw
    have h₂ : 0 < #A := Nat.pos_of_ne_zero fun h => by rw [h, mul_zero] at hd; omega
    obtain ⟨x,hx⟩ := card_pos.mp h₂
    refine ⟨{x}, 2*x, 1, singleton_subset_iff.mpr hx, Placed.leaf x, by simp, ?_, ?_⟩
    · simp only [mem_singleton]
      omega
    · simp only [mem_singleton]
      exact ⟨x,rfl,x,rfl,by omega,by omega,by intros; omega⟩
  | succ d ih =>
    have hentry : 2 ^ (16 + 2^29*(a+1)) ≤ W := by
      apply le_trans _ hw
      apply Nat.pow_le_pow_right Nat.zero_lt_two
      rw [next_width]
      omega
    obtain ⟨n, hn, _, hscale, v, hb, hc⟩ := two_bands A t W a hA hd hentry
    have hchild : 2 ^ treeWidth d (26+2*a) ≤ n := by
      apply Nat.le_of_mul_le_mul_right _ (Nat.two_pow_pos (2^29*(a+1)))
      rw [← pow_add]
      apply le_trans _ ((hw.trans (show W ≤ 2*W by omega)).trans hscale)
      apply Nat.pow_le_pow_right Nat.zero_lt_two
      rw [next_width]
      omega
    have left_band : ∀ x ∈ lefts A n v 10 11, v/2 - (n:ℤ)/2 ≤ x ∧
        x < v/2 - (n:ℤ)/2 + (n:ℤ) := by
      intro x hx
      have hh := (from_left hx).2.2
      omega
    have right_band : ∀ x ∈ lefts A n v 80 90, v/2 - (n:ℤ)/2 ≤ x ∧
        x < v/2 - (n:ℤ)/2 + (n:ℤ) := by
      intro x hx
      have hh := (from_left hx).2.2
      omega
    have hleft : n ≤ 2^(26+2*a) * #(lefts A n v 10 11) := by
      rw [lefts_card, pow_add, Nat.mul_comm 2, pow_mul]
      exact hb
    have hright : n ≤ 2^(26+2*a) * #(lefts A n v 80 90) := by
      rw [lefts_card, pow_add, Nat.mul_comm 2, pow_mul]
      exact hc
    obtain ⟨B,u,s,hB,p⟩ := ih _ _ _ _ left_band hleft hchild
    obtain ⟨C,w,r,hC,q⟩ := ih _ _ _ _ right_band hright hchild
    exact join hn hB hC p q

/-- Given an integer budget M, round down to a power of two and obtain
a symmetric placement strictly larger than one quarter of M squared. -/
theorem place_budget (A : Bag) (t : ℤ) (W a M : ℕ)
    (hA : ∀ x ∈ A, t ≤ x ∧ x < t + (W:ℤ))
    (hd : W ≤ 2^a * #A) (hm : 1 ≤ M)
    (hw : 2 ^ (16 + 2^29*(M-1)*(a+26)) ≤ W) :
    ∃ d : ℕ, ∃ B : Bag, ∃ v s : ℤ,
      B ⊆ A ∧ Certified d B v s ∧ 2^d ≤ M ∧ M < 2 * 2^d ∧ M^2 < 4 * #B := by
  have he := Nat.log2_self_le (show M ≠ 0 by omega)
  have hh : M < 2 * 2^M.log2 := by
    rw [← pow_succ']
    exact Nat.lt_log2_self
  have hn : 2 ^ treeWidth M.log2 a ≤ W := by
    apply le_trans _ hw
    apply Nat.pow_le_pow_right Nat.zero_lt_two
    unfold treeWidth
    gcongr
  obtain ⟨B,v,s,hB,hc⟩ := place A t W a M.log2 hA hd hn
  refine ⟨M.log2,B,v,s,hB,hc,he,hh,?_⟩
  rw [hc.size, show (4:ℕ)^M.log2 = (2^M.log2)^2 by
    rw [← pow_mul, Nat.mul_comm, pow_mul]; rfl]
  nlinarith only [hh, Nat.zero_le M]

end Midpoint
