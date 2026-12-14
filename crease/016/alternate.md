---
type: Project Plan
title: Study 016 · Are convex sweeps unavoidable?
generated:
  by: openai/codex
  at: '2026-12-14T14:28:18.338Z'
superbee_updated_by: openai/codex
---
# Are convex sweeps unavoidable?

[Initial construction](../014/grid.md) · [Strict refinement](../015/chunks.md) · [Earlier obstruction](../015/review.md)

**Protocol.** Study 016 independent search on bd1ab9f. Use whole-side folds on the infinite strip with both rays guarded, full resets and no contact whatsoever between an old tip and a later hinge. Seek a strict O(log² n) upper bound for uniform and alternating signs by replacing the dense sweep with nonlinear motion of the already folded part. Ask whether an old processed packet could create a useful additional signed image. Test a tempting double preparation against the smallest nontrivial odd spacing and check exact signs by independent material replay. If the initial approach fails, delimit the obstruction precisely and search for a changed invariant. The old restricted lower bound assumed nondecreasing gaps. A replacement result should either remove that restriction or evade the restriction. For any successful program use the seven prior development sizes and small irregular samples. Count actual paid turns, distinguish guarantees and measured counts and include negative evidence. No priority or physical validation claim.

[Study 016](../study-016.md) · [Related periodic lower bound](../015/period-review.md) · [Contact convention](../015/tips.md)

## A one-phase obstruction without a convexity assumption

This is a written proof. In the strict model a phase added in front of a nearly single-lattice suffix can grow its off-lattice coverage by at most a square root of the uncovered scale. This order is tight in one phase. The argument permits arbitrary hinges, extra signs, non-monotone sweeps, and motion of either whole side.

Fix a shifted lattice r+Sℤ with S≥2. Write T=(n+1)/S. For a suffix of a correct program let E consist of **every** off-lattice site touched by that suffix, including any forgotten sites. Put H=1+|E|. Prepend one phase, writing H′ for the enlarged count. Then

    H′ ≤ 18H + √(24HT).
    In particular H′ ≤ 23√(HT) whenever H≤T.

It suffices to consider all mountains. A simultaneous flip of every sense, and flipping senses at even hinges, account for the other three uniform or alternating targets since integer reflections preserve parity.

**A reflected pair.** Ignore a phase with no actual bend. Before the first effective hinge the strip is straight. Any idle turns can have changed its rigid placement but nothing else. Call the first material point to bend h. Every later fresh write y has a companion at 2h−y. They coincide with opposite orientations after the first fold and therefore receive opposite signs together, or stay unwritten together. Each bends at most once because its neighbors coincide after bending. The infinite guards ensure both are inside the target. Any fresh V must already be covered by the suffix.

Cut the interval [0,n+1] at h, at the sites in E, and at their mirrors about h that lie inside the interval. There are at most 2H windows. Measure residues relative to r and let b=2(h−r) mod S. Every fresh write in a window's open interior has class either 0 or b. This follows because one of each mirrored pair receives V, and none of these pairs meets E. If b=0, every off-lattice addition is on a cut, so the estimate follows at once. Otherwise every interior 0 receives V and every b receives M. In particular the signs at both residues are fixed even though we only care about new off-lattice coverage.

**One path.** Consider any closed subinterval of a window. Split at the first interior bend x. Its material vertices remained straight until that time, so the first bend is unique. No interior point y of the shorter child can bend afterwards. Its mirror z=2x−y lies strictly inside the opposite child. The fold at x identifies their reversed neighborhoods, forcing opposite signs at y and z. Such signs would require y+z≡b in coordinates relative to r. But 2x is either 0 or 2b modulo S, neither equal to b. This is a contradiction. For a tie either child can be called shorter. Thus every remaining bend in this subinterval lies in the longer child, and repetition gives a single path of splits. Outside activity does not break an earlier identification.

**Strict gaps.** Label each split by the end from which the shorter child was consumed. Distances between successive bends from the same end must strictly increase. Indeed suppose consecutive left bends occur at ℓ then x, with any number of right bends between. At x the already bent left endpoint ℓ is mapped to the position of 2x−ℓ in the longer child, possibly its endpoint. The next left bend must lie beyond 2x−ℓ. Points strictly between x and 2x−ℓ have a shorter-child mirror as above, and 2x−ℓ itself coincides with the old tip ℓ and can never be on a later hinge. If 2x−ℓ is the right endpoint there cannot be a next left bend. The same argument applies from the right. The first consumed length on each side is excluded since a window endpoint need not be a tip.

