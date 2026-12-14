---
type: Project Plan
title: Study 010 · Independent mixed-cut audit
generated:
  by: openai/codex
  at: '2026-12-14T02:30:22.237Z'
superbee_updated_by: openai/codex
---
# Independent mixed-cut audit

[Study](../study-010.md) · [Earlier full-sign audit](../009/uneven.md)

## What would disprove the index?

One wrong cut decision, feasible-interval total, completion count or canonical obstruction. A completion is one full M/V signing compatible with the pins on the **interior** marks of a cut. Distinct ways of folding the same signing count once. Every mark must bend. Cutting removes both boundary marks and all information from outside the piece.

## Independent procedure

The harness in `crease/frontier/oracle.test.mjs` uses `crease/lab/vertex-masks.mjs`, extracted unchanged from the Study 009 cut test. It reconstructs full coordinate chains, tries every hinge at a straight joint, rejects hinges that split rigid panels and tests whether all crossings can bend in the same world sense. A bit mask keeps all full signings that survive each turn. Union across alternative histories counts each signing once. Mapping every vertex x to |x−h| after a turn at h normalizes the state up to translation and reflection. Reversing world orientation swaps both available senses. Each turn bends another joint, so recursion terminates.

For each mixed word the checker sums surviving compatible full signings. It obtains a cut's expected answer from its own geometry and sign word, solved in an earlier or current round. For an impossible query it inspects every candidate in decreasing start and increasing end order up to the first impossible one. It checks both immediate trims separately. The method uses no window, parity, rank or frontier rule from the index. A second scalar search in `crease/mixed/oracle.mjs` treats ? directly and confirms the expansion convention for all 22,143 inputs through five panels.

## Exhaustion

Run `node --test crease/frontier/oracle.test.mjs` from the repository root. Enumerate 1–7 panels, all tuples of widths 1, 2, 3 and every word over V, M, ?. This includes 0–6 marks, all-pinned and all-free instances, ties, reversals, unsolvable parents with solvable cuts and one-panel cuts. Check each parent's count and each nonempty interval's decision, blocker and exponent. A zero count must return null for the exponent. Otherwise the exponent must be the base-two logarithm of the number of completions.

| Quantity | Result |
| --- | ---: |
| Parents | 1,793,613 |
| Feasible parents | 397,782 |
| Nonempty interval queries, including parents | 48,679,788 |
| Feasible queries | 37,931,724 |
| Blocked queries | 10,748,064 |
| Sum of completion counts across queries | 60,967,656 |

These are queries with repetition across parents. Freeze SHA-256 over concatenated byte rows, one row per geometry, ordered by panel count then lexicographic widths. Emit panel count, all widths, then the number of completions for every mixed word in increasing ternary order, first mark least significant and digits 0, 1, 2 representing V, M, ?. Each count fits one byte. The digest computed independently before running the index was `12d22c004d28d5154f283a6d222c4034b068d9479646bf92af00717c5e4cd42f`.

## Cases beyond the grid

- On widths 3,1,1,2,2,1,1,3, `M???V??` has **zero** completions although every proper cut works. The first fold pairs marks 1 and 7. A later turn pairs 7 and 5. Both pairs require opposite signs, so 1 and 5 must agree. Checking only conflicts between directly paired pins misses this case. Changing the V to M gives four completions. Freeing all marks gives eight.
- On widths 2,2,2,2,3,1,1,2,2,1,1,3 and `MMMMMMVMVV?`, exactly 73 of 78 cuts are feasible. Every failure has canonical blocker [4,12]. Translating the conflict exposed a defect beyond the exhaustive grid. The first link-cut implementation could hang because its sentinel depended on the number of variables although edge weights are panel indices. Reproduced using the original sentinel. The corrected implementation passed this case and the grid.
- Start with [1,1]. At level k concatenate two copies of level k−1 and extend the two outer panels to k. A successful first turn must be central. Off-center turns leave unmatched marks over a panel interior. The surviving half again has both outer panels longer than the inner ones. Each level contributes one independent sign. Odd-indexed marks alternate, so marks 1 and n−3 must agree at n = 2^k, k ≥ 3. Stress these queries up to 1,024 panels after 0, 1, 31, 32 and 63 extra panels to exercise boundaries of the range-minimum structure.

## Priced labels

Run `node --test crease/frontier/prices.test.mjs`. Enumerate 1–6 panels over the same three widths and all mixed words. Assign one deterministic pair of M and V prices per mark per parent geometry, reusing the parent's exact interior prices for each cut. Include pinned marks in the total. The checker prices each feasible full signing and distributes that cost to every partial word it satisfies. It compares the minimum and the base-two logarithm of the multiplicity, or null when impossible.

All **4,038,744** queries on 199,290 parents agreed. There were 3,345,012 feasible cuts, 263,592 with multiple cheapest completions. The total multiplicity of minimizers was 3,631,548 and the sum of minimum prices was 7,381,560. Counts include repeats across parents. This grid exhausts geometry and signs at the given sizes, with a sample of prices.

- On widths 2,1,1,2 with all free marks and prices [3,5], [1,2], [3,5], the outer marks individually prefer M. Forcing opposite signs gives two equally cheap assignments at cost 9. This disproves monotone loss of ties. Using changes in tie count as nonnegative rank weights would be wrong.
- BigInt checks use prices around 2^100 and safe Number entries whose sum exceeds the exact Number range. Additional nested pieces have 8, 32, 128 or 512 panels. For each, generate all 2^k signings by alternating at each level. Replay every complete word at the original vertices. Directly sum prices near 2^80 and compare optimum and multiplicity at four offsets with and without pins.

## Runs and limits

Node 24.22.3. The original three tests passed in 18.0 seconds locally on the corrected link-cut version. Git blobs `4fe6616cdd` for the harness, `4541fa22f2` for the independent mask checker, `abf4c1d830` for the index entry and `4074f0851f` for the forest. The earlier Study 009 cut tests also passed after extraction.

The visibility version passed all eight tests together in 6.25 seconds locally with `node --test crease/frontier/oracle.test.mjs crease/frontier/prices.test.mjs`. Git blobs `dfd273d001` and `947b4ad2b4` for the tests, `de271b5696` for the index entry, `2440188a02` for rank and pricing and `b50a5d6a78` for range minima. Timing here includes oracle enumeration and test overhead. This finite challenge cannot prove a complexity bound, all input sizes, novelty or physical realizability.

