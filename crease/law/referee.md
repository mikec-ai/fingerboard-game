---
type: Research Note
title: Which implication did the kernel actually check?
generated:
  by: openai/codex
  at: '2026-12-15T02:33:12.199Z'
superbee_updated_by: openai/codex
---
# Which implication did the kernel actually check?

15 December 2026 · Internal review · [Breadth argument](../breadth.md) · [Provisional claim policy](../project.md) · [Earlier control](../breadth/grooming.md) · [Frozen paper source](https://github.com/mikec-ai/fingerboard-game/blob/23e6ee62d7fd246fd37e977b1de59b7fb98d22c6/crease/breadth/Price.tex)

## At the start of verification

The [initial Lean statements](https://github.com/mikec-ai/fingerboard-game/blob/23e6ee62d7fd246fd37e977b1de59b7fb98d22c6/crease/breadth/Architecture.lean#L108-L158) concern finite sets, an ergodic binary source and upper bounds on counts expressed in nats. The conclusions say that almost every prefix eventually escapes a cheap dictionary or every coverage set associated with a cheap plan. Both implications were replayed. All construction claims below remain provisional until corresponding end-to-end proofs are checked.

| Claim in the paper | Evidence that must reach the model |
| --- | --- |
| Native price on a single source | Legal outputs, exact costs and size-dependent caps. An admissible construction and an independent count. A pathwise limit, including the zero entropy case. |
| Multiple lanes with errors | Independent streams. One total error budget. All subsets in assembly and distribution. Only the two extremes for the reversible model. An achievability proof paying for addressing, preparation, readout and restoration. |
| Factor two | The optimizers can differ with errors. Compare minima on the same feasible space, take the appropriate limits, identify them with actual costs and instantiate the fair and constant sources for sharpness. |
| Equal-window layouts | The same fair bits and all growing-window counts must match. Floors, guard lengths and the last shortened gap matter. Limit in size with d fixed, then increase d. |
| Divergence under combined constraints | Finite channel calculation, reduction from blocks, correspondence with the machine laws, then the small-ε limit. A finite balanced-shell example concerns constrained lists only. |
| Rare exceptional targets | Both target-count bounds at each tolerance, order of limits, empty feasible sets, and the admissible input sizes for each model. |

I checked the written claims against the original paper and its lane notes. A new Lean theorem about one line of this chain does not discharge an earlier or later line. The lead owns integration of each declaration, the clean run and synchronization. External expert review and publication priority are unconfirmed.

## Follow-up controls

* **Independence has a precise use.** In two fair lanes of length s the dictionary of all pairs (x,x) has only 2ˢ members. A single fair path copied into both lanes hits it every time. Counting marginal rates as two independent bits per position would predict eventual avoidance. This failure persists at every length. The Lean proof uses the product measure.
* **Even the product measure need not be ergodic for the joint shift.** Use two independent, uniformly phased alternating paths. Each lane is ergodic. Equal phases define a joint invariant event of probability one half. The new product converse peels off one lane, bounds the number of large fibers, then uses the remaining independent lanes on the small fibers. It never assumes ergodicity of the tuple.
* **Wrapped windows require a length guard.** For s = 1 and k = 2, let the target consist of either single bit, equiprobably, with fixed output. The sole window is 00 or 11. It has one bit of entropy. Twice the target entropy is two bits. The displayed covering inequality on page 5 therefore needs s ≥ k, which holds eventually for fixed k. A mask must cover each original coordinate exactly k times.
* **Units matter in the projected converse.** Use nats per lane length s. The whole price in bits per input symbol must be multiplied by d log 2. Individual lane loads and uncertainties in bits per symbol each receive only the log 2 factor. For each retained lane use its empirical conditional entropy, divided by k, as uncertainty. Taking the maximum against the load before summing and taking it after summing are distinct operations.

## Scope of the new source proofs

The source modules now compile locally. Check [the working record](../law.md) for integration and fresh replay. This review contributed those modules and should not serve as their sole independent review.

1. The product dictionary bound allows arbitrarily chosen dictionaries fixed before the sample is drawn. In the profile version, a realized plan, retained set of lanes and profile may vary with the observed sample. The enclosing books and uniform bounds must be supplied. Polynomially many labels have subexponential cost.
2. The pair of projected and pooled lower bounds uses exactly the two operations on maxima described above. In particular the pooled version needs a separate total-load bound. Neither implication on its own proves that a particular machine attains a block optimum.
3. The native converse allows an arbitrary machine with an explicit finite output count. The assembly specialization has no count assumption. At almost every path, for every a below the source rate in nats and all sufficiently large n, any successful g-join execution obeys g log n > a n. This works at all reusable budgets B(n). The separate width lemma chooses a legal logarithmic scale for the dictionary compiler.

## Integration review

Local Lean compilation returned the standard three axioms for the following endpoints. The release record on [the parent page](../law.md) determines which versions have also passed a fresh replay. I helped build the product-source and native converse proofs, so those pieces still merit independent scrutiny.

| Endpoint | Interpretation to preserve |
| --- | --- |
| `assembly_lanes_limit` and `Relay.lanes_rate` | Independent stationary ergodic lanes, fixed d ≥ 1 and c > 0. The exact normalized optimum tends almost surely to the average of the individual maxima of entropy in bits and one-density divided by c. Assembly uses every common lane length. Relay side lengths are d r with r increasing, for partitions and covers. |
| `assembly_lossy_lower` and `relay_lossy_lower` | For fixed total error fraction D ≥ 0 and any real a strictly below the optimized block price, almost surely every sufficiently late legal approximation within that budget costs more than a. The conclusion applies to any output chosen after observing the sample. The projected count, actual joint tables, compactness and order of limits are discharged. Separate upper proofs were completed during integration. |
| `assembly_lossy_limit`, `Relay.relay_lossy_limit` and `common_lossy_price` | All three actual optima, for joins, disjoint relays and overlapping relays, converge almost surely to the same optimized block price A. Here d, c and D are fixed. The normalized difference on the same samples tends to zero at matched sizes. This includes zero-rate cases where a ratio would be undefined. |
| `Pool.sharp` and `Fair.unbounded_penalty` | The first concerns the ratio of the two block optima. The second compares a joint channel optimization with separate optimizations. A claim about the ratio of actual machine minima requires the corresponding native equalities. |
| Reversible oracle | The support restriction concerns omitted readout toggles. The balanced-slot construction pays for preparation and restoration. Its special sequence of lengths and per-slot balance do not give the entire independent-stream limit. |
| Strip placement | A new deterministic example under explicit geometric caps. Its window agreement and price separation are separate from page 8's random layouts for joins, relays and gates. |

The multi-lane proofs share one finite count interface. It permits both a grammar and a rectangle cover. The code cost increases with the number of operations. Weight outside the selected lanes reduces it by an amount proportional to that weight. A rectangle pin carries half the log of the total matrix size, since it names a row or column. A join carries the entire log of the total length. The same compactness argument can use the resulting empirical bounds at every fixed window width. This explains where the two machines actually share a proof.

## What closed the operational upper bound

For positive D, the optimized block problem gives a finite width, a channel per lane, a separate allowance for each lane and room for rounding. The distortion allowances average below D. Budgets for different lanes need not coincide. The proof uses the law of the observed stream, including internal dependence, to control the cost of a legal reconstruction in each lane.

For joins, concatenate these plans with d−1 final joins. The reusable weight limit at total length is at least the limit at lane length. The extra readout cost from replacing log n by log(d n) tends to zero after normalization. For relays, use the full column address space and distinct bands of rows. Both constructions deliver feasible outputs in the same total Hamming ball as the converse. For D = 0 they use the exact proof directly. The upper and lower proofs use one probability-one event at a countable sequence of price tolerances.

The theorem `common_lossy_price` is the strongest shared endpoint of this review. The infima are over **all** legal plans. Eventual feasibility is explicit. A common answer for these models does not determine the full reversible-oracle answer. The distinction between actual prices and optimizer comparisons is still important for any claimed factor of two.

## Adversarial strip controls

The height-four model bounds all material unit edges over any one world unit interval at every prefix of every phase. The weaker crossing cap bounds straight sites taking ink at a turn. For the central insertion, the exact price 2l follows in the strict height-four model. For the crossing cap alone the construction gives an upper bound. A per-turn crossing cap by itself does not limit each phase to two turns. For the late insertion the exact price under either restriction is the number of sites agreeing with the original alternating phase, including any matching payload sites.

I independently enumerated 8,184 pairs. Use s = 1 through 5, l in {4s, 4s+1, 8s}, every (2s+1)-bit payload, and background starting at 0. Insert immediately after l or 3l−4s background symbols. For every pair, direct sliding counts agree through width 2s. The inclusive bound compiled independently and has been folded into the main statement. It moves a range of 4s+1 window starts, ending at 3l−2s+1 after the shift. This is the last legal start at width 2s. The replay should check the inclusive statement.

Two regression examples show why the guards matter.

* With s = 1, l = 4 and payload 000 the two strings are `010100001010` and `010101010000`. The former has one 001 triple and the latter has none. In general choose the last payload bit opposite to the background bit at l. The final 2s suffixes then differ. Equality also at width 2s+1 would force the same suffix by subtracting all right-extension counts from the 2s histogram. This sharpness argument is written mathematics here.
* Moving the late insertion one step earlier breaks parity. At s = 1, l = 4 and payload 001 the middle string is `010100101010` and the altered late string is `010101000110`. Their adjacent-pair counts already disagree.

A trial combined replay hit a private declaration name collision after Lean removed module prefixes. Extracting the table mass calculation into a named theorem resolved that collision in a direct name scan. Retain the complete replay check, including private helpers, and update the claim list only from that run.