**Count.** Each positive distance between successive same-end bends belongs to one of at most three residues 0, b, −b modulo S. For u bends from that end there are u−1 strictly increasing distances, at most three in each half-open bin of width S. Their sum is at least S·max(0,u−4)²/6 by summing floor(i/3) for i=0,…,u−2. Left and right consumed intervals are disjoint up to endpoints. If a window has length D and k bends, then D≥S·max(0,k−8)²/12. Hence

    k ≤ 8 + √(12D/S).

At the cuts only h and the mirrors of E can add new sites, at most H of them. Summing over windows by Cauchy–Schwarz gives H′≤2H+16H+√(24HT), as claimed.

## Consequence for long programs

Suppose a backwards schedule starts an interval of phases with H/T ≤ m^(−δ) and ends with H/T ≥ c, where c,δ>0 are fixed, m=⌈log₂ n⌉ large and T≥2^(m/3). Then that interval needs Ω(m log log m) paid turns. For a proof, if cost already exceeds m³ there is nothing to show. Every phase of length below m/8 touches at most 2^(m/8) sites by doubling, so even all such phases together increase H/T by at most m³ 2^(m/8)/T. For large m this is below m^(−δ). Before the first crossing of min(1,c), after t longer phases and any shorter phases the normalized count is bounded by

    24² (2 m^(−δ))^(1/2^t).

At t=0 this follows by the small-phase bound. For the next step apply the 23√x estimate, then use the remaining factor 24√x or the direct small-phase bound to absorb every short phase before the next long one. Equivalently truncate at the first crossing. Thus t≥log₂ ln m−O(1). Each longer phase costs at least m/8.

If Ω(m) disjoint subprograms have this property, possibly for different shifted lattices, the total cost is Ω(m² log log m). This rules out **any** replacement of a dense first sweep by boundedly many arbitrary strict phases under the stated coverage condition. For example at scale S and period JS, having only the S-grid plus O(K) classes modulo JS and polynomially many single sites satisfies the starting condition in the middle range if K/J=O(m^(−δ)). Completing the S/2-grid gives the required ending condition. Measure actual suffix coverage when applying this argument. An algorithm may have implicitly earned extra off-lattice sites and retained them without recording them. The result is a limitation on schedules with these sparse checkpoints. It leaves a general O(m²) construction possible.

## Sharpness and negative controls

Take S=4, origin zero, h=4+d_k and n=2h−1. First fold left at h with rising sign M, then use h+d_i for i=1,…,k. Let d_i=1+2i(i−1). Strictly increasing gaps from zero keep every old tip clear, so only h−d_i (V) and h+d_i (M) are written at each later fold. All V sites lie on the 4-grid. A suffix of single grid corrections suffices on the touched sites. Remaining untouched sites can be written with individual earlier folds. Here H=1, H′=k+2, T=k(k−1)+5/2, showing the square-root exponent cannot improve in general. In contrast d_i=1+4(i−1) carries tips. With k=1200 it gives H′=1202, T=2400.5 and 1,198 contact turns. This violates even the coarser 23√(HT) ceiling without the strict rule.

The tempting extra dyadic preparation on spacing S/2 is unsafe for this invariant. At S=4, P=12, c=3, consider a single prepared center c+12=15. The first radial hinge at distance 4 writes V at 11 or 19. Neither lies on the 4-grid or in the sparse available axis classes ±3 mod 12. Extra nominal axes become real sign debts.

Run node --test crease/universal/alternate.test.mjs. The material oracle enumerates 1,876 effective strict histories on 1 through 9 sites, both moving sides and both senses. Each step stays inside 1…n because after the first turn the distance budget to the first outward ray is min(h,n+1−h) and each new turn consumes its travel distance. The inverse ordered-stack oracle independently agrees. Across 161,856 spacing, shift and extra-coverage tests the clean windows contain at most two bends at these sizes. Consequently a separate ten-stop example exercises the strict same-end comparison. Four square-root examples and the 1,200-stop carried control use both oracles. These are finite challenges, separate from the proof.

## A stronger obstruction for arbitrary common periods

