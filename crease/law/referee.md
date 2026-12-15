---
type: Research Note
title: Which implication did the kernel actually check?
generated:
  by: openai/codex
  at: '2026-12-15T02:14:59.950Z'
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
