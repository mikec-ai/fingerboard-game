# When can a part be reused?

A binary straight-line program has two free leaves, 0 and 1. Each paid gate joins two available strings end to end. It may use the same input twice. Its depth is one plus the larger input depth, with leaves at depth zero. Charge every gate including the entire dictionary. The output is a single string, without a decoding step.

Fix c > 0. A part containing more than B = ⌊c log₂ N⌋ ones may be built, but it may be used only once. Here N is the final length. The cap applies separately to each part. This is a mathematical restriction on a reusable library. No physical manufacturing claim is intended.

## Result

For a stationary ergodic binary source with entropy rate h in bits and probability p of a one, let

    r = max(h, p/c).

Write G(N,d) for the fewest gates at depth at most d for the first N bits. Normalize gate counts by multiplying by log₂(N)/N. Almost surely

* Unrestricted depth and depth ⌈log₂ N⌉+1 both have normalized limit r.
* At N = 2^m and depth m, the normalized cost has liminf r and limsup 2r. In fact its set of subsequential limits is the entire interval [r,2r].

This is a written proof. One extra level suffices even though the minimum legal depth can cost twice as much. Fair bits and equally likely phases of an alternating sequence have the same density. For c = 1 the rates with one extra level are 1 and 1/2 respectively. Conversely all zeros and all ones both have entropy zero, with rates 0 and 1.

The statements hold unchanged for a **finite list** of caps. For cap j, assume a nonnegative charge w on strings with w(empty) = 0, a fixed constant K and

    w(u) + w(v) ≤ w(uv) ≤ w(u) + w(v) + K.

Use budget ⌊c log₂ N⌋ for that charge. In the formula for r include the term ρ/c for each cap, where ρ is the almost sure limit of w(X₁…Xₙ)/n. It exists and is constant by the subadditive ergodic theorem applied to w+K on nonempty segments. The charge per symbol is bounded by K plus the larger letter charge, so convergence also holds in mean. Examples include nonnegative letter weights, transitions with K = 1 and occurrences of a fixed pattern of length t with K = t−1. A violation of any cap forbids reuse. The empty list gives r = h. Reversal or bit complementation can be made free on each edge when the allowed transformations preserve the cap tests. Complementation alone need not preserve a ones cap.

## Lower bounds and a finite compiler

All remaining logs are binary. Delete unused gates. An output from g paid joins has a description of at most g log(g+2)+O(g+1) bits. Traverse the rooted graph depth first. Expand a gate at its first visit. Write one flag for expansion or reference. There are g expansions and g+1 references, each reference naming a terminal or an already discovered gate. This also covers a fixed finite set of orientation flags per edge. Hence at most 2^((a+o(1))N) words have cost at most aN/log N for fixed a > 0. For a < h, these lists eventually miss almost every stream. Indeed almost surely every sufficiently long prefix has probability at most 2^(−(h−δ)N) by Shannon–McMillan–Breiman. The mass of qualifying prefixes inside each list is summable when 0 < δ < h−a. Apply Borel–Cantelli and take a countable sequence of a increasing to h. No independence between lengths is needed.

Unfold the output graph into an ordered tree. A node above budget has only above-budget ancestors by monotonicity. A repeated occurrence of that node would therefore require some above-budget gate with two uses. Prune a branch when its piece first satisfies every cap, including the terminal letters for all large N. If the resulting tree has b leaves, its b−1 internal nodes all require different gates. For each charge,

    w(output) ≤ bB + (b−1)K.

This proves the lower bound ρ/c. If transformations are allowed, evaluate each piece in its final orientation. The charge bound still holds because eligibility is invariant.

Here is a deterministic construction allowing arbitrary aligned tiles. Fix k and positive integer fees ℓ(v) for k-bit words with Σ 2^(−ℓ(v)) ≤ 1. For all charges simultaneously raise those fees to

    λ(v) = max{ℓ(v), ceil((w(v)+K)/c) for each cap}.

