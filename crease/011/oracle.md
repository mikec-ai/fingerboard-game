---
type: Project Plan
title: Study 011 · Independent vertex challenge
generated:
  by: openai/codex
  at: '2026-12-14T03:14:16.419Z'
superbee_updated_by: openai/codex
---
# Independent challenge at original vertices

[Study](../study-011.md) · [Previous mixed-cut challenge](../010/oracle.md)

## Frozen before solver execution

A single decision, optimum, longest length, completion set, blocker, price, tie count or witness disagreement rejects the corresponding claim. Compare three previous methods and the new mixed optimizer using all original vertices. Retain the retrospective M????VM collision and trigger a failure if the two remaining optima coincide. Separate this diagnostic from the frozen challenge.

Source `crease/review/oracle/challenge.mjs`, seed 136291, multiplicative generator 48271 modulo 2147483647. Serialize each generated object with JSON.stringify followed by LF. Frozen input SHA-256 `c9c8ac925130d4ca8d12cf3b237e59734ec541d2bf38cf05b5d13c8043d4c9d7` over 40 unequal geometries, 356 parent pin patterns and one price vector per geometry. For every length of 8–12 marks, include three grown strips, one grown strip with safe coordinates near the exact Number limit, two wide equal runs beside a second width, one blocked parent with an embedded reversible core and one symmetric shape. Check all 63,488 fully signed parents. For each of the 356 chosen pin patterns, exhaust the compatible full signings of each cut. Related sign and geometry variants are deliberate. Treat these as constructed challenges, separate from performance samples.

## Independent method

The oracle in `crease/review/oracle/vertex.mjs` imports nothing. A state lists every material vertex, including old bends. Try each coordinate of a straight joint. A turn is unavailable if it crosses the interior of any rigid panel. At one coordinate all straight joints must bend together. For a world mountain, a forward-facing joint requires M and a backward one requires V. For a world valley, both requirements reverse.

Anchor the first panel. Of the two ways to turn a chain at a coordinate, the one that leaves the first panel fixed suffices. The two successors are mirror images. Mirroring switches all future world senses together, preserving attainable material signs and costs. A turn creates at least one bend. A rigid incident panel cannot split, so existing bends never reopen. Consequently the graph is acyclic. Records at the same anchor merge only when every original vertex coordinate agrees. The small scalar search supports 0–16 marks and positive integer widths with safe total length.

Two computations use that graph. The scalar path filters edges by the actual pins and minimizes remaining turns. The catalogue, limited to twelve marks, propagates sets of full sign words separately for every attainable length. Each bit stands for one word. Mark 1 occupies the low bit of the word, and a set bit means M. Intersect with the two allowed sets on each edge, shift by one turn and union across choices. A word reached through two histories at one length remains a single word. Both computations share the geometry graph, so their agreement directly checks sign handling and optimization. The turn rule is shared.

Submitted witnesses are replayed in original world coordinates with the longer side fixed. For each full signing, check membership in the reported parity partition. For each feasible one, replay the single geometry schedule with only its senses filled in. Compare its length to the independently found maximum. Also compare the fixed planner to the minimum and replay it. For the parent patterns, obtain each interval's labels by running a fresh vertex catalogue on the isolated piece and filtering by surviving interior pins. For every interval compare count exponent, minimum additive price including hard pins, number of cheapest words, feasibility and the failure chosen by latest start then earliest end. Check the feasible total for each parent. For fully pinned parent patterns also check persistent shortest costs and translated witnesses.

The diagnostic M????VM uses eight unit panels. Right turns at 7 then 4 leave two turns, while right turns at 6 then 4 leave three. Both use M at 4. One scalar cost per surviving boundary pair and depth would conflate these states. Reversing the first sense causes replay to reject each prefix.

## Results

Both `node crease/review/oracle/check.mjs` and `node crease/review/oracle/check.mjs --mixed` passed on Node 24.22.3. The latter adds Study 011's mixed shortest search and both tie directions of its new scan. All new positive plans and the reconstructed common schedules replayed. The input and expected-answer digests are asserted. The second digest was pinned after the first challenge run.

| Geometry family | Full words | Feasible | Interior optima | Feasible cuts among the pin patterns |
| --- | ---: | ---: | ---: | ---: |
| Inverse growth | 23,808 | 7,840 | 7,008 | 8,605 |
| Scaled growth | 7,936 | 2,880 | 2,720 | 2,916 |
| Two constant runs | 15,872 | 15,872 | 15,728 | 5,964 |
| Blocked exterior | 7,936 | 0 | 0 | 1,941 |
| Symmetric sample | 7,936 | 0 | 0 | 1,525 |
| Total | 63,488 | 26,592 | 25,456 | 20,951 |

An interior optimum is strictly above ceil(log₂ panels) and strictly below the common schedule length. The first turn can bend at most one mark. Each reflection maps at most two old coordinates onto one new coordinate, so the next turn can bend at most twice as many marks as the preceding upper bound. In t turns at most 2^t−1 original marks can bend.

- **Common schedules.** Of 40 geometries, 30 had solutions. On 29 at least one word admitted multiple lengths. A single schedule for each feasible geometry worked on every accepted full word and attained its maximum. This held for the ordinal schedule and both tie choices of the new scan.
- **Fixed optima.** 25,600 successful full words had a strictly shorter plan than the common one, including the 25,456 interior optima. All reported minima and rejections agreed with the vertex catalogue. The persistent fixed index passed 5,627 cut queries.
- **Partial cuts.** Of 356 pinned, free or mixed parent patterns, 245 were feasible. The 23,832 nonempty intervals across all 356 parents included 20,951 feasible queries and 1,458 with multiple cheapest words. The all-cut index matched every requested answer. These counts include repeated pieces from different parents.
- **New mixed search.** The default optimizer matched all 23,832 cut optima including impossible cases. On 190 whole parent patterns containing at least one ?, a shorter plan existed than the common one.
- **Post-freeze diagnostic.** Over all 40 geometries, try every pair of pins and the four possible choices of signs. The new mixed search matched all 7,360 minima. Of these queries 5,444 remained feasible, including 276 that needed more turns than their unpinned geometry. Another 76 failed on feasible geometries. Other failures were already geometric. This diagnostic deliberately overlaps the corpus.

Expected-answer SHA-256 `f941226cec340e78b1a74533c0c1d355319413bc57965ca28c725d50d914a846`. For each generated row, emit minimum and maximum turns per full word in increasing numeric order, then minimum, maximum, word count, minimum price and price multiplicity per cut in pin-pattern order, increasing panel count then left edge. Missing extrema and prices are −1. Encode decimal fields separated by commas and LF after each record. The two-pin diagnostic is counted separately.

Base source be934d9. Git blobs d977440bf0 for inputs, 61d2f41463 for vertices, e189f7d07b for the audit, 06daf79ca2 for mixed search and ee243480b6 for the scan. These are finite internal tests. They establish neither priority nor a complexity bound. The verifier assumes ideal all-layer motion and cannot certify continuous collision freedom or real material behavior.


Integration at 836be7d changed only the initial complexity comment of the mixed search after the audit. Its released blob is 1d82f69550. The release repeats this check.
