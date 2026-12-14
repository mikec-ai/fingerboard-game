---
type: Research Note
title: Crease · Independent review of finite-precision guessing
generated:
  by: openai/codex
  at: '2026-12-14T22:04:58.817Z'
superbee_updated_by: openai/codex
---
# How precision controls a list of guesses

14 December 2026 · Independent review for the [finite precision study](precision.md). The uniform formula holds under the matching Fourier and carrier hypotheses of [the fixed-map result](linear.md). The stronger claim for posterior support and collision entropy also passes. This is a hand proof. Priority remains open.

## Scope

Fix finitely many linear outputs MₐX, with component blocks of X supported on compact carriers of upper box dimensions sᵢ. The same joint law must have squared Fourier transform bounded by C∏ᵢ(1+|vᵢ|)^(−tᵢ) for vectors of positive exponents t approaching s from below. Use half-open dyadic bins, and let nₐ between zero and n be the precision for output a. A depth-zero bin still records the integer part. Compactness makes this a bounded cost.

    r(M) = min_J [s(J) + rank M_{Jᶜ}]
    C = Σ_{ℓ=1}^n r(stack of outputs with nₐ≥ℓ)

The minimum includes the empty set. Restricting to the observed outputs gives C_obs. For almost every sample, the entropy of the posterior on the remaining bins at its observed bins is C−C_obs+o(n), uniformly over all depth assignments and Rényi orders in [0,2]. Entropy here is in bits and refers to the posterior for that reading. The full-measure event may depend on the fixed list of maps.

In particular, for Z=LX at depth k and Y=TX at depth n≥k, the conditional cost is

    (n−k)r(T) + k[r(stack of L and T)−r(L)].

No full-rank or strict cut test is needed to state this finite-bin formula. Under the earlier strict cuts with L of row rank d, r(L)=d, and the bracket equals the exact-reading dimension by the earlier theorem. Without those hypotheses, a statement about an exact real-valued reading needs its own proof.

## Support and collision checks

**Nested choices.** For active row sets S⊇R write g_S(B)=rank M[S,B], and f_S(J)=s(J)+g_S(Jᶜ). For A=Xᶜ and B=Yᶜ,

    g_S(A)−g_S(A∩B) ≥ g_R(A)−g_R(A∩B) ≥ g_R(A∪B)−g_R(B).

The first inequality projects a quotient of column spans onto the corresponding quotient for fewer rows. The second is rank submodularity. Thus f_S(X∪Y)+f_R(X∩Y) ≤ f_S(X)+f_R(Y). Each f_S has a largest minimizer by closure under unions. Taking these minimizers shows they shrink as rows disappear.

**Cover.** For each input block, use one cover at the finest depth at which it belongs to the chosen minimizing set. Fix one tuple of covering pieces. On a stretch (a,b] of constant active rows S and minimizer J, the contribution of J varies by O(2^(−b)). The other columns contribute in a fixed space of dimension g_S(Jᶜ). Inside any depth-a parent on the surviving rows, the resulting tube meets O(2^((b−a)g_S(Jᶜ))) depth-b cubes, by covering a ball in that plane enlarged by O(2^(−b)). The number of stretches is bounded by the fixed number of outputs. Multiplying and including the chosen input covers gives at most 2^(C+o(n)) possible bin tuples.

**Collision.** A Schwartz majorant of a box with compact Fourier support reduces the collision probability for two independent draws to 2^(−Σₐ nₐ dim(output a)) times the integral of the squared transform over the corresponding frequency box, up to constants. Use the previous dyadic power count with one extra coordinate projection per output, capped at nₐ and carrying zero weight. At level ℓ the surviving frequency coordinates are those of the active outputs S. The blocks with factor sizes below that level, indexed by Jᶜ, impose rank M[S,Jᶜ] independent row constraints there. The volume exponent for that level minus the active decay charges is therefore at most dim(active frequency space)−r_t(M[S,:]). This follows by greedily extending a basis of scalar rows from smallest scales upward. Uniform bounded factors in the cutoffs cost only O(1) levels. Summing polynomially many scale assignments and then letting t approach s gives collision ≤2^(−C+o(n)). This argument also applies to the observed bins alone.

**Posterior.** Let p_z be the observed-bin probabilities, N_z the number of positive posterior bins, and B_z the sum of their squared conditional probabilities. Outside events of exponentially small probability, 2^(−C_obs−εn)≤p_z≤2^(−C_obs+εn) by the observed support and collision bounds. On this good set,

    Σ p_z N_z ≤ 2^(C−C_obs+εn+o(n)),
    Σ p_z B_z ≤ 2^(−C+C_obs+εn+o(n)).

For the first bound sum the support counts. For the second use Σ p_z² B_z equal to the joint collision probability. Markov with an extra εn in the exponents, a union over the polynomially many level assignments, and Borel–Cantelli prove the two entropy endpoints. Rényi monotonicity gives every order in between. Any fixed success probability in (0,1) has the same list-size exponent, by Cauchy–Schwarz and the support bound. Balls and grid bins at comparable radii cover one another at a bounded cost in fixed dimension.

## An independent route to the fixed-success upper bound