Take b = ⌊log N − 4 log log N⌋. At any fixed alignment greedily combine consecutive full tiles until the next fee would exceed b. Ignore the two boundary fragments for now. For large N this is possible as k and the fee table are fixed. Every resulting piece satisfies all caps, since w(piece) ≤ Σ(w(v)+K) ≤ cb. All but possibly the last have fee greater than b−max λ. The number of distinct pieces possible is at most 2^(b+1). Indeed λ is a prefix code length by Kraft, and sequences of codewords of total length at most b inject into binary strings of length at most b. This code only counts pieces. No decoding work is free in the construction.

Build each distinct piece from letters in at most kb joins. Every subpiece is eligible for sharing. This costs O(kb·2^b) = o(N/log N) joins. Assemble the actual sequence by paying one join per additional piece. Pay O(k) for the boundary fragments. This bounds the total by

    Σ λ(v)/(b−max λ) + o(N/log N),

where the sum uses the particular full tiles, uniformly over targets and alignments at fixed k. To use an overlapping score, choose the cheapest of the k offsets. Its sum is at most 1/k times the sum over all complete sliding windows.

## Why one additional level suffices

For any η > 0 choose a fixed k and ℓ with E λ(X₁…Xₖ)/k < r+η. Use the maximum of 1 and the rounded-up negative log of a block probability under an equal mixture of the source and the uniform distribution. This obeys Kraft. On source samples, ℓ/k tends to h by Shannon–McMillan–Breiman, and it is bounded by 1+2/k. Each charge per symbol tends to its ρ and is bounded. The finite maximum therefore converges in mean to r. The finite compiler above now proves the unrestricted upper bound by the ergodic theorem on sliding windows.

We need a local version to control depth. For a word W of length L ≥ k define

    A(W) = (1/k) Σ λ(v)

over all its length-k windows. At least one offset has full-tile cost at most A(W). Consequently

1. At most k·2^(2k+t+1) length-L words have A(W) ≤ t. Record the offset, the boundary letters and the encoded sequence of full tiles.
2. Every charge satisfies w(W)/c ≤ A(W)+C for a constant C independent of L. The two fragments and their boundary defects cost only a fixed amount.
3. Almost surely, in any partition of the first N bits into length-L blocks and one short remainder, all but a vanishing fraction of full blocks have A(W) ≤ (r+2η)L, whenever L→∞ and L=o(N).

For the third claim put f = λ(X₁…Xₖ)/k. For fixed q replace each value of f by the average of the next q values including itself. On each block this changes the normalized sum by O((q+k)/L) because only the ends are affected. Average the absolute deviation of each block mean from E f. The triangle inequality bounds this average, up to the end error and the omitted remainder, by the time average of |q-window mean − E f|. For each q the latter converges almost surely to its expectation by ergodicity. This expectation tends to zero by bounded convergence as q→∞. This proves the claim without assuming ergodicity of the L-place shift or any mixing rate.

Choose L = ⌊log N/(r+3η)⌋. Build every block by splitting at its midpoint recursively, sharing identical eligible subwords. Good full blocks, meaning those with A(W) ≤ (r+2η)L, satisfy the caps eventually. Their count of possible **distinct** values is O(2^((r+2η)L)). Building one balanced tree per value costs o(N/log N) in total. The one short remainder costs O(L).

For the other full blocks choose a fixed d so that after d midpoint splits all pieces have length at most (log N)/2 and satisfy all caps for large N. This is possible by the linear bound on each charge. The universal dictionary of all such eligible small pieces and their balanced constructions costs O(√N log N). Finishing the exceptional blocks uses at most 2^d−1 joins per occurrence. The number of exceptional blocks is o(N/L), so the total extra cost is o(N/log N). Joining all roots in a balanced tree costs at most ⌈N/L⌉−1 gates. The depth is bounded by

    ⌈log L⌉ + ⌈log ⌈N/L⌉⌉ ≤ ⌈log N⌉ + 1.

Taking a countable sequence η↓0 proves the upper limit. This is an existence argument for minimum cost. The compiler need not know the source. It may try every fixed block width and keep the cheapest legal program.

## Why the last level matters

At length N = 2^m and depth m, the unfolded tree must be perfect. At each level with block width 2^j ≥ 2, pay once per distinct eligible aligned block and once per occurrence of an ineligible one. This count is optimal. Every occurrence requires a node at the given position in the tree. Distinct words require distinct gates and ineligible gates cannot repeat. Conversely identical eligible aligned words have identical balanced splits and can be merged from the bottom up. If reversals or complements preserve eligibility, take classes under those transformations.

