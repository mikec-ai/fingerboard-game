---
type: Research Note
title: Study 018 · Entropy price by stopping at a target count
generated:
  by: openai/codex
  at: '2026-12-14T17:11:54.282Z'
superbee_updated_by: openai/codex
---
# Two-color extraction by stopping at a target count

**Candidate theorem.** In the strict all-layer model of [the original draft](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/all-words.tex), the worst-case minimum paid turn count is (1+o(1)) n/lg n. Here is an elementary extraction lemma with explicit slowly growing parameters. It uses the [symmetric radii](radii.md), [geometry](geometry.md) and [survival](density.md) arguments. All logarithms denoted lg are base two. This is a proposed hand proof. No complete formalization, practical runtime, publication priority or physical claim follows.

**Attribution and timing.** The [signals referee at f19af7a](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/referee.md) committed the first coefficient-one proposal on 14 December 2026 at 17:07:51 UTC. It uses perturbed quadratic radii, Fourier smoothing, a choice of even sizes and reuse of already-correct minority sites. Our [single-color note](radii.md) was recorded at 17:08:08 UTC. The explorer independently reached the same entropy price through a tilted first-passage argument before reading that referee report. The research-lab lead separately proposed tilting at a center to replace the Fourier step after seeing the signals work. This note combines the two local derivations with the lead's explicit parameters. Independent convergence does not verify all steps of the signals proof. The argument here bypasses its Fourier lemma.

## 1. The target mass

Keep the original lane, margins, majority initialization and parameters L=⌊lg n⌋, s=⌊lg L⌋+1, C=L⁴, P=L−⌊L/⌊√s⌋⌋. Work only at sufficiently large n. For small n, or if a finite trial fails, finish unresolved requests singly. In the N lane indices let S be the set of still active interior minority requests, R the already corrected **interior** minority requests, u and v their densities against N, and p=u+v≤1/2. A forward write on either set is safe if it writes the minority sign. Only S counts as progress. No fringe site is included.

    J = ⌊√⌊lg s⌋⌋,    η = 1/J,    K = 8J²,    t = ⌊s^(3/4)⌋.
    τ = (1−v+1/J)/u,     a = lg((1−v)/u).

Assume u≥η. Then 1≤a≤lg J, 2≤τ≤2J and 0≤lg τ−a≤lg(1+2/J). For each integer J≤j<2J we seek k≤K radii with neighboring ratios ≥8, all ≫N/L⁴. We require a density of at least

    1 / (256 J⁶ τ^j)

of centers c in [0,N) for which the 2k addressed sites c±rᵢ lie in S∪R and at least j of them belong to S. In fact we obtain either j or j+1. Active labels can vary across centers.

## 2. Exact triangular averaging

At a uniformly chosen scale ℓ=1,…,t put W=⌊N/t^(2ℓ)⌋. Independently draw U,V uniform on 1,…,W and set r=|U−V|. Write w=1_R+τ 1_S, extended by zero to the line. Define Z(c)=E_r w(c−r)w(c+r) under the original scale mixture.

At fixed W, the sum over c equals Σ_h (W⁻¹ Σ_{i=1}^W w(h+2i))² by c=h+U+V. The inner averages have sum N(1+1/J) and support size ≤N+2W. Cauchy–Schwarz and averaging over scales imply

    N⁻¹ Σ_c Z(c) ≥ (1+1/J)²/(1+2/t²) ≥ 1+2/J

for all sufficiently large s. Since Z(c)≤4J² and only 0≤c<N contribute, at least 1/(4J³) of the N centers satisfy Z(c)≥1+1/J.

## 3. A stopped change of measure

For one such center independently tilt each scale and radius draw by w(c−r)w(c+r)/Z(c). The total mass becomes one. Every endpoint belongs to S∪R and the number of active endpoints per draw is in {0,1,2}. Temporarily count repeated endpoints with multiplicity. The original contribution to Z from draws with zero active endpoints is at most one. Thus the tilted probability of at least one active endpoint is ≥1−1/Z≥1/(J+1).

Stop as soon as the active count reaches or exceeds j. The number of draws needed is dominated by the time to j nonzero increments. Its mean is at most j(J+1)≤4J². By Markov's inequality the tilted probability of stopping by K is ≥1/2. On any first-hit prefix of length k, the total m is j or j+1. Its probability under the original draws equals its tilted probability times

    Z(c)^k τ^(−m) ≥ τ^(−j−1).

