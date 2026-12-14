# Approximate arithmetic progressions with exact reflection symmetry

14 December 2026 · Written argument with a [Lean variance bound](Variance.lean) · [Exact arithmetic checks](check.py) · [Underlying equal-sum argument](../../height/review/discrete.md)

Can we slightly perturb equally spaced points into a set of integers while keeping each opposite pair exactly equidistant from a common center? For example, **0, 5, 9, 14** is within 1/8 of a gap of the progression −0.5, 4.5, 9.5, 14.5. Both opposite pairs sum to 14. The entries 0, 3, 6, 10 also approximate a progression to this accuracy, but the sums are 10 and 9.

The argument here gives a parity distinction for a variant of the approximate van der Waerden and Szemerédi problems. For a fixed even length and fixed positive relative tolerance, there is a **polynomial** bound in the number of colors for exactly symmetric approximants. For every odd length at least three a polynomial bound is impossible. The even result also applies to sets sparse enough to have no genuine three-term progression.

This uses a variance argument in addition to the discrete energy decomposition. The previously stated two-band conclusion gives neither arbitrary precision nor all the required pairs. Lean verifies the finite matrix extraction in Step 2. The application from integer sets through to the final progression is a written argument. We make no priority claim or assertion that this settles a previously posed conjecture.

## Problem and comparison

