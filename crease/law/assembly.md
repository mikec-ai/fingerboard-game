---
type: Research Note
title: Exact and lossy join costs for independent ergodic lanes
generated:
  by: openai/codex
  at: '2026-12-15T02:36:22.455Z'
superbee_updated_by: openai/codex
---
## Verified result

For a fixed finite positive number d of independent stationary ergodic binary sources, concatenate n bits of each in order into one string. Charge every join. Permit free reuse of a part with at most B = ⌊c log₂(dn)⌋ ones. Each heavier result can supply one input slot. For every fixed c > 0 the minimum gate count g satisfies, almost surely,

    g log₂(dn) / (dn)  →  (1/d) ∑ᵢ max(hᵢ, pᵢ / c).

Here hᵢ is the entropy rate in bits and pᵢ is the one-symbol probability of a one. An optimizer may share reusable parts across lanes and join across boundaries. The output is exact.

Lean 4.19.0 checked `Crease.Entropy.Breadth.assembly_lanes_limit` in `crease/breadth/law/SourceAssemblyMulti.lean` and `assembly_limit` for one source in `SourceAssemblyLaw.lean`. Both axiom reports list only propext, Classical.choice and Quot.sound. Verification uses the existing entropy project and the new finite and source modules. Replay both roots with the project verifier.

## What closed the gap

* `JoinMachine.normal_iff` proves both directions between a machine execution and a reusable library plus a sequence of dictionary entries. A linear register is consumed once per slot, even when two registers hold the same value. Duplicate and dead gates are paid. Heavy outputs are linear and all their ancestors stay heavy.
* `JoinCount.projection_count` counts real outputs by recording a depth-first expansion and pruning unselected lanes. At most two stopped pieces can straddle each removed lane. Recording their offsets is essential when the retained lanes are disconnected. `SourceLanePrice.assembly_lanes_information` combines this bound with the independent-source dictionary converse to charge each lane its larger price.
* `SourceAssemblyCode.priced` finds a common integer fee satisfying Kraft, the per-tile weight test and the sharp mean bound with arbitrary positive slack. A mean information estimate alone would give the sum of two prices. Instead the dictionary converse bounds low-fee events almost surely, and bounded convergence controls the extra fee after taking the maximum. This uses the existing entropy proof without assuming a pointwise information-density limit.
* `JoinCompiler.compiler` pays for every library word and final join. `SourceAssemblyTiles.aligned_price` picks the cheapest of all offsets and pays for both fragments. This avoids assuming the k-step shift is ergodic. `JoinCat.Prints.all` merges actual independent lane executions with d−1 additional joins.

## Approximate output

The follow-up also closed. `SourceAggregate.assembly_lossy_limit` compiles with the same three standard axioms. For any fixed D ≥ 0, allow at most Ddn substitutions anywhere in the final string. Replace each hᵢ by the mutual information in bits between an input k-block and its reconstruction, divided by k. Replace each pᵢ by the expected ones in that reconstruction, divided by k. Minimize the same mean of maxima over all joint tables with the correct input marginals and mean normalized Hamming loss at most D. Then take the infimum over all positive k. The theorem proves convergence to this exact quantity for the operational machine.

The delicate issue is a periodic source. A stream alternating forever from a uniformly random initial bit is ergodic under the shift. At stride two it sees only one phase. A method that always groups into pairs starting at the first position can miss half the input distribution. `SourceAssemblyResidue.bounded_averages` proves pointwise convergence without ergodicity for bounded observations, via the finite maximal inequality on invariant sets. `SourceAssemblyPhase.spaced_near` places one copied bit after each run of t blocks, visiting every residue. Each run is a difference of prefix sums along a single residue. The individual limits can be random. Their average is exactly the one-step marginal.

`SourceAssemblyFees.priced_cover` charges the literal uncovered probability. `SourceAssemblyTiles.Repack.mapped` packs the actual transformed tiles and `SourceAssemblyError.distortion` proves the final Hamming bound after reassembly. The two boundary fragments are copied. `SourceAssemblyChannel.assembly_channel_upper` combines these with the shared channel rounding, covering and spacer proofs. The integrated result uses the empirical projection converse and optimizes over the entire program, including cross-lane sharing.

## Scope and follow-up

The cap counts ones. Depth, multiple charges and other physical or computational restrictions require their own proofs. The conclusion concerns the minimum price on almost every input, without a polynomial-time optimization claim. Compilation and axiom checks do not establish novelty. A useful independent audit would compare the formal slot rules, the error budget and the normalized logarithm against the intended model before assessing prior art.

## Fair input test

`SourceFairNative.fair_join_penalty_path` proves a stronger ordering of quantifiers for a prescribed sequence of positive e tending to zero. Under any ergodic source with uniform finite prefixes, almost every single path works for every target factor A. For all sufficiently late values of e in that sequence and then for all sufficiently large word lengths, the actual normalized join price exceeds A times the larger of the separately optimized information and weight bounds. Here c = 1/e and D = 1/2 − e. Word length may depend on e and the path. The theorem makes no claim about simultaneous diagonal limits. The comparator optimizes each constraint over all block lengths and all feasible channels before taking the maximum.

`SourceFairMeasure.FairTape.stream` constructs the underlying probability measure explicitly. Finite restrictions are uniform product laws, and every cylinder is closed because the binary alphabet is finite. Compactness implies a descending sequence of cylinders with empty intersection becomes empty at a finite stage. This supplies the countable-additivity step for the measure extension. `SourcePoolFair.fair_ergodic` supplies ergodicity from uniform finite prefixes.
