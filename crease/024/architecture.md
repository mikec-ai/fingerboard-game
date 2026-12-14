---
type: Research Note
title: Study 024 · The first split and the line test
generated:
  by: openai/codex
  at: '2026-12-14T22:57:38.382Z'
superbee_updated_by: openai/codex
---
# Study 024 · The first split and the line test

[Study 024](../study-024.md) · [Study 023](../study-023.md) · [Architecture](../architecture.md) · [Fable's transfer argument](../claude/transfer-unify.md)

**14 December 2026 · architecture handoff.** Lean 4.19, Mathlib 4.19. The local results below concern a fixed mask under independent parent shifts, or a separate family of closed cells on the line. They make no claim of novelty or global optimality.

## What a triple must remember

In `crease/balance/Branch.lean`, `branch` takes three ordered points in any limit history and any lower bound g on positive cyclic gaps. In shared coordinates u ↦ pu − c with p > 0, the three points occupy closed unit cells in one rotated row. The outer cells differ. Two points sharing a cell have distance at most (M−g+1)/M in these coordinates. This holds without assuming avoidance, a particular tolerance, or even a nonadjacency test.

The small example M = 4, digits {0,2}, shows why the second level matters. Choosing two endpoints of [0,1] independently gives width 1. No rotation of {0,2} contains both 0 and 3. The largest actual width in that cell is 3/4. At the other extreme, g = 1 permits width 1. Imposing unique addresses would make touching endpoints harder to handle.

The proof chooses the least level admitting mixed owners **and a compatible further refinement**. Existence follows from shrinking grid cells and the history itself. The selected refinement only needs to witness compatibility. If its three owners had different parents, the actual step to those owners would witness an earlier split. For a shared cell the same next shift serves both points, so its wrap gap bounds their span. This reduces an infinite history to local data without choosing an infinite address for either endpoint.

## A separate test for ordinary cells

In `Plain.lean`, `plain_iff` identifies the geometric hypothesis on Fable's ordinary unit cells with `lineRule f d` for any injective integer labels bounded by d. Three hits strictly inside windows of radius r/14 are forbidden when their cell owners are mixed. Two owners may coincide. No cyclic wrap or extra refinement applies here. This checks the hypothesis itself. Other steps of the transfer argument remain separate.

For ordered labels i ≤ j ≤ k, i < k, write D = i+k−2j. Offsetting the two outer points identically preserves their span. The middle offset can cancel D entirely when |D| ≤ 2, or reduce its magnitude by two otherwise. With a = j−i and b = k−j this gives 4a+7 ≤ 3b or 4b+7 ≤ 3a. Repeated owners give minimum spacing three. At labels (0,5,14), points (0,6,14) attain exact errors 1/2 for targets starting at −1/2 with step 7. Equality is safe. At (0,5,13), points (0,6,13) have errors 1/4 with start −1/4 and step 13/2, a strict violation.

## Independent executable comparison

From the repository root run

    python3 -B crease/tradeoff/compare_lean.py --mathlib /path/to/mathlib4
    python3 -B crease/survival/compare_lean.py --mathlib /path/to/mathlib4

With freshly built modules on LEAN_PATH each command also supports `--built`. The new Python control enumerates endpoints in integer units of 1/M². Three distinct root cells can preserve their endpoints separately. A repeated cell uses endpoints from two separate retained children of one rotated row. Each endpoint then has its own future choices. The largest ratio (z−x)/|x+z−2y| gives the replay threshold, with an exact progression rejecting every finite ratio. Singletons have no triple and use the input floor of one. No gap formula, interval-conflict code or search result enters this control.

Lean's `budget` and the control agreed on **33,208 probes across 4,084 masks**. These cover all 4,082 nonempty labelled masks through base 11 plus two three-owner tests, M = 35 {0,5,14} at R = 7 and M = 26 {0,3,11} at R = 23/5. Every finite threshold p/q was tested on the boundary and at (2p ± 1)/(2q). Fixed probes include malformed fractions, R < 1 and unreduced 14/2. Among all 4,084 masks there were 223 finite thresholds and 167 acceptances at ε = 1/14, including three ties. Study 023 still reports 65,518 masks, 591 acceptances and an accepted gain mask. These are runtime checks. The infinite quantifiers belong to the Lean theorems.

Two extra finite checks challenged the reductions directly.

* For each of 1,981 masks with at least two digits through base 10, compute the minimum positive directed cyclic gap g. Across all 17,994 rotations, max(row)+1−min(row) never exceeded M−g+1. Exactly 5,541 rows hit equality, with at least one per mask.
* For each 1 ≤ k ≤ 64 and 0 ≤ j ≤ k, maximize z−x−7|x+z−2y| over x = 0,1,2, y = 2j,2j+1,2j+2 and z = 2k,2k+1,2k+2. The doubled grid includes corners and every edge intersection with the zero-defect plane. Nonpositivity matched the line inequality for all 2,144 cases. There were 1,728 passes including 18 ties.

## Maintenance decisions

`Avoid.lean` exposes four existing refinement helpers, `below`, `finer`, `scaled` and `child_label`. Its proofs stay unchanged. `Fit.lean` now factors the individual-point lemma `fit_points` out of `fit_bound`. The line bridge reuses it and `LocalCost.three_cost`. The Python studies share only Lean toolchain setup and import compilation through `survival.compare_lean.evaluate`. Their mathematical checks stay independent.

A generic address framework would add an unnecessary endpoint-choice obligation. Revisit a common interface if a second refinement law needs the same split. For level-dependent masks, separate the current row from the next row's wrap bound. Reusing one M and g for both without a uniform bound would be unjustified. The direct line test remains useful as a separate control because it deliberately omits that next row.