For an upper bound, let j be the first index with 2^j > m/(r+3η). Levels j and above together cost at most 2N/2^j. At any fixed number of levels immediately below j, the good blocks are eligible and the number of distinct good values at each such level is O(2^((r+2η)m/(r+3η))). The exceptional fraction vanishes by the local argument. So each such level costs o(N/m). Choose the fixed number large enough that every still smaller width is at most m/2 and small enough to satisfy all caps. Those remaining levels together cost O(m·2^(m/2)). It follows that the limsup is at most 2r. This also settles r = 0.

Now let r > 0, pick r/2 < a < r, and take m = ⌊a·2^j⌋ as j grows. Widths below 2^j contribute o(N/m) by the same argument, since 2^{j−1} < m/(r+3η) eventually for sufficiently small η. At width 2^j almost every aligned occurrence must have its own node.

* If ρ/c = r for some cap, the fraction below budget vanishes. To see the local lower bound, use a fixed large k with E w(X₁…Xₖ)/k > ca. By superadditivity, w(W) dominates the sum of the charges of complete k-tiles at **every** offset, hence also their sliding average. Apply the preceding q-window argument to w/k. The cap per letter tends to ca.
* If h = r, suppose a fixed positive fraction δ of the blocks are copies of earlier blocks infinitely often. Encode each by a flag and either a pointer of m bits to an earlier occurrence, an index in the good-word list of length at most (h+2η)2^j+O(1) bits, or the raw 2^j bits for the vanishing exceptional fraction. Allow a fixed number of orientation bits. The resulting list of possible outputs has logarithmic size at most (h+2η−δ(h+2η−a)+o(1))N. For small η this contradicts the almost-sure lower bound for exponentially small lists. More explicitly, choose a rational rate strictly between this expression's limiting coefficient and h, and use as the list all outputs with valid descriptions no longer than that rate times N. No computability of the source is needed. Taking countably many rational δ proves the claim.

A repeated higher block would repeat its constituent width-2^j blocks. In the charge case, an eligible higher block would contain only eligible constituents. Consequently all levels from j up contribute (2+o(1))N/2^j in total. The normalized limit along this sequence is 2a. A countable dense choice of a, the lower bound r and the upper bound 2r give the entire interval of limit points. These constants concern **native joins**, independent of bit lengths used to encode references.

## Contiguous sources add their separate prices

Fix a finite list of independent stationary ergodic streams. At length N concatenate prefixes of deterministic lengths nᵢ = θᵢN+o(N) with θᵢ > 0 and Σ nᵢ = N. Let hᵢ and ρᵢⱼ denote the entropy rate and charge densities in stream i. With the preceding cap rules and unrestricted depth, the almost-sure normalized minimum is

    Σᵢ θᵢ max(hᵢ, maxⱼ ρᵢⱼ/cⱼ).

For an upper bound compile each segment at its own length and join the resulting roots. Budgets allowed at nᵢ do not exceed those allowed at N, and log nᵢ/log N tends to one.

For the lower bound, mark each segment where some charge term **strictly exceeds** its entropy. Choose a maximizing charge j = j(i) for each marked segment. Leave ties unmarked. Prune the output tree as before. Let bᵢ count pruned leaves contained wholly in marked segment i. At most two more leaves can intersect it at the ends. Their clipped pieces still satisfy its cap by monotonicity. Hence

    wⱼ(segment i) ≤ (bᵢ+2)(Bⱼ+Kⱼ).

Delete those bᵢ whole leaves for every marked segment. Contract unary nodes. If at least one leaf survives, exactly Σ bᵢ internal vertices disappear from the pruned binary tree. Each was an over-budget gate with only one occurrence. Keeping the unmodified under-budget subgraphs and rejoining the surviving leaves therefore costs at most the original number of gates minus Σ bᵢ. This reasoning uses the original orientation and permits the retained program to ignore all caps. If nothing survives, the original cost is already at least Σ bᵢ−1 and there are no unmarked segments.

