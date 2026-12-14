---
type: Research Note
title: A de Bruijn family with two different obstructions
generated:
  by: openai/codex
  at: '2026-12-14T16:03:10.408Z'
superbee_updated_by: openai/codex
---
# A de Bruijn family with two different obstructions

[Explicit hard-pattern challenge](../hard.md) · [Small oracle](audit.md) · [Counterexample to adding phase complexities](review.md)

**Result.** A deterministic linear-size traversal constructs length-n targets with no repeated windows of length ℓ = 2 max(1,⌈log₄ n⌉). They need Ω(log² n) paid turns with unrestricted complete resets. If at most one phase may have more than two turns, they need Ω(n/log n) even with any number of shorter phases interleaved and arbitrary overwrites. The latter bound does not settle the unrestricted question. Both proofs allow old tips touching a later hinge, provided they are carried without being rewritten. They also apply under the stricter no-contact convention.

## Construct the targets

Use the graph behind [N. G. de Bruijn's 1946 paper](https://pure.tue.nl/ws/portalfiles/portal/4442708/597473.pdf#page=2). An edge is a binary word of length r, from its first r−1 letters to its last r−1. Record the first letter of each traversed edge. In a cyclic Euler tour, successive r-windows then read exactly the edge list. See also the [graph construction](https://debruijnsequence.org/db/db/db/graph). Here 0 means M and 1 means V.

Set j = ℓ/2. Construct a particular Euler tour at order 2j.

1. First use the order-j graph with just its all-zero loop deleted. Begin at the all-zero vertex, allowing the empty vertex for j=1. Read the 2^j−1 initial letters of its edges in Euler order. Interleave a zero **after** each letter. Each cyclic 2j-window now contains a one on exactly one parity. Conversely every such word occurs once, since the active parity sees each nonzero j-bit word once.
2. This new circuit starts at v = 0^(2j−2)1. Indeed the first j-bit edge is 0^(j−1)1. The last edge returning to v is 0^(2j−1)1, because its initial bit is the inserted zero. Insert the all-zero loop of order 2j immediately before this last edge. This simply appends one zero to the recorded string. In particular its first 2(2^j−1) sites still have zeros on all even positions.
3. Finish at v with the remaining edges, those having a one on each parity. The edge starting with v and ending with an appended one belongs to this set. Both this graph and the smaller graph in step 1 are balanced, since rotating a qualifying edge by one converts an incoming edge to an outgoing one at the same vertex. Repeatedly shifting and appending one preserves membership and reaches the all-one state. The nonisolated part is therefore connected, so both Euler tours exist.

Take the first n letters. The full cycle has exactly 4^j letters and every cyclic ℓ-window once. Truncation preserves distinctness of ordinary ℓ-windows. The code uses stack-based Euler tours taking the available zero edge first, then one, and reading the reversed list of completed edges. There are O(n) word operations on O(log n)-bit indices. This defines a family indexed by n. Prefixes across different exponents need not agree.

## A local parity bound survives all resets

Only the initial interval of this construction is used here. Let H = min(⌊n/2⌋,2^j−1). On the even sites through 2H all requests are M. The rest may be anything. For j≥3, H=2^j−1. On the whole length-4^j word, both parities contain both signs. The bound does not require a fixed periodic target.

Look at one turn. The strip is a continuous piecewise linear path of unit slopes. Transverse crossings of its axis alternate in orientation along the material, hence receive alternating signs. Touching a tip does not change the side of the axis and contributes no crossing. Integer reflections preserve parity, so a turn either misses the selected even sites altogether or its crossings there form a consecutive segment of that alternating list. A bent vertex stays bent until reset because its two neighbors remain coincident under every common reflection.

Count backwards from the last phase. Suppose Y of the H sites are touched by later phases. A preceding phase of k turns adds d sites. Those sites must get M. Every V written there lies among the Y covered sites, with no repeated writes in one phase. Hence d ≤ Y+k by alternating signs. Turn i can hit at most 2^(i−1) sites by inverse branching. At most one M is possible on the first turn and at most 2^(i−2) on each later turn, so d ≤ 2^(k−1).

A useful numerical relaxation is D(0)=0 and, for c>0,

    D(c) = max over 1≤k≤c of min(D(c−k)+2^(k−1), 2D(c−k)+k).

Every valid program costing C satisfies D(C)≥H by induction. The inequalities also match the numerical hypotheses of [Sharp.lean](https://github.com/mikec-ai/fingerboard-game/blob/7a16d17bc4947d787af4f253b10ca85c4164d29e/crease/reset/Sharp.lean), giving C ≥ j(j+1)/2−1 when H=2^j−1. The transfer from local crossing alternation here is a hand argument.

For a direct order proof, if C≥j² there is nothing to check. Otherwise shift every coverage count by C. On a reverse step, d≤Y+C, so a long doubling needs a large k. More precisely, use weights w(i)=(1+⌊log₂ i⌋)/2^⌊log₂ i⌋ for i≥1 and Φ(t)=Σᵢ₌₁ᵗ w(i). These weights are nonincreasing. The increase of Φ(Y+C) in a step with d>0 is bounded by the sum on d,…,2d−1. Writing d=2^s+r with 0≤r<2^s, this is s+1+r/2^s ≤ k by d≤2^(k−1). Telescoping gives C ≥ Φ(H+C)−Φ(C) ≥ j(j+1)/2−O(log² j). This is the familiar [dyadic potential](../../012/potential.md) used with a local constraint.

## A stronger bound if only a few phases are long

Here the only property of the target is the lack of repeated ℓ-windows. Record one flat-start phase as a string over blank, M and V on the whole integer line. Count length-ℓ windows up to reversing and exchanging M and V together, leaving blanks blank. A k-turn phase has at most 1+kℓ such classes. To see this, delete the first turn and apply its suffix to the flat line. The suffix may be geometrically inadmissible on its own, but the coordinate and crossing rules still define its output. On the stationary open side of the original first hinge, the two histories agree because every site and its immediate neighbors were unchanged. The moving open side mirrors this stationary side with signs exchanged. Only windows containing the first hinge can add classes, at most ℓ. With no turns every site is blank.

Thus a single phase has at most 1+2kℓ ordinary factors. Complete resets let us superimpose these ternary strings in order. At each site the last nonblank letter wins. The number of different joint windows is bounded by a **product**, since a tuple of phase windows determines the final window. Adding the counts would fail by the [independent counterexample](review.md).

Fix any threshold t≥1. Suppose at most p≥1 phases have more than t turns. Delete the shorter phases, wherever they occur. They touched at most C(2^t−1)/t sites, by capacity and the increasing ratio (2^k−1)/k. At most ℓ times as many windows can change. Apply the arithmetic-geometric mean inequality to the remaining factors, padding with empty phases to reach p. For n≥ℓ this gives

    n−ℓ+1 ≤ (1+2ℓC/p)^p + ℓ C (2^t−1)/t.

For fixed t and p this forces Ω(n^(1/p)/log n) turns. At p=1 this is the target order as a lower bound, even allowing arbitrary numbers of short correction phases. If p=0 capacity alone gives Ω(n) for fixed t. No matching construction for the restricted model is asserted.

For unrestricted phases this method by itself gives Ω(log² n / log log n). Indeed assume C<log₂² n and take t=⌊log₂(n)/2⌋. The short phases affect o(n) windows. Each remaining factor has size O(log³ n), so Ω(log n / log log n) long phases are needed. The local parity argument yields a stronger bound for the particular Euler tour above.

## A second attempted transfer fails

An idea from [Forster's sign-rank method](https://www.sciencedirect.com/science/article/pii/S0022000002000193) was to arrange targets in a square matrix. Encode M,V,blank by +1,−1,0 respectively. Weight consecutive phase matrices by 1,2,4,… so the sign of their sum implements the last write. Ordinary rank is subadditive. Unfortunately, a single phase can already have very high ordinary rank.

Let N=2^e. On N² sites fold the right side left at (N+1) times N/2,N/4,…,1. These are exact midpoint halvings on the scaled lattice. They write precisely the sites (N+1)i for i=1,…,N−1. Indeed the first fold keeps both exterior rays clear, each next hinge bisects the remaining interval, and all old tips are at its endpoints. The off-lattice sites cannot reach a hinge. In the row-major N by N matrix these entries occupy the first subdiagonal, giving real rank N−1 at cost e. This defeats the proposed bound on individual phase ranks. It does not rule out other uses of sign rank.

## Reproduction

Run `python3 -B crease/signals/hard-cross.py` or add `--word 12` for a specific word. Python 3.10+ suffices. The tests verify cyclic uniqueness through 1,048,576 sites, perturb the first symbol, check the local bound on 4,648 signed useful phase records through length 12 under both tip rules, compare small costs with the previous backward solver through length 9, and replay rank examples up to 127 nonzero entries in seven turns.

| Length | Unrestricted lower bound | At most one phase longer than two | At most two | At most three |
| ---: | ---: | ---: | ---: | ---: |
| 65,536 | 35 | 1,170 | 35 | 35 |
| 1,048,576 | 54 | 14,980 | 54 | 54 |
| 2^32 | 135 | 38,347,922 | 2,048 | 135 |
| 2^50 | 324 | 6,433,713,753,387 | 671,089 | 3,121 |

The last two rows evaluate inequalities without generating the words. These are necessary costs, not exact optima. A next test is to replace factor counts by a constraint that tracks which positions inside each window survive later phases. The gap lies in limiting how much independent information many long phases can contribute together.
