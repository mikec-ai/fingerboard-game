---
type: Research Note
title: Aperiodic targets · Fibonacci and Thue–Morse on one stride
generated:
  by: openai/codex
  at: '2026-12-14T14:57:23.375Z'
superbee_updated_by: openai/codex
---
# Fibonacci and Thue–Morse separate under the same folding strategy

[Signals](../signals.md) · [Periodic compiler](../study-016.md) · [Uniform proofs and affine lifting](../study-015.md) · [Exploration protocol](../exploration.md)

**Owner** · Cross-domain explorer. **Question** · Can a single stride split a long nonrepeating binary word into few constant pieces that an existing folding compiler can handle? **Finding** · For Fibonacci the minimum number is Θ(√n). For Thue–Morse every stride needs at least n/5 pieces. The bounds concern this decomposition. Only the resulting upper bounds transfer to unrestricted folding.

## What a spectrum can price

Follow each residue modulo q in order through the n sites. Cut whenever the sign changes. With signs ±1, let C(q) be their aperiodic autocorrelation at distance q, including C(n)=0. Start one piece per residue, then one more at every disagreement. For 1 ≤ q ≤ n this gives exactly

    R(q) = q + (n − q − C(q))/2 = (n + q − C(q))/2.

This is the minimum count of monochromatic arithmetic progressions at that stride, even allowing overlaps, since a constant progression cannot cross a change. The complete list of counts is determined by the spectrum. The nine-mark pair in the signals experiment therefore ties at every stride despite its five- versus six-turn optima. The positions of the cuts and the exact folding cost are distinct objectives.

[Joshi and Rust, definitions 2.2–2.5 and §4](https://arxiv.org/html/2501.05830v2) study the longest monochromatic progression and its first occurrence. Their Fibonacci rotation argument motivates the following coverage analysis. A single long progression does not guarantee cheap coverage.

## Turning a rotation into a folding program

Use the infinite-line integer model with complete free resets and no exterior marks. Encode a rotation by xᵢ = 1 if {β + iα} is in one half-open circular interval, and −1 otherwise. This includes the Fibonacci word M → MV, V → M, with V at position j ≥ 1 iff floor((j+1)α) − floor(jα) = 1 for α = (3−√5)/2. The test constructs both descriptions independently.

Set Q = floor(√n). Among Q+1 multiples of α starting with zero on the unit circle two adjacent points have circular gap at most 1/(Q+1), counting a tie as zero. Their index difference in absolute value gives 1 ≤ q ≤ Q with δ = distance(qα, integers) ≤ 1/(Q+1). Each residue strand moves by a consistent signed step of size δ. Unwrap the circle. A strand of length m crosses each endpoint at most 1+(m−1)δ times, assigning an exact endpoint to only one step according to the half-open convention. Summing gives

    R(q) ≤ 3q + 2(n−q)δ ≤ 5Q + 2.

Compile each piece of length m beginning at material mark b as a uniform m-site program. Replace each world hinge h by b+q(h−1), preserving moving side and sense. On that lattice the dynamics are a rescaled copy, including the two exterior guards. Every off-lattice point remains off the lattice at integer material sites, since reflection preserves a nonzero residue up to sign. It cannot bend or become a contacting tip. Reopen completely between pieces. Their disjoint writes finish the full word.

Applying Study 014 Grid with contact, or Study 015 Chunks without it, gives respectively **O(√n log² n)** and **O(√n log² n (1+log* log n))** paid turns for any such rotation. These hand bounds use the earlier all-length constructions. The finite experiment instead uses Packet. No fixed-period hypothesis is used in the decomposition.

## Why even changing the stride cannot beat √n pieces for Fibonacci

Write L = 1−α < 2/3. Any single constant progression must stay in a circular interval of length at most L. For any positive stride d, distance(dα, integers) ≥ 1/(3d). Indeed, if p is the nearest integer, (dα−p)(d(3−α)−p) is a nonzero integer and the second factor has absolute value at most √5 d + 1/2 < 3d.

For δ < α an orbit stepping by ±δ inside that interval cannot jump across its complement, so an m-term progression satisfies (m−1)δ ≤ L. For δ ≥ α, take every other term. The new step is 1−2δ ≤ 1−2α < α and at least 1/(6d). Thus in either case m ≤ 2+8d. Span gives m ≤ 1+n/d, hence m ≤ 2+√(8n). Covering n marks needs at least n/(2+√(8n)) pieces even when each piece can use its own stride. This says nothing about plans with mixed signs or temporary errors.

## Why Thue–Morse breaks the same approach

Let tᵢ be binary digit-sum parity, starting at i = 0. For odd stride 2a+1, compare the pair (t₂ⱼ,t₂ⱼ₊₁) with its shift. The first pair is complementary. The shifted pair is (1−tⱼ₊ₐ,tⱼ₊ₐ₊₁), which is constant whenever j+a is even. Hence each aligned block of four comparisons contains a disagreement.

For arbitrary q = g(2a+1) with g a power of two, stripping the shared low bits repeats each comparison g times. There are at least g floor((n−q)/(4g)) mismatches. Consequently R(q) ≥ q and R(q) ≥ q + (n−q)/4 − g ≥ (n−q)/4. Their maximum is at least n/5. A new approach would have to permit more flexibility than one stride with independent uniform pieces.

## Finite challenge

Run `python3 -B crease/signals/aperiodic.py` with Python 3.10+ and Node 24+ from the signals branch. The script checks every binary word through nine letters against explicit splitting and direct autocorrelation. It searches all q for each listed target, breaking ties by smaller q, and tests the winning stride, q=1 and the near-rotation stride. Duplicate choices run once. The independent ordered-stack checker accepted all 710 strict programs over 72 lengths, checking the final word and zero contacts.

| Prefix of length 65,536 | Minimum-count stride | Pieces | Packet turns | Packet turns at stride 1 |
| --- | ---: | ---: | ---: | ---: |
| Uniform | 1 | 1 | 896 | 896 |
| MMVV | 4 | 4 | 2,628 | 65,536 |
| Fibonacci | 233 | 483 | 31,842 | 65,536 |
| Thue–Morse | 3 | 21,847 | 61,440 | 65,536 |

The direct rotation choice can lose. At n = 16,384 it uses q = 89 and costs 9,951 versus 9,894 at q = 144. Applying the same rotation stride 233 to the uniform 65,536-mark control increases cost from 896 to 25,227. The table reports one restricted compiler, with no optimal-turn or runtime claim. Scanning every stride uses big-integer shifts and population counts. It is only a finite baseline.

**Next test** · For Thue–Morse, allow short signed motifs across strands or different strides per piece. Count actual paid turns including repairs before calling a smaller description an improvement. The single-stride obstruction does not extend to those methods.
