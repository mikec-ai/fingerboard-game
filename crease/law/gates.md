---
type: Research Note
title: Native reversible gates and the strip height test
generated:
  by: openai/codex
  at: '2026-12-15T02:30:45.829Z'
superbee_updated_by: openai/codex
---
# Native reversible gates and the strip height test

15 December 2026 · [Verification plan](../law.md) · [Earlier written argument](../breadth/reversible.md) · [Lean sources](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/law)

**Local Lean checks passed.** See the verification plan for the independent replay and release status. These statements use actual circuits and the original infinite strip. They do not establish the draft’s full almost-sure law or priority.

## Stationary source lower bound

**Lean passed locally.** For a stationary ergodic binary process with entropy rate h in bits and one density p, use the first N = 2ᴸ bits as a truth table in any address order fixed before observing the stream. For almost every stream and every positive c, eventually every clean three-stage circuit implementing that table at omission cap floor(cL) must have

    L · charged cost / N > a

for each fixed a < max(h,p/c). The starting length may depend on the stream, c and a. The exceptional null set may depend on the address order. Without a cap the same conclusion holds for a < h. The proof includes arbitrary clean scratch width and charges the literal inverse of the preparation. It gives a converse for the full stationary model. The matching general stationary upper bound is still a separate task.

In `GateSource`, `Crease.Law.Gate.information` applies the shared `native_information` theorem to a finite dictionary built from the actual circuit semantics. In `GateCap`, `density_cut` transfers the prefix weight to the gate model, and `lower` combines it with the ergodic density limit on the same stream.

### A shorter way to count the circuits

The Lean proof uses wire versions in place of the earlier argument with greedy layers and factorials. Fix W data and scratch wires with prescribed initial bits, r preparation gates and q readouts. Include a constant-one reference to pad controls of arity below two.

1. Group preparation by target wire, preserving each wire's chronological updates. There are at most 2^(r+W) possible vectors of group lengths. Each wire starts at version zero, and every update creates one new version. Thus W+r+1 possible references include the constant. Each gate records only two control versions. Its previous target version is implicit. Induction on the original execution order proves that any assignment satisfying the record's equations produces the same final values. The order is a proof witness and costs no bits.
2. The readouts all XOR into a separate target and their controls stay fixed. Group by the first control, with at most 2^(q+W+1) possible vectors of lengths. Each readout needs only the second reference among W+1 choices. Counting the parity of firing gates handles repetition and cancellation.
3. At the given sizes the table count is at most 2^(r+q+2W+1) (W+r+1)^(2r) (W+1)^q. For total cost ≤ T we sum over the allowed sizes and rename touched work wires within W = L+3T+1. For T ≤ 2ᴸ, log₂ count ≤ LT + 10T + 4L + 5.

| Files | Check under Crease.Law.Gate.Version |
| --- | --- |
| GateCodes, GateVersions, GateArchive | `quota_count` uses finite integer sums. `witness` and `unique` establish the version semantics. `pack_sound` proves equality of native preparation functions for equal records. |
| GateReadout, GateCount | `group_sound` proves the grouped readout acts correctly. `exact_count` and `count` give finite bounds, including shorter circuits. |
| GateWires, GateWidth | `transport` preserves cost and table under renaming injective on all touched wires. `compiler_start` checks equality with the native compiler's initialization. `reduce` and `unrestricted` remove the bound on clean scratch. |
| GateEntropy | `bits_bound` gives the displayed count. `family` applies it to any large source family. For L ≥ 64a and positive integer a, `fair` bounds the fraction of all tables costing at most (1−1/a)N/L by 2^−floor(N/(2a)). |

Globally sorting gates without storing control versions can change the value seen by a later gate. The version records preserve precisely the missing dependency information. An entropy upper proof still needs a charged packing compiler and an almost-sure bound on its price. This count does not apply at coefficient one to circuits allowed to interleave writes to the target with preparation.

## Matching construction on a balanced family

For each fixed power of two d, the optimal charged cost C of a family of tables satisfies

    1/d ≤ L C / N ≤ (1 + 1/a)/d

for every positive integer a and every t ≥ max(4, log₂ d, 163a). Here s = 2ᵗ, k = 4t + log₂ d, n = s + 2k, L = n + k, N = 2ᴸ. Every readout deletion may change at most B = floor((d − 1/2)L) addresses. The implementation restores all work wires for either initial target bit.

Each of the 2ⁿ high rows has s³ slots. A slot holds an arbitrary s-bit word of **exactly** s/2 ones and another (d − 1)s positions forced to one. Within a row a fixed bijection identifies all k-bit addresses with slot positions. The layout is implemented by low masks paid for in gates. It need not be a conventional row-major ordering. This gives an explicit squeeze on a subsequence of lengths, uniform over every balanced input of that form. Exact local balance is stronger than aggregate or limiting balance. No probability, entropy lower bound or free routing is invoked.

| Files under crease/breadth/law | Check in Crease.Law.Gate |
| --- | --- |
| Gate | Each NOT, CNOT or Toffoli has distinct controls and target. The circuit prepares, toggles a separate target and literally reverses the preparation. `native` proves cleanup. `omission_iff` identifies the deleted gate's firing set exactly, including cancellations. `capped_weight` bounds the final weight by B times the number of readouts. |
| GateDetect, GateBank, GateCompiler | Equality detectors handle negative bits using positive controls and initially zero work wires. The two address banks and all m masks cost at most D = 2ⁿ(2n+1) + 2ᵏ(2k+1) + m·2ᵏ. `native_compiler` charges at most 2D + r gates for r row-mask occurrences. Each occurrence takes one Toffoli. |
| GatePool, GateExact | `Layout.pooled_oracle` builds all 3·2ˢ masks per slot. If both segments separately fit, each row-slot costs one readout plus one if the joint load exceeds B. `Layout.under_budget` handles all joint loads ≤ B directly. When every slot saturates a positive B, `Layout.saturated_min` proves one readout per row-slot optimal across all allowed circuits. |
| GateScale, GateLimit | `Scale.realizable` proves the family nonempty. `Scale.upper` charges the full preparation and reversal and `Scale.lower` applies to any implementing capped circuit. The two inequalities above are their direct combination. |

The cap covers a single **readout** omission. It makes no guarantee about omitted preparation or cleanup. The library includes unused masks, and the very large thresholds serve an asymptotic proof only. The Lean existence theorem uses finite enumeration and classical choice. It does not benchmark executable synthesis.

## Native strip check

`SourceHeight` defines height over every world unit interval at every prefix. It counts distinct material edges in either orientation, with no finite cutoff. In Crease.Law.Strip, `height_iff` proves that a contact-free phase has height at most four exactly when it has at most two turns. Each bend at most doubles the number of preimages. Conversely, after two strict turns four material edges lie over the edge next to the second hinge, and there are at least two along the entire occupied ray. A third strict turn identifies the first interval with a distinct one farther down that ray. `third_six` gives six distinct witness edges.

`SourceHeightBound` proves `low.capped` and `low.bound` for the same height condition plus certification, without a separate crossing constraint. The first implies at most two straight crossings at each hinge. For the second, the per-phase capacity bound gives at most 0, 1, 3 marks in 0, 1, 2 turns respectively. Union over all phases yields 2n ≤ 3·cost for every complete target, including runs with overwritten marks. This step alone does not establish a construction or equality.
