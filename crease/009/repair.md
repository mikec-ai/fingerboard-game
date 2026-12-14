---
type: Project Plan
title: Study 009 · Weighted sign repair by repetition decoding
generated:
  by: openai/codex
  at: '2026-12-14T01:52:58.629Z'
superbee_updated_by: openai/codex
---
# Study 009 · Weighted sign repair by repetition decoding

[Study](../study-009.md) · [Outside techniques](../exploration.md) · [Common schedule](../008/exploration.md)

**Question.** A designer supplies preferred directions, uncertain signs and immutable pins. Can one changed preference update the minimum correction cost, number of optimum assignments and any one optimum sign without rescanning the strip? For fixed feasible geometry and additive per-mark costs, the common partition gives a direct solution. This extends the interface to the same mathematical structure used for completion counts. Count these related deductions together when assessing contribution.

## What transfers from coding theory

- [Sarkis, Giard, Vardy, Thibeault and Gross, Fast Polar Decoders, §IV.B, p. 5, Eq. 19](https://arxiv.org/pdf/1307.7154v1#page=5). A repetition constituent can be decoded by summing evidence for its common bit and thresholding the sum. The code supplies one decision per block. The geometry of a strip supplies the blocks here.
- [Daskalakis, Dimakis, Karp and Wainwright, Probabilistic Analysis of Linear Programming Decoding, §II.B, pp. 2–3, Eq. 1](https://arxiv.org/pdf/cs/0702014v2#page=3). A memoryless channel yields an additive objective over feasible codewords. Our application accepts user-specified nonnegative integer costs and explicit exclusions. It requires neither a probabilistic noise model nor a linear-program solver.
- [Hull, Coloring Connections with Counting Mountain-Valley Assignments, §3, Thm. 3.4](https://arxiv.org/pdf/1601.02727v1#page=3). Independent binary choices for components already imply powers of two under complete graph constraints. The [earlier review](../008/exploration.md) explains why a universal all-layer schedule supplies complete constraints here.

## Rule and limits

Encode M as 0 and V as 1. For each mark i the common partition gives a root r and parity p. Every feasible full label is exactly one choice of independent root bits b, with sign at i equal to b[r] XOR p[i]. After these fixed flips the feasible words form a direct product of repetition codes. Each root has two possible total costs. For each choice sum all finite prices for the implied signs and count how many are forbidden. A positive exclusion count rules out that choice. Keep costs and exclusions separate so reversing an edit never subtracts infinity.

If both choices are excluded, two opposite pins on this root are already a contradiction. For feasible geometry, either pin alone can be honored. These two indices are a minimal explanation that can be rechecked by solving just those two pins. They do not provide an independently checkable geometric proof path. If both choices have equal finite total, the root contributes a factor two to the number of minimizers. Otherwise it has a unique best bit. Summing minimum totals and counting tied roots gives the optimum and binary exponent exactly.

The code removes one root's old contribution, changes two prices, then adds back the root's new contribution. Preparation and storage are linear in mark count. A single edit, optimum query or single-sign query takes constant arithmetic operations. Integer bit costs depend on the operands. Reconstructing a complete word or locating a conflict pair costs at most linear time. Changing widths invalidates the partition. Joint penalties across groups and limits on simultaneous layers fall outside the argument. The objective prices signs regardless of which program realizes them.

## Reproduction and attacks

From the repository root on Node 24 run `node --test crease/mixed/repair*test.*`. The implementation lives in `crease/mixed/repair.ts`. Use `repair(gaps)` for uniformly safe integer or uniformly bigint widths. Each mark initially has two zero prices. `set(i,m,v)` takes a one-based mark and two nonnegative safe integer or bigint prices. A null price forbids that sign. At least one sign per mark must remain allowed. `optimum()` returns bigint cost and an exponent e for exactly 2^e cheapest full words, or null. `target()` recovers one optimum, preferring root M on ties. `at(i)` returns M, V or ? according to whether all minimizers agree. Both return null on failure. `conflict()` distinguishes impossible geometry, an incompatible pair of pins and no conflict.

- For 0–4 marks use all widths over 1–3. For 5 marks use widths 1–2. Include [3,1,1,2,2,1,1,3] to force several sign transfers. Exhaust unrestricted full words using the vertex oracle, then price those words directly. Traverse price pairs (0,0), (0,1), (2,0), (0,forbidden), (forbidden,0) in reflected Gray order. Check cost, multiplicity, a target, agreement of each sign and whether every reported pin pair alone blocks all words.
- Across 428 strips, 440,848 queries and 440,420 individual edits all checks passed. Geometry excluded 181,375 cases and contradictory pins excluded 32,990. There were 121,564 tied and 104,919 unique optima. The test freezes these totals.
- A majority can be wrong even after parity correction. In the seven-mark fixture signs 3 and 7 must oppose sign 1. If all three prefer M and the penalties for changing them are 2h+1, h and h, mark 1 wins against two votes. At 2h, h and h both directions tie. The test uses h = 2^512 and proportionally scaled bigint widths. Unit tests also remove a pin while another exclusion remains active.

## Cost check

Exploratory local comparison on Node 24.22.3. Fix 4,095 marks with exterior widths 2,048 and all 4,094 interior widths 1. The partition gives 2,048 roots. Begin with all price pairs (0,2), set successive marks 1–256 to (3,0) and read optimum after every edit. A direct recalculation adds each mark's two prices to zeroed per-root arrays by parity, then scans roots for minima and ties. That visits 1,048,320 marks and 524,288 roots. Incremental edits revisit 256 marks and update just their root each time.

After one warmup, five alternating-order runs with bigint prices matched every answer. Median elapsed time per batch was 31.86 ms for direct recalculation versus 0.081 ms for incremental edits. The latter ranged from 0.031 to 0.214 ms. Initialization, rendering and full target output were excluded. This is one local sanity check, too short for a portable speed claim. The committed correctness tests do not rely on timing.

**Handoff.** Verify a returned two-pin explanation with an independent parity-path checker and reject a deliberately corrupted mark. A further coding question is how many alternative feasible words lie within a given penalty bound. Its answer need not be a power of two.

## Second use of the same partition · Minimum peak

[Independent proof and challenge](review.md) · The objective here sums nonnegative weights of original marks bent for the first time at each turn. The heaviest such turn determines the peak. A simultaneous bend in a coincident stack can therefore cost more than a turn across just one original mark. A previous fold touching the same location contributes nothing if its mark already bent.

Call `minimumPeak(strip, weights)` from `crease/mixed/load.ts`. Supply one nonnegative safe integer or bigint per mark in original order. It returns null for infeasible signs or geometry, otherwise the ordered moves, exact bigint peak and exact loads in turn order. Empty peak is zero. On success the implementation runs the ordinal planner with pins and computes the unpinned partition separately. Both passes use the same geometry rule. Summing by common root and reading each turn's root gives the actual loads. This costs linear comparisons and arithmetic operations, with bigint costs depending on operand size.

**Combined use.** A designer can first repair assignments, then run the peak analyzer on the returned target. Every optimal full word from the repair query is supported by the common schedule. If loads are fixed independently of signs, this attains both the cheapest assignment and the least peak. The claim needs to be reconsidered if a load changes with bend direction. Minimum turn count under a cap is also a different problem. These weights have no physical calibration.

Run `node --test crease/mixed/load*test.*` from the repository root with Node 24. The history enumerator reflects original coordinates and follows both moving sides when spans tie. It enumerates all width tuples over 1–3 at 0–5 marks, all over 1–2 at 6 marks, plus the seven-mark delayed-conflict geometry.

- 1,221 strips and 9,977 successful geometry histories. Every binary weight vector, including zeros, plus mark index times its preceding width yielded 426,452 comparisons of the chosen route with alternative or identical histories. Each checks every cumulative top-k sum in descending order, with zero padding and exact total equality.
- For the varying weights, every ternary input over M, V and ? was separately compared to the minimum over all compatible histories. All 294,789 queries matched. The checker replayed every one of the 100,254 positive witnesses. Negative inputs returned null.
- Separate cases test empty routes, invalid values, ties and rank transformations preserving equal widths using powers of a 513-bit integer. The census freezes the above counters. This TypeScript evidence is distinct from the [reviewer's Python census](review.md) with a different width universe.