In [Rödl and Sales, Definition 1.2](https://arxiv.org/pdf/2102.04651#page=2), an approximate progression consists of points each closer than ε times the gap to the corresponding place on a regular progression. Here we **also** require opposite points to have precisely the same sum. If the target length is odd, this forces the middle point to equal half that sum.

For fixed length and sufficiently small ε their [one-dimensional upper bound in Theorem 1.7](https://arxiv.org/pdf/2102.04651#page=3) for sets avoiding ordinary approximants has the form N^(1 − c / log(1/ε)), with c depending on the length. We obtain that exponent form for avoiding the more constrained even configurations. This is a different target. Their Theorem 1.3 concerns a different parameter regime, including sharper length dependence for fixed colors in the ordinary problem. Compare also [Fraser, Shmerkin and Yavicoli, Theorem 1.1(b,c)](https://arxiv.org/pdf/1910.10074#page=3) for dimension bounds including stronger small-ε dependence for ordinary avoidance. Rounding a real set to integers can destroy exact reflection. No dimension bound for arbitrary real sets follows here.

## Finite theorem

Let A occupy a fraction α > 0 of N consecutive integers. Fix an integer k ≥ 2 and 0 < ε ≤ 1/8. Use

    a = log₂(1/α)
    L = ⌈2²⁰ k² / ε⌉
    η = 1/(2¹⁸ k)
    J = ⌈2²⁰ k(a+1)⌉.

If N ≥ L^J, there are integers n = ⌊N/Lʲ⌋ and m = ⌊n/L⌋ for some 0 ≤ j < J, with the following properties.

* There are at least α²n/192 distinct centers μ, all integers or half-integers. For each center at least n/(16k) positive integer gaps Δ in [n/(8k), n/(4k)+1] work.
* For every such center and gap one can independently choose a pair from A for each i = 0,…,k−1. Each pair has the form μ ± rᵢ with |rᵢ − (i+1/2)Δ| < εΔ. There are at least α²m/64 options per pair. All 2k sites are distinct.
* Counting increasing tuples once even when several gaps fit, there are at least (n/3)(α²m/32)ᵏ such tuples.

A gap describes the ideal progression. The actual gaps can vary. All counts refer to the selected scale. In particular the lower bound on the number of tuples uses n and m, which can be far smaller than N.

## Proof

### 1. Find a scale with a small total deficit

Write E(B) for the number of ordered quadruples in B satisfying x₁ + x₂ = x₃ + x₄. A length-b interval has D_b = (2b³ + b)/3 such quadruples, by squaring and summing the triangular histogram of pair sums. Let M_b be the maximum of E(A ∩ I)/D_b over length-b intervals I.

Cauchy–Schwarz on fewer than 2N pair sums gives M_N ≥ α⁴/2. For 1 ≤ b ≤ N, dividing into length-b intervals and padding the last gives one of density at least α/2, hence M_b ≥ α⁴/32. Also M_b ≤ 1.

For the widths ⌊N/Lʲ⌋ there is a consecutive pair n,m with M_n > (1−η)M_m. Otherwise M_N ≤ exp(−ηJ) ≤ exp(−4(a+1)) < α⁴/2. Here 1 ≤ m ≤ n/L. Write Λ = M_m D_m.

Translate A in an interval attaining M_n to B ⊆ {0,…,n−1}. Count decompositions X = Y + Z, with X an equal-sum quadruple from B and Z any such quadruple in {0,…,m−1}. There are M_n D_n D_m decompositions. Each Y is an equal-sum quadruple in {1−m,…,n−1}.

For fixed Y each coordinate of Z lies in a translate of a subset of A inside an m-window. Thus at most Λ choices work. Indeed, for two such sets P,Q the squared norm of the pair-sum histogram is the inner product of their two individual difference histograms. This is at most √(E(P)E(Q)) ≤ Λ. A second Cauchy–Schwarz gives the same bound for the mixed count on four sets.

Since D_(n+m−1)/D_n ≤ (1+m/n)³ ≤ 1+4m/n ≤ 1+η, summing Λ minus the actual counts over all Y gives a nonnegative deficit less than 2ηΛ n³. This is the [finite decomposition](../../height/review/discrete.md). No monotonicity of M_b is needed.

### 2. Many radii at one fine sum

Let z range over the integers from ⌈n/4⌉ to ⌊3n/4⌋−1 and t,u over T = {1,…,h}, where h = ⌊n/4⌋. The vectors

    Y = (z−t, z+t, z−u, z+u)

are distinct and admissible for that deficit sum. For fixed z define f_t(s) for s = 0,…,2m−1 to count pairs of integers p,q in [0,m) with

    p + q = s,       z−t+p ∈ B,       z+t+q ∈ B.

The number of decompositions for Y is exactly the inner product ⟨f_t,f_u⟩. In particular ‖f_t‖² ≤ Λ. Write F for the mean of f_t over t. The sum of deficits at z is h²(Λ − ‖F‖²). At least n/6 choices of z satisfy

    Λ − ‖F‖² ≤ 512ηΛ = Λ/(512k).

Indeed there are at least n/3 choices and h ≥ n/5. Even n/6 exceptions would cost more than 2ηΛ n³.

Fix one such z. The mean of ‖f_t−F‖² over t is at most Λ − ‖F‖². Call t bad at s if f_t(s) < F(s)/2, with bad fraction b(s). Consequently

    Σ_s b(s) F(s)² ≤ 4 mean_t ‖f_t−F‖² ≤ Λ/(128k).

Keep those s with b(s) ≤ 1/(16k) and F(s) ≥ √(Λ/(16m)). The first cut removes at most Λ/8 of squared mass and the second removes at most 2m·Λ/(16m) = Λ/8. The retained F(s)² sum to more than Λ/2.

A width-m interval containing βm points of A would give M_m ≥ β⁴/2. Thus every f_t(s) and F(s) is at most (2M_m)^(1/4)m, by counting possible first entries. There are at least

    Λ / (2√(2M_m) m²) ≥ α²m/32

retained sums for this z, using D_m ≥ 2m³/3 and M_m ≥ α⁴/32. For each retained sum all good radii have at least F(s)/2 ≥ √(Λ/(64m)) ≥ α²m/64 choices.

### What Lean verifies

[Variance.lean](Variance.lean) treats any finite nonnegative rational matrix f with row and column sets T,S and column means F. In the proof above the last column, s = 2m−1, is always zero. Keep it so that |S| = 2m. Use K = k, E = Λ and d = α² in the formal statement.

* `Midpoint.weighted_bad_rows` proves the weighted bad-row bound with its exact factor four, given each row’s squared norm is at most E.
* `Midpoint.retained_mass` uses 512K(E − ‖F‖²) ≤ E to verify both cuts leave more than E/2 in squared mass.
* `Midpoint.retained_count` also requires d²m³ ≤ 48E and f_t(s)⁴ ≤ 3mE. These follow on paper from M_m ≥ α⁴/32, the maximum local density bound above, and D_m ≥ 2m³/3. It yields **more than α²m/24** retained sums, implying the stated α²m/32. For each such sum all but at most a fraction 1/(16k) of the offsets provide at least α²m/64 choices.

The hypotheses connecting these matrices to actual interval counts, the simultaneous choice of offsets below, and the counting and Ramsey consequences remain hand arguments. Rebuild and audit the module with the [campaign verifier](../verify.py).

### 3. Force all odd half-multiples simultaneously

Fix z and a retained s. For a real d in [n/(8k),n/(4k)] try tᵢ = ⌊(i+1/2)d⌋. These integers all lie in T. A bad t excludes less than four units of d-length in total. To see this, put v = i+1/2. If ⌊vd⌋ = t then

    4kt/n ≤ v < 8k(t+1)/n.

The ratio of the bounds is at most four. For each eligible v the excluded interval has length at most 1/v. Summing over unit-spaced half-integers gives at most 2 + ln 4 < 4, by bounding the first term by two and integrating 1/x over the remaining range.

The excluded length over all bad t is therefore at most 4h/(16k) ≤ n/(16k), at most half the available length. The remaining real d give at least n/(16k) distinct integer gaps Δ = ⌈d⌉, since each rounded value comes from a set of length at most one.

Choose any such d and one of the available pairs at each tᵢ. Their common center is μ = z + s/2 in the translated coordinates. The right radius is tᵢ + (q−p)/2. Its distance to (i+1/2)Δ is less than

    m/2 + 1 + k < ε n/(8k) ≤ εΔ,

by n ≥ L and 1 ≤ m ≤ n/L. This also makes all the target intervals disjoint and all radii positive. Different p give different radii at fixed s. Undo the translation. Since each μ occurs for at most m choices of (z,s), there are at least (n/6)(α²m/32)/m centers.

For the tuple count take only one gap for each (z,s). Each retained s gives at least (F(s)/2)ᵏ increasing tuples, with center determined by the outer two points. The power-mean inequality, padding to 2m entries with zeros, gives at least

    (n/(6m)) 2^(−k) (2m)^(1−k/2) (Λ/2)^(k/2)
      = (n/3) (√(Λ/(16m)))ᵏ
      ≥ (n/3) (α²m/32)ᵏ.

The division by m accounts for repeating the same tuple at different coarse centers. This proves the theorem.

**Beyond equally spaced targets.** The same centers work for any prescribed list of positive radii in [1/2,k−1/2] separated by at least one, scaled by a suitable gap. The gaps may depend on the list. The exclusion proof used only the minimum, maximum and spacing. A subset of a symmetric set can therefore approximate any fixed finite centrally symmetric shape lacking its center, after normalizing the shape. First dilate until the least positive radius is at least 1/2 and successive radii differ by at least one. Then increase k if needed to fit the outermost radius. The next section explains the role of the missing center.

## Consequences and limitations

1. **Fixed k and ε.** If a set avoids these symmetric 2k-tuples then log₂ N < (2²⁰ k(a+1)+1)log₂ L. In particular its size is at most 4 N^(1−1/(2²⁰ k log₂ L)). For r colors substitute α ≥ 1/r, obtaining the polynomial threshold L^⌈2²⁰ k(log₂ r+1)⌉.
2. **Smaller errors.** Fix k ≥ 2 and C > 0 independently of N. Given α ≥ exp(−C√(ln N)), put ε = exp(−c√(ln N)) for c = 2⁻²⁴/(k(C+1)). Then J ln L ≤ (C/(16(C+1)ln 2) + o(1)) ln N < (ln N)/2 for sufficiently large N. Consequently m ≥ ⌊√N⌋ and n ≥ Lm. The gap is at least √N and the relative error tends to zero. This applies even to some sets free of genuine 3-term arithmetic progressions.
3. **Odd lengths.** Exact symmetry of an odd tuple of length at least three forces an actual 3-term progression, using the middle point and any opposite pair. Here is the obstruction in full. For a positive integer b, let q = 2ᵇ and N = (2q)ᵇ. Color integers from 0 to N−1 by the upper-half flags of their b base-2q digits and the sum of squares of the digits reduced modulo q. At most 2ᵇ(1+b(q−1)²) ≤ 2⁴ᵇ colors occur. A monochromatic equation x + z = 2y lets us subtract the common upper-half offsets. The remaining digits have no carries, so their vectors satisfy the same equation coordinatewise. Equal squared norms force all three to coincide. This is the sphere method behind [Behrend-type constructions](https://arxiv.org/pdf/2406.12290#page=2). With b = ⌊(log₂ r)/4⌋ it gives a lower bound exp(Ω((ln r)²)) for odd lengths. The largest class has α ≥ 2⁻⁴ᵇ ≥ exp(−4√ln N), qualifying for item 2 on this sequence. Its symmetric approximants must have even length and a center outside the class.

## Prior art and what it supplies

* [Rödl and Sales, Proposition 2.1](https://arxiv.org/pdf/2102.04651#page=4) selects one point per cluster. That supplies accuracy but selected points need not have equal opposite sums. For any fixed number of points the ladder xᵢ = Qi + i² with sufficiently large integer Q approximates a progression as closely as desired. Equality of two pair sums forces equality of both the index sums and the sums of squares, hence the same unordered pair. This refutes the shortcut of extracting a symmetric quadruple from an arbitrary approximate progression.
* [Martin and O’Bryant, Theorem 1.1](https://arxiv.org/pdf/math/0410004#page=3) study the size of a symmetric subset of a measurable set. A large reflection intersection alone does not locate pairs at all the required radii. For example, take two short blocks at opposite ends of a long interval. At their global center the radius ratio is close to one, inadequate for a four-term pattern. Another center could still work.
* [Cladek and Tao, Theorems 1.3–1.4](https://arxiv.org/pdf/2012.02747#page=2) illustrate induction on scales for additive energy with regularity hypotheses. Here the input is an arbitrary finite set of integers and the goal is a common sum with many representatives at prescribed distances.
* [Fraser and Yu, Theorem 2.1](https://arxiv.org/pdf/1905.05034#page=2) give power-size absolute errors for ordinary approximants under a different density hypothesis. [A 2026 preprint on exact progressions](https://github.com/openai/math/tree/main/preprints/Quasipolynomial-Bounds-for-Arithmetic-Progressions-September-23-2026) concerns exact progressions at higher densities. Our proof does not invoke either result. We make no assertion about the status of the reciprocal-sum conjecture.
* I found no immediate deduction of the two-band quantitative guarantee from these sources. This was a targeted search. It leaves prior publication of this variant unsettled. The next comparison is whether the stronger small-ε dependence in the ordinary avoidance problem can be retained with exact equal sums. The argument here loses a fixed factor of normalized energy at a bad scale. It does not show that this factor tends to zero with ε.

## Controls

Run `python3 -B check.py` here, with assertions enabled. Only the standard library is needed.

* Independent start-and-gap elimination finds 0, 3, 6, 10 as a minimum-diameter failure of exact symmetry among four-site 1/8-approximants. A gap of 10/3 and start −1/3 fit. A 19-point perturbed progression has distinct unordered pair sums.
* The local histograms, mixed bound, variance estimate and bad-radius inequality were checked in 7,659 cases, including 4,504 with positive variance. A separate rational interval computation checked 69,544 exclusions. The maximum sum of lengths seen for one forbidden radius was two.
* Exhaustive pair scans verified the colors at b = 2,3. For N = 4,096 there were 704 nonempty classes and the largest had 15 sites.
* For k = 2 and ε = 1/8 use all even sites of [0,N), with N = 2^104857600. The checker represents this length as an integer, uses the interval and parity formulas for counts, and verifies the scale hypothesis and literal witnesses. At j = J−2 the actual widths are 2⁵⁰ and 2²⁵. N−2 has the same density and misses the sufficient threshold. This structured example exercises the quantitative scale without enumerating the enormous input. It checks neither all centers nor arbitrary large sets.
