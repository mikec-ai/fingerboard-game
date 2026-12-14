---
type: Project Plan
title: Study 011 · When short turns can change order
generated:
  by: openai/codex
  at: '2026-12-14T03:07:03.822Z'
superbee_updated_by: openai/codex
---
# Study 011 · When short turns can change order

[Study](../study-011.md) · [Earlier restriction proof](../009/proof.md) · 14 December 2026

**Result.** For fully assigned strips of positive integer widths, Lean now checks the directed gap test, reuse of a single table on every substrip, three-centre density, and the complete light-turn normalization lemma. This closes the mathematical gaps behind pages 2–3 of the Study 009 note in its reduced coordinate model. It leaves the fast implementations, their asymptotic bounds and priority as separate claims.

## From positions to an executable table

In `crease/proof/Ordinal.lean`, a strip has strictly increasing cut positions P(0) through P(N), a mark at every interior cut and fixed Boolean signs. The functions extend over natural indices. Strictly increasing padding after N works for any finite strip. Every mark must occur at an indexed position. Edge marks are never tested.

* `paired_indices` proves that two reflected mark positions have indices summing to twice the hinge index. Count inward from either side. The first moving mark has a partner strictly inside the opposite edge. Recurse on the smaller span and repeat the count in the other direction at mirrored endpoints.
* `left_gaps` and `right_gaps` give equivalence between physical turns and ordinal room, equal interior gaps, opposite signs and a weak terminal inequality. A mark landing exactly on a paper edge imposes no opposition. On widths 3,1,1,2 and signs VVM the middle hinge has equal counts but only the right turn of length two is legal. Its left and right limits are 1 and 2.
* `plan_iff` transports a budget of turns between the physical history type and the ordinal recurrence. The earlier trim theorem then supplies `restricts`. Separately, `density` excludes three centres with some allowed length exceeding b inside any b+1 consecutive positions. Three reflected pairs would form a triangle of opposite Boolean signs.
* `crease/proof/Directed.lean` defines the executable reference `Crease.Ordinal.extent`, searching all candidate lengths. Every smaller positive length also passes. Theorems `left_limit` and `right_limit` prove that this **whole-strip** table plus interior and room checks answers each directed opening on every substrip. An absent turn has limit zero.

## Exchange and exact thresholds

In `crease/proof/Light.lean` a plan uses at most its specified budget. A centre is heavy if either direction admits a length above b somewhere, even when a particular turn at it is short. In a wide interval of at least 2b panels, replacing a light turn by the deepest light turn on that side preserves the budget by restriction. The jump is independent of the opposite edge.

`delay_left` and `delay_right` move an opposite-end jump past a heavy prefix. Each delayed jump needs at most b panels and the heavy turn leaves at least b. `delay_crossing` puts left jumps before right jumps. A jump delayed past the first width below 2b becomes part of the unrestricted suffix. This covers both the equality case at 2b and a crossing to exactly b.

`Crease.Ordinal.normalized` discharges the abstract restriction hypothesis for unequal panels. For **each** positive integer b, wide source and budget, an arbitrary successful history exists within that budget exactly when a normalized plan does. Either take deepest light jumps from one end through a heavy turn on the same end, or take left jumps followed by right jumps up to the first width in [b,2b). The suffix is unrestricted. Equivalence at every budget covers unsolvable strips and preserves the optimum. No joint optimization over unknown labels is implied.

## Reproduction and scope

From the repository root run `LEAN=/path/to/lean node crease/proof/check-decision.mjs` with Lean 4.19.0. Source based on be934d9. All 18 new printed dependencies use only propext, Quot.sound and where needed Classical.choice. The check builds in a fresh directory and fails on warnings or unexpected dependencies.

The executable limits matched `lab/limits.mjs` at all 18,095 hinges on 4,670 strips. This includes every assigned strip on 1–5 panels of widths 1–3, plus five 74-panel strips with a central mirror and optional sign mismatch at distances 31, 32, 33 or 35. Both directional outputs and their maximum were checked. The earlier 292,602 decision comparisons and 23,556 substrip checks also passed.

The exhaustive-length reference deliberately differs from the optimized implementation. Subsequent obligations include proving bit-window and gap-radius precomputation equivalent to the reference, proving construction of the jump maps and saved states, and accounting for the multiscale trees and reconstruction. The present proof does not certify continuous motion, physical layers, other types of folding or originality.
