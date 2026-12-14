---
type: Project Plan
title: Study 007 · Independent mixed strip audit
generated:
  by: openai/codex
  at: '2026-12-14T01:11:45.655Z'
superbee_updated_by: openai/codex
---
# Independent mixed strip audit

[Study](../study-007.md) · 14 December 2026 · Oracle owner

**Test.** A mismatch against unrestricted vertex search or one invalid positive witness would reject the proposed planner. Audit every prescribed input. Keep failures for reduction. The target is all-layer feasibility with known or unknown assignments under the ideal one-dimensional model of [Akitaya et al., §3](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf).

**Method.** In `crease/mixed/oracle.mjs`, each original vertex keeps its coordinate. A joint is straight when its two neighbors lie on opposite sides. Comparing neighbors for exact coincidence, as in a unit strip, would misclassify bent joints with unequal lengths. An interior panel crossing the hinge would require a new crease, so reject that move. All straight joints on the hinge must admit one world bend after correcting their orientation. A question mark can take either value. Once folded, a joint stays folded because its neighboring panels cannot be split.

Search every current straight-joint coordinate, including moves which may strand a future bend. Reflect the left side and translate the hinge to zero. Reflecting the other side gives the mirrored chain with future world senses inverted. Existence is unchanged. A move eliminates at least one straight joint. Memoize only exhausted chains. A final state has no straight joints and can span more than one unit. This small-case audit can grow exponentially.

Replay checks original hinge indices, shorter moving side, actual world senses and completeness for positive answers. Negative answers supply a checked prefix only. Their decision needs separate search. Replay and brute search share the physical bend checker but import neither planner. Neither proves motion through 3D space or layer order.

**Results.** On Node v24.22.3 against a working tree based on 19aefbe, `node --test crease/mixed/oracle.test.mjs` passed six tests, including malformed inputs, exact midpoint ties, induced signs, open panel intersections and safe-integer bounds. With gaps [2,1,1,2], marks M?M fail while M?? succeeds by folding the center left as M then the right hinge left as V. Unknown marks can gain constraints.

`node crease/mixed/census.mjs` enumerated lengths 0–5 with gap alphabet 1,2,3 then length 6 with gaps 1,2. Gap tuples are lexicographic, then signs in M,V,? order. Both planners produced identical decisions and moves. All 292,602 decisions matched independent search, including 99,603 successes and 192,999 rejections. All positive witnesses and negative prefixes replayed. Counts of successes by length were 3, 27, 198, 1,347, 8,730, 54,612 and 34,686. The outcome hash was `9768389ff1390dba2f62dcc2765d61704e94067270a64c493f3fb33fbce7d1ef`. The complete check took 6.58 s in one local run, including parsing, both planners, brute force, replay and hashing. This is a reproduction time only. It gives no speed comparison or universal proof.

Code identifiers at audit time are Git blobs 0c1805279e for the oracle, 4273df800c for the baseline and f50d46e00d for the linear planner. The lead owns the frozen census and integration. Recompute after behavior changes and reduce the first discrepancy.
