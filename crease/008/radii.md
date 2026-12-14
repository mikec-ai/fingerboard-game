---
type: Project Plan
title: Study 008 · Executable radii and extreme hinge proof
generated:
  by: openai/codex
  at: '2026-12-14T01:25:04.991Z'
superbee_updated_by: openai/codex
---
# Executable radii and extreme hinge proof

[Study](../study-008.md) · 14 December 2026 · formalization

## Construct the table, then justify every lookup

In `crease/proof/Index.lean`, the even Manacher sweep stores a placeholder at index zero and appends each computed radius. At center h the prior entries are exact, the window center p is strictly earlier, and its radius s matches. In the covered case the reflected center 2p−h lies between 1 and h−1. Use its radius clipped to p+s−h. Otherwise start at zero. The executable extension inspects pairs up to the first disagreement or boundary. Its recursion corresponds to Gap.Expand, so Gap.center gives exactness and the cost of that step.

Crease.Gap.index_exact proves maximality of the computed radius at every interior hinge. Crease.Gap.comparison_bound proves at most 2n−1 gap comparisons per sweep, where **n counts gaps**. The invariant after k centers is comparisons ≤ k+p+s. It also handles an empty input by natural subtraction. The cost counts inspected pairs, excluding array operations, access costs of the input function and loop overhead. This verifies the Lean algorithm. Equivalence to emitted TypeScript requires separate evidence.

**Implementation correction.** Compiler IR inspection under Lean 4.19.0 showed that partial application of a function returning another function can move preprocessing into each lookup. This happened even with a let-bound table in the definition. Bind `let values := Crease.Gap.table gap n` once per word, outside the hinge loop, then use `values[h]?.getD 0`. This is definitionally equal to `Crease.Gap.index gap n h`. A uniform 8,000-gap run returned the expected minimum of h and n−h everywhere with 7,999 comparisons in the sweep.

An additional executable check enumerated 29,523 words of 1–9 gaps, lengths ascending then code from zero through 3^n−1. Gap i was 1 plus the i-th least significant ternary digit. For all 221,436 interior hinges, the table agreed with the length of the longest initial run of matching mirrored pairs computed from scratch. No word exceeded either the proven budget or that direct scan’s comparison count. This latter comparison is finite evidence.

## Force the selected geometry

In `crease/proof/Extreme.lean`, Crease.Mixed.forced assumes Good for a fixed full labeling and Extreme for a candidate h. Good requires a valid hinge in every marked subinterval. Extreme means the leftmost geometrically plausible hinge on the left half or the rightmost on the right half, allowing a midpoint on either side. Apply Good to the open interval centered at h reaching the nearer endpoint. A valid q there must equal h. Otherwise q itself or its reflection across h is plausible in the full strip and lies closer to that endpoint. The reflection argument uses only geometry. All mirrored mark pairs required for h lie inside the open interval, so the signs at h are compatible in the full strip. This supplies one implication of the selection argument in [Akitaya et al., §3, Lemma 3.1](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf#page=11). The connection between Good and successful routes is a separate obligation.

## Checks

From crease/proof with Lean 4.19.0, set LEAN_PATH to a fresh temporary directory and build Gap, Index, Model and Extreme in that order with `lean -o "$LEAN_PATH/Name.olean" Name.lean`, replacing Name with each module. The two index theorems report propext, Classical.choice and Quot.sound. The extreme theorem reports propext and Quot.sound. Reviewed file SHA-256 prefixes are 5afdbf39 and 5f7c488a respectively.
