---
type: Project Plan
title: Study 012 · Verified mixed budget search
generated:
  by: openai/codex
  at: '2026-12-14T03:30:41.583Z'
superbee_updated_by: openai/codex
---
# Study 012 · Verified mixed budget search

[Study](../study-012.md) · [Coordinate bridge](../011/proof.md) · 14 December 2026

**What Lean checks.** `Crease.Slack.mixed_budget_iff` relates an executable decision to the earlier unrestricted signed history model. On any nonempty consecutive section of a strip with positive integer panel widths and arbitrary M, V or free marks, the decision accepts budget k exactly when some **single** total assignment respecting the pins has a legal history of length at most k. The theorem covers both positive and negative answers. The first accepted budget is therefore optimal whenever a solution exists. This is a corollary for any correct iteration over budgets.

## Why the search can omit turns

* In `crease/proof/Slack.lean`, `trace_iff` attaches a list of surviving panel counts to the actual physical hinges and moving sides of a history. `weighted_deficit` gives n + Σᵢ 2ⁱ(2nᵢ₊₁−nᵢ) = 2ᵐ, where m is that history's length. The counts strictly decrease and 2nᵢ₊₁ ≥ nᵢ. These are counts of panels, irrespective of their physical widths.
* A budget k may exceed m. At any actual prefix of i turns, `prefix_bound` puts the remaining unused capacity between zero and ⌊(2ᵏ−n)/2ⁱ⌋. If the original slack is less than 2ⁱ, `forced_suffix` forces all later counts to halve. `forced_hinge` forces the central **index** at zero current slack. Signs and even the direction still require a test.
* In `SlackSearch.lean`, `flap_iff` gives exactly the arithmetic range max(1,n−2ᵇ) through ⌊n/2⌋ with b turns available **after** this one. `branches` bounds the number of candidate widths by ⌊D/2⌋+1 for D = 2ᵇ⁺¹−n ≥ 0. Interior mirrored widths make the end-panel comparison sufficient to select a moving side at equal counts. If both sides fit, `tie_left` reflects the successful suffix and inverts its signs under the same complete original assignment. `budget_iff` verifies the executable fixed-label search using the [previous directional test](../011/proof.md).

## Why a mixed child keeps every promise

`SlackMixed.lean` represents the allowed senses at each mark by two Boolean values. The projected survivor intersects its own allowed set with the complement of its reflected partner's. A failed intersection is an immediate conflict. A live hinge may take any allowed sense.

In one direction the same complete assignment witnesses each surviving mark. In the other direction, start from a successful completion of the child. Keep every stationary sign, restore each deleted mark with the opposite sign to its partner, and choose an allowed hinge sign. The local geometry test uses the same open interior as the physical model. `search_congr` proves that changing labels outside the surviving open interval cannot disturb its continuation. `projection_iff` and `mixed_budget_iff` combine these steps up the entire search tree. No claim that a mere count of pins suffices enters this proof.

## What the partition counts

For a tight deadline with 2ᵏ < 2n and n ≤ 2ᵏ, `unique_shape` in `Slack.lean` recovers one strictly decreasing panel-count trajectory from each length-k vector of nonnegative deficits of weighted total 2ᵏ−n. `decode_deficits` proves the inverse. The strict inequality excludes a zero-length flap during reconstruction.

`SlackBinary.lean` attaches a binary flag to each positive deficit. At zero the flag is fixed to zero. Encoding saves one copy for each flag and writes twice their total binary value as the number of ones. The remaining multiplicities shift up one power of two. `ordinary_weight`, `recover_ordinary` and `ordinary_recover` check the doubled weight and both inverse directions using padded digit lists. `partition_shape` recovers a valid count trajectory from each multiplicity list of total 2D at the tight deadline. This verifies the arithmetic underlying the viewer. It does not certify every oriented trajectory on a particular signed or uneven strip.

## Reproduce

From the repository root with Lean 4.19.0 and Node 24, run `LEAN=/path/to/lean node crease/proof/check-slack.mjs`. Source based on 836be7d. The runner builds in a fresh directory, checks 26 new printed theorem dependencies against the approved core axioms and executes `SlackFixtures.lean`.

* All 22,143 width and pin cases on 1–5 panels with widths 1–3, plus all 9,841 unit cases through nine panels, overlap on 121 strips. Each was checked at every budget from zero through panel count. Eight further strips at 15 and 16 panels use a first width of one or two, other widths one, and all-free or all-M pins. These use budgets zero through five.
* Across 31,871 distinct strips and 222,966 budget queries, the executable Lean decision, independent material-vertex optimum and both JavaScript projection methods agree. Of these queries, 81,044 succeeded. Both witnesses for each success passed independent vertex replay. The runner also checks each witness's weighted identity, floor bound, forced suffix and direction at equal counts.
* The mathematical proof applies to the reduced integer-coordinate model. Mutable logs, rollback and the fast JavaScript mirror tables are compared empirically. The theorem does not certify those implementations, a runtime bound, floating-point inputs, continuous clearance, physical thickness, or priority.
