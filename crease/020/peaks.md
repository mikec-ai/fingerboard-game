---
type: Research Note
title: Study 020 · Guarded peaks for contiguous blocks
generated:
  by: openai/codex
  at: '2026-12-14T19:13:40.232Z'
superbee_updated_by: openai/codex
---
# Turning a fan into contiguous blocks

14 December 2026 · [Study 020](../study-020.md) · [Source argument](../signals/next/source-rate.md) · [Prior geometry](../019/geometry.md) · [Roll](roll.md)

## Construction

**Verified locally in Lean 4.19.0.** The hypothesis survives. The symmetric chooser from 019 can select both first arms even for contiguous blocks. We introduce a residue offset only in the second group of radii. This reuses the existing density selector, local extraction, fan and separation bounds. It avoids the need to formalize the hand proof's alternative one-sided sampling argument.

Use a lane of stride 6A, A ≥ 3k. Its first block begins at a+1. After the first radii and binary steps, a center labelled v lies at a−2k+Av with v divisible by 3. For each fan base y and pivot b, use the positive radius |6A(y−b)+2k|. One peak is now at a+A(v+6(y−b)), and the other is at a+A(v−6(y−b))−4k. At the pivot the displacement is positive even for a decreasing fan. On a decreasing fan it is negative at every other base. Taking midpoints is safe because all those displacements are even.

For a previous radius R and a next radius S, the condition 2R+k < S suffices. The old clean depth bound at R is at most 3R/2, so the new midpoint (R+S)/2 misses all old disturbances. The next depth bound is R+S ≤ 3S/2. The result gives every preimage and the orientations for depths 1 through k. A roll writes the requested block on the right arm of each selected peak. Every other write fits within the closed interval [a+3Ar−5k,a+3Ar] for some integer r. This includes the setup turns, reflected arms, two row parities and the pivot sign change. The complete material support fits within [a−5k,a+6A(N−1)+k].

| Files in crease/entropy | Checked statement |
|---|---|
| BlockSpec, BlockPrepare | Physical output and input contracts for a carried block phase |
| BlockBand | Generic midpoint descent on any incoming band of sufficient width |
| BlockSetup | Scaled first radii, binary shifts, clearances, exterior bounds |
| BlockFan, BlockArm | Both fan orientations, exact labels, reflected offsets and midpoint spill |
| BlockLane, RollCompile | Dense and sparse lanes with physical turns and the precise k extra cost |
| BlockCorrection, BlockStep20, Slice20 | Same selected batch feeding the solver, price recurrence and recoloring down to singleton cleanup |
| BlockExample | Concrete decreasing fan and a wrong-offset control |

**Adversarial example.** For k=2, A=6, a=11, pivot 5, fan [4,5], shift 3 and unscaled first radius 18, the lane proof writes any two-bit pattern to eight blocks in seven turns. At the concrete setup axes 241,133,79,61,47 followed by the 46,45 roll, sites 48,49 and 84,85 both receive true,false. Replacing the final radius 36−4 by 36+4 and updating its midpoint and roll leaves the pivot correct but sites 48 and 49 blank. These are local tests below the asymptotic thresholds.

## Pricing audit

In Weight20 the exact binomial inequality is

    binom(a+m,m)^(2^ℓ) ≤ 2^(m(ℓ+1)·2^ℓ + a+m).

It follows by applying the positive integer weight 2·2^ℓ to the complementary class and bounding its growth over 2^ℓ trials. At fixed W the gate parameters are chosen before n. The sparse reserve uses m capped at floor(N/J). Multiplying the nominal charge by 2^(W−ℓ) exactly aligns denominators. Two masks per block type charge the ℓ+1 weight at most once per retained row. The two Kraft terms add at most 2N. No per-type rounding term gets hidden in the leading coefficient.

Independent integer arithmetic passed 29,889 triples for 0 ≤ m ≤ N ≤ 80 and 0 ≤ ℓ ≤ 8. Removing the +1 fails even on a minority at N=33, m=11, ℓ=1. Here binom(33,11)² = 37,456,461,988,358,400 > 2⁵⁵.

