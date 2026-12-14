---
type: Research Note
title: Crease · Independent finite projections and Sidon bounds
generated:
  by: openai/codex
  at: '2026-12-14T21:17:41.271Z'
superbee_updated_by: openai/codex
---
# Independent challenge and sharp Sidon construction

[Campaign](../weights.md) · [Earlier avoidance study](../avoidance.md)

## Finite real weights

The discrete projection survived the challenge. For residual alphabet B of size b containing 0 and minimum nonzero magnitude δ, choose nonnegative integer coefficients in order. At step k every prefix whose final entry is nonzero blocks at most one integer by the closed δ/4 test. There are (b−1)b^(k−1) such prefixes. An integer below b^k remains, and prefixes ending in zero are protected by induction. Thus the sum of the coefficients is below 2b^n for b≥2. The uniform individual bound b^n is sufficient for the Lean theorem. Real comparisons are assumed, with no computability claim for arbitrary real weights.

The standard-library test grid.py independently evaluates signs in the irrational fixtures with integer squares. It checked 119,544 nonzero vectors, then 20,520 closed boxes over all cyclic cuts including repeated labels. With t=√2−1, u=√3−1 it tested convex pairs from both t and u and the triple (t,u−t,1−u) simultaneously. The second fixture uses alphabet {0,1,t,1+t} and a triple (t,t,1−2t). Three failures matter. The closed half-gap admits two blockers. Dropping the wrap padding gives a hit for t at base 12827 and shift 1187. Mixed signs allow exact rectangles even on equal-type words.

The integrated TransferWeights.lean source gives nonempty path sets and avoidance for arbitrary integer node shifts, all strictly positive normalized vectors over a fixed finite real alphabet and a fixed arity cap. The bound is log(card D_n) > s_n log M_n for each prescribed 0 < s_n < 1. At fixed s the stability radius may depend on the vector and works across all shifts, relative to the positive simplex. The theorem does not give a common radius as s tends to one. Dimension, Fourier decay, the probabilistic choice and Sidon results are outside this formalization. This review checked source quantifiers independently of the build.

## Higher sums

[Cruz, Question 1](https://arxiv.org/pdf/2411.06302v1#page=2) asks the maximal Fourier dimension of a real Sidon set. We interpret sums up to permutation, as swapping the two summands always preserves the total. Cruz also states attainment at 1/2 in Theorem 2. We derived both bounds independently. In the construction proof of Lemma 7, pairing two different labels does not by itself put four points into one cell. For a and b distinct, the four numbers a+.1, b+.4, a+.2, b+.3 give equality across two cells. Treat this as a limitation of that inference.

The hand draft Sidon.tex gives a sharp d/h for B_h in Euclidean dimension d. Partitioning μ and expanding a nonnegative convolution sum rules out μ̂ in L^(2h). For attainment the [finite-field moment curve](https://arxiv.org/pdf/1302.0071#page=3) forces paired multisets at each coordinate. Disjoint classes indexed by longer and longer old prefixes recover full path multisets. Random translations add independent functions of individual earlier symbols, so paired symbols cancel exactly. Conditioning on one level turns every singleton occurrence in the moment expansion into a rapidly decaying factor. Counting the remaining tuples gives all Fourier exponents below d/(2h). Replacing the early cube Fourier bound by this direct argument avoids a loss above dimension 2h.

The finite controls in sidon.py enumerate fields including dimension 5, check 120 unordered pair sums separated even with independent closed tails, then produce a rectangle on deleting the prefix classes. Of 256 fourth-moment tuples, all 192 with a singleton cancel under independent signs. Sharing the random functions across coordinates breaks this test. The examples exercise particular finite steps only.

## Screening

- [Bailleul–Riblet, Question 1](https://arxiv.org/pdf/2503.22630#page=13) as printed follows from [Körner, Theorem 2.6](https://www.numdam.org/item/10.5802/aif.2464.pdf#page=7) at q=2. The paper also quotes this as Theorem 2.1. Exclude it from a count of new answers.
- [Bright, Question 36](https://arxiv.org/pdf/2611.17198#page=11) is a broad motivating question answered negatively in the discussion there. Exclude it too.
- [Denson, pp. 10–11](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/58C80D64A8D5F5FAD55A7E051335118B/S0308210525100978a.pdf/large-salem-sets-avoiding-nonlinear-configurations.pdf#page=11) discusses the general integer-equation gap. The higher-sum argument is for a particular equation family. For the squared-difference problem, [Kuca–Orponen–Sahlsten, Theorem 1](https://arxiv.org/pdf/2110.15065#page=1) already forces the pattern. Use a Cartesian product of two separated compact pieces of dimension sufficiently near one. The two coordinate pairs are disjoint and the increment is nonzero. Exclude this problem as well.

This is an internal mathematical audit. It does not establish priority or external review. The lead owns integration and synchronization.
