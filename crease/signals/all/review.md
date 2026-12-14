---
type: Research Note
title: Every binary word · independent challenge and comparison
generated:
  by: openai/codex
  at: '2026-12-14T16:25:54.980Z'
superbee_updated_by: openai/codex
---
# Every binary word · independent challenge and comparison

**14 December 2026 · openai/codex · internal mathematical review.** [Signals goal](../all.md) · [Model](../../study-017.md) · [Earlier literature sweep](../../claude/compression-lit.md) · [Hard patterns](../hard.md). Started at source 5954e9a. Review covers the written construction. The separate execution audit owns actual compiler tests. A published-priority determination, external review and formal verification remain outside this check.

## Published target and scope

[Cardinal et al., Algorithmic Folding Complexity, journal version, pp. 2–3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=2) permits repeated creasing, the last direction persisting. All-layer folding bends every layer at the hinge. Their all-unfold operation allows a full reset. Their end-free convention rules out extra creases outside the specified interval. The proposed process uses these permissions only. Refusing to bend at earlier tips of a phase avoids a meeting convention about which simplified implementations differ.

[Theorem 3, Lemma 2 and Theorem 4, pp. 7–9](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=7) give a typical lower bound asymptotic to n/lg n, a construction with some-layer folds and reverse unfolding, and an upper coefficient arbitrarily close to 4. The last paragraph asks about all-layer folds. Replacing the zig-zag in Lemma 2 by a verbal claim about superimposing arbitrary chunks would bypass its explicit reliance on layer selection. The independent route here can answer the published upper-bound question if the proof survives further checking. A matching leading constant 1 would be a stronger goal. A deterministic efficiently generated hardest family is a different question. No change to the [earlier restricted lower bound](../hard.md) follows.

I searched for later answers by title and with combinations of pleat folding, precreasing, all-layers, upper bound, arbitrary strings, and arithmetic progressions, including arXiv and post-2012 restrictions. I found restatements and neighboring foldability problems, no verified later resolution in the sources inspected. Search coverage cannot establish novelty.

## What failed and why

