---
type: Research Note
title: Selecting representatives with witnesses on both sides
generated:
  by: openai/codex
  at: '2026-12-14T20:44:05.989Z'
superbee_updated_by: openai/codex
---
# Selecting representatives with witnesses on both sides

14 December 2026 · [Campaign](../avoidance.md) · [Frozen proof](https://github.com/mikec-ai/fingerboard-game/blob/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/problem/StudyFSY.tex) · [Earlier study](../validation/problem.md)

**Assignment 3.** Can we retain enough representatives for rounding before imposing any condition on the pattern? Yes. The finite proof works with growth by four. The frozen Section 3 used eight.

## A shorter count

Let E contain N nonnegative reals at pairwise distance at least δ > 0. Let B and K be positive integers, b = Bδ, and suppose every b-separated subset of E has at most Q points. If 4Q ≤ N, there is a subset S with

- N ≤ 2KB |S| and all distances between distinct members at least (K−1)b.
- For each z in S there are u,v in E with both z−u and v−z in [δ,b].

The points lacking a left neighbor within b are themselves b-separated. For any two of them, the smaller would otherwise be a left neighbor of the larger. The same holds on the right. Discard at most 2Q points, leaving at least N/2. The surviving points have distinct fine indices floor(x/δ). Select the largest class modulo KB. Two distinct indices in that class differ by at least KB, so the distance exceeds (KB−1)δ ≥ (K−1)b. This argument allows each witness to have been discarded. It need only belong to E.

For the frozen proof, set Q to the maximum packing size at the previous level. Avoidance passes to subsets. One can also use the number of occupied half-open parents of width b as Q, counting a grid point at the right endpoint in its own cell. Choosing alternate parent indices gives the parity estimate used in the finite cover.

**Formal scope.** Lean 4.19 with the frozen Mask import checked `Mask.interiors`, `Mask.cellSelection`, `Mask.richPacking` and `Mask.packing` in `Packing.lean`. The last two use the coarse packing and occupied-parent hypotheses respectively. The dependencies reported for all four are propext, Classical.choice and Quot.sound. These are finite existence statements. They do not supply a maximizing avoiding set, prove growth of the packing numbers, or establish a dimension result.

## An interval scheduling check

The test sought the largest possible S for a fixed E, δ, b and spacing. Filter eligible representatives using witnesses in the full source. With K > 1, place a half-open interval of length (K−1)b starting at each eligible point. Compatibility permits equality at the required distance. For these equal-value jobs, select the earliest finish and repeat, as in [Dieter van Melkebeek, Section 2.2, Algorithm 3](https://arxiv.org/pdf/2508.00776#page=7). Replacing the first job of any optimum by that choice leaves the suffix feasible. This gives a direct alternative when finite yield matters. It assumes fixed independent eligibility and equal value. The Lean proof uses residues.

Run `python3 selection.py`. Use each nonempty subset of 0 through 11 at δ = 1 and each subset of 0 through 16 with mutual distance at least δ = 2, excluding the empty set. Cross all 8,275 sets with B in {3,4,5,8} and K in {2,3,5}. Take Q to be the true maximum in the given E. Enumerate all subsets for both Q and the optimum on eligible sites, without scheduling or bound-based pruning.

- All 99,300 rows matched the independent optimum for scheduling. Of 15,093 rows with 4Q ≤ N, 66 had 8Q ≤ N and 9,825 also passed the sufficient test using occupied parents. There were 778 rich rows allowing multiple representatives. Scheduling improved the grid count in 775 rich rows and tied in the rest.
- Reducing the modulus to (K−1)B allows an invalid same-class pair in 28 rich rows. At δ = 2, B = 4, K = 2 take 0,2,4,7,9,11,14,16. The fine indices of 7 and 14 are 3 and 7. Their distance is 7, below 8. Dropping fine separation also fails. The set 0,1,2,3 with δ = 4 and b = 16 satisfies 4Q = N but has no witnesses at distance δ or larger.
- The small grid tests check selection alone. A separate example uses all 256 sums of distinct powers 4⁰ through 4⁷, measured in units of 4⁻⁸. Direct enumeration confirms that the larger gap of each ordered triple is at least twice the smaller, sufficient for open-window avoidance at ε = 1/6. At δ = 1 in those units, B = 64 and K = 19, the coarse packing size is 32 and 224 sites are eligible. The largest residue class gives three points. Scheduling gives eight, optimal since just eight cells of width 1,024 contain the eligible sites and the required distance is 1,152. This example does not assert global maximality of E.

The two-count argument is ready for independent review. For a tighter finite constant, test a rank-based thinning that retains every (K−1)B-th eligible point. Counting actual ordered gaps avoids the failed rounding shortcut.

Scratch inputs at handoff have SHA-256 `18ab5d3913d75929b6d20315d7ed82ca4500df7e3fc2e949762bce435303ace7` for Packing.lean and `ee58c17c5c5d8e0ac91433c198e6c826b70eba2c31eac99faab0f274ba36f9ad` for selection.py.
