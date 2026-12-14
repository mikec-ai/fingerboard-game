# Optimal-order folding at logarithmic global height

14 December 2026 · Research draft for review · [Manuscript](height.tex) · [Two offline demonstrations](index.html) · [Finite proof review](review/discrete.md) · [Alternative argument](review/energy.md)

How many folds are needed to write an arbitrary string if the stack has to stay short everywhere? In the strict all-layer model with free complete resets, the proposed answer, up to absolute constant factors, is

**Θ(n / log₂ n + n / R + n / K)**

for the worst minimum over binary strings of length n ≥ 2. R ≥ 2 bounds the number of layers above each open unit interval at every stage. K ≥ 1 separately bounds the number of straight crossings at a working hinge. Omit the last term without that cap. Each turn must have a crossing, avoid old tips and bend only sites 1 through n. The last sign at each site survives. Height measures geometric multiplicity on an ideal line. Material thickness, layer order and the cost of unfolding are outside this result.

This would remove the residual slowly growing loss in the [earlier arbitrary-word upper bound](../stack/any.md). The [separate Study 019 supplement](paper/README.md) proves the uncapped leading constant one in Lean. The full height result is a **hand proof** awaiting external review. The [follow-up](../midpoint/README.md) verifies the selection lemma and recursive placements in Lean. Geometry and total cost remain separate. We make no priority claim.

## Where to challenge the proof

1. The lower bounds count programs and writes. A turn with k crossings leaves at least 2k layers beside its hinge.
2. A two-child tree can put 4ᵈ requested signs on the strip in 3·2ᵈ − 1 turns with at most 6·2ᵈ − 2 layers. Its two children can be different. The hard step is finding a suitable tree inside arbitrary data.
3. Sections 3–4 of the manuscript count equal sums in a moving interval, normalized by the full interval count. On some pair of scales those counts nearly agree. A finite decomposition, with a small expansion of the larger interval, forces many close and far pairs to share a midpoint. See [the discrete proof](review/discrete.md), [the Gaussian alternative](review/energy.md) and [a generalization to multiple distance ranges](review/bins.md).
4. Recursively select a symmetric subset of the left endpoints in each range. The right arm translates this subset. Symmetry about the child's own midpoint makes the translation exactly the reflection about the parent's midpoint. The selected sites are a subset of the requests. Other writes lie in unfinished residue classes.
5. Split into stride-six lanes, amortize the cost as each sign becomes sparser, then recurse on two remaining classes modulo three. Section 7 also gives a bound at prescribed minority fraction p when Q = min(R,K) ≤ n^(1/9). Under that hypothesis the worst minimum is Θ(n/Q + n H₂(p)/log₂ n), where H₂ is binary entropy.

## Reproduction

Open index.html locally. It runs without network access. From this directory run the following with Python 3.11 or later and assertions enabled.

~~~sh
python3 -B checks.py
python3 -B review/integer.py
python3 -B review/energy.py
python3 -B review/spot.py
~~~

A full TeX Live installation can build the manuscript with two passes of pdflatex on height.tex. For the other two studies see [Study 019, model audit and Lean replay](paper/README.md) and [neutral-atom pickups, controls and certificate verification](atoms/README.md). The atom benchmark is an independent application of compatibility and set cover. It does not require the new height lemma.

[paired.py](paired.py) reuses the earlier tree compiler. It searches doubled radii in increasing order. A window with minimum u extends up to 6u/5. Its index diameter D is at most u/10. For a nonleaf child u ≥ 16 implies 8(3D+1) ≤ 3u, no greater than the opening radius. For a leaf u ≥ 3 suffices. A far window starting at least four times the near maximum gives the second guard. At the scale in Lemma 3 each of the two prescribed ranges fits inside a window starting at its first available radius, even with the maximal extension. Each extended window fits in floor(S) indices. The first successful near window minimizes the upper endpoint among successes because these upper endpoints are nondecreasing.

* budget="proof" enforces the sufficient condition with integer powers, using minimal bounding width. Its enormous threshold makes practical-sized inputs fall back to singletons. Descending to smaller depths while removing requests is valid because the lemma guarantees a group whenever the original lane-width test passes.
* budget=None tries every sum under the window restrictions. A negative result leaves other trees possible. The test suite includes a legal 16-site group it misses.
* An integer budget limits sums per call. With three sums, the earlier segmentation planner used fewer turns on **all four** 100,000-site comparisons at R=128, K=64. The new result is asymptotic. No finite speed gain is claimed.

The controls include all 20,475 four-point subsets of 28 indices, planted groups through 4,096 sites, direct material-edge simulation with exterior rays, inverse replay, and deliberate sign and tip errors. These test the geometry and small counting identities. They cannot check the large-size existence argument by enumeration.

## Next decision

The [finite selection theorem](../midpoint/Radii.lean) is now checked in Lean. The geometric argument is the next formal step. The unsolved quantitative question here is whether logarithmic global height can retain the uncapped leading constant one. Improving the practical planner would require separate evidence at finite lengths.
