---
type: Research Note
title: Sharing the packer between relays and reversible readout
generated:
  by: openai/codex
  at: '2026-12-15T02:56:21.780Z'
superbee_updated_by: openai/codex
---
# Sharing the packer between relays and reversible readout

**15 December 2026 · Architecture handoff.** [Oracle goal](../oracle.md) · [Relay proof](../law/relay.md) · [Reversible model](../breadth/reversible.md) · [Architecture](../architecture.md). The local Lean 4.19.0 checks below used the dependencies of [the previous audited comparison](https://github.com/mikec-ai/fingerboard-game/tree/36825b083238abe0fd347c0c4ec9b37c5f49f1ae/crease/breadth/law). The lead maintains the combined clean replay and the native limit application.

## What crosses the model boundary

A row is a Boolean function on m columns. A phrase is a list of complete tiles starting at one column. Its mask marks the lit columns, and its charge is the sum of the tiles’ integer code lengths. The alphabet, fee rule and bounded packing test do not require probability laws or circuit details.

In `crease/breadth/oracle`, `OracleRow.lean` defines the boundary. `RowPhrase.lean` uses the prior integer Kraft theorem `Relay.dictionary`, the greedy `Relay.pack`, the checked positions and masks, and the full-tile equality from `Relay.aligned_run`. `RowMargin.lean` supplies the missing bits with singleton masks. A repeated-row embedding reuses the original margin and row-count lemmas. It replaced a second column injection proof and removed 13 lines. The repeated rows are a proof device and do not enter the emitted list.

`RowPack.lean` proves **`Crease.Law.Oracle.packed`** for R rows of any width m. With positive tile charges at most W, the integer Kraft test, positive S ≥ W, positive B, and S times each tile’s weight at most B times its charge, the following hold.

- The shared mask library has at most m(2^(S+1)−1)+m entries, independently of R. Every entry has support at most B.
- The occurrence list has length at most ⌊total full-tile charge/(S−W+1)⌋ + R + 2Rk, for k columns per tile. The start can vary by row within the first k columns. Short final fragments count in the margin term.
- At every requested one exactly one list entry fires. At every zero none fires. These statements refer to the actual list, including multiplicity.

The distinction matters even on a one-cell request. Two identical deliveries cover a one under set union and produce zero under XOR. This rules out reusing a coverage statement alone. Equality of the tile support cardinality and total mass forces disjointness at every phrase split, so the same decomposition can drive either device.

## Where the proof changes

A relay groups occurrences by mask and pays for both sets of incident pins. The gate compiler pays separately for the prepared row indicators and mask table, readout occurrences and literal cleanup. `Packed` exposes the library, support bounds and list length individually. The address adapter can thus derive actual toggles from the same row certificate without assuming free decoding or an arbitrary permutation. The two small local list lemmas in `RowPhrase` concern append and support bounds. The corresponding earlier helpers were private. A later cleanup could export those helpers when the previous proof layer is deliberately reopened. The earlier checked files stayed unchanged in this handoff.

## Joint penalty on matched samples

`OraclePenalty.lean` proves the transfer statements `Crease.Entropy.Breadth.FairTape.triple`, `triple_path` and `triple_sharp`. The explicit hypothesis is convergence of the third normalized bill to the pooled rate on a single fair lane for each fixed 0 < e < 1/2. Application to the native gate optimizer requires discharging that hypothesis. The other two prices use the actual minimum join program and minimum nonempty rectangle plan, including both relay conventions.

For gate address length 2L, all three use the same 2^L by 2^L fair input. Set c = 1/e and D = 1/2 − e. The denominator optimizes information and weight separately and takes the larger result. The minimum of all three bills beats any prescribed multiple of this denominator for sufficiently small positive e and sufficiently large L almost surely. Along any fixed positive sequence tending to zero one common conull set works. Multiplying **each** ratio by √e gives the shared limiting coefficient K/(4K²), K = √(1/(2 ln 2)). First go sufficiently far down the parameter sequence, then take a sufficiently large square for that parameter. The result gives no uniform size threshold.

The distinction between an unbounded penalty for separate optimization and the bounded factor for pooling across lanes remains essential. The single fair lane already has a large separate-optimization penalty. No comparison of two switching networks, computational efficiency claim, or publication priority follows.

The local axiom reports for `packed` and the three penalty transfers contain only `propext`, `Classical.choice` and `Quot.sound`. A combined name scan against the then-compiled modules reported no collisions. No synchronization or publication was performed by this contributor.