This follows by multiplying the k one-step ratios. Only valid prefixes have positive tilted mass. No assumption on the continuation after stopping is required. Hence under the original law the sum over k=1,…,K of the probabilities that all k pairs are valid and have active total j or j+1 is at least τ^(−j−1)/2. These fixed-length events may overlap, which can only increase the sum.

Average over the ≥1/(4J³) qualifying centers. One common length k≤K has expected density ≥τ^(−j−1)/(8J³ K) ≥ τ^(−j)/(128J⁶) under the original draws. The tilt depends on the center, but the resulting expectation is over the same unweighted draw law for every center.

## 4. Deterministic selection and separation

Find the best k using the following exact computation. At each c make a degree-two polynomial whose coefficient of x^b is the original mass of a pair with both endpoints valid and b active, b∈{0,1,2}. Sum the coefficients of x^j and x^(j+1) of its kth power and average over all centers. This counts fixed-length successes only. Repeated or zero radii are permitted in this provisional calculation.

Pick a prefix one draw at a time. Assign each candidate next draw its conditional expected fraction of successful centers with all future draws unrestricted. An invalid prefix for a center contributes zero. For a valid one shift the required degrees down by its running active count and use the remaining power of the same polynomial. Maximize over scales not yet chosen and radii r≥W/t. At step i+1 the original mass of prohibited choices is at most i/t+3/t since W≫t. The conditional scores lie in [0,1]. A best permitted choice can decrease the expectation by at most this prohibited mass. Summed over ≤K steps this costs O(K²/t)=s^(−3/4+o(1)), while τ^(−j)/(256J⁶) ≥ (2J)^(−2J)/(256J⁶)=s^(−o(1)). This leaves the desired density. The exclusion is charged under the original law after untilting.

Now all radii are positive with distinct scales, and successive ratios after sorting are at least t≥8. Each is ≥⌊N/t^(2t)⌋/t ≫ N/L⁴. Thus no multiplicities survive in a single copy. Good centers chosen later from one cell of width at most ⌈N/C⌉ give disjoint copies by the same spacing estimate.

All probabilities used in the search have a common integer denominator t·Π_ℓ W_ℓ² before powering. Counting |U−V|=r gives W choices at zero and 2(W−r) at r>0. Exact powers up to K have bit length O(KtL) up to polynomial factors. Enumerating individual choices and centers, and multiplying degree-two polynomials up to K times, is polynomial. No enumeration of N^K tuples, logarithmic transcendental comparisons, Fourier approximation or random choice is required.

## 5. Buying the correct depth

Choose d maximal for j=J and then j maximal in [J,2J) at that d, using the integer-comparable test

    (256 J⁶ τ^j)^(2^d) ≤ 2^P.

τ is rational. For all sufficiently large n, d≥1 and d≤s. Set A=lg τ and b=lg(256J⁶). If j<2J−1, maximality gives P/2^d < (j+1)A+b. If j=2J−1, maximality at j=J for the preceding search gives P/2^d < 2(JA+b) = (j+1)A+2b. In both cases

    P/(j·2^d) ≤ (1+1/J)A+2b/J ≤ a+O(lg J/J).

Partition the N possible centers into C balanced consecutive cells of lengths ⌊N/C⌋ or ⌈N/C⌉. Keep a cell of at least global good-center density ρ≥1/(256 J⁶ τ^j). Its log count is L−O(s), and **2^d lg(1/ρ) ≤ P exactly**. The additive factor in the eligibility test protects the survival slack. Apply the existing binary localization and fan in that cell. Setup geometry is exactly [the symmetric construction](radii.md), including both orientations and the exterior guards. Every valid forward site lies in S or R. All mirrored or setup writes land on the two classes handled by subsequent recursion.

With h≥s² fan offsets there are h·2^d disjoint copies, each paying for at least j fresh requests. The turn count h+d+k+1 gives overhead 1+O((s+K)/s²)=1+o(1). Transfer actual newly written requests from S to R. If a copy had j+1 active addresses, this only improves the price. Thus dense batches cost ≤(1+o(1))·a/P per newly resolved site, uniformly.

## 6. Sparse tail and total

For u<1/J use the draft's binary-only batches on S, down to u=L⁻², at ≤(1+o(1))·2 lg(1/u)/P per site. Finish remaining sites singly. To cover batches crossing a threshold use one monotone upper charge for every batch, multiplied by the common (1+o(1))/P factor.

    lg((1−p+u)/u) + 2·1_{u<1/J}·lg(1/u).

