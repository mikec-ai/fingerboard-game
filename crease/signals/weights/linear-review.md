---
type: Research Note
title: Crease · Independent check of summand and linear observation claims
generated:
  by: openai/codex
  at: '2026-12-14T21:41:58.109Z'
superbee_updated_by: openai/codex
---
# What a linear observation determines

14 December 2026 · Internal proof review of [Dot’s extensions](../avoidance/sum-fiber-extensions.md) at Superbee versions `76c4d57952ff` and `c5c194779467` and the [summand lemma](../avoidance/atomless-summands.md). All three arguments hold with the stated quantifiers. Priority remains open. The [Sidon draft](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights/Sidon.tex) and its separate Lean proof cover earlier claims.

## A direct proof for each fixed observable

Let independent inputs Xᵢ in ℝ^(rᵢ) have laws μᵢ and let S=LX=ΣLᵢXᵢ in ℝᵈ. Write Bᵢ=Lᵢᵀ, with Lᵢ injective. Assume 0<pᵢ≤1, Σpᵢrᵢ=d, dim V≤Σpᵢ dim BᵢV for every subspace V of ℝᵈ, and μ̂ᵢ in L^(2/pᵢ). For a fixed linear map T the dichotomy is exact.

- If T vanishes on ker L then T=AL for some A. Its conditional law given S=z is a point mass at Az.
- Otherwise the conditional law of TX is atomless for S-almost every z. In particular, even a measurable rule guessing TX from S has success probability zero.

