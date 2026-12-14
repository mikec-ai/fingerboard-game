# A sufficient height for the sharp coefficient

14 December 2026 · Hand proof, open for independent review · [Fixed-cap obstruction](README.md)

Let L = log₂ n. Write log* L for the number of binary logarithms needed to reach at most one. In the strict complete-reset model, if

    R / (L · 2^(log* L)) → ∞,

then the worst minimum turn count at global height R is (1+o(1)) n/L. A separate hinge bound K is allowed if min(R,K) meets the same growth condition. In particular this includes R = L log*L · 2^(log*L). It does not reach a fixed multiple of L. With such a fixed multiple the [background obstruction](README.md) applies to this construction.

The ingredients are the [Study 019 shared selector, Sections 5–7](../../height/paper/Study019.tex), the [one-arm branch schedule](../../stack/any.md) and the [uniform tiling](../../stack/reuse.md). The changes are to charge the width losses only where one arm is discarded, replace each terminal write by a long group, and pay for capped initialization separately. No numerical constant from the new midpoint theorem is needed here.

## 1. Parameters and lanes

Fix a large integer J. Take η = 1/J, b₀ = 1024 J and h = J b₀. Constants and sufficient lengths may depend on J. In particular h is independent of n. We will obtain price at most (1 + O(log J / J) + o(1)) n/L and height O_J(L · 2^(log* L)). The ordinary transcript lower bound gives the converse. Taking n to infinity and then J to infinity gives the claim, without any uniform dependence on J.

Use modulus q = 12(1+log* L)+16. In a length-m subproblem complete multiples of q, split into two lanes of stride 2q. Later recurse independently in the other q−1 residue classes. Translation and scaling of whole phases preserve signs, contacts and layer maxima by affine conjugation. Stop after the least t with (1−1/q)^t ≤ L⁻². There are at most q^(t+1) = 2^o(L) nodes, since t = O(q log L) and q log q log L = o(L). Every processed lane has length N with log₂ N = L−o(L). Rounding and leftover singleton writes cost O(n/L²)+2^o(L).

Initialize each lane to its majority sign by the tiling described in Section 5. Clip a margin of 100 M sites at each end of a lane, where M = ⌈N / L⁴⌉. Repair clipped minority sites individually. Let p ≤ 1/2 be the initial *interior* minority count divided by N, u the current pending count divided by N, and v = p−u the reusable fraction. A repair can write the same minority sign on both kinds.

## 2. Price budget for centers

For u ≥ 1/J, put A₀ = log₂((1−v+1/J)/u) and B = log₂(1024 J⁶) + 8. Choose d maximal with 2^d (B+J A₀) ≤ (1−η)L, then j maximal in [J,2J) with 2^d (B+j A₀) ≤ (1−η)L. These are the Study 019 parameters with a larger fixed additive budget. Its Lemma 5 produces k ≤ 8J² positive radii, separated by factors of at least eight, whose minimum is Ω_J(N). At a fraction at least 1/(256 J⁶ 2^(j A₀)) of the N centers, all 2k signed shifts are pending or reusable and at least j are pending. Partition the centers into width-M intervals, padding the last. The densest interval loses at most a factor two of density. Call its good set A.

For L⁻² ≤ u < 1/J omit the radii and take A to consist of pending positions in the densest width-M interval. Set j=1. Choose d maximal with 2^d (log₂(1/u)+9) ≤ (1−η)L. Below L⁻² finish singly.

In both cases a = log₂(M/|A|) satisfies

    2^d (a+8) ≤ (1−η)L,    d → ∞,    d ≤ log₂ L.

We will find many disjoint good centers in A. The different signed shifts of its whole interval are disjoint in the dense case. In particular newly repaired sites never get counted twice.

## 3. Selection using the width reserve

With b productive doublings left and current interval width W, put m' = number of available points, a = log₂(W/m') and

    F = log₂ W − 2^b(a+8).

Initially F ≥ ηL−o(L). Here and below estimates are along one path, uniform in all paths. The schedule for a call of parameter b is as follows.

* If b ≤ b₀, make b ordinary pairings, then use h final points with increasing jumps.
* Otherwise set l=⌈log₂ b⌉. Make b−l ordinary pairings. Create b separate child calls, each of parameter l, by the branching operation below. Each child will use only one of the two arms created by its opener.

**Ordinary pairing.** Put C = 4096. Choose a shortest interval of width w containing z = ⌈m'/C⌉ points. Then w ≤ ⌈W/C⌉ and any w-window contains at most z points, by minimality. At most 257 z points lie in its enlargement by 128 w on each side. For m' ≥ C there are at least m'/2 remote partners per chosen point. Fewer than 2W signed gaps are possible. Some fixed gap of magnitude g ≥ 128 w gives at least m'' ≥ (m')²/(4 C W) distinct lower endpoints in one width-w interval. Use these lower endpoints in the child. Every selected point can be reproduced with its mate by adding g. The new deficit a' satisfies a' ≤ 2a+3 since w ≤ 2W/C. Hence

    F' = log₂ m'' − (2^(b−1)−1)a' − 8·2^(b−1) ≥ F−14,

