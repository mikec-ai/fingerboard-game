# A finite integer proof of the two-band lemma

This alternative proves the [same statement](energy.md) by counting alone. The only approximate step is a controlled enlargement of a window. All decomposition multiplicities are exact.

Suppose A occupies a fraction α of W consecutive integers and a=log₂(1/α), with log₂ W ≥ 16+2³⁰(a+1). Call a quadruple coherent when its first two entries sum to its last two. The number of ordered coherent quadruples in an interval of n integers is

    Dₙ = n² + 2 Σ_{i=1}^{n−1} i² = (2n³+n)/3.

Let Mₙ be the largest coherent quadruple count in A within any n consecutive positions, divided by Dₙ. Then Mₙ≤1 and M_W≥α⁴/2 by Cauchy–Schwarz on the fewer than 2W possible sums. Also Mₙ≥α⁴/32 at every n≤W. Partition the W positions into width-n intervals padding the last, with total width at most 2W, and apply the same argument in one interval of density at least α/2.

**Mixed bound.** For four subsets of integer intervals of length m, all with self-count at most MₘDₘ, the number of coherent quadruples drawn one from each is at most MₘDₘ. Indeed take the inner product of the first and second pair-sum histograms. Each squared norm counts equality of two sums from a pair of sets and hence, by rearranging, equality of a difference from one set with a difference from the other. Each difference histogram has squared norm equal to its self-count. Apply Cauchy–Schwarz twice.

**Choose a scale.** Take η=10⁻⁶, J=⌈2²²(a+1)⌉, nⱼ=⌊W/2^(24j)⌋. For some j<J, n=nⱼ and m=nⱼ₊₁ satisfy Mₙ>(1−η)Mₘ. Otherwise M_W≤exp(−ηJ)<α⁴/2. Put S=n/2. Since 24J+2≤2³⁰(a+1), we have S≥W·2^(−2³⁰(a+1))≥2¹⁶ and 1≤m≤n/2²⁴.

**Enlarge by one fine window.** In a maximizing n-window translate its points to a set A′⊆{0,…,n−1}. For each coherent X in A′ count decompositions X=Y+Z, where Z is any coherent quadruple in {0,…,m−1}. There are exactly Mₙ Dₙ Dₘ decompositions, with Y coherent in {1−m,…,n−1}. For each fixed Y, coordinate i of Z must belong to (A′−Yᵢ)∩{0,…,m−1}. This is a translate of a subset of A in a width-m interval, so the mixed bound gives at most Mₘ Dₘ choices. Since

    D_{n+m−1}/Dₙ ≤ (1+m/n)³ ≤ 1+4m/n < 1+η,

the sum, over all such Y, of deficits below Mₘ Dₘ is less than 2η Mₘ Dₘ Dₙ.

**Force the two bands.** Restrict to Y=(z−t,z+t,z−u,z+u) for integers

    0.47n ≤ z ≤ 0.53n,   0.051n ≤ t ≤ 0.054n,   0.41n ≤ u ≤ 0.44n.

Every such Y is in the permitted window. There are at least (0.05n)(0.0025n)(0.025n)>3η Dₙ distinct choices, using n≥2¹⁷. Even charging all deficits to these Y leaves more than η Mₘ Dₘ Dₙ decompositions. Each X occurs at most Dₘ times. Its first and second pair radii differ from t and u by at most m/2. They therefore belong respectively to [0.10S,0.11S] and [0.80S,0.90S], and both pairs are in increasing order.

Let Hᵢ(v) count increasing pairs from A′ in band i with sum v. We obtain

    Σᵥ H₁(v) H₂(v) > η Mₘ Dₙ ≥ (η/2) Mₙ Dₙ,

where the latter inequality follows from the decomposition upper bound Mₙ≤(1+η)Mₘ. Each Σᵥ Hᵢ(v)²≤Mₙ Dₙ. If one count at each sum were less than B=(η/8)n√Mₙ, then summing B(H₁+H₂) and using Cauchy–Schwarz gives at most 2B√(2n Mₙ Dₙ)≤(√3 η/4) Mₙ Dₙ, impossible. Thus some v gives at least B≥2⁻⁴⁰ α² S distinct radii in each band. Undo the translation and use half the common sum as center.

This finite hand proof does not use monotonicity of Mₙ, which is not assumed for discrete windows. The lower density bound after padding is needed precisely to avoid any cumulative multiplicative loss.

Run `python3 -B crease/signals/height/review/integer.py` from the checkout. It enumerates every nonempty subset in widths one through seven and fine widths one through min(4,n). All 972 decompositions have the stated multiplicity and mixed-count bound. Omitting the left enlargement would drop some terms in 522 cases, beginning with A={0} at n=m=2. The script tests the counting identities on small sets. None of those sets meets the large-width hypothesis.
