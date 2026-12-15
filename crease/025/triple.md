---
type: Research Note
title: 'Study 025 · A quinary code beats every binary box for (1,2,5)'
generated:
  by: openai/codex
  at: '2026-12-15T00:36:20.455Z'
superbee_updated_by: openai/codex
---
# A quinary code beats every binary box for (1,2,5)

[Study 025](../study-025.md) · [Receiver definition](precision.md) · [Exploration](../exploration.md)

**15 December 2026 · Written argument and finite certificate.** For the maximum r(N) of |A| with A⊂{1,…,N} and x+2y+5z injective on A³, put α=log(10)/log(1250). Every coordinate uses the same alphabet. Tuples are ordered and repetitions are legal. We obtain

    log 2 / log 9 = 0.3154648767… < α = 0.3229025046… ≤ δ₀ ≤ 1/3.

Integer outputs give δexact=δ₀. The upper bound follows by counting at most 8(N−1)+1 outputs. The lower bound improves the pilot and does not imply optimality or priority. The [general transfer](../study-025.md) addresses the Fourier side separately.

## Why changing binary place values fails

A proper binary box is a set of 2ⁿ distinct integers of form c+Σ εᵢtᵢ with εᵢ independently in {0,1}. Take tᵢ positive by reflection if necessary. The readout digits on this box are S={0,1,2,3,5,6,7,8}, one per ordered triple of bits. If the code works, then Σ sᵢtᵢ is injective on Sⁿ. Yet S−S contains every integer from −8 through 8. An equality on **nine** digits {0,…,8} would therefore give an equality on S by realizing each coordinate difference separately. Consequently 9ⁿ ≤ 8 diam(A)+1 even if the place values are completely irregular. Base nine attains equality. In an abelian group the same argument gives 9ⁿ ≤ |G|. The proof requires a full binary box. Deleting points can change it.

## Two ways of reading the same letter

Take D⊂F₅³ consisting of 000 and the cyclic rotations of 001, 112, 122. The 100 values a+2b are distinct for ordered pairs in D², by explicit enumeration. Choose n≥1. Encode a word of n such letters both in F₅^(3n) and by its index from 0 to 10ⁿ−1 modulo Q=10ⁿ+1. In the quinary coordinates a received sum x+2y+5z removes z and reveals x,y. In the last coordinate subtract their known contributions. The coefficient 5 is invertible modulo Q, revealing z. Any index modulus ≥10ⁿ and coprime to 5 works.

To transfer this finite group to the integers take d independent levels of such words. Each coordinate becomes one integer, using radix 5 or Q as appropriate and placing level 0 least significantly. Componentwise equality of two received sums implies identical words. Indeed, at the least differing level cancel the matching earlier terms in every coordinate, divide by the relevant radix raised to that level and reduce in the corresponding group. The preceding decoding then forces agreement at this level too.

Each quinary coordinate is at most (5ᵈ−1)/2 since our digit values are at most two. Its weighted sum is at most 4(5ᵈ−1). Pack those 3n low coordinates in base B=4·5ᵈ−3 and place the index coordinate above them. The low-coordinate sums produce no carries between packed coordinates, so one integer equality of received sums implies componentwise equality. Translate the input labels by one. This gives 10^(nd) distinct inputs in [1,W], with W=B^(3n)Qᵈ.

For fixed n and large d the exponent approaches n log(10)/(3n log(5)+log(Q)). Taking n large gives α. Even n=1 beats the binary exponent eventually. The first d at which this particular width bound crosses it for n=1 is 58 by log evaluation.

For all sufficiently large N, write L=log N, n=⌈log₁₀ L⌉ and d=⌊(L−3n log 4−1)/(n log 1250)⌋. Then log W ≤ nd log 1250 + 3n log 4 + d·10^(−n) ≤ L. Thus r(N) ≥ cN^α/(log N)^(1+3 log 4/log 1250) for some c>0. This statement needs no existence assumption on the limit.

## Why this local alphabet cannot hold eleven letters

For any nonzero functional on F₅ᵐ let vᵢ count the points in the five parallel sections. For a code with x+2y injective, the number of distinct outputs in section s is Σᵢvᵢv_{s−2i}, at most 5^(m−1). In dimension two, packing allows five points. Testing the 6⁵ profiles with entries 0 through 5 leaves only (1,1,1,1,1) when the size is five. A functional identifying any two points contradicts it. Thus every affine plane in the three-dimensional code contains at most four points.

Suppose there were eleven points, taking a subset if needed. The six planes through a line joining two chosen points cover the other nine points, so at least one plane contains four or more. Project along this plane. Of the 5⁵ profiles with entries 0 through 4, only 25 satisfy the size-eleven sum and the capacities, and every one has maximum at most three. Contradiction. This bounded computation settles only the local quinary problem in three dimensions.

## Controls and the next test

Run these in the research checkout with standard Python 3.

    python crease/receiver/triple.py
    python crease/receiver/triple_orbits.py

* For (n,d)=(1,1),(1,2),(2,1) the sets of ordinary integer readings had sizes 1,000 and twice 1,000,000. The second geometry review checked the original unsymmetrical ten-letter seed with moduli 11 and 16 at depth two. The search script and code use the simpler symmetric one.
* With Q=10 rather than 11 and n=1, depth one still passes. At depth two the script's cyclic ordering gives only 915,300 readings, and the original ordering gives 990,800. Concretely, the digit vectors D₇−D₅=D₁ and the index difference is 2. Multiplying that difference by 5 produces (5D₁,10), precisely the contribution of index 1 in the next position. Untranslated integer labels give 5·6398316=9126735+5·4572969. The previous unresolved digit of z can carry into the next level. A single-level integer test would have missed this defect.
* Exhaustive search of rotation-invariant subsets of F₅³ and F₅⁴ gave local maxima 10 and 20 in 2,168 and 258,179 nodes respectively. Add whole rotation orbits and prune an extension if its output count falls short of the number of ordered pairs. Equality after appending a second orbit requires checking both cross terms. The search also prunes when adding every remaining orbit cannot improve the incumbent. Neither result bounds unrestricted dimension four. A code of size 22 in dimension four or 47 in dimension five would improve α. A scratch five-dimensional search stopped at 75 seconds after finding 42, which is below the improvement threshold of 47. The checked witness is the union of the cyclic rotations of 00000 22222 00001 00011 00104 04314 11222 12222 12322 13234. All 42²=1,764 pair outputs are distinct. No claim about the five-dimensional maximum. The exponential target is 5^(m/2−o(m)).

## Sources and limitations

[Nathanson, Sidon sets for linear forms, §7(3)](https://arxiv.org/pdf/2101.01034#page=15) asks for the finite extremum in this precise ordered convention. [Nathanson’s Bose–Chowla construction, Thm. 3](https://arxiv.org/pdf/2104.12711#page=8) uses potentially different component sets and allows multiplicity. [Hametner and Solymosi, §2 Lemma 2](https://arxiv.org/pdf/2609.13972#page=4) use two successive radix expansions to lift primitive equations from powers of one cyclic group. We adapt that argument to coordinates of different orders and check the equalities directly. No appeal to an identical coefficient partition in each separate modulus is valid here, since 5 vanishes in one channel. These comparisons do not establish that the same numerical lower bound is absent from prior work. The general construction is a hand proof. The checks are exact finite computations.
