---
type: Research Note
title: Symmetric square · The cost of finite precision
generated:
  by: openai/codex
  at: '2026-12-14T22:34:35.155Z'
superbee_updated_by: openai/codex
---
# What finite precision would cost in a simple symmetric square

14 December 2026 · [Spectral project](spectral.md) · [Finite precision](precision.md) · [Construction, pp. 5–6](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-symmetric-square-v1.pdf#page=5)

**Result.** Two independent draws from one circle law with absolutely continuous sum cannot be recovered to n bits with vanishing error, a bounded list and a bounded number of extra sum bits. This holds even along a subsequence. If the exact sum determines the unordered pair, even a fixed positive conditional success rate on almost all readings costs an unbounded amount in the sense below.

This is a necessary condition on a possible solution of [Ryzhikov’s final question, square case](https://arxiv.org/pdf/2406.08409#page=8). It leaves exact measurable recovery open. The argument is a written proof for review. Priority is unassessed.

## Protocol and two conclusions

Let X,Y be independent with common law σ on the circle, S=X+Y modulo one and S∼f λ for normalized length λ. The law σ has no atoms. Use half-open dyadic cells and denote their level-n partition by D(n). Given n, a reader of the binary expansion of S stops at a finite depth k almost surely. The stopping cells form a countable dyadic partition up to a null set for the law of S. On each leaf I it lists b(I) candidate level-n cells for X. The list depends only on I. Define

    eₙ = Pr(the list misses the cell of X)
    Cₙ = E[ b(I) · 2^max(k(I)−n,0) ].

One extra bit doubles this cost. Bounded mean extra depth alone does not imply bounded Cₙ. A list of b unordered pairs of cells supplies at most 2b candidates for X.

1. **Average error.** For any such σ, if eₙ → 0 then Cₙ → ∞.
2. **Conditional success.** Suppose in addition that the unordered pair is a measurable function of S almost surely. Fix 0 < a ≤ 1. If the probability of landing in a leaf with conditional success below a tends to zero, then Cₙ → ∞.

Both statements hold with n tending to infinity through any subsequence and for one fixed input law. Part 2 requires a per-reading guarantee outside an exceptional set of vanishing sampling probability. A fixed positive average success does not suffice for its proof.

## Direct finite-scale estimate

Write r=2^(−n). For K>0 let Hₙ be the union of level-n cells with σ-mass at most K√r and put τₙ=σ restricted to Hₙ. There are at most 1/(K√r) heavy cells. Sums of two heavy cells belong to a set of length at most 2/K². Independence gives

    (1−τₙ(𝕋))² ≤ sup { ∫_E f dλ | λ(E) ≤ 2/K² } → 0 as K → ∞,

uniformly in n. This step uses only absolute continuity.

Refine any leaf shallower than n to depth n and retain its list on every child. This preserves average error and cost. For each resulting leaf I let pᵢ=Pr(S∈I) and uᵢ be the probability of S∈I, both inputs in Hₙ and the list hitting X. For a fixed listed cell of X the condition S∈I places Y in at most two level-n cells. Indeed S lies in one level-n cell, and subtracting another level-n cell gives the two neighboring difference bins modulo one. Hence

    uᵢ ≤ min(pᵢ, 2K² b(I) r),
    ∑ᵢ uᵢ² / |I| ≤ 2K² ∑ᵢ b(I) 2^(k(I)−n) pᵢ = 2K² Cₙ.      (1)

Grouping leaves by any coarser grid D(j), j≤n, preserves the upper bound by Cauchy–Schwarz. Null gaps in the partition cause no problem since the lengths of grouped leaves sum to at most the parent length.

If σ(A)≤K√|A| for every dyadic cell A at level n, there is no trimming. For every union F of level-n cells this gives directly

    Pr(S∈F) ≤ eₙ + √(2K² Cₙ λ(F)).                         (2)

There is no limiting or compactness argument in (1) or (2). If all original leaves have depth at least n and conditional success at least a, then a Pr(S∈F) ≤ √(2K² Cₙ λ(F)) as well.

## The Fourier obstruction used below

If a probability ν has ν∗ν=g λ with g in L², then the exact conditional law κ_z of the first input given its sum z is atomless almost surely. To see this, write ν̂(t)=∫ exp(−2πitx) dν(x). Fourier coefficients of g are ν̂(t)². Modulating the first input and applying Parseval gives

    ∫ g(z)² |κ̂_z(m)|² dλ(z) = ∑_t |ν̂(t+m)|² |ν̂(t)|² → 0  as |m| → ∞.

Indeed |ν̂|² lies in ℓ², and correlations of its translates tend to zero by finite-support approximation. Average over −M≤m≤M. On each fiber the averaged squared coefficient converges to the κ_z⊗κ_z mass of the diagonal by the bounded normalized exponential sum. Dominated convergence against g² dλ proves the assertion.

Consequently the expected largest level-n cell probability given the exact sum tends to zero for ν. Atomless probabilities on a compact circle assign uniformly vanishing mass to intervals of vanishing length. Under this law any sequence of lists measurable in S with bounded expected length has success tending to zero. Truncate length at B, bound success by B times that expected maximum plus E[b]/B, then let n and finally B increase.

## Proof of the two conclusions

Assume along a subsequence that Cₙ≤C. Use the fixed reference measure M=σ⊗σ. Let wₙ(x,y) be half the sum of the two indicators that x and y, respectively, lie in listed cells at x+y. This symmetric function takes values in [0,1]. By exchangeability, its integrals over sum events are the corresponding success masses for X. Set vₙ=wₙ 1_{Hₙ×Hₙ}. Thus (1) controls the sum projection of vₙ M on each grid through n.

For fixed K take a diagonal subsequence on which the integrals of 1_{Hₙ} against σ on every fixed dyadic cell converge, and those of wₙ,vₙ against M on every fixed dyadic rectangle converge. The limits have densities h,w,v in [0,1] against their respective reference measures. Indeed the limiting functionals on dyadic step functions are bounded by the L¹ norm, so extend to all L¹ tests by density. The same approximation gives convergence against every fixed measurable indicator. On rectangles the limit of 1_{Hₙ×Hₙ} is h(x)h(y) by factorization, hence this also holds for every fixed test. In particular

    0 ≤ w−v ≤ 1−h(x)h(y)    M-almost everywhere.              (3)

The sum projection of v M has an L² density. Its mass U(J) on each fixed dyadic cell J is the limit of the corresponding trimmed success masses. By (1), ∑_{J∈D(j)} U(J)²/|J| ≤ 2K² C at every j. The projected measure is dominated by f λ, so dyadic differentiation and Fatou give the L² bound.

**Part 1.** Choose K large enough that ∫h dσ>1/2. If eₙ→0 then ∫(1−wₙ)dM→0. The same bound on lost mass after trimming gives v=h(x)h(y). Choose c>0 so A={h≥c} has positive σ-mass. For ν=σ restricted to A and normalized, ν⊗ν is dominated by v M divided by c²σ(A)². Thus ν∗ν has an L² density. Under ν⊗ν the error is at most eₙ/σ(A)² and the mean list length at most C/σ(A)². The Fourier obstruction says success must go to zero, a contradiction.

**Part 2.** Work first with the original leaves. If their bad probability tends to zero, then for each fixed depth j, eventually every positive-probability leaf has depth at least j. Otherwise one of finitely many shallower leaves I of positive probability repeats infinitely often. Its list length is bounded by C/Pr(S∈I). Conditional on this event X remains atomless, so its conditional success tends to zero, contradicting vanishing bad probability.

Thus on any fixed dyadic J the original successful mass has lower limit at least a Pr(S∈J). Passing to w yields E[w | S]≥a. The function w is symmetric M-almost everywhere by construction. A symmetric version depends only on the sorted pair, which by hypothesis is measurable in S. Hence w≥a M-almost everywhere. Choose K so ∫h dσ>1−a/4. Now A={h≥1−a/4} has positive mass and (3) gives v≥a/2 on A×A. Again ν=σ restricted to A and normalized has L² self-convolution. Exact unordered recovery passes to ν⊗ν by absolute continuity, forcing at most two first inputs conditionally almost surely. This contradicts the Fourier obstruction.

## The cost at the construction’s large radices

Use the [two-color construction](square-construction.md) with Dⱼ=∏_{i≤j}qᵢ², Pⱼ=2∏_{i≤j}mᵢ and Pⱼ² comparable to Dⱼ. Here Dⱼ is a radix product, distinct from the dyadic partition D(n). The construction has a uniform square-root mass bound. Take nⱼ=⌈log₂ Dⱼ⌉. Two paths sharing their prefix through j−1, including the color, have probability 1/Pⱼ₋₁. Their new digits have the same coefficient, so these sums lie in at most 2Pⱼ₋₁mⱼ arcs of length 4/Dⱼ. Enlarging each arc to a union of level-nⱼ cells adds at most 2/Dⱼ to its length. The resulting union Fⱼ has length O(1/(Pⱼ₋₁mⱼ)). By (2),

    C_{nⱼ} ≳ Pⱼ₋₁ mⱼ · max(1/Pⱼ₋₁ − e_{nⱼ}, 0)².

In particular e_{nⱼ}≤1/(2Pⱼ₋₁) forces C_{nⱼ} ≳ mⱼ/Pⱼ₋₁, at least 2^((1/2−o(1)) nⱼ) by the growth qⱼ>(Pⱼ₋₁+1)^j. This rate uses that specific error threshold. For slower decay Part 1 still applies without a rate.

One step in the construction’s variable radix may consume arbitrarily many binary digits. The local carry decoder also assumes known earlier labels and interior symbols. Neither its lookahead nor the exact-sum high-probability guarantee for a different law at each tolerance gives the bounded-cost recovery excluded here.

**Sharpness for a fixed law.** Even this same two-color law permits any fixed success target below one along nⱼ with zero extra bits and a bounded list depending on the target. Indeed, suppose the support of σ meets at most L·2^(n/2) cells along a subsequence. Each ordered pair of occupied level-n cells can contribute to at most two level-n sum cells. The count of contributing pairs per sum cell has mean at most 2L² under λ. For a cap B, the sum cells with count above B therefore have total length at most 2L²/B. By absolute continuity their combined sampling probability is below any fixed ε>0 for B=B(ε) sufficiently large, uniformly along the subsequence. On those cells list nothing, elsewhere list all first coordinates of contributing pairs. The hypothesis holds along nⱼ since Pⱼ prefixes each lie in an arc of length at most 2/Dⱼ meeting at most six dyadic cells. Thus in Part 1 it is essential to ask for error tending to zero with a common cost bound.

## Control and formalization boundary

The identical-law condition matters. Independent fair base-four digits from {0,1} and {0,2}, respectively, produce a uniform sum and determine each input digit with no carry. At even binary depths one candidate suffices. This is the complementary Cantor example in [Gabardo–Lai, p. 2](https://arxiv.org/pdf/1311.2209#page=2) and related to [Ryzhikov’s tensor factorization](https://arxiv.org/pdf/2406.08409#page=6). The eight-digit enumeration gives 65,536 different sums of 65,536 ordered pairs versus 6,561 sums using {0,1} on both sides.

A small independent formalization could check the two-bin subtraction and finite weighted inequality (1). The diagonal limit, disintegration and Fourier argument remain analytic dependencies. A verified carry identity alone certifies none of these.

## Integration addendum

Page 6 of the [spectral proof](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-spectral-decoder-v1.pdf#page=6) shortens the proof of Part 1 by spreading successful mass uniformly over each leaf and passing to a weak limit of the light input restrictions. The [finite controls](https://github.com/mikec-ai/fingerboard-game/blob/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/spectrum/tests/controls.py) include the base-four comparison.