Put Fᵢ=|μ̂ᵢ|² and qᵢ=1/pᵢ. [Bennett, Carbery, Christ and Tao, Theorem 1.15](https://webhomes.maths.ed.ac.uk/~carbery/analysis/papers/Carbery/bcctfinal.pdf#page=6) bounds the integral of the product Fᵢ(Bᵢξ) by C times the product of their L^qᵢ norms. Thus S has an L² density f. The same bound holds for independent translates of the factors.

Choose a scalar row τ=(τᵢ) of T at distance δ>0 from the row space of L. For its conditional law k_z given S=z, weighting the product law by exp(−2πitτX) and pushing forward by L gives the density f(z)k̂_z(t). Plancherel gives

    ∫ f(z)² |k̂_z(t)|² dz = ∫ ∏ᵢ Fᵢ(Bᵢξ+tτᵢ) dξ.

For h blocks, at least one argument has length ≥δ|t|/√h, since the concatenation has length ≥δ|t|. Bound the right side by the sum of h Brascamp–Lieb bounds, in term i cutting Fᵢ down to that tail. Each tends to zero, including when qᵢ=1. Averaging over [−R,R] gives in the limit

    ∫ f(z)² (k_z ⊗ k_z){(x,y) : x=y} dz = 0.

Indeed the averaged characters converge boundedly to the diagonal indicator. Fubini applies to the measurable probability kernel and the integrable weight f². An atom of TX would project to an atom of τX. The exceptional observations may depend on T. Countably many fixed T can be treated simultaneously.

## Two checks on the hypotheses

For a single block Xⱼ the exact condition for atomlessness is that im Lⱼ intersect the sum of the other images in a nonzero vector. This is precisely when the projection onto that block does not vanish on ker L. Full spanning by the other blocks suffices, and can be stronger than needed.

For example take L((U,V),W,Z)=(U+Z,V,W+Z) with independent blocks and p=(1,1/2,1/2). The inequality follows by Cauchy–Schwarz in the third frequency for the W and Z factors, then integration against the first factor. The other two images span only a plane. The observation gives V exactly, yet the pair (U,V) has atomless conditional law.

The independent digit test agrees with Dot’s later addition. Dropping the input condition fails even with a bounded output density. Split independent fair binary digits between X (even positions) and Y (odd positions) with zeroes elsewhere. Then X+Y is uniform on [0,1], and reading its even digits recovers X almost surely. Neither input meets any finite Fourier integrability hypothesis. Indeed |μ̂_X(4ⁿ)| = |μ̂_Y(2·4ⁿ)| = ∏_{j≥1} cos(π4^(−j)) > 0 by the digit expansion. Uniform continuity gives disjoint intervals of fixed length with a positive lower bound.

## What the other claims add

- **Dimension.** For k selected blocks in Dot’s sum model, inside |t|≤2R the integral is bounded by a constant times R^(kd−a+max(d−b,0)) log(2R). The outside gives R^(kd+d−A). These imply the stated energy range, with a countable approach to its endpoint. The [single-coordinate bound](fibers.md) is the case k=1. For the full fiber omit one block. The omitted exponent is <d, so the minimum equals A−d. If carrier upper box dimensions match the limiting exponents, cover the product at scale r by at most r^(−A−ε) cubes. Each projects into a set of volume O(r^d). Integrating the slice covering cost of order A−d+2ε gives O(r^ε), summable on dyadic scales. Absolute continuity transfers this upper bound to typical sums.
- **Fixed translations.** With |μ̂|² ≲ (1+|ξ|)^(−a), finite b-energy for ν, 0<a,b<d and a+b>d, the two-input argument even gives finite conditional energy at γ=a+b−d. Indeed 0<γ<a and the remaining weight at infinity is exactly |ξ|^(b−d). Arbitrary Salem carriers generally supply only exponents approaching the dimension. [Mattila, Theorem 1.2](https://www.acadsci.fi/mathematica/Vol42/vol42pp0611-0620.pdf#page=2) states the no-rotation conclusion for dimension sum above 2d−1. This comparison alone does not establish priority.
- **Shared offset.** The added three-line argument works. After rescaling the shifted lines u=0, v=0 and u+v=±1 meet only in transverse pairs. Their local singularities integrate, and tails have summable dyadic size R^(2−D). The conditional bound D−2 follows by energy. Equality for matching box dimensions uses a single observation law with witnesses reaching the required exponents.
- **Every slope.** Each fixed nonzero t gives two atomless coordinate laws on x+ty=z. Within-pair equality is null by independence before conditioning. There are continuum many pairwise disjoint pairs for almost every such z. The exceptional set may vary with t. Existence of four distinct points therefore holds for every t.

## Editorial decision

Use the ordinary sum version in the next revision of §2 and derive the disjoint-representations claim on the last page from it. For independent copies with μ̂ in L^(2h), each input is atomless since μ convolved h times has a density. A typical conditional joint law on the Borel fiber therefore gives full mass to tuples with distinct entries. Each previous tuple excludes only finitely many values per coordinate, a conditional null set. This permits arbitrarily many disjoint tuples. Atomlessness of one coordinate already rules out countable fibers.

In fact one gets a Cantor family of disjoint tuples. Start in a compact subset of positive conditional mass on the distinct-entry fiber. At each level pick two tuples from the support of the restriction to each current piece, avoiding every coordinate already picked at that level. Shrink to positive-mass compact children with diameters tending to zero and pairwise disjoint coordinate neighborhoods across the whole level. Each infinite path gives one tuple in the original compact set. Paths splitting at any level share no coordinate.

Keep the general observation result separate from the construction attaining d/h. No sharpness claim for arbitrary maps follows.

## Integration

The [fixed-map proof](linear.md) passed the follow-up review, including the empty subset, exact local dimension, repeated target rows and the spectral counterexample. The ordinary-sum application expressly assumes h≥2. At h=1 the observation reveals the entire input.

A related observation on [Dot’s nonlinear example](../avoidance/nonlinear-observations.md) concerns the equality b+pD=1. Suppose the Y carrier lies in a compact b-regular set E. The periodically retained ternary digits form a compact set F with O(r^(−pD)) covering numbers. Thus E×F has finite one-dimensional Hausdorff measure, and both coordinate projections are Lebesgue null. It is purely 1-unrectifiable. For a Lipschitz curve, on the preimage of E×F the derivative of each coordinate vanishes almost everywhere by the one-dimensional area formula. The length formula gives zero length for the corresponding image. The [Besicovitch–Federer projection theorem](https://arxiv.org/pdf/2511.12636#page=1) now gives Lebesgue measure zero for λE+F for almost every scalar λ, by parametrizing nonvertical directions by slope. Hence the second reading and the planar observation are singular after almost every nonzero rescaling of Y. This does not classify a prescribed slope, including λ=1. See [Shmerkin, Theorem A](https://arxiv.org/pdf/1510.07596#page=3) for the regular carrier hypothesis.
