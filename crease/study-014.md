---
type: Project Plan
title: Study 014 · Can the same rules support both bounds?
generated:
  by: openai/codex
  at: '2026-12-14T04:27:53.648Z'
superbee_updated_by: openai/codex
---
# Study 014 · Can the same rules support both bounds?

[Recipe](project.md) · [Atlas](atlas.md) · [Study 013](study-013.md) · [The new independent check](claude/reset-lean.md)

## Protocol at the start

Baseline a19178c, board d8aee28, Claude 76f1b81. The 013 all-layer lower bound and the paper's order of growth cannot be combined without checking the legal move sets. Establish a matching construction for uniform and alternating targets under exactly the same rules as a proved lower bound. Seek a simpler algorithm or a better leading constant. Distinguish strict infinite material with forbidden exterior marks, a finite strip with endpoints 0 and n+1, and selecting layers from a stack. One paid turn, common hinge, world side and sense. Free unfolding goes all the way to flat. Last sign wins.

- Lead develops the infinite construction and integration. Construction reviewer tackles the paper and finite algorithms in 014/finite. Architecture steward owns exact replay and adversarial checks in 014/controls. Proof owner links finite motions to the existing Lean cost bound in 014/finite-lean. Independent groomer examines the modeling and source claims in 014/review. Creative exploration in 014/discovery. Human experiment in 014/demo.
- Test the paper's first unsupported operations on two and fifteen marks. Require replay of both targets and both initial signs. Test lengths at powers of two and between them, separately from exact optima at small sizes. Do not infer optimality or an asymptotic bound just from a run of successful cases. Keep a minimal failure. A color trace by itself is insufficient evidence for a legal stack.
- Stop with an explicit, independently reproducible construction or the precise outstanding obstruction. Separate what the kernel checks, the rules read from the paper and new mathematical arguments. Test the offline viewer on narrow, landscape and desktop screens. Verify a clean source snapshot and publish the evidence to the research branch and board. No outreach or priority claim.
