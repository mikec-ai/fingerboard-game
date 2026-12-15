import CoverEntropy
import CoverUpper

/-!
One finite local codebook, with its actual integer list size, exact
additive costs and a uniform information penalty. All logarithms are
natural. This theorem leaves the choice of an integer joint table, the
union over different inputs' compositions and the machine compilers to
their respective arguments.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype Real
open scoped Classical
noncomputable section
variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

/-- Natural-log overhead for the exact ceiling, including small M. -/
def listOverhead (I A B : Type) [Fintype I] [Fintype A] [Fintype B] (k : ℕ) :=
  (3 + card A + card B + card A * card B : ℝ) * (1 + log (card I + 1 : ℝ)) +
  log (2 + (card I : ℝ) * k * log 2)

theorem lengthBound_pos (x : I → A) (y : I → B) (k : ℕ) :
    0 < lengthBound x y k := by
  have hl : 0 < log 2 := log_pos (by norm_num)
  exact Nat.ceil_pos.mpr (div_pos (by positivity) (chance_pos x y))

theorem lengthBound_le (x : I → A) (y : I → B) (k : ℕ) (hp : 0 < card I) :
    log (lengthBound x y k) ≤ card I * information x y + listOverhead I A B k := by
  have hl : 0 < log 2 := log_pos (by norm_num)
  have hc := chance_pos x y
  have h₀ : 0 < (lengthBound x y k : ℝ) := Nat.cast_pos.mpr (lengthBound_pos x y k)
  have hm := Nat.ceil_lt_add_one
    (show 0 ≤ (1 + (card I : ℝ) * k * log 2) / chance x y by positivity)
  have hs : (lengthBound x y k : ℝ) ≤ (2 + (card I : ℝ) * k * log 2) / chance x y := by
    apply hm.le.trans
    rw [le_div_iff₀ hc,add_mul,div_mul_cancel₀ _ hc.ne']
    linarith [chance_le x y]
  apply (log_le_log h₀ hs).trans
  rw [log_div (by positivity) hc.ne']
  unfold listOverhead
  linarith [(abs_le.mp (chance_error x y hp)).2]

/-- The selected codeword works for *every* additive pair cost at once.
In particular the Hamming budget and the support budget are simultaneous. -/
theorem local_codebook (x : I → A) (y : I → B) (k : ℕ) (hk : card A ≤ 2^k)
    (hp : 0 < card I) :
    ∃ C : Finset (Words y), C.Nonempty ∧
      log C.card ≤ card I * information x y + listOverhead I A B k ∧
      ∀ u : Words x, ∃ v ∈ C, hit x y u v ∧
        ∀ cost : A → B → ℝ, (∑ i, cost (u.val i) (v.val i)) = ∑ i, cost (x i) (y i) := by
  obtain ⟨l,hl⟩ := cover_binary_blocks x y k hk
  let C := Finset.univ.image l
  have hpos : C.Nonempty := by
    let j : Fin (lengthBound x y k) := ⟨0,lengthBound_pos x y k⟩
    exact ⟨l j, Finset.mem_image_of_mem l (Finset.mem_univ j)⟩
  have hsize : C.card ≤ lengthBound x y k := by
    simpa only [Finset.card_univ, card_fin] using
      (Finset.card_image_le (f := l) (s := Finset.univ))
  refine ⟨C,hpos,?_,fun u => ?_⟩
  · exact (log_le_log (Nat.cast_pos.mpr (Finset.card_pos.mpr hpos))
        (Nat.cast_le.mpr hsize)).trans (lengthBound_le x y k hp)
  · obtain ⟨j,hj⟩ := hl u
    exact ⟨l j, Finset.mem_image_of_mem l (Finset.mem_univ j),hj,hit_additive hj⟩

end
end Crease.Entropy.Breadth.Cover
