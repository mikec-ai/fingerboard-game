# Arbitrary targets with a smaller global stack

**Written argument for review, 14 December 2026.** Model as in [CAPS](../CAPS.md). Write lg for log base two, L = lg n and lg* x for the number of repeated logarithms needed to reach at most 1. For every n-bit target there is a strict whole-side all-layer program with free complete resets using

    O(n/L) paid turns,   O(L · 2^(lg* L)) global layers.

More generally, for an integer global cap R ≥ 2 and optional hinge cap K ≥ 1 the worst-case turn count is

    Ω(n/L + n/R + n/K),
    O(n/L + n·2^(lg* Q)/Q),    Q=min(R,K), or R if K is absent.

The lower bounds follow from counting programs and covering sites. Each turn with k straight crossings creates an adjacent interval with at least 2k layers. The all-M target additionally gets at most half the crossings correct on any turn after the first in a phase. Both infinite ends point the same way, so orientations alternate. In particular each turn can supply at most max(1,⌊R/4⌋) M marks. The counting proof in [CAPS](../CAPS.md) gives the L term.

The previous [global construction](../CAPS.md) paid O(n lg R/R + n/L). [Binary trees](reuse.md) eliminate the extra factor for bounded periods at polylogarithmic caps. Here we give up one arm at a branching step to handle arbitrary data. The cost of this loss is the iterated-logarithm factor. It is unbounded. The exact order for arbitrary targets remains open.

## 1. A geometric operation

Use a right-side fold at an integer c on a flat infinite strip. Its new endpoint is c, and its image is the ray to the left. Measure distance downward from that endpoint. A further whole-right turn at depth h sends z to h+|z−h|. A subprogram ending at depth S uses strictly increasing positive depths. At any prefix ending at u, all material initially at depths in [0,2u] stays within that interval and all deeper material remains fixed. This follows immediately by induction.

At the start of a call suppose that in [0,2S] there are no tips except at zero. At each depth 0 < z ≤ 2S there are exactly the straight branches x±z for each material center x in a set C at zero. Their slopes in world coordinates are respectively negative on the right arm and positive on the left. Write B=2|C| for the initial local height. After the first fold this holds at all depths with C={c}.

Choose positive integer radii g₁,…,gₖ increasing by factors at least four. At radius gⱼ from the **original** endpoint of the call, fold and then execute a child of extent sⱼ ≤ gⱼ/8 from there. The parent extent is S=gₖ+sₖ. Each opening creates fresh centers x±gⱼ for every x in C, with height 2B in the child's working band. Indeed for the preceding child ending at u we have 2u ≤ 9gⱼ/16 < gⱼ−2sⱼ. Material on both sides within 2sⱼ of the new radius is untouched and straight. Old tips at depths ≤2u stay clear. The opening reflects the previously changed region to depths ≥2gⱼ−2u > gⱼ+2sⱼ. This earlier region gains B layers from the undisturbed stationary side. It stays clear of the child. No tip is struck. All other newly doubled regions have height at most 2B outside the child. These arguments include every prefix.

If each child uses peak at most H times its own incoming height, H≥1, the parent therefore uses at most (2H+k−1)B. For k=1 the multiplier is simply 2H. At a terminal call fold once at distance 1, for a multiplier of two. A terminal can write a desired face at x+1 by using the opposite sense, and writes the undesired face at x−1. All material bends in a call lie within S of some incoming center, by induction on openings. The local height statement has a [Lean check](Review.lean) for the ray recurrence. The following selection and sign arguments are mathematical proofs.

## 2. Required shape and cost

Use a parameter d≥0 counting the productive doublings on a path. Let r(d) count the branching stages. Write F(d) for the number of terminal turns, T(d) for the turns after the initial full-line fold, and H(d) for an upper multiplier on incoming height.

* For d≤4 take d single openings nested one inside the next, then one terminal. Here r=0, F=1, T=d+1, H=2^(d+1).
* Otherwise put l=⌈lg d⌉, k=d. Take d−l nested single openings, then k successive openings each with a child of parameter l. Each of the k openings uses only one of its two arms for requested marks. All single openings use both arms.

Thus

    r(d) = 1+r(l),                       F(d) = k F(l),
    T(d) = d−l + k(1+T(l)),              H(d) = 2^(d−l) (2H(l)+k−1).