where b here denotes the number of doublings immediately before that pairing.

**Branching.** With l doublings still to perform divide the interval into C consecutive cells, widths differing by at most one. Follow a cell of greatest density, which never decreases the density along the followed path. Record one remote cell of density at least half the current density if at least half the points lie in cells whose indices differ from the followed cell's index by more than 128. Otherwise the followed density at least doubles since the 257 neighboring cells have combined width at most 514 W/C. Within b+⌊a⌋+1 subdivisions we have b records. Each recorded cell starts an independent subcall with l doublings left. Its deficit increases by at most one relative to the start of this operation. Each subdivision loses at most 13 bits of width as long as W ≥ 2C. Thus F on any recorded child is at least

    F − 13 (b+a+2) − 2^l.

**Solvency.** At a branching operation, a ≤ L/2^l while the reserve is positive. The l values decrease strictly, each satisfies 2^l ≥ b > b₀, and their reciprocal powers sum to at most 2/b₀. All remaining losses sum to O(d²+1), since 2^l ≤ 2b. Consequently F never drops below ηL−26L/b₀−o(L) ≥ ηL/2 for large n. The same lower estimate using the full charge for a proposed branch protects the intermediate subdivisions. This proves inductively that the size guards m' ≥ C and W ≥ 2C always hold when needed.

**Final points.** At b=0 there are at least 2^(ηL/2) distinct points. Repeatedly bisect their actual span, retain a half with at least half the points and record the discarded extreme. The span halves each time, and the recorded point is at distance at least half that step's span from the final pivot. There are at least log₂ m' steps. Keep points on one side at steps separated by at least three levels. Read outward from the pivot, their distances grow by at least four each time. Use h points including the pivot, giving strictly increasing jumps in direction σ = ±1.

## 4. Geometry, residues and price

Let X(i) = f + 2q i denote the lane, with f a multiple of q chosen for the local indexing. Use right-side turns. Depth is measured from the endpoint at the start of each call. A call ending at depth S changes only initial depths up to 2S. A clean band over [0,2S] means just two straight arms per incoming peak at every positive depth in that interval. We use the [clean-band calculation](../../stack/reuse.md) and give the guards explicitly.

A call is placed around one nominal peak c. Its action on several incoming peaks consists of translated copies. At a terminal call with points x₁,…,x_h, use c=X(x₁)−σ and turn at depths 1+2q|xᵢ−x₁| in order. The strictly increasing jumps keep all earlier reflected material clear of the next hinge. Choose the sense giving the desired sign to the position c + σ(1+2q|xᵢ−x₁|). The other arm writes the opposite sign outside the active residue. With input height H the peak is at most (h+1)H, since each turn reflects onto a fresh region of height H and each earlier peak gains at most H. Every terminal hinge has load H.

For an ordinary pairing with lower call centered at c', place c=c'+qg and open at depth qg. Both copies are used at c' and c'+2qg. At a branching operation with r remaining branching levels including this one, choose c=X(x)+3r for any point x of the final followed cell. Use one opening at depth |c'−c| for each recorded child with center c'. Order them from nearest to farthest, executing each child before the next opening. All depths of openings at the same node refer to the same original endpoint. Only the copy at c' is designated.

Centers lie in their cell's physical hull up to q in either direction. Extent is at most 2(2q)W by induction. For an ordinary opening the child width w is at most 2W/4096 and g≥128w. Its opening radius exceeds eight child extents. For a recorded child of width w, the radius is at least 2q(128(w−1)−1) and at most 2q(W+1) where W is the width at its subdivision. Later records in the descent lie within the followed sibling of width at most w+1, so their radii are at most 2q(w+2). The radii in execution order therefore grow by factors greater than four, and each exceeds eight child extents. These estimates also give the stated extent induction. All widths here tend to infinity.

At a separated opening g with child extent s, the two predecessor levels g±z for 0<z≤2s are positive and clear of the previous subtree, whose changed interval ends at most at twice its last depth. The new child band has twice the input height. Previous high layers reflect away from that band, gaining at most the input height per later opening. A node with k branches and child peak multiplier H' thus needs multiplier at most 2H'+k−1.

The number of branching levels r is at most log* L. At a node the center residue modulo q is D_r=3r if r≥1 and D₀=−σ at an unbranched terminal group. The terminal direction is path-specific. Each path crosses from r=1 to r=0 only once if it branches. Ordinary openings preserve it. Each discarded copy shifts the whole child by 2(D_r−D_{r−1}) modulo q. Every such shift has a positive representative at least four. Their sum along a path is at most 2(3r+1), by bounding with the sum over all levels. Intentional setup residues are D_i, never zero. Terminal residues are 0 and ±2. The chosen q prevents any wraparound to zero on a discarded copy. Thus the only bends on the active class are precisely the selected centers, with the chosen sign.

