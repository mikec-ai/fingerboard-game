---
type: Project Plan
title: Study 010 · Proof of the visible panel test
generated:
  by: openai/codex
  at: '2026-12-14T02:30:15.862Z'
superbee_updated_by: openai/codex
---
# Study 010 · Proof of the visible panel test

[Study](../study-010.md) · 14 December 2026 · Lean 4.19.0 with Std

## Which reflections suffice?

In `crease/proof/Visibility.lean`, `Crease.Mixed.visibility_iff` characterizes feasibility for uneven strips with any initial pins. Use integer coordinates and original cuts at marks and paper edges. Two end panels [a,u] and [v,b] see each other if every intervening panel is strictly shorter than both. Choose **one** complete sign assignment extending the pins on the query. For every visible pair contained in it, the midpoint of u and v must be a mark. Every mark in [u,v] must reflect to a mark across that midpoint, with opposite sign except at the midpoint itself. These tests are necessary and sufficient. Adjacent panels have u = v and pass automatically.

* Necessity follows by restriction of the same signed route. An off-centre opening reflects the next interior panel after the image of an end mark into the open interior of an end panel. Its far mark has no partner there. The two directions are proved in `visible_center`. The remaining local test is `visible_local`.
* For sufficiency, take a shorter end panel, choosing either on equality. The first other panel at least as wide exists because the opposite end qualifies. The two are visible. Their midpoint fold still works on the larger strip, since the overlap ends within the chosen panel. Recurse on the retained side, strictly decreasing its length.
* `visible_nested` proves the noncrossing property of the closed spans of inner marks. At a crossing each of two panels would be strictly shorter than the other. Two spans may have disjoint marks while sharing an end panel.

This proof uses the restriction theorem directly. The original nearest-hinge proposal is also exact by `Frontier.lean`'s `sections_iff`, using the earlier exchange argument. It still requires geometry coverage on all contained sections. Visibility removes that requirement. Neither local formulation allows unrelated choices of a free sign on overlapping sections.

## Exact reference for cut queries

`feasible_sub` retains the original witness under trimming, dropping pins on new edges. For each right cut r the executable `frontier` returns the first feasible left cut, admitting r as the empty sentinel. `frontier_iff` and `frontier_mono` prove that this threshold answers queries and never decreases. For any failed query `canonical` returns the largest impossible start and then the earliest impossible end, independently of the original start. `proper_trim` proves every strictly smaller contained cut interval is feasible.

## Reproduction and limits

Run `LEAN=/path/to/lean node crease/proof/check-decision.mjs` from the repository root with Lean 4.19.0. The runner rebuilds modules, checks reported theorem dependencies and compares the executable Lean reference with the JavaScript index and independent vertex recursion. The fixed bridge covers all assignments on 1–4 panels of widths 1–3, plus four assignments on widths 31122113. Across 2,464 strips it verifies 23,556 nonempty sections and 1,701 failed queries with matching blockers. The original 292,602 mixed decisions remain separate.

The mathematical equivalence is general in the stated model. The reference enumerates physical coordinates. The translation to ordinal indices, stack enumeration, compressed class operations, cost statistics and runtime of the fast implementation remain outside these proofs. No physical folding claim follows.
