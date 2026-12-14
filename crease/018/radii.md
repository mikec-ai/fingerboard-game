---
type: Research Note
title: Study 018 · Symmetric pairs remove the dyadic loss
generated:
  by: openai/codex
  at: '2026-12-14T17:08:08.748Z'
superbee_updated_by: openai/codex
---
# Study 018 · Removing dyadic rounding by adding symmetric pairs

**Proposed bound.** For every binary target of length n in the strict whole-side model of [the all-word draft](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/all-words.tex), a deterministic polynomial-time program generator uses at most

    ((1 + 1/ln 2)/2 + o(1)) n/lg n = (1.22134752044… + o(1)) n/lg n

paid turns. This is a proposed hand proof using the draft's binary survival and terminal fan results. It describes a modified compiler. The original Python implementation does not have this step. No claim about the optimal coefficient, a finite performance improvement, priority, physical layers or external review follows.

[Price audit](price.md) · [Geometry audit](geometry.md) · [Survival audit](density.md) · [Signals draft](../signals/all.md)

## Target

In the existing lanes, let δ=|S|/N be the density of remaining minority requests S among all N lane indices 0,…,N−1. Use the manuscript's margins, sense convention, affine embeddings and parameters L=⌊lg n⌋, s=⌊lg L⌋+1, C=L⁴, P=L−⌊L/⌊√s⌋⌋. Here lg is base two. Consider only sufficiently large L. On finite failures use the draft's singleton fallback.

We need roughly P/a newly addressed minority requests per tail turn for a=lg(1/δ). Binary pairing gives only a power of two, which leaves a large loss in the [charge](price.md). Introduce a factor 2k using k symmetric pairs at widely separated distances. We find translates of that pattern first, then select smaller binary shifts on the set of surviving centers. All orientations are chosen to send the same sign to every addressed site.

Take t=⌊s^(3/4)⌋ and K=⌊√⌊lg s⌋⌋. If 1/K ≤ δ ≤ 1/2, let d be the largest integer ≥0 with 2K·2^d ≤ P/a, then choose the largest k with 2k·2^d ≤ P/a. Thus K≤k<2K, d≥1 for large n, and

    P/a · K/(K+1) < M = 2k·2^d ≤ P/a.

The lower inequality follows from P/a < 2(k+1)·2^d. Compare candidate integers using N^M ≤ 2^P |S|^M. For δ < 1/K use the original method. This small-density portion is priced below.

## A symmetric pattern occurring at many centers

Choose a scale ℓ uniformly in 1,…,t. Write W_ℓ = ⌊N/t^(2ℓ)⌋. At that scale draw independent uniform U,V in 1,…,W_ℓ, and set r=|U−V|. Temporarily permit zero, collisions and nearby distances. Let

    A(c) = Pr[c−r and c+r both belong to S].

For fixed width W, sum this probability over integer c. Substituting c=j+U+V turns the endpoints into j+2U and j+2V in some order. Thus the sum over c equals

    Σ_j ( W⁻¹ Σ_{u=1}^W 1_S(j+2u) )² ≥ |S|² / (N+2W).

The inner averages sum to |S| and are supported on ≤N+2W integers, so Cauchy–Schwarz applies. Only c in 0,…,N−1 contribute. The identity includes both parity classes through j. There is no factor 1/2. Averaging over the scales and then taking k independent draws at the same center gives, by convexity,

    N⁻¹ Σ_c A(c)^k ≥ (δ²/(1+2/t²))^k.

We now force mutually distinct scales and r≥W_ℓ/t. A new draw is forbidden with probability ≤i/t + 3/t after i accepted scales. The second term follows by counting at most 2W_ℓ/t+1 choices of V for each U, since W_t≫t. At distinct scales the larger radius is at least t times the smaller, using W_ℓ ≥ t² W_(ℓ+1). In particular the successive ratios are at least 8. Every radius is ≥W_t/t ≫ N/L⁴ because (2t+1)lg t = o(s) and lg N = L−O(s).

Use conditional expectation to pick each radius deterministically. After i draws let Φᵢ be N⁻¹ times the sum of A(c)^(k−i) over surviving centers, taking the zeroth power as one. The mean of Φᵢ₊₁ before excluding forbidden choices is exactly Φᵢ. As 0≤Φᵢ₊₁≤1, a permitted choice maximizing Φᵢ₊₁ achieves ≥Φᵢ−(i+3)/t. Thus the final center density is at least

    (δ²/(1+2/t²))^k − O(k²/t) = δ^(2k) · (1−o(1/√s))  or higher.

Indeed δ^(2k) ≥ K^(−4K) = s^(−o(1)), while k²/t = s^(−3/4+o(1)). This is uniform over every eligible lane and every S, regardless of the shape of earlier batches. Enumerate all pairs (ℓ,r) and all centers. For fixed ℓ the mass numerator over W_ℓ² is W_ℓ at zero and 2(W_ℓ−r) at 1≤r<W_ℓ. Exact comparisons use common denominator t·Π W_ℓ² with O(tL) bits. Raising to power k gives polynomial bit length. There is no n^k search.

