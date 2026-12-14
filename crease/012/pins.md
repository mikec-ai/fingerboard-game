---
type: Project Plan
title: Study 012 · Sparse pins and distinct shortest histories
generated:
  by: openai/codex
  at: '2026-12-14T03:31:30.922Z'
superbee_updated_by: openai/codex
---
# Sparse pins and distinguishable shortest histories

[Study](../study-012.md) · [Architecture](../architecture.md) · [Earlier oracle](../011/oracle.md)

## Challenge frozen before execution

Use p ≥ 3 pins and unit panels. Can the number of distinct residual languages of shortest geometry continuations at the same interval be bounded by f(p) times a polynomial of fixed degree in N? A geometry continuation specifies remaining hinge numbers and moving sides. It is accepted if some choice of senses works. A failure of this approach would leave open an algorithm that just returns one optimal plan.

Test the proposed construction separately at p = 3 with two independent choices per pin and all ordered pairs of distinct choices. Reconstruct senses and check one full chain in original vertex coordinates. For p = 4 through 9, test first and last lattice points along each separating sum and cases involving all coordinates. Stop on a disagreement between the predicted acceptance and replay, a nonminimal length, or an incorrect geometry bound. These are deterministic correctness checks.

## Result and limits

**At one fixed interval and depth, the number of distinct nonempty optimal geometry continuation languages is Θ_p(N^p) in the worst case for infinitely many N, for each p ≥ 3.** The lower bound uses one unit strip per parameter pair. All initial pins are M. All prefixes reach the same endpoints after p+1 turns. All their residual pins are V at even positions. Every prefix lies on a globally shortest program.

The languages are pairwise incomparable. For either ordering of two prefixes, a shortest hinge sequence with specified sides works for the second prefix and fails on the first for all choices of senses. A deterministic state that must answer every optimal continuation test cannot merge the two. The count therefore rules out an f(p)N^c bound for *explicitly enumerating* all such states with c independent of p. There is a matching upper bound at fixed endpoints. Each of the p original pins is either consumed or contributes one signed surviving position. Reflected layers are aligned with the untouched unit grid and unassigned marks may be set at their actual bending turns.

There is also a common optimal unsigned suffix for **all** these states. That fact is constructive and tested. An algorithm returning one optimum could choose that common script without preserving the other choices. The complexity of that problem in p remains open. This construction has large slack and does not contradict the small-slack algorithm.

## Construction

See `crease/slack/pins/README.md` for the proof including signs, padding and containment. Take P = 2^m with m ≥ 2p+6, W = 12P, S_{p+1} = W and S_{i−1} = 2S_i−P. The original width N = S_0 = (11·2^{p+1}+1)P. Pin marks N+W−2S_i for i = 1 through p. Turn left at N−S_i+a_i/2 and finally at N−W. Each variable offset a_i has 2^{m−2p−5} values. It fixes the new position of one reflected V inside the surviving interval. All offsets are below P. Distinct powers of two dividing these positions give each pin a different turn during exact halvings. Turn right at local coordinate 8P, then halve the remaining 8P. This is the common continuation. Total turns m+p+5 attain the width lower bound.

To distinguish offset vectors, compare the sums of the first coordinate with each other coordinate and the sum of the second and third coordinates. Together these recover the entire vector. After three halves, a turn at half a differing sum puts equal V signs in opposition in the first state. The second state can finish by halving a padded interval of length P. Congruences of the offset lattice ensure that any pins assigned to the same turn have compatible signs.

An elementary second bound for unit panels is ceil(log₂ N) + max(0,p−1) turns. While at least two pins remain, bend the leftmost one if it lies on its own half and otherwise bend the rightmost one. Each step consumes one pin and moves no other pin. A single remaining pin always admits the nearest-midpoint sequence with suitable senses.

## Independent checks

From source based on 836be7d, run `node crease/slack/pins/check.mjs`. Node 24 needs no installed package. `family.mjs` constructs geometry scripts. The checker directly tracks each original pin after every reflection without consolidating superposed marks. Contradiction is observed on the turn where both bend. Separately, a full uncompressed replay inspects every original vertex and rigid panel of one 724,992-panel witness. All 173 separators passed including the common suffix checks. The p = 3, m = 12 cube contributes 56 directed comparisons. For p = 4 through 9, each tested sum contributes three extreme-digit comparisons. These finite cases complement the mathematical construction.

Review caught an arithmetic error in an intermediate bound. In units F = P/64, the first proof draft claimed the padding origin was below 36F. Subtracting 8F from the allowed position of the reflected pin gives 32F < z < 35F for j = 2 and 34F < z < 37F for j ≥ 3. The required inequality still holds because the test hinge exceeds 38F. The checker now recovers z from the actual first padded turn. It verifies the combined 32F and 37F bounds and records 36 of the 173 cases above 36F. Neither the construction nor the replay digest changed.

SHA-256 `6389f31e08f76a3ca92e23a8add235133d08b56413f4319d7c1eba516826c0b9` over the JSON records in the checker, one per line. Git blobs eea65a6f92 for the proof, 464c62fb2e for the check and d4a42a8614 for the generator. No timing comparison. The ideal model ignores thickness and continuous collision constraints. Internal argument, pending outside review.

## Architecture handoff

Preserve the ordered strip and original-world move contracts from the [architecture record](../architecture.md). Reuse comparison-only radii and geometry fit checks in `slack/search.mjs` and `slack/register.mjs`. A decision returns a found flag, moves and statistics. Treat failure at the width budget as an excluded budget. Global impossibility needs separate evidence such as the exact scan.

- The copied projection from 011 and the mutable rollback search serve as paired implementations. Keep differential tests including partial writes before conflicts. Sharing the mutation routine would undermine this check. Keep the independent original-vertex checker free of both.
- The registered dyadic method and the Gray-code probe are distinct hypotheses. Route another budget solver through the decision contract. Attach a full shortest-search guarantee separately. Preserve the frozen benchmark method list and report added methods on a new protocol.
- The interactive table now imports `partitionTable` from `slack/count.mjs` and `within` from `slack/search.mjs`. The independent recurrence in `slack/count.test.mjs` passed all tight budgets through 2,048 panels including normalized ties. A standalone count previously rounded log₂(2^49+1) down to 49. Bit length of n−1 gives the exact budget for safe integers. The integrated count module now rejects impossible table sizes.
- A change of material or a layer cap would invalidate the projection equivalence. Give such a model a separate verifier before considering reuse of the search rules.

