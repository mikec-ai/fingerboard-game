---
type: Research Note
title: Study 019 · One shared draw through the last reset
generated:
  by: openai/codex
  at: '2026-12-14T17:50:55.564Z'
superbee_updated_by: openai/codex
---
# From an average to one certified program

[Study 019](../study-019.md) · [Formal statement](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/Sharp.lean) · [Proof map](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/README.md)

## One draw, many centers

Lane entries are pending, reusable or unavailable. A draw chooses one scale and one radius. An invalid pair kills a live center. At its first success a center leaves the live list, and its credit is frozen. Game.run optimizes the sum for the live list with one shared decision. Each candidate is scored in exact nonnegative integers. Game.solve_contract retains the earliest of the largest groups to reach their goal on the same turn. The chronological contract matters before radii can be sorted for physical use.

The scale law counts ordered pairs. The implementation sums the triangular histogram of their absolute differences, scales by the least common multiple of the squared widths, sorts widths and tries each possible radius once per width. The histogram, denominator and ascending tie rule are now part of the executable that the theorem concerns. Width ties are consequential. Reversing [2,8] in the independent oracle loses all three winners in a synthetic 32-site example. A separate regression deliberately gives the runner descending [8,2].

Averaging allows multiplicities. Physical endpoints must be distinct. On 327 artificial small inputs, 106 chosen prefixes repeat a radius. Deduplicating the sites would leave 269 of 435 centers below the required count. They stress selection outside the theorem regime. Lane.selection proves scale separation under its true hypotheses. Crease.Credits.dense in the source file Dense.lean selects an actual cell and fan, proves uniqueness of subset translations and invokes Law.distinct to exclude collisions across centers. Counting fresh sites happens only after that step.

## From the first assignment through the last reset

The same finite Harvest handles dense and sparse cases. Pairing uses the shortest interval containing a quota and a signed shift, then keeps both copies for each surviving point. Fan discards extremes while halving and uses the nearest chosen extreme as pivot. This eliminates the exceptional equality case for doubled distances. Sparse needs at least one pairing so the tail fits its guarded interior. Depth.sparse_pos and Pairs.moving_span prove it.

Crease.Credits.finish recurses on actual pending labels, preserving availability under recoloring, decreasing the pending count and returning Price.Run for the very same turn count. Palette.lean and SideFinish.lean add the dyadic background, both edges, singletons and a possible clipped site. Whole.lean builds both children by a stride-three lift. Lift.lean uses the fact that three unit steps spanning distance three have a single orientation. From this the sign and strict hinge checks lift without assuming a layer-order simulator.

## Explicit error rather than a variable J

For error 1/d choose e = 7d, then J from Limits.size e, independent of n. Write L = floor(log₂ n), s = floor(log₂ L)+1, P = L−40s², C = L⁴, T = 2^(2s²), b = 4s. A Bernoulli inequality bounds the entire accumulated pairing loss. The schedules, positive depth, room, leaf allowance, and overhead follow from a single explicit lower threshold on s. This is where a cost theorem conditional on a tree becomes a theorem about all words. Ratio.tree gives e L k ≤ (e+7)n. Cancelling seven proves the exact tolerance requested. There is no machine-checked execution-time guarantee for constructing the entire program.

## Transfer

The formal theorem uses the same certificate on both sides and has a blank-memory version. The integer proof does not establish priority or mechanize real stack order. Recheck the published inclusion in the [model audit](../018/model.md) and [independent review](review.md). In a larger rewind model do not move the lower bound by inclusion.
