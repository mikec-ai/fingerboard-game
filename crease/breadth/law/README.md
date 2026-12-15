# What placement can cost

[Interactive folding comparison](Placement.html) · [Two-page note](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-placement.pdf) · [Proof status in Superbee](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/law.md) · [Lean audit](audit.json)

There are two distinct results here. The first says where to find a gap in folding cost. The second gives one optimized price for two constrained construction models. The reflection argument for folding does not follow from the common price.

## Moving the same nine bits

Start with 87 alternating signs, beginning with 0. Insert **011100101** after 32 signs or after 80. Each strip has 96 sites. The two strips have identical overlapping substring counts through length eight, including every window crossing either boundary of the insertion. The minimum costs at height four are **64 and 84 turns**. Changing the nine bits leaves the first price fixed and the second in the interval 80–89.

Every phase starts flat on the infinite strip. A paid turn reflects a whole world side. Reversed layers receive the opposite sign. The hinge must cross material, no tip may touch the hinge, and no exterior site may be marked. A free full reset preserves ink. New marks can overwrite earlier marks. Height counts material edges over every world unit interval after each prefix. A crossing limit instead counts straight material sites at the current hinge.

For integers s ≥ 1 and L ≥ 4s take 3L sites and insert any 2s+1 bits after L or 3L−4s background signs. The following Lean statements are in Crease.Law.Strip.

| Entry point | Scope |
| --- | --- |
| [same_windows](SourceWindows.lean) | Explicit bijection on starting positions for all lengths k ≤ 2s. At s=1,L=4, payload 000, the pattern 001 already distinguishes the words at k=3. |
| [playing](SourceStrip.lean) | Each turn at a hinge with at most two crossings earns at most one final agreement with any reflection-invariant reference. This includes the alternating reference and its complement. |
| [height_iff](SourceHeight.lean) and [low.bound](SourceHeightBound.lean) | A strict phase fits four layers exactly when it has at most two turns. At least two turns per three completed sites are needed in aggregate. |
| [triples_spec](SourceTriple.lean) and [placement](SourcePlacement.lean) | At most 2L turns versus at least 3L−4s. At L=8s, a gap of at least 25% for all payloads with matching window counts through one twelfth of the length. Applies under either cap. |
| [low_exact](SourcePlacement.lean) and [late_exact](SourceEndpoint.lean) | The middle minimum equals 2L under height four. The late minimum equals the number of alternating matches under either cap. All minima have legal witnesses. |
| [seam_price](SourceSeam.lean) | Reverse every sign after position a in an alternating strip. At height four the exact minimum is max(2L, a, 3L−a) for every cut, including the ends. |

The last control is important. A one-parameter pattern already shows a large price difference. The example isolates placement, without identifying information density as its cause. The two caps are distinct. The Python check gives a nine-turn, 15-site example with two crossings per hinge, reaching height six. Height four would require at least ten turns. No result here asserts a layout gap for uncapped folding or a physical thickness model.

[A stricter follow-up](Parity.md) also holds both parity counts fixed. Its integer inequalities are checked by [a separate script](check_parity.py). The general argument is provisional and outside the Lean audit.

## The common price and its limits

Fix independent stationary ergodic binary streams of equal length and a fixed total allowable Hamming error fraction D ≥ 0. A sample is read either as a concatenated word or as equal horizontal bands in a square matrix. In the matrix model the side m is a multiple of the number of lanes d. The caps have a common coefficient c > 0 and **different scales**.

* [Assembly](JoinMachine.lean) pays one per binary join. A part containing more than floor(c log₂ N) ones can be used only once. The minimum is multiplied by log₂ N / N.
* [Relays](Relay.lean) serve requested record-client pairs using rectangles. Pay for both record and client pins. At most floor(c log₂ m) records may feed one relay. The minimum is multiplied by log₂ m / m². Either require a disjoint partition of the reconstructed requests or permit overlaps.

[common_lossy_price](SourceRelayAggregate.lean) puts the two normalized minima on the same sample and proves that both converge almost surely to the same number. Their difference tends to zero at matched sizes. [native_limit](SourceRelayNative.lean) also states the relay theorem directly for nonempty rectangles and symmetric difference. At D=0 the answer is the average over lanes of max(hᵢ,pᵢ/c), where hᵢ is the entropy rate in bits and pᵢ the density of ones.

