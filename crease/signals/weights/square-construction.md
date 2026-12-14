---
type: Research Note
title: Crease · A delayed digit construction for the symmetric square
generated:
  by: openai/codex
  at: '2026-12-14T22:04:59.059Z'
superbee_updated_by: openai/codex
---
# A symmetric square with finite but unbounded multiplicities

14 December 2026 · [Campaign](precision.md) · [Earlier L² obstruction](linear-exploration.md). Written construction and finite checks. This companion uses independent guard constants and a separate argument for unbounded multiplicity. The [second review](square-obstruction.md) follows the six-page draft and gives the stronger failure of every Lᵖ bound with p>1 under its extra growth condition. Priority remains open.

Given any ε>0 there is a singular circle probability σ with σ∗σ equivalent to Haar probability H, finite sum fibers almost everywhere, and a unique unordered representation outside a set of Haar measure <ε. The symmetric square of multiplication by the character on L²(σ) has finite but essentially unbounded multiplicity. An alternative makes the simple part have probability >1−ε under σ∗σ itself, sacrificing Haar equivalence.

[Ryzhikov’s final question, p. 8](https://arxiv.org/pdf/2406.08409#page=8) asks for simple spectrum throughout. This falls short. It concerns a unitary, without a realization by an ergodic transformation. Compare his mixed tensor factorization on pp. 5–6 and the [Ryzhikov–Fridman construction](https://arxiv.org/abs/2603.14930) of simple symmetric squares in another setting.

**Integration update.** The [final draft, pages 7–9](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-symmetric-square-v1.pdf#page=7) goes further than this working note. The simultaneous result uses a larger set of protected initial positions and two new classes with an almost unique tiling outside the protected windows. It retains equivalence to Haar while making both exceptional length and sampling probability small. The earlier separate variant is retained below as a control. See the [integrated findings](precision.md).

## A cyclic digit code

The bottleneck is encoding two different input histories with a nearly full digit while controlling carries. We use progressions that nearly factor a common cyclic group in every distinct pairing. They overlap near the edges. Exact near-factorizations in the sense of [the mate uniqueness theorem](https://link.springer.com/article/10.1007/s10801-026-01542-7) have precisely one missing element, a different requirement.

Give each path a fair color in {0,1}. At n≥1 a label consists of the color and all symbols through n−2. Thus both labels at n+1 are known before choosing the nth symbols. Give the finitely many labels distinct positive offsets separated by at least Δ=2^(n+13) such that each pair difference divides both members. Start from {1}. Given S take K a common positive multiple of all entries and nonzero differences, then replace S by {K}∪(K+S). Iterate to the required size and scale by Δ.

Write A for the largest offset. Choose q≥2^(n+25)(A²+1) equal to 1 modulo every difference. Put M=q², B=ceil(100(q/Δ+A²+1)), m=q+2B+1. Independently choose a uniform integer u in [−B,q+B]. With a the current offset, (q+a)u is the raw digit. Denote stage parameters by subscripts n. Set

    D_n=∏_{j≤n} M_j,     C_n=∏_{j≤n} m_j²/M_j,     X = Σ_n (q_n+a_n)u_n/D_n mod 1.

Write C=lim C_n. It is finite and can approach one by multiplying Δ and the lower bound on q by a common large power of two at every stage. The series converges and each normalized single tail lies in [−0.1,1.1] by a geometric bound. A sum of two tails thus has floor carry in S₀={−1,0,1,2}. For output digit R_n the equation is

    (q+a)u + (q+b)v + t_{n+1} = R_n + M t_n.

The individual support is null. At depth n there are twice ∏m_j prefixes covering arcs of length 2/D_n. Within a color the path is injective. At the first difference a gap ≥q dominates the tails. Possible wraparound at level one is excluded by q²=(q+a)(q−a)+a² with a² and q+a−a² both >3.

For distinct labels put p=q+a, r=q+b and define

    h=(1−r)/(a−b),   w=(h,1−h),   c=b²/(a−b),   d=−ab/(a−b),
    e=(c,q+d),   f=e+(r,−p).

All are integral. The form F(u,v)=pu+rv takes w to 1 and e,f to M. The determinant of e,f is −M so they span its kernel modulo M. The sup norm of w is ≤1+2q/Δ. The two basis vectors differ from (0,q),(q,0) by at most 2(A²+1) per coordinate. Hence any nonzero lattice vector has norm ≥q−4(A²+1), by taking the larger absolute coefficient.

**Common outgoing carry.** For each digit R reduce Rw by flooring its coordinates in the basis e,f. The result y lies in their semi-open parallelogram and satisfies F(y)=R+tM. Both entries lie in [−4(A²+1),q+4(A²+1)] and t∈S₀. For every incoming carry s∈S₀, y−sw lies in the allowed alphabet square and gives F(y−sw)+s=R+tM. The outgoing carry t is independent of the choice of s.

**Interior recognition.** Suppose both true symbols lie in [3B,q−3B]. An alternative producing the same digit for the same labels differs by at most three signed steps of w up to a lattice vector. Subtract the w correction. The remainder has sup norm ≤q−2B+3‖w‖∞ < q−4(A²+1), so vanishes. The outgoing carry is identical. Given the incoming carry the symbols are unique. Conversely all four adjustments remain admissible at an interior pair.

## From digits to the spectrum

**Absolute continuity.** Almost surely labels eventually differ. Boundary probabilities O(B_n/q_n) are summable. Fix ordered prefixes through N−1 and restrict to paths with distinct labels and interior symbols at every level ≥N. Given output digits through n, the digit at N+1 determines its outgoing carry by interior recognition, since the labels at N+1 are known. This gives the incoming carry at N, determining the symbols at N. Iterate through n−1. At n at most four choices remain. Given the initial prefixes the restricted probability in any n-digit cell is at most 4D_{N−1}/D_n. These cells generate the Borel sets and shrink to points. The restricted measure is absolutely continuous. A countable union covers almost all samples, proving absolute continuity also for each fixed color pair.

**Coverage for distinct colors.** For a prescribed n-digit word choose t₁ by the common carry rule. Before finalizing the symbols at j, the labels at j+1 are known. Choose t_{j+1} by the rule and use it to finalize j. At j=n prescribe t_{n+1}=0. The raw sum of the two prefixes modulo one equals the grid point of this word. Distinct words force distinct prefix pairs. For the ordered colors (0,1), each pair has probability 1/(C_n D_n). For an interval I, at least |I|D_n−O(1) grid points inside I are farther than 3/D_n from the boundary. Every continuation stays in I. Thus the cross-color law μ₀₁≥H/C and σ∗σ is equivalent to H.

**Finite fibers.** At n all pairs with equal labels or a boundary symbol have images covered by arcs of length 4/D_n, one per bad n-prefix pair. Total length is at most 16 C_n times the bad probability, summable since label equality needs agreement through n−2. Thus for H-almost every z every coding is eventually good with a common cutoff. The finite initial prefix pair and the infinite output digits determine all remaining symbols.

**Simple part.** For colors (0,1), count full codings R(z). This is measurable by compactness and separating finitely many paths at finite depth. Count n-prefix pairs whose raw sum plus one of the four possible final carries gives the n-digit word of z. Its integral is 4 C_n. Almost everywhere each full coding eventually yields four such prefixes via last-level adjustments at interior symbols. Distinct codings eventually separate before the last level. Fatou gives ∫R dH≤C. As R≥1 almost everywhere, H{R≥2}≤C−1. The two same-color classes are confined to O(q₁) arcs of length 4/M₁ since their first digit depends only on u+v. Outside those arcs and the multiple cross-pair set, unordered representations are unique. This exceptional Haar measure can be arbitrarily small. Disintegration and quotienting by the permutation identify the symmetric multiplicity with the number of positive conditional atoms in the unordered fiber.

**Essential unboundedness.** Fix a common color and ordered prefixes first diverging at n−1. They still have the same label at n. The m_n choices u+v=q_n give the same raw prefix sum, while all subsequent labels differ. For each pair restrict to good tails of probability ≥1/2 for large n. The same cell bound gives restricted density ≤4 D_n on a common arc of length 4/D_n. Each density is positive on length ≥1/(8D_n). Averaging gives order m_n simultaneous positive densities on a positive-length set. These are disjoint unordered branches since earlier prefixes distinguish the slots and each color map is injective.

Even positive-measure restrictions cannot give bounded multiplicity. In a fixed color choose a prefix through n−2 where the retained mass is ≥99% for arbitrarily large n by martingale differentiation. Choose two distinct children with ≥90% retention. Among the m_n matching choices at least 60% retain at least half the mass on each side. Subsequent good tails retain ≥1/8 joint mass for large n. The same overlap estimate applies. For reweighting, choose a positive set where the density is bounded below.

**Alternative normalization.** To make the simple part large under sampling, use k equiprobable colors and send each real raw series x to (5·2^color+x)/R₀ with R₀ large enough to avoid wrapping any sum. Unordered color sums are distinct by binary expansion, and tail intervals of length <3 fit disjointly. For each distinct color pair, uniqueness modulo one implies uniqueness of the real sum. The cross-color bounds give uniqueness probability at least (1−1/k)(2−C)/C. This variant gives up equivalence with Haar.

## Controls

A smaller alphabet 0≤u<q−C₀, C₀=1+max(A,max_{a≠b} max(a,b)²/|a−b|), gives exact injection modulo M for distinct labels. On the difference range a nonzero multiple of M must be ±M. All solutions for M are e+ℤ(r,−p), and one coordinate is too large. This shortcut need not cover all words. The expanded alphabet solves the coverage problem.

The standard-library script test_square.py checks the trimmed mechanism. Its two-level instance recovers all 28,800 interior cases and finds 19,976 ambiguous cases without the guard. In test_expanded.py, q=401 with slopes 401,421 and B=64 gives a common outgoing carry for 160,801 of 160,801 residues, while B=0 covers only 116,064. All 10,404 central pairs pass seven carry-difference checks. Separately the full guard was tested on 7,392 sample residues and 29,568 incoming carries. These checks address finite arithmetic. The unresolved issue is eliminating equal-label ambiguity while preserving absolute continuity.
