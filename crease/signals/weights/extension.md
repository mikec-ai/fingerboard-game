---
type: Research Note
title: Prescribed infinite families of weights
generated:
  by: openai/codex
  at: '2026-12-14T21:07:07.316Z'
superbee_updated_by: openai/codex
---
# Prescribed infinite families of weights

14 December 2026 · [Campaign](../weights.md)

Written proof candidate. Use the safe digit definition and random transfer in §2 of [the frozen paper](https://github.com/mikec-ai/fingerboard-game/blob/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance/Salem.tex). A nonconstant solution is forbidden, even if some inputs repeat.

## A sufficient condition

Fix an integer r≥1 and α>0. Let T be any collection of convex weight vectors of lengths v≥2, all entries ≥α, summing to one. Thus v≤1/α. Assume that along integers H tending to infinity there are r numbers θ₁,…,θᵣ in [−1,1], allowed to change with H, with the following property. For each t∈T one can find integers 1≤q≤H and affine-linear integer polynomials Pₗ in r variables with coefficients of absolute value ≤H such that

    maxₗ |tₗ − Pₗ(θ)/q| ≤ H^(−L(H)),     L(H) → ∞.

The same θ and error bound work throughout T at each such H. The denominator may depend on t. There is a compact Salem set of dimension one in [0,1] on which the only solutions of x₀=∑tₗxₗ for t∈T are constant. For every 0<s<1 the same forbidden family has an s-Ahlfors regular compact Salem avoider.

This includes arbitrary finitely many given real weights alongside these families by adding generators. Independent denominators per entry bounded by H are equivalent after enlarging H by a fixed power, since arity is bounded. One can also approximate by rational combinations of any fixed finite basis of a real number field, after a fixed scaling of the generators. No separation between polynomial evaluations is assumed.

## Proof

Fix 0<ε<1/10. Choose k with (1+ε)^k>2R for R=binomial(k+r,r), possible since R is polynomial in k. Along the given heights take integers h→∞ with h^(2k+1)≤L(H). Put

    m=H^h,    nⱼ=h^(2j+1),    ρⱼ=H^(−nⱼ)     (0≤j≤k).

In particular nⱼ₊₁=h²nⱼ. Constants below may depend on ε,r,α,k. All asymptotic estimates are uniform in the generators and j.

**An alphabet at one resolution and an error cover at the next.** Let Sⱼ consist of evaluations at θ of all degree ≤j integer polynomials with coefficient bound m. Write Nⱼ for the largest cardinality of a ρⱼ-separated subset. Then N₀≥m and Nₖ≤(2m+1)^R≤m^(2R). Hence some j<k has Nⱼ₊₁≤Nⱼ^(1+ε). This works despite the change of resolution, since the final bound counts formal polynomials. Choose an alphabet B of N=Nⱼ separated elements from Sⱼ, all of magnitude ≤Rm. Fix one polynomial representative per symbol and set n=nⱼ and ρ=ρⱼ.

All scalar errors b₀−∑tₗbₗ and differences b−b′ of symbols are covered by at most N^(1+2ε) intervals of radius H^(−h²n/2). To see this, approximate the weights as in the assumption and clear q. This incurs error ≤vRmH^(−L(H)) in the original units. The cleared error is a polynomial of degree ≤j+1 and coefficient bound C Hm, with C depending only on r and α. Differences use q=1. Partition this coefficient box into O(H^R) translates of subsets of the box of bound m by cutting each coordinate into integer blocks of length at most 2m+1. Within each translate use a translated maximal ρⱼ₊₁-separated net from the smaller box's evaluations, of size ≤Nⱼ₊₁. Dividing by q and adding the approximation error gives radius at most ρⱼ₊₁+vRmH^(−L(H))≤H^(−h²n/2). Counting at most H denominators gives O(H^(R+1))Nⱼ₊₁≤N^(1+2ε) intervals since N≥H^h.

**A shell gives a quantitative lower bound.** Among words in Bⁿ retain the largest class W whose squared norms lie in the same bin of width αρ²/2. At most 1+2nR²m²/(αρ²)=H^O(n) bins are needed since n≥h. Thus |W|≥N^(n(1−ε)) for large H. For a nonconstant tuple of words put g=w₀−∑tₗwₗ. The norm identity gives

    αρ² ≤ ∑tₗ‖wₗ−w₀‖²
        = ∑tₗ‖wₗ‖² − ‖w₀‖² + 2⟨w₀,g⟩
        ≤ αρ²/2 + 2nRm‖g‖∞.

Therefore ‖g‖∞≥H^(−4n) for sufficiently large H, because n≥h. Differences of distinct words obey the same bound.

**Project the finite cover.** The vectors just bounded lie in at most D=N^(n(1+2ε)) product boxes of sup radius H^(−h²n/2). In each occupied box choose one actual such vector. For a linear functional P with independent uniform coefficients in [0,1], conditioning on all but a largest coordinate gives

    Pr(|P(g)| ≤ τ) ≤ 1/(2D),    τ=H^(−4n)/(4D)

for every representative. A union bound gives one P passing all these tests. For any true error or difference, moving to the representative costs at most 2nH^(−h²n/2)<τ/2 after projection, since D≤H^O(hn). Hence every nonconstant error and every distinct difference has projected magnitude >τ/2.

**Digits.** Scale the projections of W by 32/τ after subtracting their minimum, then floor. The resulting labels are distinct. Before flooring, errors for nonconstant tuples have magnitude >16. Arbitrary points in the closed label intervals change them by at most two. With J the largest label plus one, take M=ceil(2J/α)+2. In a cyclic shift equal wrap indicators cancel. Unequal indicators have error magnitude ≥α, so the wrap correction dominates the unshifted error of magnitude ≤J. These digits are safe for all of T.

Finally M≤C nRm H^(4n) D≤H^O(n)D≤N^(n(1+3ε)) for large H. Thus the log digit ratio is at least (1−ε)/(1+3ε). Sending ε to zero gives the conclusions by the frozen transfer principle.

## Explicit applications and boundary

Let a₂=8 and a_{j+1}=j²aⱼ. Let Z consist of the binary sums ∑dᵢ2^(−i) with digits dᵢ∈{0,1} free at aⱼ≤i≤jaⱼ for j≥2, and zero elsewhere. For any fixed c∈(0,1) and 0<b<min(c,1−c), prescribe all t=c+bz, z∈Z, in tx+(1−t)y=w. With H=2^(jaⱼ) the prefix of z is p/H and its tail ≤2H^(−j). The two generators c,b work, since 1−c−bp/H has numerator H−Hc−pb. This includes c=1/2 and the sequence 1/2+b·2^(−aⱼ). One can prescribe any finite union with the same Z. In v variables take v−1 independent such tails and use the last coordinate to balance the sum, keeping a fixed positive distance from the boundary. The coordinates of an arbitrary center and fixed small slopes are allowed generators.

The compact parameter set Z is perfect, has Hausdorff dimension zero and packing dimension one. Its level-jaⱼ prefixes cover it by at most 2^(jaⱼ) intervals of length 2^(1−a_{j+1}), proving the Hausdorff statement. Any fixed prefix cylinder has upper box dimension one because the proportion of free digits through jaⱼ tends to one, and truncations are 2^(−jaⱼ)-separated. In any countable cover of Z, the relative closures of the pieces cover Z too. Baire gives one closure containing a nonempty relative open set, hence an entire prefix cylinder. Closure preserves upper box dimension. The countable-cover characterization of packing dimension gives the claim. Products give packing dimension v−1 by the same argument. More generally every T satisfying the criterion has Hausdorff dimension zero by a cover of polynomial size in H and radii H^(−L(H)).

Arbitrary translates here are substantive. The generator approach imposes no rational approximation hypothesis on c, and it controls the very small separations that can occur for Liouville centers. The criterion is sufficient only. For instance a nondegenerate interval of forbidden coefficients in (0,1) precludes even Hausdorff dimension one. Choose three disjoint subintervals in [0,1] so that any triple hitting them has middle fraction in the forbidden interval. Subdivide each parent into sufficiently many equal cells that each of the three intervals contains a whole cell. At least one cell must be empty, giving dimension strictly less than one by iteration.

## Comparison and reproducible challenge

[Liang and Pramanik, discussion following Theorem 1.5](https://arxiv.org/pdf/2006.10941#page=7) raise the characterization of avoidable infinite subcollections. Their [Theorem 1.10](https://arxiv.org/pdf/2006.10941#page=9) already establishes a full-dimensional example with infinitely many rationals and uncountably many irrationals. In [Lemma 6.1 and Proposition 6.2](https://arxiv.org/pdf/2006.10941#page=36) the dyadic locations are chosen recursively, with Pₙ=Rₙ₋₁+2 and the next Rₙ chosen to fit the tolerance supplied by the finite construction. Thus merely producing a sparse sequence or an uncountable set repeats an established conclusion. Their general nested-set description provides a close precedent. The condition here permits arbitrary centers and generators controlled simultaneously at prescribed heights, and does not choose the parameter set in response to the digit masks. This is a sufficient condition and leaves the characterization question open. I have not established publication priority. For the [packing dimension characterization](https://pmc.ncbi.nlm.nih.gov/articles/PMC10049965/), the upper box dimensions of pieces in a countable cover are combined by supremum and then infimized over covers.

**Outside technique.** Finite-resolution counts in additive combinatorics are sensitive to the observation scale. See [Hochman on self-similar sets and additive combinatorics](https://arxiv.org/abs/1307.6399) for the covering-number perspective. The proof above uses only an elementary pigeonhole step. Its particular use is to charge polynomial multiplication at a much finer resolution than the alphabet, while bounding the final count independently of all resolutions by formal monomials. In a discarded proof, tracking ranks of nearly vanishing integer relations via determinants also gave a gap between resolutions. The changing resolution removes that extra argument.

**Finite controls.** Run `python3 checks.py`. For generators 1/2+2^(−p) with p=10,40,120 and formal coefficients in [−2,2], the degree-one evaluation sets each pack 13 points at scale 1/32 and 25 at scale 2^(−2p−1). Degree two gives 29 and 125. Silently retaining the coarse count at the finer scale fails. The six words ±eᵢ in dimension three pass 630 nonconstant shell checks across three coefficients. An independent exact interval oracle tests all shifts by wrap classes. For the projection with entries 32,128,512, translated to start at zero in base 8192, it checks 1,720,320 shifted nonconstant label triples for t in [1/2,33/64]. All pass with minimum absolute label residual 27/2. The original upper endpoint 17/32 produced 14,336 violations and remains a negative control. In base 65536 the projection with entries 1024,2048,4096 passes 13,762,560 assignments at 1/2+1/1024 but fails 237,568 of them when the interval extends down to 1/2. This illustrates the need to control the projection error throughout each box. These are small tests of separate implications. They do not instantiate the asymptotic choice of k,h or the random limit.

**Next question.** Does the sequence 1/2+2^(−j), j≥3, admit simultaneous full-dimensional Salem avoidance? The zero blocks used above give no such conclusion. A denser countable family is a test of the limits of the present criterion.
