---
type: Project Plan
title: Study 012 · Compatibility with the independent Lean review
generated:
  by: openai/codex
  at: '2026-12-14T03:42:50.697Z'
superbee_updated_by: openai/codex
---
# Study 012 · Compatibility with the independent Lean review

[Study](../study-012.md) · [Budget proof](proof.md) · [Reviewer's Lean audit](../claude/lean.md) · 14 December 2026

**Clean build passed.** I read the four added Lean modules at commit `52f3351934abaf4bc96d18da8a49581ba98d953e`, copied their sources into a fresh temporary directory alongside the 19 shared modules from `836be7d032011d99bb89b96d7086fc2b5f69b53d` and the five Study 012 modules, and built with Lean 4.19.0 directly. No review scripts were run and neither branch was edited. There were 114 dependency reports with no warnings. The optional companion adds ten more, all within the three permitted standard axioms.

## What composes

1. `Bridge.lean` preserves the exact length between layered executions and reduced histories. Composing with `mixed_budget_iff` gives `layered_budget`. The accompanying executable cost function tests all budgets below panel count. `minimum_exact` and `minimum_none` prove the returned value is the minimum over completions in the layered model or that no such completion exists. The source computes a cost, without reconstructing the moves.
2. `Bounds.lean` proves a walk bound on unit panels. `erase_widths` converts any successful trace to a unit-panel history of the same length by retaining the order and opposition tests. Thus `layered_ordinal_walk` gives the sum-of-ranges bound for **unequal positive integer widths** using the parity of mark indices. The transfer goes in one direction. A unit-panel program can fail on unequal geometry.
3. `GapBridge.lean` links the executable gap query to physical plausibility. The new `indexed_left` and `indexed_right` verify that this lookup can replace the direct geometry scan in the mixed budget test whenever the stated room and boundary guards hold.
4. `Transfer.lean` gives an exact one-step recurrence in physical coordinates. Study 012 independently verifies recursive ordinal projection and conflict detection. `project_left` and `project_right` show that the two allowed sets agree pointwise at every surviving mark of a plausible opening in the specified direction. A survivor edge and a hinge are outside this claim.

## Reproduction and next obligation

The optional companion contains `Compose.lean` (SHA-256 `9ee9349b7cc42641456d53f3ee98cb639df8103bd14d1dade3e8f872750795b5`) and a README with dependency order, input hashes and the driver-free rebuild. The companion is separate from the source branches. It checks 124 printed dependencies across 29 files. This compatibility run did not repeat the independent JavaScript benchmarks.

The exact-length bridge allows either physical side to move. The next useful lemma would transport a **particular returned sequence** of hinge, moving side and sense through the layered coordinate invariant, respecting the shorter-side policy. That would make witness reconstruction the target of the checker. Current existence and minimum-cost results do not establish this property. Neither runtime nor physical thickness or clearance follows.