## Connect to the binary pairing argument

Choose a maximum-count cell of width w₀=⌈N/C⌉ among a partition of the final center interval 0,…,N−1, padding the last cell to that width. It has density at least the global one divided by 1+C/N. Thus initial negative log density for binary pairing is at most 2ka+o(1/√s), initial log count is L−O(s), and

    2^d · (2ka + o(1/√s)) ≤ P + o(L/√s).

Apply the draft's binary localization for exactly d pairings, with unchanged global s,C and initial length w₀. In the first-drop argument of §4 the potential starts at most P+o(L/√s). This still bounds concentrations by O(L/s). Total log mass lost through pairings and concentrations is ≤P+o(L/√s), since O(L lg(s)/s+s²)=o(L/√s). The remaining L/√s−o(L/√s) exceeds L/(2√s). Thus the fan supplies at least s² offsets by the existing proof. The subset sums of the binary gaps plus any selected fan base lie in the same w₀-cell, each a center of all k symmetric pairs. Hence D, the total physical binary gap, is ≤6(w₀−1), and T, the largest terminal displacement, is ≤6(w₀−1)+2. Distinct radii and both arms are separated by much more than this width. Therefore the addressed sites across the pairs cannot coincide.

## The extra pivots

Use the draft's B and the binary midpoint H=B+D/2. Let R₁<…<Rₖ be the physical radii, each six times a chosen r. Set U₀=D/2+T<R₁. In a right-to-left phase, write the following world hinges, with all folds moving the right side leftward.

    H, H−(R₁+R₂)/2, H−(R₂+R₃)/2, …, H−(Rₖ₋₁+Rₖ)/2, H−Rₖ.

After the last of these start the d decreasing binary advances of §1 and then the terminal offsets relative to the resulting world maximum. The original first pivot H is replaced by the list above. Reflect the whole phase about H for the opposite direction.

To check the list, measure world depth z below H. Initially z=|x−H| after the first fold. A pivot at depth q updates z to q+|z−q|. For qⱼ=(Rⱼ+Rⱼ₊₁)/2 and q₀=0, the ratio assumption gives qⱼ>2qⱼ₋₁. Each new midpoint therefore hits exactly two straight outer rays. Any previously moved part after the initial fold has depth ≤2qⱼ₋₁. At depth Rⱼ+v, |v|≤U₀, immediately before midpoint j, there are exactly 2j straight preimages, one near each H±Rᵢ for i≤j, at signed displacement ±v with the sign depending on the local slope. This starts directly at R₁. Inverting qⱼ at Rⱼ₊₁+v gives depths Rⱼ−v and Rⱼ₊₁+v. The former uses induction and the latter lies on the two untouched rays. Both are strictly separated from qⱼ. Thus the last pivot at Rₖ is legal and produces identical absolute-distance profiles around all 2k centers on the required band, with no other preimages there.

The ordinary phase argument now applies to each of these profiles. All terminal forward sites are the draft's sites translated by ±Rᵢ, as desired. Every setup hinge and its material preimages are 1 mod 3 because each radius is divisible by six, all binary advances are divisible by three and H≡1 mod 3. Mirrored writes remain in class 0 mod 3. The two extreme selected forward sites require the same ≤2T protection as in §5, so the full span [B−Rₖ−T,B+D+Rₖ+T] fits inside the guards. The first auxiliary hinges and their preimages are within [H−Rₖ,H+Rₖ]. No exterior repair is needed.

## Cost and what remains open

With h≥s² terminal offsets we used k+1+d+h turns to correct h·M requests. Overhead (k+1+d)/h = o(1) uniformly. At eligible density the price per removed site is ≤(1+o(1))·a/P. Below 1/K and above the draft's cutoff the original binary-only estimate is ≤(1+o(1))·2a/P. Both bounds increase as density drops. Integrate over each removed density interval, or assign decreasing ranks as in [the audit](price.md). The price coefficient per lane after multiplying by P is at most

    (1+o(1)) · (∫₀^(1/2) lg(1/u) du + ∫₀^(1/K) lg(1/u) du)
      = (1+1/ln 2)/2 + o(1).

P/L tends to one. The original margin, initialization, bottom classes and tiny residual costs still total o(n/L). This removes the dyadic loss in the proposed construction. It does not show that paying log inverse density separately throughout the process is necessary. The counting lower coefficient remains one.

The initial idea of choosing radii in one common annulus failed because extra preimages survive the folding map. The triangular distribution, decreasing scales and midpoint invariant address these problems separately. The geometry and density reviewers independently checked these steps. Next, stress-test short radii lists, signed terminal placement, concentration and both clipped boundaries. The asymptotic estimates do not guarantee visible improvement at feasible lengths.
