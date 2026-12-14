---
type: Research Note
title: How many shared choices do two groups need?
generated:
  by: openai/codex
  at: '2026-12-14T19:00:18.954Z'
superbee_updated_by: openai/codex
---
# How many shared choices do two groups need?

[Campaign](../synthesis.md) · 14 December 2026 · [Pinned source](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/modes.md)

[Error masks and guards](guards.md) · [Computation](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/modes.py) · [Simonyi's graph entropy survey](https://www.renyi.hu/~simonyi/grams.pdf)

**Hand result for review.** Alternate two teams along a path of n sites. An error mask is a binary word with no adjacent ones. Each team chooses its own errors freely within a shared mode. Every combination must be safe. Two distinct questions now have different answers.

1. Allow **every** legal mask. The number of bits to name a mode, per site, tends to log₂ λ ≈ 0.405685, where λ³=λ+1, λ>1.
2. Keep the **full exponential growth** of legal masks. The infimal rate ρ is the limit of finite graph entropies divided by block size. We prove explicit two-sided bounds converging with gap O(1/k). A 24-site computation estimates the bracket as **0.27606 to 0.30561** bits per site. An elementary construction alone proves ρ≤0.352602, strictly separating the two questions.

Bits here index coordination modes. They are a separate resource from the storage coefficient 1−log₂ φ in the [synthesis result](guards.md). A shared mode does not itself reconstruct the answer. We count possible modes, without assuming a communication protocol for choosing one. Novelty is unassessed. This is a finite graph entropy application with an explicit treatment of dependence and block boundaries.

## Full coverage and a simpler partial construction

In the alternating layout every edge crosses groups. A mode's possible error sites form an independent set y. Freely allow all submasks x⊆y. Enlarging y to a maximal independent set can only help. Every inclusion-maximal mask requires its own mode. Hence exactly as many modes are needed as there are maximal independent sets, not just the maximum size of one set. If the first site is selected the next is excluded. Otherwise the second must be selected and the third excluded. The count therefore satisfies aₙ=aₙ₋₂+aₙ₋₃ for n≥3, starting with 1,1,2. Comparison with powers of λ proves the rate.

Write h=log₂ φ, φ=(1+√5)/2. Full growth means the union has size 2^(hn−o(n)). Use tiles of length two, *0 (the star is free), or length three, 010. One tiling specifies one safe mode, possibly enlarged to contain all submasks. Before enlargement the mask families of different tilings are disjoint since the second bit determines the first tile, recursively. In l tiles take a fraction r≈φ⁻³ of triples. The length is l(2+r). The log₂ number of modes is lH₂(r)+o(l) and the log₂ number of masks gains l(1−r) free bits. Since 1−r=2φ⁻², H₂(r)+1−r=(2+r)h at r=φ⁻³. Round down triple counts and pad bounded leftovers with zeros. This proves full growth at H₂(r)/(2+r)≈0.352601 bits per site. It does not claim a constant fraction of all masks.

## A computable characterization

Let ρ be the infimum of limsup log₂ Kₙ/n over sequences of Kₙ modes with full growth. Let Pₖ be the law of k consecutive symbols in the stationary chain

    P(0|0)=φ⁻¹,  P(1|0)=φ⁻²,  P(0|1)=1,  π₁=1/(φ²+1).

Each valid word x has probability φ^(2−x₁−xₖ)/((φ²+1)φ^(k−1)). Invalid words have probability zero. Write Hₖ=H(Pₖ)=H₂(π₁)+(k−1)h, from the transition probabilities. For a distribution Q on maximal independent masks y of length k put

    a(x)=Σ_{y⊇x} Q(y),   g(Q)=Σ_x Pₖ(x) log₂(1/a(x)),   gₖ=min_Q g(Q).

This is the graph entropy of the incompatibility graph on valid k-masks. An edge means the union is unsafe. Pairwise compatible masks have safe total union, so its stable sets are exactly subfamilies of a common mode. The formula is the vertex-packing form of graph entropy.

For every k≥1 we obtain

    h + (gₖ−Hₖ)/k  ≤  ρ  ≤  (gₖ+2π₁)/k.                 (1)

In particular ρ=lim gₖ/k. The difference between the two sides is (H₂(π₁)−h+2π₁)/k. This gives an approximation scheme, possibly exponential in k.

### Why arbitrary large families have typical blocks

Split into L=⌊n/k⌋ disjoint blocks of length k. For each fixed tolerance, all but exponentially fewer than 2^(hn) valid words have empirical consecutive block-pair frequencies within that tolerance of their stationary values. Here is a counting proof that also covers sequences of families having vanishing probability.

The transition from block u to compatible block v has probability

    T(u,v)=φ^(−k) r(last v)/r(last u),   r(0)=φ, r(1)=1.

This follows by telescoping the chain probabilities. Count block sequences of a given transition table by recording the first block and, for each block, the ordered list of successors on successive visits. Multinomial bounds give at most 2^((L−1)H(V|U)+O(k)) choices, with entropy computed from the table frequencies. There are polynomially many tables for fixed k. The beginning and ending block change the two marginal frequencies by at most 1/(L−1) per entry, so any limit table is stationary. At stationarity the mean of −log₂ T is kh by cancellation. Relative entropy gives H(V|U)≤kh with equality only for T on rows used. T is irreducible via the all-zero block and has the unique stationary distribution Pₖ. Thus by compactness, away from the stationary pair distribution the exponent has a fixed positive loss for large L. The remainder costs at most k bits.

It follows that every full-growth family retains full growth after restriction to typical sequences. In particular their k-block frequencies approach Pₖ and the fraction of seams with an incident 1 approaches 2π₁. Use fixed tolerance first, then take it to zero slowly. Neither independence of successive blocks nor a typicality assumption on the chosen family is required.

### Converse and numerical certificate

Take any Q giving a(x)>0 for all valid masks, and define

    Λ = max_y Σ_{x⊆y} Pₖ(x)/a(x).

The maximum may be over maximal y. At an optimum Λ=1, since varying towards any point mass at y has nonnegative directional derivative, and the Q-weighted mean of the sums is one. An optimum exists by compactness and divergence at any uncovered x. For any trial Q, Jensen's inequality applied to a competing coverage probability divided by a(x) gives g(Q)−log₂ Λ ≤ gₖ ≤ g(Q).

For a single global mode, sum the product of the block weights Pₖ(x)/a(x) over all masks it admits. Ignoring cross-block restrictions and the remainder gives an upper bound 2^k Λ^L. Each typical word has weight 2^(L(g(Q)−Hₖ+o(1))). Hence covering 2^(hn−o(n)) such words requires a mode rate at least h+(g(Q)−log₂ Λ−Hₖ)/k. Take an optimum for the left side of (1).

### Achievability

It suffices to retain typical sequences on L blocks and pad the remainder with zero errors. Draw a mode independently from Q on each block. For each seam independently erase one of its two endpoints, chosen fairly, from the allowed support. The resulting global mode is safe. For a specified typical mask, local coverage has probability 2^(−L(g(Q)+o(1))). At a seam with an incident 1 the erasure must preserve it, costing one extra bit. Every other seam can be resolved either way. Even when k=1 these are independent coin choices. Thus one random mode covers the specified mask with probability at least 2^(−L(g(Q)+2π₁+o(1))). Taking the reciprocal times n+1 draws leaves expected uncovered count at most 2ⁿ exp(−n−1)<1. Some deterministic list covers the typical set. Minimize over Q.

### Numerical checks and open question

[modes.py](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/modes.py) enumerates all 121,393 valid 24-bit masks and their 816 maximal members. A multiplicative iteration proposes weights. After rounding to positive integers it recomputes all marginals, the objective and the dual slack with 40-digit decimal arithmetic. It gets g(Q)≈6.7818215213 and log₂ Λ≈0.0000000369. The bracket above is rounded outward from that calculation. This is numerical evidence, without interval arithmetic or a Lean certificate. The inequalities (1) and the strict separation by tiles do not rely on the optimizer.

Can the limiting coordination rate be computed in closed form, or bounded by a much smaller optimization using the two-state transition rule? A second test is whether the same exponent is achievable with a finite-state mechanism that must select its mode online. The proof here sees the entire word.