For D>0, at each positive block length k choose a joint input and reconstruction law for each lane, preserving its input marginal. For each lane take the larger of mutual information per symbol and expected output ones per symbol divided by c. Average those maxima, then minimize over the joint laws with **one shared** average error bound. Take the infimum over k. This is [rateA](PoolRates.lean). The alternative rateC takes the maximum after averaging the two demands.

| Reused proof step | What the machine still has to supply |
| --- | --- |
| [Counts on independent lanes](SourceProduct.lean), [projected dictionaries](SourceLaneCount.lean), [cyclic profile bounds](SourceCyclicTables.lean) and [the optimized converse](SourceConverse.lean) | Each machine proves which outputs can remain after projection. Assembly accounts for parts crossing a cut. Relay restriction accounts for omitted records. No joint-shift ergodicity is presumed. |
| [Finite codebooks](CoverPool.lean), [nearby joint tables](CoverLimit.lean), [periodic sources](SourceAssemblyPhase.lean), [one common book](SourceRelayBook.lean) and [allocation with slack](PoolAttain.lean) | Assembly builds and concatenates the parts. Relay code groups rows and pays for the library, record pins, row pins and leftovers. |
| [Assembly limit](SourceAggregate.lean) and [relay limit](SourceRelayAggregate.lean) | The native costs and the allowed plans differ. Neither proof asserts equality of the unnormalized minima at finite length. |

[FairConcrete](FairConcrete.lean) constructs examples using a [probability law](SourceFairMeasure.lean) whose [ergodicity](SourcePoolFair.lean) follows from prefix uniformity. These two comparisons use different denominators.

1. **Pooling.** For one fair lane and m all-one lanes at c=m+1/2 and D=0, the native join and relay prices divided by the pooled benchmark converge to 2−1/(2m+1). The comparison with rateC is sharp. The [follow-up](../oracle/OracleSharp.lean) makes this a comparison with the actual minimum for the three-stage reversible model.
2. **Separate optimization.** On fair bits set c=1/ε and D=1/2−ε. Optimizing information and output cost independently, then taking their maximum, can underestimate **both** native prices by any prescribed factor. The first limit sends the input length to infinity at fixed ε. Only then does ε tend to zero. The ratio for the limiting price is asymptotic to √(ln 2/(8ε)). [FairRates](FairRates.lean) accounts for all positive block lengths, including correlated reconstructions. There is no uniform finite-size threshold.

### Scope of this checkpoint

[Gate.lossy_lower](SourceGate.lean) proves the pooled lower bound for the specified reversible oracle with clean scratch, a fixed address order, and a cap on the effect of omitting a readout toggle. [GateLimit](GateLimit.lean) proves the matching scale for a balanced family of slots. The [next replay](../oracle/README.md) supplies the stationary upper bound for contiguous lanes in the three-stage model. The growing-window layout comparison and the limiting machine-specific success exponent remain open proof obligations. [CoverSuccess](CoverSuccess.lean) handles finite lists of a fixed input type. The folding experiment above is separate from the manuscript’s random layouts. No novelty, peer-review or universality claim is made.

## Reproduce

From the repository or extracted archive root, use Lean 4.19.0 and a clean built Mathlib v4.19.0 checkout at c44e0c8ee63ca166450922a373c7409c5d26b00b. The verifier trusts the external libraries and rejects a different Mathlib revision. It stages the pinned Study 019 and Study 020 dependencies with the new sources, checks listed theorem names, walks axioms and replays the safe local declarations in a clean environment. Use a fresh output directory.

```sh
export MATHLIB=/path/to/mathlib4
python3 -B crease/breadth/law/check_strip.py
python3 -B crease/breadth/law/check_parity.py
python3 -B crease/breadth/law/check_audit.py
crease/breadth/law/verify.sh --mathlib "$MATHLIB" --jobs 3 --output /tmp/crease-law
python3 -B crease/breadth/law/check_audit.py /tmp/crease-law/audit.json
```

The first Python check independently enumerates 584 small optima by reverse search, replays 420 constructed targets, checks 8,184 placement pairs and exercises counterexamples. The audit check verifies source hashes and seven intentional failure cases. It cannot substitute for Lean replay. Check the standalone HTML with the repository's Playwright dependency and `CHROMIUM=/path/to/chromium node crease/breadth/law/check_ui.mjs`. The page uses no network resources.

The proof material includes a specialized construction adapted from Mathlib's Probability.ProductMeasure by Etienne Marion. See [NOTICE](NOTICE) and [the license](LICENSE-Mathlib).