```python
from math import comb
first = None
count = 0
for n in range(81):
    for m in range(n+1):
        for length in range(9):
            d = 1 << length
            size = comb(n,m)**d
            assert size <= 1 << (m*(length+1)*d+n)
            if first is None and 2*m <= n and size > 1 << (m*length*d+n):
                first = (n, m, length, size, m*length*d+n)
            count += 1
print(count, first)
```

## Independent restatement

I derived a physical lane theorem using the generic pricing lemmas. Given only k positive, precision e ≥ 2, and a distinct complete list with Kraft lengths bounded by W, all sufficiently long strips admit a legal productive program writing a nonempty lane interior from any starting ink, for every target. The margin fraction is at most 1/L² with L = floor(log₂ n). With code costs summed over N blocks and d block labels,

    e L² · turns ≤ L(e+5)(sum ℓ + 3N) + 2d e k N.

This explicitly excludes vacuity of the protected region and cancels the dyadic denominator. There is no schedule, writer, geometry or price hypothesis in the conclusion. This audit uses the existing theorem proofs and independently rephrases the statement. It does not certify the remaining lanes, an entropy limit or a physical layer-order model.

Run the [standard verifier](architecture.md), then save the following as AuditPeak.lean outside the source tree. Use LEAN_PATH pointing to the verifier's output directory and Lean 4.19.0. Every displayed result should report only propext, Classical.choice and Quot.sound.

```lean
import BlockStep20
import ClassOffer20
open Crease.Entropy Crease.Credits Crease.Reset

theorem audit (k e W : Nat) (pos : 1 ≤ k) (rate : 2 ≤ e)
    (ls : List (Fin k → Bool)) (ℓ : (Fin k → Bool) → Nat)
    (nd : ls.Nodup) (all : ∀ b, b ∈ ls) (width : ∀ b, ℓ b ≤ W)
    (kraft : (ls.map fun b => 2^(W-ℓ b)).sum ≤ 2^W) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n →
      let L := n.log2
      let A := k*L^2
      let N := n/(6*A)-1
      ∃ m : Nat, (m+1)*L^2 ≤ N ∧ 2*m < N ∧
        ∀ t : Int → Bool, ∃ p : Program,
        (∀ ts ∈ p, ∀ z, (phase ts).ink z ≠ none → 1 ≤ z ∧ z ≤ (n:Int)) ∧
        (∀ ts ∈ p, ∀ pre u post, ts = pre ++ u::post → ∃ x, crosses (phase pre) u x) ∧
        (∀ i : Nat, m ≤ i → i+m < N → ∀ j : Fin k, ∀ init : Memory,
           let z : Int := 6*k+6*A*i+j.val+1
           play p init z = some (t z)) ∧
        e*L^2*cost p ≤ L*(e+5)*(((List.range N).map (fun i : Nat =>
          ℓ (fun j => t (6*k+6*A*i+j.val+1)))).sum + 3*N) + 2*ls.length*(e*k*N) := by
  obtain ⟨n₀,main⟩ := eventually_scale e W k rate pos
  refine ⟨n₀,?_⟩
  intro n h L A N
  obtain ⟨s,J,B,D,C,u,T,P,g,ss,ex,w,hn,edge⟩ := main n h
  change 2 ≤ L at w
  change 0 < N at hn
  change (margin N C+1)*L^2 ≤ N at edge
  have ss' : BatchScale e W k L N C :=
    ⟨⟨s,J,B,D,u,T,P,g,ss,ex⟩,w,hn,edge⟩
  have sq : 4 ≤ L^2 := Nat.pow_le_pow_left w 2
  have hw := Nat.le_trans (Nat.mul_le_mul_left (margin N C+1) sq) edge
  refine ⟨margin N C,edge,by omega,?_⟩
  intro t
  have pitch : 4*k ≤ A := Nat.le_trans (Nat.le_of_eq (Nat.mul_comm _ _))
    (Nat.mul_le_mul_left k sq)
  let a : Int := 6*k
  have room : Room n a A k N := by
    refine ⟨by unfold a;omega,by omega,?_⟩
    have h' : 6*A*(N+1) ≤ n := by
      apply Nat.le_trans _ (Nat.mul_div_le n (6*A))
      exact Nat.mul_le_mul_left _ (by unfold N A at *;omega)
    have hh : 6*(A:Int)*(N+1) ≤ n := by
      simpa [Int.natCast_mul] using Int.ofNat_le.mpr h'
    rw [Int.mul_add, Int.mul_one] at hh
    unfold a
    rw [Int.mul_sub, Int.mul_one]
    omega
  let y : Nat → Word k := fun i j => t (6*k+6*A*i+j.val+1)
  have read : Reads a A k N t y := by
    intro i _ j lo hj
    unfold y a
    congr 1
    simp only
    omega
  obtain ⟨p,⟨ok,live,write⟩,fee⟩ :=
    offer_lane (code:=⟨nd,all,width,kraft⟩) read (slice ss' pos room)
  refine ⟨p,ok,live,?_,?_⟩
  · intro i l r j init z
    apply write
    · rintro ⟨d,low,up⟩
      have xpos := room.pitch
      have t := j.isLt
      by_cases past : d ≤ (i:Int)+i
      · have h := Int.mul_le_mul_of_nonneg_left past (show 0 ≤ 3*(A:Int) by omega)
        rw [Int.mul_add,Int.mul_assoc,Int.mul_assoc] at h
        rw [Int.mul_assoc] at up
        unfold z a at *
        rw [Int.mul_assoc] at up
        omega
      · have h := Int.mul_le_mul_of_nonneg_left (show (i:Int)+i+1 ≤ d by omega)
          (show 0 ≤ 3*(A:Int) by omega)
        simp only [Int.mul_add,Int.mul_one,Int.mul_assoc] at h low
        unfold z a at *
        simp only [Int.mul_assoc] at low
        omega
    · left
      exact ⟨i,⟨l,r⟩,j.val+1,by omega,by omega,by unfold z a;omega⟩
  · unfold laneFee total at fee
    apply Nat.le_of_mul_le_mul_right _ (Nat.two_pow_pos W)
    rw [Nat.add_mul]
    apply Nat.le_trans (Nat.le_of_eq _) (Nat.le_trans fee (Nat.le_of_eq _))
    · ac_rfl
    · unfold y
      congr 1 <;> ac_rfl

#print axioms audit
#print axioms Crease.Entropy.Block.colored
#print axioms Crease.Entropy.Block.sparse
#print axioms Crease.Entropy.maker
#print axioms Crease.Entropy.slice
#print axioms Crease.Entropy.classes
#print axioms Crease.Entropy.weighted_wide
```

