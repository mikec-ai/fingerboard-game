# Model, priority and verification review

14 December 2026 · Internal review of [the manuscript](Study019.tex) and [the finite theorem](https://github.com/mikec-ai/fingerboard-game/blob/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/credits/Sharp.lean)

## What would settle the published question?

[Cardinal et al., Algorithmic Folding Complexity, journal author manuscript](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) give an upper coefficient four with arbitrarily small slack in Theorem 4 for some-layer turns with reverse unfolding. The closing question asks whether that upper bound is possible with all layers. Check the [model on pages 2–3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=2) and the [parallel question in the conference version](https://erikdemaine.org/papers/PleatFolding_ISAAC2009/paper.pdf#page=10). The review used author copies. The [journal record](https://doi.org/10.1007/s00373-011-1019-0) identifies the article as Graphs and Combinatorics 27 (2011), 341–351.

A uniform upper coefficient at most four for a legal subclass suffices. The strict integer construction gives one. Here are the steps an external reader should challenge.

1. The infinite strip starts at the identity. Each material unit interval is mapped with unit slope magnitude and integral endpoints, so every world hinge preimage lies at an integer site. Exterior safety includes both infinite rays. Every paid axis has a preimage and no tip there.
2. A strict axis therefore has through joints across all layers. The stack is exposed on top, and the entire selected side can rotate as one piece. At intermediate angles moving off-axis points are away from the plane of the stationary material. On landing, reverse their order and flip orientations. An even alternating orientation list survives that operation. The first turn establishes the common alternating order, and later turns concatenate compatible lists. Compare [Arkin et al., §2 and Fig. 5](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6). The swing determines opposite signs for opposite material orientations. This argument uses zero thickness and permitted superposition.
3. A complete reset is a permitted reverse unfolding. Earlier signs persist except on sites written again, as required by the ideal last-fold convention. No selection of a subset of layers is needed. This proves an upper-bound transfer under the stated interpretation. The formal state omits stack order and three-dimensional motion. Lean does not check the transfer.
4. The strict lower bound is a separate formal theorem. For the hand extension to LIFO rewind, append enough undo operations to return to flat. The history is determined by a balanced push/pop word plus a list of crossing label, side and sign triples. There are at most (16n)^k descriptions at cost k. This is the counting idea of Cardinal et al., Theorem 3, specialized to productive all-layer moves. The estimate does not license arbitrary alternative unfoldings or imply a lower bound in every stronger mechanical model.

## Priority check

I searched for the title in combination with all-layers, arbitrary sequences, upper bound, fold complexity and pleats, including searches confined to the period after 2011. I checked the introduction, algorithm and closing question in the author copy and the cited simple-fold rules. I also looked up the two matching publication records via OpenAlex and screened their forward citation lists by title. On this retrieval the [journal query](https://api.openalex.org/works?filter=cites:W2783369107) returned seven records although the work metadata reported eight citations. The [conference query](https://api.openalex.org/works?filter=cites:W1498164696) returned six, including the journal version. These indices can miss papers. The discrepancy remains unresolved.

The closest apparent matches require checking the cost model.

* [Inverse String Folding with Minimum Crease Complexity](https://doi.org/10.1007/978-3-032-42866-0_7) was screened via the [SPIRE proceedings](https://link.springer.com/book/10.1007/978-3-032-42866-0) and the project's [independent abstract review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/literature.md). The reported objective counts creases of a compatible projected string. I did not obtain its full text.
* [Optimal Simple Fold-and-Cut of a Polygonal Line](https://doi.org/10.1007/978-981-96-6561-7_26) concerns alignment for a cut. The project's earlier literature review compared the technical report and the later abstract. This was a metadata and prior-review screen only.
* [Folding a Paper Strip to Minimize Thickness](https://arxiv.org/abs/1411.6371), screened by abstract, minimizes a thickness objective for a specified pattern, a different resource.
* The [Allouche survey](https://webusers.imj-prg.fr/~jean-paul.allouche/japon.pdf#page=6) recognizes folding as a sequence complexity measure. This is a precedent for the connection to combinatorics on words.

This search did not identify a matching published resolution of the all-layer upper bound. It does not establish priority. Obtain independent review of the inclusion and the current literature before claiming an open problem solved. In particular the count does not exhibit a deterministic family attaining worst-order complexity.

## Why the shorter proof works

Under the original common radius law each retained center has weighted pair mass at least 1+1/J. Excluding used scales and tiny radii still leaves at least 1+1/(2J). For a single center tilt each draw by that pair weight and renormalize. Zero progress has probability at most the reciprocal of the remaining mass. The tilted expected number of draws to hit j pending endpoints, truncated at 8J² draws, is at most 6J². Stop on success. The likelihood ratio at the stopping prefix is at most τ^(j+1). The extra exponent matters since a draw can add two endpoints.

Returning to the common law before summing over centers is necessary. Combining center-dependent tilted laws directly would not produce shared radii. The proof loses only a constant in the density bound before amplification by subset sums. Choosing a fixed positive budget slack absorbs that loss. This is a hand simplification of the deterministic project proof. The exact formal result does not depend on these probability manipulations.

The control with j=1, τ=3 and one valid two-endpoint draw of probability 1/8 illustrates the overshoot. The tilted draw succeeds surely, so its likelihood ratio is eight, greater than τ and less than τ². The other 360 checks use small synthetic adaptive laws. The [reproduction guide](README.md) distinguishes these examples from the formal proof.

## Architecture

The package shares the existing source loader and preserves the original Lean verifier without editing its import graph. A digest gate checks all 70 inputs before the verifier starts. In the kit, a local source tree replaces the loader. A second independent transcript interpreter checks the seven-turn phase without importing a planner. The same mathematical motion can be tested against either the Lean or a future fast selector. A cap on stack depth or a carried tip changes the state or legality checks. A second model needs a separate endpoint theorem and replay rather than a switch in this verifier. The paper deliberately keeps the alternative proof separate to avoid implying kernel verification of a new probability argument.