In the dense case prepend the shared setup of [Study 019, Lemma 2](../../height/paper/Study019.tex) at this root, using the physical radii 2q times the lane radii. Its 2k peaks have the desired signed translations and clean width exceeding twice the root extent, since each radius is Ω_J(qN) and the local tree extent is O(q M). All setup axes and bends have the nonzero root residue. The setup peak is bounded in terms of J alone, even by doubling at every turn. In the sparse case use the single root fold. Root shifts remain close to an interior requested point because the center cell has width M. Setup bends are within the extreme shifted peaks and all local tree bends lie within the stated extent of a peak. The clipped margins therefore exclude exterior bends.

Let F_b now denote the number of terminal groups, T_b the turns after the prepared root, and H_b the peak multiplier. At b≤b₀ these are 1, b+h and 2^b(h+1). Otherwise

    F_b = b F_l
    T_b = b−l + b(1+T_l)
    H_b ≤ 2^(b−l) (2 H_l + b−1).

So T_b/F_b ≤ T_l/F_l + 2/F_l. Successive group counts increase by factors at least two outward. Hence T_d/F_d ≤ h+b₀+4, and H_d ≤ 2^d (h+2) 2^r. Indeed H_b / 2^(b+r) ≤ H_l / 2^(l+r−1) + 2^(−r), and the added terms sum to less than one. The initial 1+k turns cost o(F_d) because d tends to infinity. By the disjoint selections and separated bands there are at least h F_d j 2^d fresh repairs. The batch price per request is at most

    (1 + O(1/J) + o(1)) / (j 2^d),

and the global height is O_J(L · 2^(log* L)). The estimates are uniform across all lanes and batches at fixed J.

## 5. Initialization and summation

For initialization use the [uniform tiles](../../stack/reuse.md) with physical radii (4q)·64^i and 5(4q)·64^i, center one unit below the desired nominal site and terminal displacement +1. At level i the incoming child extent is at most (4q)·64^i/8, by induction from extent one. The reused two-child geometry therefore applies. In lane indices the output displacements are 2Σ a_i 64^i for a_i in {−5,−1,1,5}. Split the lane into even and odd indices. On either half the digits a_i together with digits 8j or 8j+1, 0≤j<8, give each residue modulo 64 exactly once. Successive division therefore tiles that half-line's ambient integer lattice. Use complete tiles, write boundary leftovers singly and translate their axes into the lane. Setup writes and opposite arms have residues −1 and −2 modulo q. Keep an end margin of one lane index for exterior safety. At depth e each full tile serves 4^e sites at cost 3·2^e−1 with height ≤6·2^e−2. Choose 2^e between JL and 2JL. The price per lane is O(N/(JL) + (JL)^6), including boundary singles. Thus initialization costs O(n/(JL))+o(n/L) in all.

For dense batches, maximality of j gives (1−η)L / 2^d < B+(j+1)A₀, or <2(B+J A₀) when j=2J−1. Dividing by j and using A₀ = log₂((1−p+u)/u)+O(1/J) bounds the price by

    (1+O(log J/J)+o(1)) log₂((1−p+u)/u) / ((1−η)L).

For sparse batches use 2(log₂(1/u)+9)/((1−η)L) times the same prefactor. Each batch can charge the decreasing ranks of its newly repaired sites, since the expressions increase as u decreases within either regime. Across the threshold use the sum of the dense price and an extra sparse price for ranks below 1/J. The dense logarithmic sum over the full lane is log₂ binom(N,pN) ≤ N. The sparse surcharge is O(N log J/J) by summing log₂(N/i)+9 over 1≤i≤N/J. Each site belongs to at most one processed lane. Clipped costs and singleton cutoffs are o(n/L). This finishes the estimate.

## What failed

An attempted sharper schedule used a full binary tree of common translations. Averaging 2^s translated copies by s triangular differences preserves the right density exponent but direct pruning at the available separated scales only provided s around log₂ log₂ L for constant entering density. The remaining log₂ L ordinary setup per leaf defeats fixed-length terminal groups. Requiring mirror symmetry of the selected terminal offsets also conflicts with [increasing jumps](../review/README.md). Neither issue is a lower bound for all programs.

## Finite controls

Run `python3 -B groups.py` from this directory. Sixteen scaled phases test ordinary openings, sequences of one-arm calls through three branching stages, mixed terminal directions, both face choices and optional two-radius setup. The earlier inverse replay and independent profile computation agreed. The largest group wrote 7,680 requested sites in 165 turns, with 175,231 bends, peak load 2,048 and peak height 7,040. Changing one sense was detected in all eight mutation cases. Reducing q to four leaked collateral marks into the active class in all eight tests. The program uses manufactured sparse coordinates. No test realizes the asymptotic density threshold or verifies the whole cost proof.