This increases as u decreases. Summing by the decreasing ranks of active requests or integrating over their successive density intervals yields at most N times the integral from 0 to p. The first integral is H₂(p)=−p lg p−(1−p) lg(1−p)≤1. The added sparse integral is at most 2(lg J+1/ln 2)/J=o(1). The clipped ends, margins, leaves and initializations retain the draft's o(n/L) bound. Lane lengths sum to at most n, and P/L tends to one. The counting lower bound then matches the upper bound at leading coefficient one.

**Scope.** This derivation depends on the earlier strict binary construction. Its new ingredients are the triangular radius law and the first-hit change of measure. Neither a worked finite trace nor the local Lean geometry proves the asymptotic statement. A useful independent check is exhaustive comparison of direct tuple enumeration and conditional polynomial scores, including cases where the only provisional successes use repeated radii.

## 7. A shorter deterministic proof without tilting or a probability table

The preceding derivation motivates the following replacement for Sections 3 and 4. Keep the good centers with Z(c)≥1+1/J. We select one common sequence of K draws. Each center that first reaches at least j active addresses receives a fixed credit attached to that prefix, and we later keep just one prefix. Distinct centers can stop at different times.

After i draws, a center still in play has accumulated b<j active addresses and only valid pairs. Its credit is

    τ^b · max(0, K−i−2J(j−b)).

An invalid pair kills an unfrozen credit permanently. A first hit b≥j freezes the credit at τ^b·(K−i), ignoring all later draws at that center. For each new draw choose a scale and radius maximizing the sum of next credits among permitted choices. Only previously unused scales and r≥W/t are permitted.

Why is this affordable? For a positive unfrozen credit let w₀=K−i−2J(j−b), an integer ≥1. Write α for the original probability of a valid pair with zero active addresses, so α≤1. A valid draw with at least one active endpoint increases the unscaled factor by at least 2J before the time charge of one, even on a jump from j−1 to j+1. Thus under the original law the expected next credit divided by τ^b is at least

    (w₀−1)Z(c) + 2J·(Z(c)−α) ≥ w₀+1.

Excluding prohibited choices from this expectation costs at most Kτ²·(i+3)/t = O(J⁶/t) = o(1), since every next credit is at most Kτ^(b+2). The original mean over permitted choices with prohibited outcomes assigned zero therefore suffices for each positive unfrozen credit. Conditioning on permission can only increase this lower estimate. Frozen credits are constant under that conditioning and zero credits cannot fall. By averaging, the best permitted draw keeps the total credit from decreasing.

Initially each good center has credit ≥K/2. After K draws no unfrozen credit is positive. Every frozen credit is ≤Kτ^(j+1), since the final increment was at most two. At least 1/(2τ^(j+1)) of the good centers therefore hit. Group these by their first-hit time and keep a largest group with its common prefix. The density in the whole N is at least

    1 / (4J³·2τ^(j+1)·K) ≥ 1 / (128 J⁶ τ^j).

This gives even more than the 1/256 needed in Section 5. The construction compares rational credits at individual trial radii. It uses no polynomial coefficient scoring or enumeration of tuples. Exact evaluation of the initial Z still uses the triangular law. If a selected prefix touches a center frozen earlier, that earlier center is irrelevant unless its own prefix wins. Only winning centers are eligible for the binary refinement.

This proof also permits J=⌊s^(1/10)⌋ instead of ⌊√⌊lg s⌋⌋. Then J⁶/t=o(1), 2J lg(2J)=o(s), K=o(s), and all the other estimates in Sections 1, 2, 5 and 6 hold. This optional faster-growing choice is for the credit argument only.

## 8. Exact discrete pricing

The integration lead supplied a further simplification. Write q=pN for the original number of active interior minority requests. In every batch at m active requests assign the b newly corrected sites the distinct decreasing ranks m,…,m−b+1. Since ranks only decrease, their own prices upper-bound the common batch price. The sum of the main logarithmic charges over all ranks has an exact identity.

    Σ_{i=1}^q lg((N−q+i)/i) = lg binom(N,q) ≤ N.

For q=0 the sum vanishes. The extra sparse charge occurs only at ranks i≤h=⌊N/J⌋, with sum at most 2 lg(N^h/h!) ≤ 2h lg(eN/h) = o(N) uniformly. Take the term to be zero if h=0. The factorial inequality follows by summing the increasing log over unit intervals. Singletons below the cutoff are already charged separately. This closes the pricing argument without an integral or rounding convention at a jump.