For two outputs at depths k≤n let P be the law of (Zₖ,Yₙ) and define a probability Q by Q(z,y)=P(Yₙ=y) P(Zₖ=z | Yₖ=coarsen(y)). Then P{P<2^(−εn)Q}≤2^(−εn). Single-scale support and collision estimates for Yₙ, Yₖ and (Zₖ,Yₖ) control Q at a sampled pair, giving −log₂ P ≤ k r(stack of L and T)+(n−k)r(T)+O(εn) with exponentially small failure. The rectangular collision bound gives the reverse inequality. Divide by the observed-bin mass. To transfer the statement to posterior lists, sum the conditional failure probabilities given Zₖ over n and k. Their expectations are summable, so the conditional failures tend uniformly to zero for almost every reading. This avoids the nested-cover step for fixed success. It does not by itself control every positive posterior bin.

## Exact readings corrupted by noise

The same calculation covers an analog observation V=Z+ΔU, where Z stacks the unquantized observed outputs and Δ is diagonal with entry 2^(−nₐ) on each row of sensor a. Suppose U is independent noise with bounded density supported in a fixed ball. Replace counting measure for the observed bins by dm(v)=dv/det Δ. Let p_{z,y} be the original joint bin probabilities and g_y(v) the density against m of the event of target bin y jointly with V.

At any v the kernel sees only boundedly many observation bins z, and g_y(v)≤C Σ_{z near v}p_{z,y}. Conversely each z can affect only a set of m-volume O(1). Consequently

    Σ_y ∫ g_y² dm ≤ C′ Σ_{z,y}p_{z,y}²,
    Σ_y m{g_y>0} ≤ C′ #{(z,y) with p_{z,y}>0}.

The same holds for the observation marginal. Replace sums over z in the posterior argument by integrals over m. This proves the same conditional entropy and list results for the exact noisy reading, almost surely for jointly realized inputs and noise. A polynomially growing support radius and polynomial density bound cost only o(n) bits.

For standard Gaussian noise, first condition on |U|≤n. The truncated model satisfies these bounds with polynomial losses. At the true reading the posterior tail weight w=P(|U|>n | V) is at most exp(−c n²) eventually almost surely, by Markov and summability with a small c>0. Failure events of the truncated model transfer to the true model at an additional cost at most P(|U|>n). The true posterior is a mixture of the truncated posterior and a term of weight w. Its ℓ² norm increases by at most w. For fixed 0<q<1 the sum of its q-powers is bounded by N^(1−q)+w^q K^(1−q), where N is the truncated posterior support size and K the full target count, at most exponential in n by compactness. This gives the same list and entropy exponents for q in any closed subinterval of (0,2]. Order zero can fail because a strictly positive Gaussian likelihood preserves all positive-prior bins.

## Sharpness and controls

**Orders above two.** Take independent X₁,X₂ uniform on [0,1] and Y with density 1/(2√y) on (0,1). Observe Z=X₁+X₂ and ask for Y. These satisfy the strict cuts and s=(1,1,1). Splitting the Fourier integral at |ξ|⁻¹ and integrating by parts above that point gives |μ̂_Y(ξ)|=O(|ξ|^(−1/2)). The posterior masses at depth n are 2^(−n/2)(√(j+1)−√j), for 0≤j<2ⁿ. For q>2 their q-powers sum to order 2^(−nq/2), so H_q/n tends to q/(2(q−1)), strictly below one. H_∞/n tends to 1/2. These attain the universal lower bounds from the ℓ² norm. A uniform Y attains the upper bounds.

**Guessing with very low success.** For B guesses and c=C−C_obs, the best posterior success lies between min(1,B·2^(−c−o(n))) and min(1,√(B·2^(−c+o(n)))). The lower bound uses the B largest masses. The upper bound uses Cauchy–Schwarz. In the preceding scalar example, for 1≤B≤2ⁿ, the best success equals √(B/2ⁿ) by telescoping. Uniform Y gives B/2ⁿ. A guarantee of success with a fixed positive probability and a guarantee against one lucky guess are different quantities.

**Why marginal regularity fails.** Take uniform binary Y and form Z from its even-indexed digits, starting at index two. Both marginals are uniform. Given exact Z, the free odd digits give conditional dimension 1/2. A k-bit reading fixes exactly min(k,⌊n/2⌋) of the first n bits of Y. At k=⌊n/2⌋ the actual exponent is 1/2 whereas endpoint interpolation predicts 3/4. The joint law of (Y,Z) has no matching product Fourier bound. Indeed its joint depth-n support occupies only 2^(2n−⌊n/2⌋) cells, contradicting the collision lower bound on support size that would follow from such decay.

## Relation to earlier work

[López and Moreira, Theorem 1.1](https://arxiv.org/pdf/1107.0424#page=2) use the nonempty-subset rank minimum for projections with generic block rotations and dilations. [Haghighatshoar and Abbe, Theorem 2](https://arxiv.org/pdf/1301.6388#page=4) express information dimension and its conditional analogue using expected ranks for independent discrete and absolutely continuous mixtures. The present hypotheses include singular inputs with product Fourier decay. The target is a pointwise posterior statement uniform over precision assignments. Neither comparison establishes novelty.