[Earlier affine lattice analysis](../014/discovery.md) · [Affine construction](../014/grid.md) · See crease/universal/alternate-rank.tex for the two-page proof alongside alternate.tex.

Even **unrelated common periods** cannot describe most of the trajectory of a hypothetical quadratic strict plan. This is a conditional lower bound on every correct program satisfying a concrete coverage condition. Dropping that condition is open.

Write m=⌈log₂ n⌉ and fix an integer K≥1. Let D=D(m)→∞ with D≤m/20. For each dyadic integer U between 2^(m/3) and 2^(2m/3), consider all suffixes touching between U and 2U−1 sites. There is always one. Each prepended phase adds at most the old count plus one, since every new site except possibly h needs a distinct opposite partner already covered. Count a range U if **any** such suffix has at most U exp(−D) touched sites outside at most K classes of some common period P≥(n+1)/(KU). The classes need only cover those points. Holes are allowed. The choice of period, classes and witnessing suffix is independent at every range.

Let R be the number of counted ranges. Then the strict cost is

    Ω_K(R m (log D)^(1/K)) whenever R≥2r,
    with r=O_K((log D)^(1−1/K)) specified below.

In particular O(m²) requires R=o(m). With exception allowance U/m the additional factor is (log log m)^(1/K). With exp(−m/20) U, which still permits polynomially many extras at all these ranges, the factor is (log m)^(1/K). The proof strengthens an affine-rank argument by deriving its recurrence from actual signs and physical identifications inside each phase. It does not assume classes are nested, that the phases fold convex sweeps or that wrong writes only occur at preparation sites.

### Tracking a union of classes

Start at one witness and hold its period P fixed. Track A⊆ℤ/Pℤ of size k. Initially k≤K. Let T=(n+1)/P and H=1 plus the actual number of off-A sites touched. Consider a prepended phase with first actual bend h and write b=2h modulo P. A phase with no bends leaves both A and H unchanged.

If b belongs to {2a+c−d : a,c,d in A}, set A′=A∪(b−A). Every new tracked point is an integer affine combination of old ones of coefficient norm at most five. The total count of classes at most doubles. The old exceptions and their reflections, together with h, account for all possible exceptions afterwards, so H′≤2H. If b lies outside the specified set keep A fixed. Cut at the exceptions, their mirrors and h as in the single-residue proof. In every window V lies in A, M in b−A and the sets are disjoint. Indeed A+A is contained in {2a+c−d}. An opposite pair has residue sum in b+(A−A), impossible for twice a member of A or twice a member of b−A. The one-path and strict-gap proofs apply without changes. Gap residues now number at most 4k². One side's u splits give total gap length at least P max(0,u−1−4k²)²/(8k²). Thus any window of length W has at most 2+8k²+4k√(W/P) splits. Summing over windows, both branches satisfy

    H′≤(6+16k²)H + 4k√(2HT) ≤ 28k²√(HT) if H≤T.

The stronger condition on b is necessary for this proof. On 9 sites, taking hinges 5,8,9 moving left and rising sign M gives VVM?M?VMM without any contact. Use P=5 and A={1,2}. Every V is covered and the sign classes A and −A are disjoint. However the last hinge bends both 1 and 3 about 2, inside the same window. Here b=0 is outside A+A but equals 2·2+2−1 mod 5.

### Maintaining the invariant

At a witness U we have U/(2K)≤T≤KU for large m. The upper bound is by the choice of period and the lower bound follows from K(T+1)≥U(1−exp(−D)). Assume total cost below m³, since otherwise the claim already follows. Ignore phases shorter than m/8 turns in tracking A. In a whole program these increase H/T by at most m³·2^(m/8)/T≤exp(−D). Set p=⌊(log₂ D)/2⌋. After s≤p long phases the class count is at most K2^s and

    H/T ≤ (30K² 4^p)² ((2K+2) exp(−D))^(1/2^s) = o(1).

The initial bound before multiplication by the large prefactor uses the exception allowance, 1/T and every short phase. In the induction use the previous square-root estimate with 28K² 4^p. Slack in 30 versus 28 absorbs another exp(−D) at each stage if necessary. Since D/2^p≥√D the bound tends to zero uniformly, which justifies the condition H≤T at each use.

### Extracting rational differences