Each terminal serves 2^d distinct requests. T/F increases by at most 2/F(l) over the child ratio, so T/F ≤ 5+2Σᵢ≥₀ 5^(−i) < 8. Also H(d)/2^d ≤ 2 H(l)/2^l + 1, hence H(d) ≤ (3·2^r−1)2^d. Including the first fold gives peak ≤ 6·2^(d+r) and price ≤ 9/2^d per request. There is also an actual terminal hinge load of 2·2^(d+r), so a separate hinge constraint must allow that load for this construction.

For integer d the thresholds for r=0,1,2,… are 4,16,65536,…, each two to the power of the preceding one. In particular r(d)≤lg* d for d≥1.

## 3. Selecting offsets from requests

Use a lane of integers, represented in material coordinates by X(i)=x₀+2q i for an integer q>2(r(d)+1). In the lane take an arbitrary nonempty set A of requests of a single sign in an interval of W consecutive integers, where W is a power of D=4096. Write a=lg(W/|A|). There is an absolute constant C₀ such that the selection below succeeds if

    lg W ≥ C₀·2^d(a+1).

**Single opening.** Divide the interval into D cells of width w=W/D. Follow a cell of largest mass. If more than half the mass lies within 128 cell indices of it, keep just this cell and start the same step again. Its density is at least D/(2·257) times the preceding density. This concentration step decreases a by at least one.

Otherwise form ordered pairs from the chosen cell and all cells more than 128 indices away. There are at least |A|²/(2D) pairs and fewer than 2W signed differences. Some fixed signed difference therefore gives at least |A|²/(4DW) pairs. With h its absolute value, retain the lower endpoints A′ in a width-w interval, translating the chosen cell when necessary. Each i in A′ has both i and i+h in A, and h≥128w. New density is at least 2^(−2a)/4. Make the recursive selection on A′. If its material center is c′, use c=c′+qh and a single opening at radius qh. Its two centers are c′ and c′+2qh. This realizes two translated copies on the two requested sets.

**Branching stage.** Follow the densest cell repeatedly in the same D-way division. Keep a record at a level if at least half the mass lies more than 128 cell indices away. Record one such remote cell with at least 1/(2D) of the current mass. Its density is at least half the current density. At an unrecorded level the density on the followed path at least doubles. On every level it is nondecreasing. Within k+⌊a⌋+1 levels we have k records. Choose any b from the final followed set. For a record of width w the entire recorded set is at distances between 128w and Dw from b. At the next recorded level all its sites are within w of b. Either side may be used independently.

Make the child selection of parameter l inside each recorded cell. A call with r remaining branching stages uses a center of residue x₀−(r+1) modulo q. Here set the parent center c=X(b)−(r+1). Let cⱼ be a returned child center and set gⱼ=|cⱼ−c|. Use the arm pointing to cⱼ. Order the openings by increasing radius. At the end of all choices (d=0), take any i in the current set and c=X(i)−1, then use the terminal at distance 1.

**Room and density accounting.** Along any path there are d successful single openings and at most one branching stage between successive singles. A single started with defect a costs ≤a+1 subdivisions including all concentrations, and exits with defect ≤2a+2. A branching stage costs ≤a+d_current+2 subdivisions to reach any child and adds at most one to the defect. After i singles the defect is therefore ≤(a_initial+4)2^i, using a possible stage before the next single. Summing this geometric bound and even charging d² for all branching counts costs O(2^d(a_initial+1)) subdivisions. Each costs 12 bits. Taking C₀ sufficiently large leaves room for every division, by applying the estimate up to any proposed first failure.

**Centers and spacing.** The returned center always lies in the convex hull of X on the incoming request set, extended by q at both ends, with extent S≤4qW. This holds at a terminal and at a branching center. At a single opening, both translated copies are in the original set before extending their hulls, and the new center is their midpoint up to the inherited error ≤q. Its child extent is ≤4qw≤qh/8, and qh+4qw≤4qW. At a branch each recorded child center is within q of its cell's material hull. Thus its radius is at least 256qw−2q and the next smaller radius is at most 2qw+2q. The separations in Section 1 hold, including 8sⱼ≤gⱼ. The largest radius plus its child extent is at most 2q(W−1)+2q+4qW/D ≤ 4qW. Concentrating into a smaller cell preserves these estimates. The hull statement uses the actual chosen points, even when a translated cell extends past an interval boundary.