All unmarked segments are intact in the retained output. Record their new positions with O(log N) bits per segment to extract them. Their joint normalized negative log probability tends almost surely to Σ unmarked θᵢ hᵢ by independence and the source theorem. The same graph count and summable small-list argument now lower-bound the normalized retained cost by this sum in the liminf. The deleted gates add at least Σ marked θᵢ ρᵢⱼ/cⱼ in the liminf. No random independence of the chosen cuts is required. Without source independence, in the uncapped model a repeated segment could share its entire construction with the first copy.

In particular half a fair stream and half all ones at c = 1 cost coefficient one, although the overall entropy per letter is 1/2 and the density tends to 3/4. Both causes of cost are now localized in different parts of the word.

## Checks and literature

Run `python3 -B crease/breadth/assembly.py` from the repository root. The first exact oracle enumerates ordered full trees and charges every ineligible internal occurrence and every distinct eligible internal word. Merging by word is valid even at a specified depth. Use the shallowest occurrence of each eligible word as its definition and replace its children recursively by their shallowest definitions. Length decreases, depth cannot increase and all eligible descendants stay eligible. The second exact oracle searches dictionaries of reachable under-budget substrings and uses shortest word segmentation to pay for the rest. A pruned tree supplies such a segmentation, and any such construction pays its entire dictionary cost. These independent unrestricted answers agreed on 1,530 input and budget pairs, all nonempty words through eight letters at caps 1, 2 and 8. The depth comparison uses the first oracle. It finds 353 strict improvements when one level is added. A separate decoder replays 56 compiler traces at 32,768 letters and rejects an illegal reuse.

The deletion step has its own independent test. Run `python3 -B crease/breadth/assembly_projection.py` with Python 3.10 or later. It checks all 3,294,720 projections at eight positions across 429 ordered full tree shapes, 256 outputs, caps 1 and 2 and all 15 nonempty subsets of four two-bit lanes. In 2,342,924 cases at least one join disappears. The outside ones fit into the deleted pieces plus the spill across cuts, and each crossing contributes at most one cap. Dropping the spill term would give a false bound in 796,372 cases. This tests the finite deletion inequality, independently of rate or distortion arguments.

For `00001001` at cap one, the minimum depth is three. Its perfect tree needs six joins. At depth four the successive joins yield `00`, `001`, `00001`, `00001001`. The repeated parts meet the cap and four joins are optimal. For `11111111` unlimited sharing costs three, while cap one forces seven.

* [Charikar et al., The Smallest Grammar Problem, pp. 2561–2562](https://web.cs.ucla.edu/~sahai/work/web/2005%20Publications/TransOnInfoTheory2005.pdf#page=8) describes BISECTION and its relation to binary decision diagrams. The unweighted perfect tree with sharing at powers of two is exactly this familiar representation.
* [Kieffer and Yang, Structured Grammar-Based Codes, Theorems 1 and 3](https://www.intlpress.com/site/pub/files/_fulltext/journals/cis/2002/0002/0001/CIS-2002-0002-0001-a002.pdf) treats redundancy of transmitted bits and structural bounds for grammar size. Universal coding itself is established theory.
* [Ganardi, Jeż and Lohrey, Balancing Straight-Line Programs](https://arxiv.org/abs/1902.03568) obtains logarithmic depth with constant-factor growth from arbitrary grammars. The additive one-level constraint and first-order gate coefficient here are different questions.
* [Bieniawski, Assembly Theory and the Smallest Grammar Problem, §2A](https://arxiv.org/abs/2608.19228) discusses the equivalence between string assembly steps and binary straight-line grammar size. This equivalence is prior work.
* Closely related asymptotics include [Gröpl, Prömel and Srivastav, Ordered binary decision diagrams and the Shannon effect](https://doi.org/10.1016/j.dam.2003.02.003). The [abstract of Gröpl’s dissertation](https://doi.org/10.18452/14357) already highlights exceptional ranges near variable counts 2^j + j for random functions. Only metadata for the article and the abstract for the thesis were checked. Treat oscillations for fair strings as particularly exposed to prior results. Node suppression and variable order must be aligned before comparing constants.

The local cap and exact-depth claims are candidates for external scrutiny. The search was partial, and no publication priority is asserted.