Choose one witness per counted range in increasing order of U. Put j₀=⌈log₂(32K⁴)⌉, B=j₀+log₂(8K²) and r=⌈4(B+1)p^(1−1/K)⌉. Group transitions between witnesses into disjoint blocks of r transitions, ignoring an incomplete final block. If more than p long phases occur in one block then it already averages Ω_K(p^(1/K)) long phases per transition. Otherwise let q(i) count the long phases through the first i transitions of this block and C=1+q(r)/r. Minimize 2Ci−q(i) over i=0,…,r. A minimizer t is at most r/2 since larger i give strictly positive values, whereas i=0 gives zero. The choice of t gives q(t+j)−q(t)≤2Cj for every j=0,…,r−t.

Start tracking at witness t with starting classes a₁,…,a_k modulo P, k≤K, and range U. At j transitions ahead the new range V≥2^j U has some period Q satisfying V/(2K)≤(n+1)/Q≤KV. At least one class modulo Q contains V/(2K) or more hits also covered by the tracked classes modulo P. Indeed the exceptions to each cover number o(V). Let z=P/gcd(P,Q)≥2^j/(2K²). Any single tracked class intersects this chosen class in at most KV/z+1 sites, since the common period is Qz. We must have z<V for large m, since at most K2^p classes are tracked, and otherwise they contribute at most (K+1)K2^p sites. At least z/(4K²) distinct tracked residues are thus represented. Also z≤4K³·2^(2Cj).

For j≥j₀ there are at least four such residues. They are congruent modulo P/z. Sort their representatives in [0,P). The closest adjacent pair has difference d_j P/z with 1≤d_j≤8K² by averaging. Put z_j=z. Each representative is an integer affine combination modulo P of the original a_i of norm at most 5^(2Cj). On subtraction the coefficients sum to zero. Subtract a₁ from each a_i, and absorb the multiple of P in an extra coordinate. This gives an integer row R_j acting on v=(P,a₂−a₁,…,a_k−a₁) with

    R_j v = d_j P/z_j,
    ‖R_j‖₁ ≤ 4·5^(2Cj)+1 ≤ 2^(8Cj),
    j−j₀ ≤ log₂ z_j ≤ 3Cj.

For the norm bound, the multiple of P is bounded by 2·5^(2Cj)+1 since |a_i−a₁|<P. For the upper bound on log₂ z_j use j≥j₀≥log₂(4K³). For the omitted j from zero through j₀−1 use R_j=e₁ and d_j=z_j=1, which still satisfies the final bounds.

### Rank cost

Scan R₀,…,R_L where L=r−t≥r/2. Keep the first row in each new independent direction, at indices 0=i₁<…<i_d, where d≤K. Write S_s=Σ_{a≤s}i_a. If s rows have been kept through index ℓ, a nonzero s-row square minor Δ of those rows makes ΔR_ℓ an integer combination of them by Cramer's rule. Evaluate on v/P. Then z_ℓ divides Δ d_ℓ times the product of the earlier z_{i_a} for a≤s, since multiplying by that product clears every denominator on the right. Hadamard gives |Δ|≤2^(8C S_s), hence ℓ≤B+11C S_s. Just before the next independent row this implies

    S₁=0,   S_{s+1}≤ (1+11C) S_s + B+1.

Applying the same bound at L yields L≤(B+1)(1+11C)^(K−1). Since L≥r/2, the case K=1 is impossible. For fixed K≥2 it forces C−1=Ω_K(p^(1/K)). Therefore every complete block costs Ω_K(r p^(1/K)) long phases. For R≥2r the complete blocks cover at least R/2 transitions, each long phase costs at least m/8, proving the result.

### Finite challenges and scope

The same test command now also checks 399,588 histories and residue-set pairs from all nontrivial proper multiresidue sets of periods 2 through 7. Of these 380,828 allowed expanding the tracked set. The other 18,760 force the one-path test, covering 77,712 windows. The three-hinge negative control catches use of the weaker disjointness condition. These are small finite challenges of the geometric lemma. The rank argument is a written proof, without a machine certificate.

The result gives a specific direction for upper bounds. To avoid this obstruction one must retain substantially distributed auxiliary coverage through nearly all intermediate sizes. Replacing a single lattice by two or five shifted copies, even with a movable common spacing and an asymptotically negligible tail of exceptions, cannot suffice repeatedly.