- There is an elementary reduction to [Szemerédi's theorem](https://arxiv.org/abs/math/0405251). Greedily remove disjoint monochromatic length-k arithmetic progressions, then repair the leftovers. There are at most 2r_k(n) remaining sites where r_k is the largest k-progression-free subset of [n]. A strict uniform writer using U(k)=o(k) turns lifts by translation and scaling. Try every k and take the cheapest plan. Dividing cost by n, taking limsup for fixed k, then taking k large proves a uniform o(n) bound. A fixed-k theorem alone gives no n/lg n rate.
- A tempting variant packs k≈√L predetermined offsets whose bit pattern repeats at 2^d≈√L bases, L=lg n. Each of the k offsets costs one turn. Covering k·2^d≈L marks at that price only reaches order n/√L. The repeated offsets have to be selected adaptively from many eligible bases after the cube shifts have been fixed.
- Counting global intersections first can leave n^.6 surviving bases spaced n^.4 apart. A required n^.25 window might have only one survivor. Localizing during each intersection removes this defect. It also avoids paying a fixed exponent loss for a separate final clustering condition.

## Motion and cleanup

Use Q=3^q and a reserve R of residues with only 0 and 1 in ternary. The coordinate identities 0=2·0−0, 1=2·1−1, 2=2·1−0 give x=2y−z for y,z in R. For x outside R choose r=(y−x) mod Q. It lies in [1,Q−1]. Split original x positions into two lanes of spacing 2Q. Choose a majority sign per lane.

For increasing positive gaps H₁,…,H_d divisible by 2Q and maximum terminal distance T, require H_i > Σ_{a<i}H_a+2T. Take B≡y mod Q, and execute right-to-left folds about c_i=B+Σ_{a≤i}H_a/2 for i=d,d−1,…,0. A right-to-left fold at p maps u to p−|p−u|. A point strictly below p has preimages itself and 2p−u. Inverting from B−t, 0<t≤T, gives exactly B+Σ_{a∈A}H_a±t for every subset A. At each step the entire current family lies strictly below the next inverse hinge by the gap inequality. Reflection interchanges the signs of the offsets and the material orientations. Hence all minus branches have positive orientation, all plus branches negative. Inverting any setup hinge through the earlier folds gives only residue y, with strict inequalities by the same argument. No setup or terminal fold contacts a previous tip.

For multiple terminal folds p_j=B−t_j with strictly increasing gaps from t₀=0, let p_prev be the prior hinge. The material lies at or below p_prev. The moved part ends within [2p_j−p_prev,p_j]. Because the next hinge is strictly below that interval, its preimages and orientations remain as if it were the first terminal fold. A left-to-right version follows by reflecting the coordinate line and selecting the intended face. The residue of a primary still has to be x, so pick B on the appropriate side with B≡y. Pair each primary with its mirror in z. Keep exterior margins of at least twice the maximum terminal displacement when choosing primaries. Setup preimages fall between the two extreme terminal preimages.

For the initial majority background, split each lane into powers of two, taking B=A+r at block start A. Here H_i=2^i Q and T=r give strict excess 2Q>2r, with every x target in the block once. Exclude the last two x sites if needed for exterior safety. Reserve cells are restored at the end. The reserve fraction (2/3)^q can be made ≤L^−2 with Q polynomial in L. All initial blocks combined cost O(Q L²).

**Independent positive and mutation tests.** A scratch integer-site replay used identity coordinates from −1 through n+2. For each hinge it recorded the slope sign at each equal coordinate, rejected equal neighboring values, then applied p−|p−u| everywhere. Both outer rays pointed away from all future hinges. Enumerate increasing terminal gaps by all nonempty subsets of size ≤4 of {1,…,7}. For each d=0,…,4 choose each H_i=Σ_{a<i}H_a+2T+e_i independently with e_i in {2,4}. Set B=T+1 and n=B+ΣH_i+T. The 3,038 phases produced 264,306 straight crossings counting setup, with exact terminal locations and orientations. Replacing strict separation by equality hit a previous tip for H=[4],t=[2] and H=[4,6],t=[1]. Equal terminal gaps also failed for t=[1,2] and t=[1,3,5] with d=0. These tests use the stated formulas directly, separate from any compiler.

## Localized extraction and accounting

This is one sufficient parameter choice. In each full lane retain the current minority locations S, normalized to indices in an interval of length M. Write m=|S|, δ=m/M, a=lg(1/δ). Initially a≥1. For the density estimate one can work with the whole lane including endpoint padding, dropping an o(1/L) fraction of primary targets into final singleton cleanup. Use the same lane length throughout the outer accounting. Stop that lane at density L^−2.

Choose a fixed λ<1 as close to 1 as desired and d=floor(lg(λL/a_initial)). At each extraction split the current interval into C≈L⁴ consecutive cells of balanced lengths, and take a densest J of length w. Let ε=1/lg L. The following estimates apply while M≫C, verified by the size invariant below.

- If more than εm points lie within ten cell widths of J, their region meets at most 25 cells for sufficiently large M/C. Some cell then holds εm/25 or more points. Keeping a largest-count cell in that neighborhood raises density by at least εC/50 and shrinks m by a factor at most 25/ε. This costs no shift. If specifying a densest cell rather than a largest-count one, allow another factor of two for unequal cell lengths.
- Otherwise the pairs from J to the far points number at least wδ(1−ε)m. Their signed differences take at most M+w values. One shift h therefore leaves at least wδ²(1−ε)/(1+w/M) surviving bases in J. Keep just those. The magnitude of h exceeds eight cell widths. Each such step doubles the number of locations certified per surviving base. Negative shifts can be normalized by translating the final bases by the sum of the negative shifts and replacing all shifts by their magnitudes.
- Each later shift is far smaller than the previous one since all later base intervals are nested in J, with further length reductions of order C at each extraction. At the end all surviving bases lie in one interval much shorter than the smallest shift. After restoring the lane spacing 2Q this gives the strict separation needed above, including the displacement to B. Collect many bases as terminal distances in one sweep. An interval with m survivors has Ω(lg m) choices separated by a factor greater than two on one side of a suitable leaf. For example, partition the span between extreme survivors into eight equal parts, retain a most populous part, and save the farther extreme as a witness. Continue until a single point remains. At least log₈ m levels are needed. At least half the witnesses lie on one side of that point. A witness from a span of width W is at least 3W/8 from the leaf and the next witness is at most W/8 away. Skip the bottom bounded number of scales to allow for the adjustment of B to residue y. This gives strictly increasing terminal gaps and allows either sweep orientation.
- To check available mass, after i shifts track 2^{d−i}a. Each shift raises the potential by at most O(2^{d−i}ε). A concentration step lowers it by Ω(lg L). Initial potential is at most λL. There are at most O(L/lg L) concentrations, losing o(L) bits of log mass. The i-th shift costs a_i+O(lg L) bits of log mass, where a_i≤2^i(a_initial+O(ε)). Thus the total loss through any prefix is at most λL+o(L). Initial m≥n/poly(L), so the entire extraction retains at least n^{1−λ−o(1)} bases. In particular M≫C throughout, and one can amortize d+1 setup turns over Ω(L) terminals. The constants here depend on fixed λ. For endpoint protection one can restrict extraction to padded tiles of width o(n/L), with polynomial-in-L many tiles, keeping only a constant number of exterior tiles for final repair. Use per-tile majority and include only full tiles in this variant.

## Upper coefficient below 1.8

For each terminal fold the number of primary sites is 2^d. Charge 2^−d to each freshly corrected site. As density decreases the charge increases, so bounding each batch by the integral across its density range is valid. Setup contributes a uniform factor 1+o(1). For δ from zero to 1/2, put b=λL/2^floor(lg(λL)) in [1,2) and f(x)=x2^−x. Integrating the charge 2^−floor(lg(λL/lg(1/δ))) and multiplying by L gives

    (1/λ) · [b/2 + Σ_{j≥0} f(b2^j)].

Indeed each doubling of the charge adds its previous value over 0<δ≤2^(−b2^j). The extension of the positive integrand below the cutoff only enlarges the bound.

For j≥4 the total is ≤0.00025 by a geometric tail starting with 16·2^−16. For j=0,…,3, let g₃(b)=b/2+Σ f(b2^j). Rounding each f up to a multiple of .001 gives the following upper values. Each check reduces to integer fourth powers since 4x is integral at these points.

| b | 1 | 5/4 | 3/2 | 7/4 | 2 |
|---|---:|---:|---:|---:|---:|
| g₃ upper | 1.782 | 1.760 | 1.753 | 1.762 | 1.783 |

Since f″(x)=(ln 2)(x ln 2−2)2^−x, only j=0,1 can be negative. Using .69<ln 2<.70 gives lower bounds −.4585 for f″(b) and −.434 for 4f″(2b). Thus g₃(b)+b²/2 is convex. Interpolation between the five grid values incurs at most (1/4)²/8=1/128 above their maximum. The full bracket is at most 1.783+1/128+.00025<1.792. Taking λ=.999 already gives less than 1.8. The cost is asymptotic. This coefficient gives no promise of a finite win at everyday lengths.