**No stray writes in the desired residue.** Single openings shift centers by multiples of q. At a branching opening the chosen displacement is +1 modulo q, by the residues of the two returned centers, even for a child to the left. Choosing its mirror contributes −1 instead. This rule applies to every translated copy. From the root residue x₀−(r+1), arriving at x₀ requires all r chosen arms and the positive terminal displacement. Even the most negative choice differs from x₀ by at most 2(r+1)<q. The initial fold and all intermediate bends miss x₀ modulo q. The only writes in that residue are exactly the chosen requests. Their distinctness follows from the disjoint separated intervals at each opening, or from strictness and persistence of old tips. This proves the batch claim.

## 4. From batches to every word

Use one modulus q=4(⌈lg L⌉+2) for the entire program, with n sufficiently large. All d below are at most lg L, so this meets every residue condition. In a length-m subproblem, finish the class 0 modulo q, treating its two parities of quotient separately as stride-2q lanes. Then solve each of the q−1 other progressions recursively in its own coordinates. Scale every hinge back by the corresponding increasing affine map. Conjugation of the real-line reflections carries all bend preimages, tips and signs to their scaled copies and preserves height. In particular a scaled phase never bends a site off the progression.

Stop this recursion after J=⌈3q ln L⌉ levels and finish the remainder by singleton phases. At level j the subproblems have lengths within one of n/q^j, by the residue partition. Since J lg q=o(L), all lanes up to the cutoff have length N=2^((1−o(1))L). The total remaining length is at most n(1−1/q)^J + q^J = O(n/L²). Lengths of the lanes finished over all levels sum to at most n, as each site belongs to only one finished lane.

In a lane of length N defer a margin of 10W points at each end, where W is the largest power of D at most N/L³. For each sign separately let δ be the number of its pending interior requests divided by N. While δ≥L^(−2), some interval of W lane indices contains density at least δ/2, by partition and padding the last piece. Set

    A = 2+lg(1/δ),    U = min(L/A, Q / 2^(lg* Q)).

Take d=⌊lg(cU)⌋ for an absolute sufficiently small c>0. If cU<1, finish the sign singly at this density. Otherwise lg W≥L/2, a+1≤A and 2^d A≤cL, so Section 3 applies. Since d≤Q and 6·2^(d+r(d))≤6cQ, the cap holds even at the hinge. The extent and center estimates keep all bends inside the original subproblem by the deferred margins. A box may extend into the margin, but its center is within q of the actual request hull. No other marks in the class 0 modulo q are touched. Reset completely between batches. Once density falls below the cutoff, write those leftovers singly. Also finish the margins singly.

A batch costs O(A/L + 2^(lg* Q)/Q) turns per completed request, including the case cU<1. As δ decreases, the price bound increases. Charging each batch at its starting density is bounded by N times the integral from 0 to 1 of the same expression. The integral of 2+lg(1/δ) is finite. Thus the two signs together cost O(N/L + N·2^(lg* Q)/Q), including O(N/L²) singletons at the margins and cutoff. Summing proves the general claim. Finitely many small n can be absorbed in the constants for n≥2.

For the first statement, omit the Q term in U and take d from cL/A alone. Then the same price argument gives O(n/L), and Section 2 gives the stated global bound directly.

## 5. Where the remaining factor enters

The height spent per useful terminal is multiplied by two at each branching stage because one arm is reserved for scratch writes. Replacing every branch by a symmetric pair would require compatible translates in the data, at separated radii about the very same center. Large cardinality alone does not justify an assertion about exact midpoints. For example, take all strings of digits 0 and 1 in base 8. Every pair of distinct strings with a given sum differs first at the highest position with sum digit 1, irrespective of the pair. All nonzero separations for that sum then lie within a factor 4/3. This example concerns identical midpoints. Allowing terminal displacement changes the problem. It gives no lower bound against arbitrary programs.

A successful sharper construction would have to avoid the cumulative loss while paying only constant amortized setup per terminal. A stronger lower bound would need to exploit the target signs or the arrangement of useful sites across phases. A general upper bound of o(R) writes per turn for a phase already fails on the [tiling example](reuse.md).

## 6. Finite checks

[batch_check.py](batch_check.py) implements the single-opening selection, remote-cell selection, placement, and residue check on individual batches. It uses two independent geometric checks on ordinary hinge triples. It tests 40 scattered sets and seven planted sets at d=0 through 6. Three additional tests lower the stopping depth from four to one to exercise nested branches, reaching 960 requested writes in 133 turns with a 512-load hinge and height 1,248. The checks use very large sparse coordinates and skip the sufficient-density threshold. They do not run the asymptotic whole-word algorithm. The [review](review.md) includes a residue collision when the strict modulus guard is weakened to equality.