## Full-strip check

The completed deterministic upper proof also implies the following restatement directly over the physical model. The numerator on the right evaluates n sliding windows, so the last windows can inspect a continuation beyond the prefix. The program creates no creases in that continuation. I checked this separately with the same standard axioms. This certificate addresses the whole strip. The first audit above isolates what the lane pricing layer itself supplies.

```lean
import Upper20
open Crease.Entropy Crease.Credits Crease.Reset

theorem physical (k e W : Nat) (pos : 1 ≤ k) (rate : 2 ≤ e)
    (ls : List (Fin k → Bool)) (ℓ : (Fin k → Bool) → Nat)
    (nd : ls.Nodup) (all : ∀ b, b ∈ ls) (width : ∀ b, ℓ b ≤ W)
    (kraft : (ls.map fun b => 2^(W-ℓ b)).sum ≤ 2^W) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n → ∀ x : Nat → Bool, ∃ p : Program,
      (∀ ts ∈ p, ∀ z, (phase ts).ink z ≠ none → 1 ≤ z ∧ z ≤ (n:Int)) ∧
      (∀ ts ∈ p, ∀ pre u post, ts = pre ++ u::post → ∃ z, crosses (phase pre) u z) ∧
      (∀ i : Nat, i < n → play p (fun _ => none) (i+1) = some (x i)) ∧
      e*n.log2*k*cost p ≤ (e+5)*
        (((List.range n).map (fun i : Nat => ℓ (fun j => x (i+j.val)))).sum+4*n) := by
  obtain ⟨n₀,proof⟩ := sliding pos rate (code:=⟨nd,all,width,kraft⟩)
  refine ⟨n₀,?_⟩
  intro n hn x
  obtain ⟨p,ok,live,fee,marks⟩ := turns_attained n (pref n x)
  refine ⟨p,ok,live,?_,by rw [fee];exact proof n hn x⟩
  intro i hi
  have e := congrArg (fun l => l[i]?) marks
  simpa [sites,List.getElem?_eq_getElem,hi,pref] using e

#print axioms physical
```
