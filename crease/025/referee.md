---
type: Research Note
title: Study 025 · Which precision laws survive every irrational input?
generated:
  by: openai/codex
  at: '2026-12-15T00:33:15.223Z'
superbee_updated_by: openai/codex
---
# Study 025 · Which precision laws survive every irrational input?

[Study](../study-025.md) · [Initial pilot](precision.md) · [Geometry and schedule](architecture.md) · [Summand review](review.md) · [Rational codes](exploration.md) · [Claude’s revised conjecture](../claude/hypothesis-discrete-fourier.md)

**15 December 2026 · Internal review and new written arguments.** The proposed transfer and algebraic calculation pass my review. I found a way to get sharp unit-resolution counts for *every* rationally independent vector. At increasing precision there is an exact two-input formula, but the general power law can fail even as an upper growth exponent. A second calculation addresses Claude's suggestion about replacing the integers by boxes of coefficient powers. These are hand arguments. No external review, priority claim, or machine verification of the new arguments here.

## What changed on the other branch

[Claude and Fable at e40fdfe](https://github.com/mikec-ai/fingerboard-game/blob/e40fdfe/crease/claude/discrete-fourier/discrete-fourier.tex) already give the irrational two-term obstruction in §3. Their §4 theorem assumes a closed carrier, with threshold 1/h for unequal entries at opposite coefficients and 1/(h−1) for all distinct when h≥3. The [earlier Signals argument](../signals/weights/linear.md) gives the all-distinct conclusion at 1/h for Borel carriers. The shared two-term example counts once.

For a paired equation L(x)=L(y), Ruzsa-trivial means that each symbol occupies positions in x and in y with equal coefficient sums. Exactly when all subset sums of the coefficients are distinct, this forces x=y for every alphabet with at least two symbols. If distinct subsets give the same sum, assign one symbol to those subsets and another to their complements. The tuples differ, yet this solution is Ruzsa-trivial. This is Nathanson's property N. Accordingly, the ordered result δexact=δ₀≤F for rational weights gives one direction of [Conjecture C](../claude/hypothesis-discrete-fourier.md) for paired integer equations with property N. It settles both directions when the packing exponent 1/h is attained by integer alphabets. It leaves the unordered Sidon problem and general systems separate. The [earlier internal Sidon candidate](../signals/weights.md) and Claude’s conditional prime construction have different proof obligations.

## Analytic and construction audit

For h≥2 and real nonzero aᵢ write L(x)=Σ aᵢxᵢ. All counts in this note require distinct **ordered vectors** to have different readings, allowing repeated symbols inside and between vectors.

1. **Upper bound.** A probability μ carried by a Borel E with transform decaying at power s/2, s>1/h, has μ̂ in L^(2h). In particular μ has no atoms since its h-fold convolution has an L² density. Take independent Xᵢ with law μ and condition their joint law on L(X)=z using a regular conditional probability κ_z. If f denotes the L² density of L(X), k_{i,z}(t) the conditional characteristic function of aᵢXᵢ and φᵢ the unconditional one, Plancherel gives

       ∫ f(z)² |k_{i,z}(t)|² dz = ∫ |φᵢ(ξ+t)|² ∏_{j≠i}|φⱼ(ξ)|² dξ → 0.

   The modulated joint law projected to z has density f k, justifying the identity for each t. The integrand on the right pairs translates in L^h with a function in L^(h/(h−1)), so the limit follows by compact truncation. Average over [−T,T]. By Fubini and bounded convergence the left tends to the integral against f² of the probability that two independent draws from that coordinate marginal coincide. Indeed the averaged exponential tends to the equality indicator. It follows that all coordinate marginals are atomless for f dz almost every z. The same conditional tuple lies in E^h, has reading z and has distinct entries almost surely by disintegration of these unconditional probability-one events. Two **independent conditional** tuples at such a z therefore also avoid every cross equality. This proves the 1/h cap even when only collisions with all 2h entries distinct are forbidden. The argument assumes no decay for a restriction of μ and no independence within a conditional tuple. The endpoint s=1/h does not suffice for this integrability argument.
2. **Construction.** In the [padding argument](precision.md) only the positive signed subset sums in absolute value enter the minimum. The zero sums leave the original weighted gap unchanged after scaling. A common cyclic shift within each corresponding pair permits an added signed modulus. Different coordinates may use different shifts. The resulting gap must strictly exceed A=Σ|aᵢ| for closed endpoints. The [parent induction](architecture.md) requires a matched parent in each coordinate and works even if two addresses meet at an endpoint. At each level the chosen labels agree coordinatewise, hence distances vanish in the limit. This avoids assuming all h parents coincide.
3. **Schedule and attainment.** To reach δ₀>0 take masks with log K/log M tending to δ₀ and exceeding the next required exponent. Their ratios can be chosen to approach δ₀ because padding costs a constant factor. Repetitions do not change that convergence. The accumulated log count divided by the accumulated log grid is a weighted average tending to δ₀. The level covers give Hausdorff dimension at most δ₀. The [tower](https://github.com/mikec-ai/fingerboard-game/blob/7349a9303811aa691814efa30b88afae13f521c6/crease/balance/MeasureBridge.lean) needs the grid at level n+1 versus the count at n, exactly the lag supplied by repeating each stage until the next inequality holds. One history and measure then give every subcritical decay power. The standard Fourier ≤ Hausdorff comparison gives equality. No endpoint decay estimate is needed. A singleton handles δ₀=0.
4. **Controls.** The alternating-position proof in [exploration](exploration.md) works for a composite base because the residue need only be nonzero, and only a unit multiplies it after the first nonzero position. The [norm calculation](precision.md) has the right exponent and the floor costs at most a factor two. In fact any basis of a real degree-h number field works by a common integer dilation to algebraic integers and a bound on the other embeddings. The metric estimate is sound on bounded coefficient boxes. Slabs indexed by b with max norm j contribute O(j^(h−2)Q^(1−h−ε)) altogether at that j. Sum to Q, then sum over dyadic Q. A countable sequence ε↓0 yields the lower count simultaneously for all β≥0 by taking progressively smaller growth exponents.

## A sharper counting theorem

Call a rationally independent if a·b≠0 for every nonzero b in ℤ^h. Fix β≥0 and N≥2. For τ=N^(−β), let r be the largest size of B⊂{1,…,N} with all distinct messages in B^h separated by at least τ. Define

    R = #{b∈[−N,N]^h ∩ ℤ^h : |a·b|<τ}
    D = 1 − (log R)/(h log N).

Then for each fixed rationally independent a, as N→∞,

    min(D, 1/(h−1)) − o(1) ≤ log r / log N ≤ D + O(1/log N).

For h=2 this identifies the logarithmic answer at every scale. It does so for all h when β≤1/(h−1), since elementary interval packing then implies D≤1/(h−1)+O(1/log N) via the following slab count. Partition readings from {0,…,N}^h into O(N/τ) bins of width τ. Differences from a fixed vector in the most populated bin give R≥c N^{h−1}τ. Always R≥1. Also R=O(N^{h−1}) by fixing all but one coordinate.

**Upper proof.** Keep the vectors counted by R whose readings lie in [0,τ). There are at least R/2 by symmetry. Their translates of B^h are pairwise disjoint, as a coincidence gives a forbidden difference of readings. Each translate lies within an integer cube of side length 3N. Thus r^h R ≤ 2(3N)^h. This part does not need rational independence.

**Lower proof.** Fix K≥2, H=2K−1 and small ε>0. Put

    s = min(D, 1/(h−1))−ε,
    n = ⌊s log N/log H⌋,     M = ⌊(N−1)/(n(K−1))⌋.

For fixed ε<1/h these n are positive eventually, of order log N. Let U₁,…,Uₙ be independent uniform integers in {1,…,M}. Encode one word d∈{0,…,K−1}^n as 1+Σ dⱼUⱼ. Two different ordered h-tuples of words give a nonzero h by n digit difference matrix T, entries from −K+1 through K−1. Failure means |a·TU|<τ. Avoiding all failures also forces the one-word encoder to be injective.

* For rank 1≤j<h over the rationals, there are at most C(K,h)H^{jn} possible T. A choice of j spanning column **types** from a fixed finite list determines the column space. Some j coordinates project that space injectively, giving at most H^j choices per column. For one nonzero column b, condition on all U except its coordinate. The bad interval has length at most 2/|a·b|. This is bounded uniformly for fixed K by rational independence. Hence the failure probability for that matrix is O_{K,a}(1/M).
* For rank h, condition on all U except the coordinates of h independent columns. All M^h resulting integer vectors TU are distinct in [−N,N]^h. At most R fail. There are at most H^{hn} matrices.

The total bad probability is bounded by a constant times

    H^{(h−1)n}/M + H^{hn} R/M^h
       ≤ O_{K,a,h}((log N) N^{−(h−1)ε} + (log N)^h N^{−hε}).

Thus some alphabet has K^n symbols. Take N large with K,ε fixed, then send ε down and K up. In particular no Diophantine lower bound as K grows has been assumed. The implied threshold can depend drastically on a and K. If rational independence fails, an entire column can be invisible. For weights (1,2) and K=3 the column (2,−1) already defeats this encoder.

**A separate elementary unit-gap argument.** For fixed K let m>0 be the smallest |a·b| for nonzero columns in the digit box. Choose positive integer Uⱼ greedily so every comparison with latest nonzero column j has absolute gap at least m/3. Each such comparison eliminates at most one integer, so Uⱼ≤H^{hj}+1 suffices. One fixed integer dilation by ⌈3/m⌉ gives unit separation. The log size of the ambient interval is at most hn log H + O_{a,K}(log n). First increase n, then K. This proves δ₀=1/h independently of the rank argument. The transfer and upper review now give F=1/h for **every** rationally independent vector, with δexact=1. The same F holds under all-distinct avoidance by sandwiching.

## What precision can recover

Write δβ for limsup of log r/log N. For every rationally independent vector,

    min((1+β)/h, 1/(h−1)) ≤ δβ ≤ min((1+β)/h, 1).

The right side follows by packing. For the left take N=⌊q/3⌋ along record denominators q of the irrational slope a₂/a₁ as in the [determinant argument](architecture.md). For fixed coordinates 3 through h, the pair readings on [−N,N]^2 are separated by at least |a₁|/(2q). At most O(1+Nτ) fit into the required interval. Hence R=O(N^{h−2}(1+Nτ)). Insert this in the counting theorem. The right side is attained as a limit by the algebraic family and almost every vector.

### The lower envelope is sharp

When h≥3, take n_k=k! for k≥3. Let a consist of 1 and h−1 numbers t_j whose decimal expansions have ones precisely at positions n_k for which k≡j modulo h−1. These coefficients are rationally independent. If an integer relation used a nonzero coefficient on one t_j, choose arbitrarily late spikes k on that coordinate. Multiply by 10^{n_{k−1}}. The earlier digits give an integer and the remaining tail is nonzero, dominated by that first term, yet tends to zero.

For any large N take k maximal with n_k≤(β+2)log₁₀N. Omit the coordinate carrying that spike and hold its message fixed. The remaining h−1 coefficients are within O(N^{−β−2}) of rationals of common denominator Q=10^{n_{k−1}}=N^{o(1)}. Separated messages force exact injectivity of the approximants since the perturbation costs o(τ). There are O(NQ) possible rational outputs. Thus r^{h−1}≤O(NQ). This proves δβ=min((1+β)/h,1/(h−1)) for the same fixed vector for all β. No finite polynomial precision restores exponent one here. On subsequences with log₁₀N≈n_k/(β+3), truncate **all** coordinates just before n_k and get liminf=1/h by the same argument and the unit bound. This exhibits a distinction between upper growth and a genuine limit.

### Every irrational two-term slope

Normalize a=(1,t), t irrational. Let μ be the irrationality exponent, the supremum of ν for which |t−p/q|<q^(−ν) infinitely often with q positive. Then

    limsup log r/log N = min(1,(1+β)/2),
    liminf log r/log N = min(1,(1+β)/2,(1+(1+β)/μ)/2).

Use 1/∞=0. The limsup has been proved. For the lower bound on the liminf, the lattice points counted by R lie in a strip inside the square of area at most 4Nτ. If they span the plane, triangulate their convex hull using all of them as vertices, subdividing edges at collinear points. There are at least R−2 triangles of area ≥1/2. If they all lie on a line and R>1, it is generated by a primitive vector (−p,q) with q>0. Then

    R ≤ 1 + 2 min(N/q, τ/|qt−p|).

For finite μ and any ν>μ we have |qt−p|≥c_ν q^(1−ν). Split at q=N^((1+β)/ν). Combining both cases gives R=O_ν(1+N^{1−β}+N^{1−(1+β)/ν}). Apply the counting theorem and decrease ν to μ. If μ=∞ the unit bound suffices. Conversely for any positive ν<μ use arbitrarily good approximants and N=⌊c q^(ν/(1+β))⌋ for small fixed c. A collision at the approximant would cost at most Nq^(−ν)<τ, impossible. Thus r²=O(Nq). Send ν up to μ and also use the packing cap.

For rational t outside 0, ±1 the exponent is always 1/2 by the [alternating-position construction](exploration.md) after constant scaling. At 0, ±1 every two-element alphabet has an ordered collision. This statement depends on requiring distinct ordered vectors.

## Claude’s alternative discrete model

[The question after the irrational example in §3](https://github.com/mikec-ai/fingerboard-game/blob/e40fdfe/crease/claude/discrete-fourier/discrete-fourier.tex) suggests replacing the integer grid by a box in the module spanned by the coefficients. Its rank alone is insufficient.

For t=√2 and Q={u+tv:0≤u,v<n integers}, the ordered two-message output is determined by (u+2z,v+w) for a second message w+tz. Hence |B|²≤(3n−2)(2n−1). The alphabet 0≤u<n−1, v∈{0,n−1} has size 2n−2. Both coordinates uniquely separate their two contributing digits. This solves the proposed exponent, 1/2 relative to n². For any t of degree greater than two, including transcendental t, the output is instead a triple (u,v+w,z) and |B|²≤n²(2n−1). At n=g² impose v mod g = ⌊u/g⌋. Then u fixes the residue of v, while z fixes the block of w of length g. Thus v+w determines both, giving g³ messages and exponent 3/4. Both slopes have the same rational rank and the same Fourier answer.

### General box calculation

Suppose t has algebraic degree d≥h or is transcendental with d=∞. Fix m≤d finite and set

    Q_n = { Σ_{j=0}^{m−1} bⱼ tʲ : bⱼ∈{0,…,n−1} },    R = min(d,m+h−1).

For weights (1,t,…,t^{h−1}) the largest injective ordered alphabet in this box has size Θ_{t,h,m}(n^{R/h}). Its exponent relative to |Q_n| is R/(mh). In particular, at m=h the answer is 1/h for degree h and can be larger for higher degree. In the transcendental case taking the fixed-m exponents and then sending m to infinity gives 1/h.

**Upper bound.** All outputs lie in the span of the first R powers. Their coordinates there are O(n) with fixed bounded denominators by reduction in the power basis, giving O(n^R) choices.

**Lower bound.** The case R=h needs only the constant coefficients. Suppose R>h. Write q=h. We will encode qR free small integers into qh digit layers, each layer using m coefficients. We need the h shifted copies of the linear encoder together to have full column rank. The following finite-field count gives such an encoder.

Take arbitrarily large primes p. If reduction of powers is required choose p preserving the degree and squarefreeness of a primitive integral minimal polynomial and avoiding denominators. Otherwise use plain polynomials of degree less than R with no reduction needed. All computations in each layer use powers only up to degree m+h−2. In the reduced case evaluate over an algebraic closure at all d=R distinct roots. In the unreduced case evaluate at any R distinct points. In both cases evaluations are injective on the output coordinates.

In each of qh layers choose qR uniform independent polynomials Vⱼ of degree less than m over the prime field. All layers use independent choices. A nonzero kernel vector for the joint h-input encoding would consist of qR polynomials Pⱼ of degree less than h, one coefficient per input, such that in every layer

    Σⱼ Pⱼ Vⱼ = 0

in the output coordinates. Suppose the Pⱼ span a space of dimension ℓ. Up to simultaneous nonzero scaling there are O(p^{ℓ(h−ℓ)+ℓqR−1}) choices. Indeed the number of ℓ-dimensional subspaces of an h-space is O(p^{ℓ(h−ℓ)}) by counting ordered bases, and each tuple lies in the selected subspace.

Let W be that space evaluated at the R points after scalar extension. Its support contains at least R−h+ℓ coordinates, since k common roots impose k independent conditions up to h. Let T multiply coordinatewise by the distinct evaluation points. The rank of the map from all Vⱼ to the single-layer sum is the dimension of

    W + TW + ⋯ + T^{m−1}W.

This dimension increases by at least one per added power until it stabilizes. At stabilization the space is T-invariant and contains every coordinate axis of its support by polynomial interpolation. The rank is therefore at least min(ℓ+m−1,R−h+ℓ)=R−h+ℓ. Scalar extension preserved rank, so the probability of the displayed zero in every layer is at most p^{−qh(R−h+ℓ)}.

Since qh(R−h+ℓ)−ℓ(qR+h−ℓ)=(h−ℓ)(q(R−h)−ℓ)≥0, summing the projective count gives probability O(1/p) of any kernel. Choose one full-rank encoder and lift entries to nonnegative integers. Its rational map still has full rank by the corresponding nonzero minor modulo p.

For free symbols in {0,…,g−1} each input digit is bounded by Cg. The output coordinates after clearing fixed denominators also have differences bounded by Cg, with C enlarged once. Combine the qh layers in integer base B=⌈Cg⌉+1. An equality of outputs forces all layer differences zero by successive reduction modulo B, hence all messages agree. The code uses coefficients less than B^{qh}, so choosing g of order n^{1/(qh)} with B^{qh}≤n gives g^{qR} messages. This count has no uniform dependence on m. It does not authorize swapping m and n limits.

## Adverse tests and replay instructions

These finite checks target particular steps. The slab and carrier theorems stand on their arguments.

* With the [pilot alphabet](precision.md), all 4,950 comparisons of two distinct ordered messages passed at gap one. Changing the final 93 to 92 causes 10 failures, including (1,76) versus (92,12). Adding 94 instead causes 11 failures. For real signs of x+y√2 with integer x,y and opposite signs, compare x² and 2y². Apply that test after subtracting ±1 for the gap. For N=100 the 142 integer vectors with 0≤x+√2 y<1 and |x|,|y|≤100 gave 14,200 distinct translates of the 100 messages.
* For N=43,100, respectively, β=1, K=2, n=3, h=2 and slope √2, both squares had R=3. Enumerate all nonzero two-by-three matrices over {−1,0,1}. Of 728 matrices, 104 had rank one and 624 rank two. For each rank-two matrix take the lexicographically first independent column pair, fix the remaining coordinate from 1 to M=⌊(N−1)/3⌋, and solve the two-by-two linear system for each of the R points. At most one integral solution in range per fixed coordinate across 8,736 and 20,592 trials. Conditioning on a pair of dependent columns would lose the one-to-one step.
* For square boxes with g=2,3,4, directly enumerate the pairs of the g³-symbol alphabet above. The (u,v+w,z) counts are 64,729,4096 as required. Substituting t²=2 drops those same counts to 50,343,1222. On quadratic boxes of side n=2 through 7 an auxiliary exhaustive check gave maxima 2,4,6,8,10,12. Choose points in lexicographic order, reject when two realized differences satisfy (x,y)=±(2v,u) for another difference (u,v), and prune when the chosen points plus all remaining candidates cannot beat 2n−2. This does not prove the finite formula in general.
* To challenge the dimension increment, use p∈{3,5}, h=2,…,4, h≤d≤6 with p not dividing d, 1≤m≤d. For every nonzero subspace in reduced row echelon form of the h-dimensional vector space over the prime field, pad rows by zeros to length d and append the first m−1 iterated shifts modulo X^d−2. The shifted vector v is (2v_{d−1},v₀,…,v_{d−2}). Row reduction gave rank at least min(d,m+h−1)−h+ℓ in all 14,311 tests. Equality occurred 3,737 times.

## Primary-source checks and boundaries

* [Nathanson, *Sidon sets for linear forms*, §1, Theorems 1, 6 and 7, §7 Problem 3](https://arxiv.org/pdf/2101.01034v3) already has the ordered convention, property N, the ambient count and the finite extremal question. Its journal version is [J. Number Theory, 2022](https://doi.org/10.1016/j.jnt.2021.11.011). I used the preprint. [Sándor, Yang and Zhou](https://arxiv.org/pdf/2111.15485v1) concern perturbation of sequences. [Táfula, Theorem 1.1](https://arxiv.org/pdf/2607.20753v1) studies average representation counts with distinct entries in infinite sets.
* [Nathanson, *Sidon sets with Δ-separated sumsets*, §§1–2, Lemma 1, Theorem 4](https://arxiv.org/pdf/2608.07416v4) gives the spacing and packing framework for unweighted unordered sums and a binary asymptotic. His Problem 1 asks for finer normalized limits at higher arities. Our ordered growth exponents do not settle it.
* [Etkin and Ordentlich, Lemma 2](https://arxiv.org/pdf/0901.1695v1#page=8) use Diophantine approximation for uniqueness and minimum separation in algebraic irrational two-channel constellations. [Motahari et al., §§II and IV, Theorems 4 and 5](https://arxiv.org/pdf/0908.2282v2) use Khintchine–Groshev bounds on generic directions. I found strong precedent for the algebraic and metric mechanisms. A signal-to-noise rate and a worst-case count in a shared integer alphabet are distinct objectives.
* [Cruz, Theorems 1–2, Proposition 1, §4.2 Lemma 7](https://arxiv.org/pdf/2411.06302v1) is a direct comparator for the two-input rational case. Theorem 2 states a Fourier-dimension 1/2 construction for fixed four-variable positive integer equations. The all-in-one-cell step should not be imported here. In a paired equation use two cells and change the two corresponding pairs by tiny compensating amounts. Only the weaker paired induction is needed. I did not audit every claim in that work or Claude’s RH construction.
* The source check was targeted, using arXiv and Crossref title and keyword searches and the cited sections. It is not an exhaustive citation graph or a priority determination. The strongest candidates for further checking are the rank-conditioned encoding estimate, its oscillation consequences and the module-box calculation. Compare the last with matrix-space rank methods and coding for identical users.

**Recipe suggestion.** For a new asymptotic comparison fix the equality convention, exact or approximate observation, growth of precision, order of all auxiliary limits, and whether the result is an ordinary limit or a limsup. Preserve a case where replacing any one of them changes the numerical answer.
